package com.dosemate.v2.service;

import com.dosemate.v2.dto.MedicineDtos.*;
import com.dosemate.v2.entity.Inventory;
import com.dosemate.v2.entity.MedicationSchedule;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.exception.AppException;
import com.dosemate.v2.exception.ResourceNotFoundException;
import com.dosemate.v2.repository.DoseRecordRepository;
import com.dosemate.v2.repository.InventoryRepository;
import com.dosemate.v2.repository.MedicationScheduleRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Service
public class MedicineService {

    private final MedicineRepository medicineRepository;
    private final MedicationScheduleRepository scheduleRepository;
    private final InventoryRepository inventoryRepository;
    private final DoseRecordRepository doseRecordRepository;
    private final UserRepository userRepository;
    private final ScheduleGeneratorService scheduleGeneratorService;

    public MedicineService(MedicineRepository medicineRepository,
                           MedicationScheduleRepository scheduleRepository,
                           InventoryRepository inventoryRepository,
                           DoseRecordRepository doseRecordRepository,
                           UserRepository userRepository,
                           ScheduleGeneratorService scheduleGeneratorService) {
        this.medicineRepository = medicineRepository;
        this.scheduleRepository = scheduleRepository;
        this.inventoryRepository = inventoryRepository;
        this.doseRecordRepository = doseRecordRepository;
        this.userRepository = userRepository;
        this.scheduleGeneratorService = scheduleGeneratorService;
    }

