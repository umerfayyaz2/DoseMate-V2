package com.dosemate.v2.service;

import com.dosemate.v2.dto.DoseDtos.*;
import com.dosemate.v2.dto.MedicineDtos.InventoryDto;
import com.dosemate.v2.entity.DoseRecord;
import com.dosemate.v2.entity.Inventory;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.exception.AppException;
import com.dosemate.v2.exception.ResourceNotFoundException;
import com.dosemate.v2.repository.DoseRecordRepository;
import com.dosemate.v2.repository.InventoryRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.*;
import java.util.ArrayList;
import java.util.List;

@Service
public class DoseService {

    private final DoseRecordRepository doseRecordRepository;
    private final InventoryRepository inventoryRepository;
    private final MedicineRepository medicineRepository;
    private final UserRepository userRepository;

    public DoseService(DoseRecordRepository doseRecordRepository,
                       InventoryRepository inventoryRepository,
                       MedicineRepository medicineRepository,
                       UserRepository userRepository) {
        this.doseRecordRepository = doseRecordRepository;
        this.inventoryRepository = inventoryRepository;
        this.medicineRepository = medicineRepository;
        this.userRepository = userRepository;
    }

    public List<DoseRecordResponse> getTodayDoses(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));

        ZoneId userZone;
        try {
            userZone = ZoneId.of(user.getTimezone());
        } catch (Exception e) {
            userZone = ZoneOffset.UTC;
        }

        LocalDate todayLocal = LocalDate.now(userZone);
        Instant startOfDayUtc = todayLocal.atStartOfDay(userZone).toInstant();
        Instant endOfDayUtc = todayLocal.plusDays(1).atStartOfDay(userZone).toInstant().minusNanos(1_000_000);

        List<DoseRecord> doses = doseRecordRepository.findByUserIdAndScheduledTimeBetweenOrderByScheduledTimeAsc(
                userId, startOfDayUtc, endOfDayUtc);

        List<DoseRecordResponse> response = new ArrayList<>();
        for (DoseRecord d : doses) {
            response.add(mapToResponse(d));
        }
        return response;
    }

    @Transactional
    public ActionDoseResponse takeDose(Long userId, Long doseId) {
        DoseRecord dose = doseRecordRepository.findByUserIdAndId(userId, doseId)
                .orElseThrow(() -> new ResourceNotFoundException("DoseRecord", doseId));

        if ("TAKEN".equalsIgnoreCase(dose.getStatus())) {
            InventoryDto invDto = getInventoryDto(dose.getMedicineId());
            return new ActionDoseResponse("Dose is already marked as taken.", mapToResponse(dose), invDto);
        }

        // Handle inventory decrement
        InventoryDto updatedInventoryDto = null;
        if (dose.getMedicineId() != null) {
            Inventory inventory = inventoryRepository.findByMedicineId(dose.getMedicineId()).orElse(null);
            if (inventory != null) {
                BigDecimal units = dose.getUnitsPerDose() != null ? dose.getUnitsPerDose() : BigDecimal.ONE;
                if (inventory.getCurrentQuantity().compareTo(units) < 0) {
                    throw new AppException("Insufficient inventory stock (" + inventory.getCurrentQuantity() +
                            " " + inventory.getUnit() + ") to take " + units + " " + inventory.getUnit() + ". Please refill first.");
                }
                inventory.setCurrentQuantity(inventory.getCurrentQuantity().subtract(units));
                Inventory savedInv = inventoryRepository.save(inventory);
                updatedInventoryDto = toInventoryDto(savedInv, dose.getMedicineName());
            }
        }

        Instant now = Instant.now();
        dose.setStatus("TAKEN");
        dose.setTakenAt(now);
        dose.setActedAt(now);
        DoseRecord savedDose = doseRecordRepository.save(dose);

        return new ActionDoseResponse("Dose taken successfully.", mapToResponse(savedDose), updatedInventoryDto);
    }

    @Transactional
    public ActionDoseResponse skipDose(Long userId, Long doseId) {
        DoseRecord dose = doseRecordRepository.findByUserIdAndId(userId, doseId)
                .orElseThrow(() -> new ResourceNotFoundException("DoseRecord", doseId));

        // If dose was previously TAKEN, refund the inventory
        InventoryDto updatedInventoryDto = null;
        if ("TAKEN".equalsIgnoreCase(dose.getStatus()) && dose.getMedicineId() != null) {
            Inventory inventory = inventoryRepository.findByMedicineId(dose.getMedicineId()).orElse(null);
            if (inventory != null) {
                BigDecimal units = dose.getUnitsPerDose() != null ? dose.getUnitsPerDose() : BigDecimal.ONE;
                inventory.setCurrentQuantity(inventory.getCurrentQuantity().add(units));
                Inventory savedInv = inventoryRepository.save(inventory);
                updatedInventoryDto = toInventoryDto(savedInv, dose.getMedicineName());
            }
        } else if (dose.getMedicineId() != null) {
            updatedInventoryDto = getInventoryDto(dose.getMedicineId());
        }

        Instant now = Instant.now();
        dose.setStatus("SKIPPED");
        dose.setTakenAt(null);
        dose.setActedAt(now);
        DoseRecord savedDose = doseRecordRepository.save(dose);

        return new ActionDoseResponse("Dose skipped successfully.", mapToResponse(savedDose), updatedInventoryDto);
    }

    @Transactional
    public ActionDoseResponse undoTake(Long userId, Long doseId) {
        DoseRecord dose = doseRecordRepository.findByUserIdAndId(userId, doseId)
                .orElseThrow(() -> new ResourceNotFoundException("DoseRecord", doseId));

        if (!"TAKEN".equalsIgnoreCase(dose.getStatus())) {
            throw new AppException("Cannot undo take: Dose is not in TAKEN status.");
        }

        // Refund inventory
        InventoryDto updatedInventoryDto = null;
        if (dose.getMedicineId() != null) {
            Inventory inventory = inventoryRepository.findByMedicineId(dose.getMedicineId()).orElse(null);
            if (inventory != null) {
                BigDecimal units = dose.getUnitsPerDose() != null ? dose.getUnitsPerDose() : BigDecimal.ONE;
                inventory.setCurrentQuantity(inventory.getCurrentQuantity().add(units));
                Inventory savedInv = inventoryRepository.save(inventory);
                updatedInventoryDto = toInventoryDto(savedInv, dose.getMedicineName());
            }
        }

        dose.setStatus("PENDING");
        dose.setTakenAt(null);
        dose.setActedAt(null);
        DoseRecord savedDose = doseRecordRepository.save(dose);

        return new ActionDoseResponse("Dose reverted to pending.", mapToResponse(savedDose), updatedInventoryDto);
    }

    @Transactional
    public ActionDoseResponse undoSkip(Long userId, Long doseId) {
        DoseRecord dose = doseRecordRepository.findByUserIdAndId(userId, doseId)
                .orElseThrow(() -> new ResourceNotFoundException("DoseRecord", doseId));

        if (!"SKIPPED".equalsIgnoreCase(dose.getStatus())) {
            throw new AppException("Cannot undo skip: Dose is not in SKIPPED status.");
        }

        dose.setStatus("PENDING");
        dose.setTakenAt(null);
        dose.setActedAt(null);
        DoseRecord savedDose = doseRecordRepository.save(dose);

        InventoryDto updatedInventoryDto = getInventoryDto(dose.getMedicineId());
        return new ActionDoseResponse("Dose reverted to pending.", mapToResponse(savedDose), updatedInventoryDto);
    }

    public List<DoseRecordResponse> getHistory(Long userId, String status, Instant startDate, Instant endDate) {
        List<DoseRecord> records;
        if (startDate != null && endDate != null) {
            records = doseRecordRepository.findByUserIdAndScheduledTimeBetweenOrderByScheduledTimeAsc(userId, startDate, endDate);
        } else if (status != null && !status.isBlank() && !"ALL".equalsIgnoreCase(status)) {
            records = doseRecordRepository.findByUserIdAndStatusOrderByScheduledTimeDesc(userId, status.toUpperCase());
        } else {
            records = doseRecordRepository.findByUserIdOrderByScheduledTimeDesc(userId);
        }

        List<DoseRecordResponse> result = new ArrayList<>();
        for (DoseRecord r : records) {
            result.add(mapToResponse(r));
        }
        return result;
    }

    @Transactional
    public DoseRecordResponse updateDoseStatus(Long userId, Long doseId, String newStatus) {
        String cleanStatus = newStatus.trim().toUpperCase();
        if (!List.of("PENDING", "TAKEN", "SKIPPED", "MISSED").contains(cleanStatus)) {
            throw new AppException("Invalid dose status: " + newStatus);
        }

        DoseRecord dose = doseRecordRepository.findByUserIdAndId(userId, doseId)
                .orElseThrow(() -> new ResourceNotFoundException("DoseRecord", doseId));

        String oldStatus = dose.getStatus();
        if (oldStatus.equalsIgnoreCase(cleanStatus)) {
            return mapToResponse(dose);
        }

        // Adjust inventory if needed
        if ("TAKEN".equalsIgnoreCase(oldStatus) && !"TAKEN".equalsIgnoreCase(cleanStatus)) {
            // Refund
            if (dose.getMedicineId() != null) {
                inventoryRepository.findByMedicineId(dose.getMedicineId()).ifPresent(inv -> {
                    inv.setCurrentQuantity(inv.getCurrentQuantity().add(dose.getUnitsPerDose()));
                    inventoryRepository.save(inv);
                });
            }
        } else if (!"TAKEN".equalsIgnoreCase(oldStatus) && "TAKEN".equalsIgnoreCase(cleanStatus)) {
            // Decrement
            if (dose.getMedicineId() != null) {
                Inventory inv = inventoryRepository.findByMedicineId(dose.getMedicineId()).orElse(null);
                if (inv != null) {
                    if (inv.getCurrentQuantity().compareTo(dose.getUnitsPerDose()) < 0) {
                        throw new AppException("Insufficient stock to change status to TAKEN.");
                    }
                    inv.setCurrentQuantity(inv.getCurrentQuantity().subtract(dose.getUnitsPerDose()));
                    inventoryRepository.save(inv);
                }
            }
        }

        dose.setStatus(cleanStatus);
        if ("TAKEN".equalsIgnoreCase(cleanStatus)) {
            dose.setTakenAt(Instant.now());
            dose.setActedAt(Instant.now());
        } else if ("SKIPPED".equalsIgnoreCase(cleanStatus) || "MISSED".equalsIgnoreCase(cleanStatus)) {
            dose.setTakenAt(null);
            dose.setActedAt(Instant.now());
        } else {
            dose.setTakenAt(null);
            dose.setActedAt(null);
        }

        return mapToResponse(doseRecordRepository.save(dose));
    }

    private DoseRecordResponse mapToResponse(DoseRecord d) {
        return new DoseRecordResponse(
                d.getId(),
                d.getMedicineId(),
                d.getMedicineName(),
                d.getDosage(),
                d.getDosageUnit(),
                d.getMedicineType(),
                d.getUnitsPerDose(),
                d.getScheduledTime(),
                d.getStatus(),
                d.getTakenAt(),
                d.getActedAt()
        );
    }

    private InventoryDto getInventoryDto(Long medicineId) {
        if (medicineId == null) return null;
        Inventory inv = inventoryRepository.findByMedicineId(medicineId).orElse(null);
        if (inv == null) return null;
        Medicine med = medicineRepository.findById(medicineId).orElse(null);
        String name = med != null ? med.getName() : "";
        return toInventoryDto(inv, name);
    }

    private InventoryDto toInventoryDto(Inventory inv, String medicineName) {
        boolean isLow = inv.getCurrentQuantity().compareTo(inv.getLowStockThreshold()) <= 0;
        return new InventoryDto(inv.getMedicineId(), medicineName, inv.getCurrentQuantity(), inv.getUnit(), inv.getLowStockThreshold(), isLow);
    }
}
