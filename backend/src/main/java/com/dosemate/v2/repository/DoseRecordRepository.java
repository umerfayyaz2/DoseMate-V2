package com.dosemate.v2.repository;

import com.dosemate.v2.entity.DoseRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

@Repository
public interface DoseRecordRepository extends JpaRepository<DoseRecord, Long> {

    List<DoseRecord> findByUserIdAndScheduledTimeBetweenOrderByScheduledTimeAsc(Long userId, Instant start, Instant end);

    List<DoseRecord> findByUserIdAndStatusOrderByScheduledTimeDesc(Long userId, String status);

    List<DoseRecord> findByUserIdOrderByScheduledTimeDesc(Long userId);

    Optional<DoseRecord> findByUserIdAndId(Long userId, Long id);

    boolean existsByMedicineIdAndScheduledTime(Long medicineId, Instant scheduledTime);

    List<DoseRecord> findByMedicineIdAndStatusAndScheduledTimeAfter(Long medicineId, String status, Instant now);

    void deleteByMedicineIdAndStatusAndScheduledTimeAfter(Long medicineId, String status, Instant now);

    long countByUserIdAndScheduledTimeBetween(Long userId, Instant start, Instant end);

    long countByUserIdAndStatusAndScheduledTimeBetween(Long userId, String status, Instant start, Instant end);

    @Query("SELECT d FROM DoseRecord d WHERE d.status = 'PENDING' AND d.scheduledTime <= :cutoff")
    List<DoseRecord> findOverduePendingDoses(@Param("cutoff") Instant cutoff);
}
