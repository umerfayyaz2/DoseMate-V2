package com.dosemate.v2.service;

import com.dosemate.v2.dto.DashboardResponse;
import com.dosemate.v2.dto.DoseDtos.DoseRecordResponse;
import com.dosemate.v2.dto.MedicineDtos.InventoryDto;
import com.dosemate.v2.entity.Inventory;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.exception.ResourceNotFoundException;
import com.dosemate.v2.repository.InventoryRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class DashboardService {

    private final DoseService doseService;
    private final UserRepository userRepository;
    private final MedicineRepository medicineRepository;
    private final InventoryRepository inventoryRepository;

    public DashboardService(DoseService doseService,
                            UserRepository userRepository,
                            MedicineRepository medicineRepository,
                            InventoryRepository inventoryRepository) {
        this.doseService = doseService;
        this.userRepository = userRepository;
        this.medicineRepository = medicineRepository;
        this.inventoryRepository = inventoryRepository;
    }

    public DashboardResponse getDashboard(Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User", userId));

        ZoneId userZone;
        try {
            userZone = ZoneId.of(user.getTimezone());
        } catch (Exception e) {
            userZone = ZoneOffset.UTC;
        }

        DashboardResponse response = new DashboardResponse();
        response.setUserName(user.getFullName());

        LocalDate today = LocalDate.now(userZone);
        response.setTodayDate(today.format(DateTimeFormatter.ofPattern("EEEE, MMM d")));

        // Get today's doses
        List<DoseRecordResponse> todayDoses = doseService.getTodayDoses(userId);
        response.setTodayDoses(todayDoses);

        int total = todayDoses.size();
        int taken = (int) todayDoses.stream().filter(d -> "TAKEN".equalsIgnoreCase(d.getStatus())).count();
        List<DoseRecordResponse> missed = todayDoses.stream().filter(d -> "MISSED".equalsIgnoreCase(d.getStatus())).toList();

        response.setTotalDosesCount(total);
        response.setTakenDosesCount(taken);
        response.setMissedDosesCount(missed.size());
        response.setMissedDoses(missed);
        response.setAdherencePercentage(total > 0 ? (taken * 100) / total : 0);

        // Find next pending dose
        DoseRecordResponse nextDose = todayDoses.stream()
                .filter(d -> "PENDING".equalsIgnoreCase(d.getStatus()))
                .findFirst()
                .orElse(null);
        response.setNextDose(nextDose);

        // Find low stock medicines
        List<Medicine> medicines = medicineRepository.findByUserId(userId);
        if (!medicines.isEmpty()) {
            List<Long> medIds = medicines.stream().map(Medicine::getId).toList();
            Map<Long, String> medNameMap = medicines.stream().collect(Collectors.toMap(Medicine::getId, Medicine::getName));
            List<Inventory> inventories = inventoryRepository.findByMedicineIdIn(medIds);

            List<InventoryDto> lowStockList = new ArrayList<>();
            for (Inventory inv : inventories) {
                if (inv.getCurrentQuantity().compareTo(inv.getLowStockThreshold()) <= 0) {
                    lowStockList.add(new InventoryDto(
                            inv.getMedicineId(),
                            medNameMap.getOrDefault(inv.getMedicineId(), ""),
                            inv.getCurrentQuantity(),
                            inv.getUnit(),
                            inv.getLowStockThreshold(),
                            true
                    ));
                }
            }
            response.setLowStockMedicines(lowStockList);
        }

        return response;
    }
}
