package com.dosemate.v2.service;

import com.dosemate.v2.dto.DoseDtos.ActionDoseResponse;
import com.dosemate.v2.dto.DoseDtos.DoseRecordResponse;
import com.dosemate.v2.entity.DoseRecord;
import com.dosemate.v2.entity.Inventory;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.exception.AppException;
import com.dosemate.v2.repository.DoseRecordRepository;
import com.dosemate.v2.repository.InventoryRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DoseServiceTest {

    @Mock
    private DoseRecordRepository doseRecordRepository;

    @Mock
    private InventoryRepository inventoryRepository;

    @Mock
    private MedicineRepository medicineRepository;

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private DoseService doseService;

    private DoseRecord doseRecord;
    private Inventory inventory;
    private Medicine medicine;

    @BeforeEach
    void setUp() {
        doseRecord = new DoseRecord();
        doseRecord.setId(100L);
        doseRecord.setUserId(1L);
        doseRecord.setMedicineId(10L);
        doseRecord.setMedicineName("Amoxicillin");
        doseRecord.setDosage("500");
        doseRecord.setDosageUnit("mg");
        doseRecord.setMedicineType("CAPSULE");
        doseRecord.setUnitsPerDose(new BigDecimal("1.00"));
        doseRecord.setScheduledTime(Instant.now());
        doseRecord.setStatus("PENDING");

        inventory = new Inventory();
        inventory.setId(5L);
        inventory.setMedicineId(10L);
        inventory.setCurrentQuantity(new BigDecimal("10.00"));
        inventory.setUnit("mg");
        inventory.setLowStockThreshold(new BigDecimal("3.00"));

        medicine = new Medicine();
        medicine.setId(10L);
        medicine.setName("Amoxicillin");
    }

    @Test
    void takeDose_Success_DecrementsInventory() {
        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));
        when(inventoryRepository.findByMedicineId(10L)).thenReturn(Optional.of(inventory));
        when(inventoryRepository.save(any(Inventory.class))).thenReturn(inventory);
        when(doseRecordRepository.save(any(DoseRecord.class))).thenReturn(doseRecord);

        ActionDoseResponse response = doseService.takeDose(1L, 100L);

        assertNotNull(response);
        assertEquals("TAKEN", response.getDose().getStatus());
        assertEquals(new BigDecimal("9.00"), inventory.getCurrentQuantity());
        verify(inventoryRepository, times(1)).save(inventory);
        verify(doseRecordRepository, times(1)).save(doseRecord);
    }

    @Test
    void takeDose_InsufficientStock_ThrowsException() {
        inventory.setCurrentQuantity(new BigDecimal("0.50")); // Less than unitsPerDose 1.00
        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));
        when(inventoryRepository.findByMedicineId(10L)).thenReturn(Optional.of(inventory));

        AppException ex = assertThrows(AppException.class, () -> doseService.takeDose(1L, 100L));
        assertTrue(ex.getMessage().contains("Insufficient inventory"));
        assertEquals("PENDING", doseRecord.getStatus());
        verify(inventoryRepository, never()).save(any());
    }

    @Test
    void takeDose_AlreadyTaken_IsIdempotent() {
        doseRecord.setStatus("TAKEN");
        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));

        ActionDoseResponse response = doseService.takeDose(1L, 100L);

        assertNotNull(response);
        assertTrue(response.getMessage().contains("already marked as taken"));
        verify(inventoryRepository, never()).save(any());
    }

    @Test
    void undoTake_Success_RefundsInventory() {
        doseRecord.setStatus("TAKEN");
        inventory.setCurrentQuantity(new BigDecimal("9.00"));

        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));
        when(inventoryRepository.findByMedicineId(10L)).thenReturn(Optional.of(inventory));
        when(inventoryRepository.save(any(Inventory.class))).thenReturn(inventory);
        when(doseRecordRepository.save(any(DoseRecord.class))).thenReturn(doseRecord);

        ActionDoseResponse response = doseService.undoTake(1L, 100L);

        assertNotNull(response);
        assertEquals("PENDING", response.getDose().getStatus());
        assertEquals(new BigDecimal("10.00"), inventory.getCurrentQuantity());
        verify(inventoryRepository, times(1)).save(inventory);
    }

    @Test
    void skipDose_Success_DoesNotDecrementInventory() {
        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));
        when(doseRecordRepository.save(any(DoseRecord.class))).thenReturn(doseRecord);

        ActionDoseResponse response = doseService.skipDose(1L, 100L);

        assertNotNull(response);
        assertEquals("SKIPPED", response.getDose().getStatus());
        assertEquals(new BigDecimal("10.00"), inventory.getCurrentQuantity());
    }

    @Test
    void undoSkip_Success_RevertsToPending() {
        doseRecord.setStatus("SKIPPED");
        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));
        when(doseRecordRepository.save(any(DoseRecord.class))).thenReturn(doseRecord);

        ActionDoseResponse response = doseService.undoSkip(1L, 100L);

        assertNotNull(response);
        assertEquals("PENDING", response.getDose().getStatus());
    }

    @Test
    void updateDoseStatus_CorrectionToMissed() {
        when(doseRecordRepository.findByUserIdAndId(1L, 100L)).thenReturn(Optional.of(doseRecord));
        when(doseRecordRepository.save(any(DoseRecord.class))).thenReturn(doseRecord);

        DoseRecordResponse response = doseService.updateDoseStatus(1L, 100L, "MISSED");

        assertNotNull(response);
        assertEquals("MISSED", response.getStatus());
    }
}