    @Transactional
    public MedicineResponse createMedicine(Long userId, MedicineRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));

        Medicine medicine = new Medicine();
        medicine.setUserId(userId);
        medicine.setName(request.getName().trim());
        medicine.setDosage(request.getDosage().trim());
        medicine.setDosageUnit(request.getDosageUnit().trim());
        medicine.setMedicineType(request.getMedicineType().trim().toUpperCase());
        medicine.setUnitsPerDose(request.getUnitsPerDose());
        medicine.setStartDate(request.getStartDate());
        medicine.setEndDate(request.getEndDate());
        medicine.setOngoing(request.isOngoing());
        medicine.setPaused(false);

        Medicine savedMed = medicineRepository.save(medicine);

        // Schedule
        MedicationSchedule schedule = new MedicationSchedule();
        schedule.setMedicineId(savedMed.getId());
        schedule.setFrequencyType(request.getFrequencyType());
        schedule.setTimesPerDay(request.getTimesPerDay());
        schedule.setDoseTimes(request.getDoseTimes().trim());
        schedule.setSelectedDays(request.getSelectedDays() != null ? request.getSelectedDays().trim() : "EVERY_DAY");
        MedicationSchedule savedSchedule = scheduleRepository.save(schedule);

        // Inventory
        Inventory inventory = new Inventory();
        inventory.setMedicineId(savedMed.getId());
        inventory.setCurrentQuantity(request.getInitialQuantity() != null ? request.getInitialQuantity() : BigDecimal.ZERO);
        inventory.setUnit(savedMed.getDosageUnit());
        inventory.setLowStockThreshold(request.getLowStockThreshold() != null ? request.getLowStockThreshold() : new BigDecimal("5.00"));
        Inventory savedInventory = inventoryRepository.save(inventory);

        // Generate upcoming doses (7 days ahead)
        scheduleGeneratorService.generateDosesForMedicine(user, savedMed, savedSchedule, 7);

        return mapToResponse(savedMed, savedSchedule, savedInventory);
    }

    public List<MedicineResponse> getMedicines(Long userId) {
        List<Medicine> medicines = medicineRepository.findByUserId(userId);
        List<MedicineResponse> responses = new ArrayList<>();

        for (Medicine med : medicines) {
            MedicationSchedule schedule = scheduleRepository.findByMedicineId(med.getId()).orElse(null);
            Inventory inventory = inventoryRepository.findByMedicineId(med.getId()).orElse(null);
            responses.add(mapToResponse(med, schedule, inventory));
        }
        return responses;
    }

    public MedicineResponse getMedicineById(Long userId, Long id) {
        Medicine medicine = medicineRepository.findByUserIdAndId(userId, id)
                .orElseThrow(() -> new ResourceNotFoundException("Medicine", id));

        MedicationSchedule schedule = scheduleRepository.findByMedicineId(id).orElse(null);
        Inventory inventory = inventoryRepository.findByMedicineId(id).orElse(null);
        return mapToResponse(medicine, schedule, inventory);
    }

    @Transactional
    public MedicineResponse updateMedicine(Long userId, Long id, MedicineRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));

        Medicine medicine = medicineRepository.findByUserIdAndId(userId, id)
                .orElseThrow(() -> new ResourceNotFoundException("Medicine", id));

        medicine.setName(request.getName().trim());
        medicine.setDosage(request.getDosage().trim());
        medicine.setDosageUnit(request.getDosageUnit().trim());
        medicine.setMedicineType(request.getMedicineType().trim().toUpperCase());
        medicine.setUnitsPerDose(request.getUnitsPerDose());
        medicine.setStartDate(request.getStartDate());
        medicine.setEndDate(request.getEndDate());
        medicine.setOngoing(request.isOngoing());

        Medicine updatedMed = medicineRepository.save(medicine);

        MedicationSchedule schedule = scheduleRepository.findByMedicineId(id)
                .orElse(new MedicationSchedule());
        schedule.setMedicineId(updatedMed.getId());
        schedule.setFrequencyType(request.getFrequencyType());
        schedule.setTimesPerDay(request.getTimesPerDay());
        schedule.setDoseTimes(request.getDoseTimes().trim());
        schedule.setSelectedDays(request.getSelectedDays() != null ? request.getSelectedDays().trim() : "EVERY_DAY");
        MedicationSchedule updatedSchedule = scheduleRepository.save(schedule);

        Inventory inventory = inventoryRepository.findByMedicineId(id).orElse(null);
        if (inventory != null) {
            inventory.setUnit(updatedMed.getDosageUnit());
            if (request.getLowStockThreshold() != null) {
                inventory.setLowStockThreshold(request.getLowStockThreshold());
            }
            inventoryRepository.save(inventory);
        }

        // Reschedule upcoming pending doses
        doseRecordRepository.deleteByMedicineIdAndStatusAndScheduledTimeAfter(updatedMed.getId(), "PENDING", Instant.now());
        if (!updatedMed.isPaused()) {
            scheduleGeneratorService.generateDosesForMedicine(user, updatedMed, updatedSchedule, 7);
        }

        return mapToResponse(updatedMed, updatedSchedule, inventory);
    }

    @Transactional
    public MedicineResponse pauseMedicine(Long userId, Long id) {
        Medicine medicine = medicineRepository.findByUserIdAndId(userId, id)
                .orElseThrow(() -> new ResourceNotFoundException("Medicine", id));

        medicine.setPaused(true);
        medicineRepository.save(medicine);

        // Remove future pending doses only
        doseRecordRepository.deleteByMedicineIdAndStatusAndScheduledTimeAfter(id, "PENDING", Instant.now());

        MedicationSchedule schedule = scheduleRepository.findByMedicineId(id).orElse(null);
        Inventory inventory = inventoryRepository.findByMedicineId(id).orElse(null);
        return mapToResponse(medicine, schedule, inventory);
    }

    @Transactional
    public MedicineResponse resumeMedicine(Long userId, Long id) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));

        Medicine medicine = medicineRepository.findByUserIdAndId(userId, id)
                .orElseThrow(() -> new ResourceNotFoundException("Medicine", id));

        medicine.setPaused(false);
        medicineRepository.save(medicine);

        MedicationSchedule schedule = scheduleRepository.findByMedicineId(id)
                .orElseThrow(() -> new AppException("Medication schedule not found for medicine: " + id));

        // Generate future doses
        scheduleGeneratorService.generateDosesForMedicine(user, medicine, schedule, 7);

        Inventory inventory = inventoryRepository.findByMedicineId(id).orElse(null);
        return mapToResponse(medicine, schedule, inventory);
    }

    @Transactional
    public void deleteMedicine(Long userId, Long id) {
        Medicine medicine = medicineRepository.findByUserIdAndId(userId, id)
                .orElseThrow(() -> new ResourceNotFoundException("Medicine", id));

        // Note: dose_records are preserved via ON DELETE SET NULL constraint.
        // We delete future PENDING doses so the user doesn't see future doses for a deleted medicine:
        doseRecordRepository.deleteByMedicineIdAndStatusAndScheduledTimeAfter(id, "PENDING", Instant.now());

        inventoryRepository.deleteByMedicineId(id);
        scheduleRepository.deleteByMedicineId(id);
        medicineRepository.delete(medicine);
    }

    @Transactional
    public InventoryDto refillInventory(Long userId, Long medicineId, RefillRequest request) {
        medicineRepository.findByUserIdAndId(userId, medicineId)
                .orElseThrow(() -> new ResourceNotFoundException("Medicine", medicineId));

        Inventory inventory = inventoryRepository.findByMedicineId(medicineId)
                .orElseThrow(() -> new ResourceNotFoundException("Inventory for medicine", medicineId));

        inventory.setCurrentQuantity(inventory.getCurrentQuantity().add(request.getAdditionalQuantity()));
        Inventory saved = inventoryRepository.save(inventory);

        Medicine med = medicineRepository.findById(medicineId).orElse(null);
        String medName = med != null ? med.getName() : "";
        boolean isLow = saved.getCurrentQuantity().compareTo(saved.getLowStockThreshold()) <= 0;
        return new InventoryDto(saved.getMedicineId(), medName, saved.getCurrentQuantity(), saved.getUnit(), saved.getLowStockThreshold(), isLow);
    }

    private MedicineResponse mapToResponse(Medicine med, MedicationSchedule schedule, Inventory inventory) {
        MedicineResponse res = new MedicineResponse();
        res.setId(med.getId());
        res.setName(med.getName());
        res.setDosage(med.getDosage());
        res.setDosageUnit(med.getDosageUnit());
        res.setMedicineType(med.getMedicineType());
        res.setUnitsPerDose(med.getUnitsPerDose());
        res.setStartDate(med.getStartDate());
        res.setEndDate(med.getEndDate());
        res.setOngoing(med.isOngoing());
        res.setPaused(med.isPaused());

        if (schedule != null) {
            res.setFrequencyType(schedule.getFrequencyType());
            res.setTimesPerDay(schedule.getTimesPerDay());
            res.setDoseTimes(schedule.getDoseTimes());
            res.setSelectedDays(schedule.getSelectedDays());
        }

        if (inventory != null) {
            boolean isLow = inventory.getCurrentQuantity().compareTo(inventory.getLowStockThreshold()) <= 0;
            res.setInventory(new InventoryDto(
                    inventory.getMedicineId(),
                    med.getName(),
                    inventory.getCurrentQuantity(),
                    inventory.getUnit(),
                    inventory.getLowStockThreshold(),
                    isLow
            ));
        }

        return res;
    }
}
