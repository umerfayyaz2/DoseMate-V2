package com.dosemate.v2.repository;

import com.dosemate.v2.entity.Inventory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface InventoryRepository extends JpaRepository<Inventory, Long> {
    Optional<Inventory> findByMedicineId(Long medicineId);
    void deleteByMedicineId(Long medicineId);
    List<Inventory> findByMedicineIdIn(List<Long> medicineIds);
}
