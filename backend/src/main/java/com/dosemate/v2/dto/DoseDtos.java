package com.dosemate.v2.dto;

import java.math.BigDecimal;
import java.time.Instant;

public class DoseDtos {

    public static class DoseRecordResponse {
        private Long id;
        private Long medicineId;
        private String medicineName;
        private String dosage;
        private String dosageUnit;
        private String medicineType;
        private BigDecimal unitsPerDose;
        private Instant scheduledTime;
        private String status;
        private Instant takenAt;
        private Instant actedAt;

        public DoseRecordResponse() {}

        public DoseRecordResponse(Long id, Long medicineId, String medicineName, String dosage, String dosageUnit,
                                  String medicineType, BigDecimal unitsPerDose, Instant scheduledTime, String status,
                                  Instant takenAt, Instant actedAt) {
            this.id = id;
            this.medicineId = medicineId;
            this.medicineName = medicineName;
            this.dosage = dosage;
            this.dosageUnit = dosageUnit;
            this.medicineType = medicineType;
            this.unitsPerDose = unitsPerDose;
            this.scheduledTime = scheduledTime;
            this.status = status;
            this.takenAt = takenAt;
            this.actedAt = actedAt;
        }

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }

        public Long getMedicineId() { return medicineId; }
        public void setMedicineId(Long medicineId) { this.medicineId = medicineId; }

        public String getMedicineName() { return medicineName; }
        public void setMedicineName(String medicineName) { this.medicineName = medicineName; }

        public String getDosage() { return dosage; }
        public void setDosage(String dosage) { this.dosage = dosage; }

        public String getDosageUnit() { return dosageUnit; }
        public void setDosageUnit(String dosageUnit) { this.dosageUnit = dosageUnit; }

        public String getMedicineType() { return medicineType; }
        public void setMedicineType(String medicineType) { this.medicineType = medicineType; }

        public BigDecimal getUnitsPerDose() { return unitsPerDose; }
        public void setUnitsPerDose(BigDecimal unitsPerDose) { this.unitsPerDose = unitsPerDose; }

        public Instant getScheduledTime() { return scheduledTime; }
        public void setScheduledTime(Instant scheduledTime) { this.scheduledTime = scheduledTime; }

        public String getStatus() { return status; }
        public void setStatus(String status) { this.status = status; }

        public Instant getTakenAt() { return takenAt; }
        public void setTakenAt(Instant takenAt) { this.takenAt = takenAt; }

        public Instant getActedAt() { return actedAt; }
        public void setActedAt(Instant actedAt) { this.actedAt = actedAt; }
    }

    public static class ActionDoseResponse {
        private String message;
        private DoseRecordResponse dose;
        private MedicineDtos.InventoryDto inventory;

        public ActionDoseResponse() {}

        public ActionDoseResponse(String message, DoseRecordResponse dose, MedicineDtos.InventoryDto inventory) {
            this.message = message;
            this.dose = dose;
            this.inventory = inventory;
        }

        public String getMessage() { return message; }
        public void setMessage(String message) { this.message = message; }

        public DoseRecordResponse getDose() { return dose; }
        public void setDose(DoseRecordResponse dose) { this.dose = dose; }

        public MedicineDtos.InventoryDto getInventory() { return inventory; }
        public void setInventory(MedicineDtos.InventoryDto inventory) { this.inventory = inventory; }
    }

    public static class StatusUpdateRequest {
        private String status;

        public StatusUpdateRequest() {}

        public String getStatus() { return status; }
        public void setStatus(String status) { this.status = status; }
    }
}
