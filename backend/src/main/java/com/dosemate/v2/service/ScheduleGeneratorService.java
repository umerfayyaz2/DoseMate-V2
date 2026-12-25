package com.dosemate.v2.service;

import com.dosemate.v2.entity.DoseRecord;
import com.dosemate.v2.entity.MedicationSchedule;
import com.dosemate.v2.entity.Medicine;
import com.dosemate.v2.entity.User;
import com.dosemate.v2.repository.DoseRecordRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.*;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

@Service
public class ScheduleGeneratorService {

    private final DoseRecordRepository doseRecordRepository;

    public ScheduleGeneratorService(DoseRecordRepository doseRecordRepository) {
        this.doseRecordRepository = doseRecordRepository;
    }

    /**
     * Generates dose records for a medicine across a rolling window (e.g. next 7 days).
     * Uses the user's configured IANA timezone to interpret local wall-clock dose times
     * and converts them to precise UTC instants for storage.
     */
    @Transactional
    public List<DoseRecord> generateDosesForMedicine(User user, Medicine medicine, MedicationSchedule schedule, int daysAhead) {
        List<DoseRecord> newDoses = new ArrayList<>();
        if (medicine.isPaused()) {
            return newDoses;
        }

        ZoneId userZone;
        try {
            userZone = ZoneId.of(user.getTimezone());
        } catch (Exception e) {
            userZone = ZoneOffset.UTC;
        }

        ZonedDateTime userNow = ZonedDateTime.now(userZone);
        LocalDate todayLocal = userNow.toLocalDate();
        LocalDate startDate = medicine.getStartDate();
        LocalDate effectiveStart = todayLocal.isAfter(startDate) ? todayLocal : startDate;
        LocalDate endDate = medicine.isOngoing() ? effectiveStart.plusDays(daysAhead) :
                (medicine.getEndDate() != null && medicine.getEndDate().isBefore(effectiveStart.plusDays(daysAhead))
                        ? medicine.getEndDate()
                        : effectiveStart.plusDays(daysAhead));

        String[] timeStrings = schedule.getDoseTimes().split(",");
        String selectedDays = schedule.getSelectedDays() != null ? schedule.getSelectedDays().toUpperCase() : "EVERY_DAY";

        // Deduplicate and trim times
        List<String> uniqueTimes = Arrays.stream(timeStrings)
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .distinct()
                .toList();

        LocalDate current = effectiveStart;
        while (!current.isAfter(endDate)) {
            // Check day match
            if (isDayActive(current.getDayOfWeek(), selectedDays)) {
                for (String timeStr : uniqueTimes) {
                    try {
                        LocalTime localTime = parseTime(timeStr);
                        ZonedDateTime scheduledZoned = ZonedDateTime.of(current, localTime, userZone);
                        Instant scheduledInstant = scheduledZoned.toInstant();

                        // Only generate future or present doses
                        if (!scheduledInstant.isBefore(userNow.toInstant().minusSeconds(3600))) {
                            if (!doseRecordRepository.existsByMedicineIdAndScheduledTime(medicine.getId(), scheduledInstant)) {
                                DoseRecord record = new DoseRecord();
                                record.setMedicineId(medicine.getId());
                                record.setUserId(medicine.getUserId());
                                record.setMedicineName(medicine.getName());
                                record.setDosage(medicine.getDosage());
                                record.setDosageUnit(medicine.getDosageUnit());
                                record.setMedicineType(medicine.getMedicineType());
                                record.setUnitsPerDose(medicine.getUnitsPerDose());
                                record.setScheduledTime(scheduledInstant);
                                record.setStatus("PENDING");
                                newDoses.add(record);
                            }
                        }
                    } catch (Exception ignored) {
                        // Skip malformed time format
                    }
                }
            }
            current = current.plusDays(1);
        }

        if (!newDoses.isEmpty()) {
            doseRecordRepository.saveAll(newDoses);
        }
        return newDoses;
    }

    private LocalTime parseTime(String timeStr) {
        String clean = timeStr.trim();
        if (clean.length() == 4 && clean.charAt(1) == ':') {
            clean = "0" + clean;
        }
        return LocalTime.parse(clean);
    }

    private boolean isDayActive(DayOfWeek dayOfWeek, String selectedDays) {
        if ("EVERY_DAY".equals(selectedDays) || "DAILY".equals(selectedDays) || selectedDays.trim().isEmpty()) {
            return true;
        }
        String dayName = dayOfWeek.name(); // e.g. MONDAY
        String shortName = dayName.substring(0, 3); // e.g. MON
        List<String> activeDays = Arrays.asList(selectedDays.split(","));
        for (String active : activeDays) {
            String trimmed = active.trim();
            if (trimmed.equalsIgnoreCase(dayName) || trimmed.equalsIgnoreCase(shortName)) {
                return true;
            }
        }
        return false;
    }
}
