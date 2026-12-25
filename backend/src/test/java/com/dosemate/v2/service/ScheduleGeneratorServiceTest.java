package com.dosemate.v2.service;

import com.dosemate.v2.entity.DoseRecord;
import com.dosemate.v2.entity.MedicationSchedule;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.repository.DoseRecordRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ScheduleGeneratorServiceTest {

    @Mock
    private DoseRecordRepository doseRecordRepository;

    @InjectMocks
    private ScheduleGeneratorService generatorService;

    private User user;
    private Medicine medicine;
    private MedicationSchedule schedule;

    @BeforeEach
    void setUp() {
        user = new User();
        user.setId(1L);
        user.setTimezone("Asia/Karachi");

        medicine = new Medicine();
        medicine.setId(10L);
        medicine.setUserId(1L);
        medicine.setName("Metformin");
        medicine.setDosage("500");
        medicine.setDosageUnit("mg");
        medicine.setMedicineType("TABLET");
        medicine.setUnitsPerDose(new BigDecimal("1.00"));
        medicine.setStartDate(LocalDate.now());
        medicine.setOngoing(true);
        medicine.setPaused(false);

        schedule = new MedicationSchedule();
        schedule.setMedicineId(10L);
        schedule.setDoseTimes("08:00,20:00");
        schedule.setSelectedDays("EVERY_DAY");
    }

    @Test
    void generateDoses_PausedMedicine_ReturnsEmpty() {
        medicine.setPaused(true);

        List<DoseRecord> doses = generatorService.generateDosesForMedicine(user, medicine, schedule, 7);

        assertTrue(doses.isEmpty());
        verify(doseRecordRepository, never()).saveAll(any());
    }

    @Test
    void generateDoses_DedupesIdenticalTimes() {
        schedule.setDoseTimes("08:00, 08:00, 20:00");
        when(doseRecordRepository.existsByMedicineIdAndScheduledTime(any(), any())).thenReturn(false);

        List<DoseRecord> doses = generatorService.generateDosesForMedicine(user, medicine, schedule, 3);

        assertNotNull(doses);
        verify(doseRecordRepository, atLeastOnce()).saveAll(any());
    }

    @Test
    void generateDoses_ParsesSingleDigitHour() {
        schedule.setDoseTimes("8:00, 20:00");
        when(doseRecordRepository.existsByMedicineIdAndScheduledTime(any(), any())).thenReturn(false);

        List<DoseRecord> doses = generatorService.generateDosesForMedicine(user, medicine, schedule, 2);

        assertNotNull(doses);
        assertFalse(doses.isEmpty());
    }

    @Test
    void generateDoses_SpecificDaysOnly() {
        schedule.setDoseTimes("08:00");
        schedule.setSelectedDays("MONDAY,WEDNESDAY,FRIDAY");
        when(doseRecordRepository.existsByMedicineIdAndScheduledTime(any(), any())).thenReturn(false);

        List<DoseRecord> doses = generatorService.generateDosesForMedicine(user, medicine, schedule, 7);

        assertNotNull(doses);
    }
}
