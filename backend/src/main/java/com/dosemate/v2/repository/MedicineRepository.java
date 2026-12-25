package com.dosemate.v2.repository;

import com.dosemate.v2.entity.Medicine;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface MedicineRepository extends JpaRepository<Medicine, Long> {
    List<Medicine> findByUserId(Long userId);
    Optional<Medicine> findByUserIdAndId(Long userId, Long id);
    List<Medicine> findByUserIdAndPausedFalse(Long userId);
}
