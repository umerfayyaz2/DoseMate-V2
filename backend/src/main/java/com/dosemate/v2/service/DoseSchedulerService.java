package com.dosemate.v2.service;

import com.dosemate.v2.entity.DoseRecord;
import com.dosemate.v2.entity.MedicationSchedule;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.repository.DoseRecordRepository;
import com.dosemate.v2.repository.MedicationScheduleRepository;
import com.dosemate.v2.repository.MedicineRepository;
import com.dosemate.v2.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.Instant;
import java.util.List;

@Service
public class DoseSchedulerService {

    private static final Logger log = LoggerFactory.getLogger(DoseSchedulerService.class);

    private final DoseRecordRepository doseRecordRepository;
    private final UserRepository userRepository;
    private final MedicineRepository medicineRepository;
    private final MedicationScheduleRepository scheduleRepository;
    private final ScheduleGeneratorService scheduleGeneratorService;

    public DoseSchedulerService(DoseRecordRepository doseRecordRepository,
                                UserRepository userRepository,
                                MedicineRepository medicineRepository,
                                MedicationScheduleRepository scheduleRepository,
                                ScheduleGeneratorService scheduleGeneratorService) {
        this.doseRecordRepository = doseRecordRepository;
        this.userRepository = userRepository;
        this.medicineRepository = medicineRepository;
        this.scheduleRepository = scheduleRepository;
        this.scheduleGeneratorService = scheduleGeneratorService;
    }

    /**
     * Runs every hour at the top of the hour.
     * Checks for PENDING doses that have exceeded the 2-hour grace period and marks them as MISSED.
     */
    @Scheduled(cron = "0 0 * * * *")
    @Transactional
    public void detectOverdueMissedDoses() {
        Instant cutoff = Instant.now().minus(Duration.ofHours(2));
        List<DoseRecord> overdueDoses = doseRecordRepository.findOverduePendingDoses(cutoff);

        if (!overdueDoses.isEmpty()) {
            log.info("Found {} overdue pending doses. Transitioning to MISSED status.", overdueDoses.size());
            Instant now = Instant.now();
            for (DoseRecord dose : overdueDoses) {
                dose.setStatus("MISSED");
                dose.setActedAt(now);
            }
            doseRecordRepository.saveAll(overdueDoses);
        }
    }

    /**
     * Runs daily at 00:05 UTC.
     * Replenishes the rolling 7-day dose window for all active user medicines.
     */
    @Scheduled(cron = "0 5 0 * * *")
    @Transactional
    public void replenishRollingWindow() {
        log.info("Replenishing rolling 7-day dose records for all active medicines...");
        List<User> users = userRepository.findAll();
        for (User user : users) {
            List<Medicine> activeMeds = medicineRepository.findByUserIdAndPausedFalse(user.getId());
            for (Medicine med : activeMeds) {
                MedicationSchedule schedule = scheduleRepository.findByMedicineId(med.getId()).orElse(null);
                if (schedule != null) {
                    scheduleGeneratorService.generateDosesForMedicine(user, med, schedule, 7);
                }
            }
        }
    }
}
