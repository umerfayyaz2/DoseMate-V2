package com.dosemate.v2.repository;

import com.dosemate.v2.entity.MedicationSchedule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface MedicationScheduleRepository extends JpaRepository<MedicationSchedule, Long> {
    Optional<MedicationSchedule> findByMedicineId(Long medicineId);
    void deleteByMedicineId(Long medicineId);
    List<MedicationSchedule> findByMedicineIdIn(List<Long> medicineIds);
}
