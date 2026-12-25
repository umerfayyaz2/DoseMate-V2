package com.dosemate.v2.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "dose_records")
public class DoseRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "medicine_id")
    private Long medicineId;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "medicine_name", nullable = false)
    private String medicineName = "";

    @Column(name = "dosage", nullable = false)
    private String dosage = "";

    @Column(name = "dosage_unit", nullable = false)
    private String dosageUnit = "";

    @Column(name = "medicine_type", nullable = false)
    private String medicineType = "";

    @Column(name = "units_per_dose", nullable = false, precision = 10, scale = 2)
    private BigDecimal unitsPerDose = new BigDecimal("1.00");

    @Column(name = "scheduled_time", nullable = false)
    private Instant scheduledTime;

    @Column(name = "status", nullable = false)
    private String status = "PENDING"; // PENDING, TAKEN, SKIPPED, MISSED

    @Column(name = "taken_at")
    private Instant takenAt;

    @Column(name = "acted_at")
    private Instant actedAt;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    public DoseRecord() {}

    @PrePersist
    protected void onCreate() {
        this.createdAt = Instant.now();
        this.updatedAt = Instant.now();
        if (this.status == null || this.status.trim().isEmpty()) {
            this.status = "PENDING";
        }
        if (this.unitsPerDose == null) {
            this.unitsPerDose = new BigDecimal("1.00");
        }
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedAt = Instant.now();
    }

    // Getters and Setters

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getMedicineId() {
        return medicineId;
    }

    public void setMedicineId(Long medicineId) {
        this.medicineId = medicineId;
    }

    public Long getUserId() {
        return userId;
    }

    public void setUserId(Long userId) {
        this.userId = userId;
    }

    public String getMedicineName() {
        return medicineName;
    }

    public void setMedicineName(String medicineName) {
        this.medicineName = medicineName;
    }

    public String getDosage() {
        return dosage;
    }

    public void setDosage(String dosage) {
        this.dosage = dosage;
    }

    public String getDosageUnit() {
        return dosageUnit;
    }

    public void setDosageUnit(String dosageUnit) {
        this.dosageUnit = dosageUnit;
    }

    public String getMedicineType() {
        return medicineType;
    }

    public void setMedicineType(String medicineType) {
        this.medicineType = medicineType;
    }

    public BigDecimal getUnitsPerDose() {
        return unitsPerDose;
    }

    public void setUnitsPerDose(BigDecimal unitsPerDose) {
        this.unitsPerDose = unitsPerDose;
    }

    public Instant getScheduledTime() {
        return scheduledTime;
    }

    public void setScheduledTime(Instant scheduledTime) {
        this.scheduledTime = scheduledTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Instant getTakenAt() {
        return takenAt;
    }

    public void setTakenAt(Instant takenAt) {
        this.takenAt = takenAt;
    }

    public Instant getActedAt() {
        return actedAt;
    }

    public void setActedAt(Instant actedAt) {
        this.actedAt = actedAt;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }
}
