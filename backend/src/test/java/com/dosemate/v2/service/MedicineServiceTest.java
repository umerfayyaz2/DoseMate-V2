package com.dosemate.v2.service;

import com.dosemate.v2.dto.MedicineDtos.InventoryDto;
import com.dosemate.v2.dto.MedicineDtos.MedicineRequest;
import com.dosemate.v2.dto.MedicineDtos.MedicineResponse;
import com.dosemate.v2.dto.MedicineDtos.RefillRequest;
import com.dosemate.v2.entity.Inventory;
import com.dosemate.v2.entity.MedicationSchedule;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.repository.DoseRecordRepository;
import com.dosemate.v2.repository.InventoryRepository;
import com.dosemate.v2.repository.MedicationScheduleRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class MedicineServiceTest {

    @Mock
    private MedicineRepository medicineRepository;

    @Mock
    private MedicationScheduleRepository scheduleRepository;

    @Mock
    private InventoryRepository inventoryRepository;

    @Mock
    private DoseRecordRepository doseRecordRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private ScheduleGeneratorService scheduleGeneratorService;

    @InjectMocks
    private MedicineService medicineService;

    private User user;
    private Medicine medicine;
    private MedicationSchedule schedule;
    private Inventory inventory;

    @BeforeEach
    void setUp() {
        user = new User();
        user.setId(1L);
        user.setTimezone("Asia/Karachi");

        medicine = new Medicine();
        medicine.setId(10L);
        medicine.setUserId(1L);
        medicine.setName("Ibuprofen");
        medicine.setDosage("400");
        medicine.setDosageUnit("mg");
        medicine.setMedicineType("TABLET");
        medicine.setUnitsPerDose(new BigDecimal("1.00"));
        medicine.setStartDate(LocalDate.now());
        medicine.setOngoing(true);
        medicine.setPaused(false);

        schedule = new MedicationSchedule();
        schedule.setId(20L);
        schedule.setMedicineId(10L);
        schedule.setDoseTimes("08:00");
        schedule.setSelectedDays("EVERY_DAY");

        inventory = new Inventory();
        inventory.setId(30L);
        inventory.setMedicineId(10L);
        inventory.setCurrentQuantity(new BigDecimal("20.00"));
        inventory.setUnit("mg");
        inventory.setLowStockThreshold(new BigDecimal("5.00"));
    }

    @Test
    void createMedicine_Success() {
        MedicineRequest req = new MedicineRequest();
        req.setName("Ibuprofen");
        req.setDosage("400");
        req.setDosageUnit("mg");
        req.setMedicineType("TABLET");
        req.setUnitsPerDose(new BigDecimal("1.00"));
        req.setStartDate(LocalDate.now());
        req.setOngoing(true);
        req.setDoseTimes("08:00");
        req.setInitialQuantity(new BigDecimal("20.00"));
        req.setLowStockThreshold(new BigDecimal("5.00"));

        when(userRepository.findById(1L)).thenReturn(Optional.of(user));
        when(medicineRepository.save(any(Medicine.class))).thenReturn(medicine);
        when(scheduleRepository.save(any(MedicationSchedule.class))).thenReturn(schedule);
        when(inventoryRepository.save(any(Inventory.class))).thenReturn(inventory);

        MedicineResponse response = medicineService.createMedicine(1L, req);

        assertNotNull(response);
        assertEquals("Ibuprofen", response.getName());
        verify(scheduleGeneratorService, times(1)).generateDosesForMedicine(eq(user), eq(medicine), eq(schedule), eq(7));
    }

    @Test
    void pauseMedicine_Success() {
        when(medicineRepository.findByUserIdAndId(1L, 10L)).thenReturn(Optional.of(medicine));
        when(medicineRepository.save(any(Medicine.class))).thenReturn(medicine);

        MedicineResponse response = medicineService.pauseMedicine(1L, 10L);

        assertNotNull(response);
        assertTrue(medicine.isPaused());
        verify(doseRecordRepository, times(1)).deleteByMedicineIdAndStatusAndScheduledTimeAfter(eq(10L), eq("PENDING"), any());
    }

    @Test
    void resumeMedicine_Success() {
        medicine.setPaused(true);
        when(userRepository.findById(1L)).thenReturn(Optional.of(user));
        when(medicineRepository.findByUserIdAndId(1L, 10L)).thenReturn(Optional.of(medicine));
        when(scheduleRepository.findByMedicineId(10L)).thenReturn(Optional.of(schedule));
        when(medicineRepository.save(any(Medicine.class))).thenReturn(medicine);

        MedicineResponse response = medicineService.resumeMedicine(1L, 10L);

        assertNotNull(response);
        assertFalse(medicine.isPaused());
        verify(scheduleGeneratorService, times(1)).generateDosesForMedicine(eq(user), eq(medicine), eq(schedule), eq(7));
    }

    @Test
    void deleteMedicine_Success_PreservesHistory() {
        when(medicineRepository.findByUserIdAndId(1L, 10L)).thenReturn(Optional.of(medicine));

        medicineService.deleteMedicine(1L, 10L);

        // Deletes future pending doses only
        verify(doseRecordRepository, times(1)).deleteByMedicineIdAndStatusAndScheduledTimeAfter(eq(10L), eq("PENDING"), any());
        verify(inventoryRepository, times(1)).deleteByMedicineId(10L);
        verify(scheduleRepository, times(1)).deleteByMedicineId(10L);
        verify(medicineRepository, times(1)).delete(medicine);
    }

    @Test
    void refillInventory_Success() {
        RefillRequest req = new RefillRequest();
        req.setAdditionalQuantity(new BigDecimal("15.00"));

        when(medicineRepository.findByUserIdAndId(1L, 10L)).thenReturn(Optional.of(medicine));
        when(inventoryRepository.findByMedicineId(10L)).thenReturn(Optional.of(inventory));
        when(inventoryRepository.save(any(Inventory.class))).thenReturn(inventory);
        when(medicineRepository.findById(10L)).thenReturn(Optional.of(medicine));

        InventoryDto result = medicineService.refillInventory(1L, 10L, req);

        assertNotNull(result);
        assertEquals(new BigDecimal("35.00"), inventory.getCurrentQuantity());
    }
}
