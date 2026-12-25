package com.dosemate.v2.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.LocalDate;

public class MedicineDtos {

    public static class InventoryDto {
        private Long medicineId;
        private String medicineName;
        private BigDecimal currentQuantity;
        private String unit;
        private BigDecimal lowStockThreshold;
        private boolean lowStock;

        public InventoryDto() {}

        public InventoryDto(Long medicineId, String medicineName, BigDecimal currentQuantity, String unit, BigDecimal lowStockThreshold, boolean lowStock) {
            this.medicineId = medicineId;
            this.medicineName = medicineName;
            this.currentQuantity = currentQuantity;
            this.unit = unit;
            this.lowStockThreshold = lowStockThreshold;
            this.lowStock = lowStock;
        }

        public Long getMedicineId() { return medicineId; }
        public void setMedicineId(Long medicineId) { this.medicineId = medicineId; }

        public String getMedicineName() { return medicineName; }
        public void setMedicineName(String medicineName) { this.medicineName = medicineName; }

        public BigDecimal getCurrentQuantity() { return currentQuantity; }
        public void setCurrentQuantity(BigDecimal currentQuantity) { this.currentQuantity = currentQuantity; }

        public String getUnit() { return unit; }
        public void setUnit(String unit) { this.unit = unit; }

        public BigDecimal getLowStockThreshold() { return lowStockThreshold; }
        public void setLowStockThreshold(BigDecimal lowStockThreshold) { this.lowStockThreshold = lowStockThreshold; }

        public boolean isLowStock() { return lowStock; }
        public void setLowStock(boolean lowStock) { this.lowStock = lowStock; }
    }

    public static class MedicineRequest {
        @NotBlank(message = "Medicine name is required")
        private String name;

        @NotBlank(message = "Dosage is required (e.g., 500)")
        private String dosage;

        @NotBlank(message = "Dosage unit is required (e.g., mg, ml)")
        private String dosageUnit;

        @NotBlank(message = "Medicine type is required (TABLET, CAPSULE, SYRUP, INJECTION, DROPS, CREAM)")
        private String medicineType;

        @NotNull(message = "Units per dose is required")
        @DecimalMin(value = "0.01", message = "Units per dose must be at least 0.01")
        private BigDecimal unitsPerDose = new BigDecimal("1.00");

        @NotNull(message = "Start date is required")
        private LocalDate startDate;

        private LocalDate endDate;
        private boolean ongoing = false;

        private String frequencyType = "ONCE_DAILY";
        private int timesPerDay = 1;

        @NotBlank(message = "Dose times are required (e.g. '08:00' or '08:00,20:00')")
        private String doseTimes;

        private String selectedDays = "EVERY_DAY";

        private BigDecimal initialQuantity = new BigDecimal("30.00");
        private BigDecimal lowStockThreshold = new BigDecimal("5.00");

        public MedicineRequest() {}

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }

        public String getDosage() { return dosage; }
        public void setDosage(String dosage) { this.dosage = dosage; }

        public String getDosageUnit() { return dosageUnit; }
        public void setDosageUnit(String dosageUnit) { this.dosageUnit = dosageUnit; }

        public String getMedicineType() { return medicineType; }
        public void setMedicineType(String medicineType) { this.medicineType = medicineType; }

        public BigDecimal getUnitsPerDose() { return unitsPerDose; }
        public void setUnitsPerDose(BigDecimal unitsPerDose) { this.unitsPerDose = unitsPerDose; }

        public LocalDate getStartDate() { return startDate; }
        public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

        public LocalDate getEndDate() { return endDate; }
        public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

        public boolean isOngoing() { return ongoing; }
        public void setOngoing(boolean ongoing) { this.ongoing = ongoing; }

        public String getFrequencyType() { return frequencyType; }
        public void setFrequencyType(String frequencyType) { this.frequencyType = frequencyType; }

        public int getTimesPerDay() { return timesPerDay; }
        public void setTimesPerDay(int timesPerDay) { this.timesPerDay = timesPerDay; }

        public String getDoseTimes() { return doseTimes; }
        public void setDoseTimes(String doseTimes) { this.doseTimes = doseTimes; }

        public String getSelectedDays() { return selectedDays; }
        public void setSelectedDays(String selectedDays) { this.selectedDays = selectedDays; }

        public BigDecimal getInitialQuantity() { return initialQuantity; }
        public void setInitialQuantity(BigDecimal initialQuantity) { this.initialQuantity = initialQuantity; }

        public BigDecimal getLowStockThreshold() { return lowStockThreshold; }
        public void setLowStockThreshold(BigDecimal lowStockThreshold) { this.lowStockThreshold = lowStockThreshold; }
    }

    public static class MedicineResponse {
        private Long id;
        private String name;
        private String dosage;
        private String dosageUnit;
        private String medicineType;
        private BigDecimal unitsPerDose;
        private LocalDate startDate;
        private LocalDate endDate;
        private boolean ongoing;
        private boolean paused;
        private String frequencyType;
        private int timesPerDay;
        private String doseTimes;
        private String selectedDays;
        private InventoryDto inventory;

        public MedicineResponse() {}

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }

        public String getDosage() { return dosage; }
        public void setDosage(String dosage) { this.dosage = dosage; }

        public String getDosageUnit() { return dosageUnit; }
        public void setDosageUnit(String dosageUnit) { this.dosageUnit = dosageUnit; }

        public String getMedicineType() { return medicineType; }
        public void setMedicineType(String medicineType) { this.medicineType = medicineType; }

        public BigDecimal getUnitsPerDose() { return unitsPerDose; }
        public void setUnitsPerDose(BigDecimal unitsPerDose) { this.unitsPerDose = unitsPerDose; }

        public LocalDate getStartDate() { return startDate; }
        public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

        public LocalDate getEndDate() { return endDate; }
        public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

        public boolean isOngoing() { return ongoing; }
        public void setOngoing(boolean ongoing) { this.ongoing = ongoing; }

        public boolean isPaused() { return paused; }
        public void setPaused(boolean paused) { this.paused = paused; }

        public String getFrequencyType() { return frequencyType; }
        public void setFrequencyType(String frequencyType) { this.frequencyType = frequencyType; }

        public int getTimesPerDay() { return timesPerDay; }
        public void setTimesPerDay(int timesPerDay) { this.timesPerDay = timesPerDay; }

        public String getDoseTimes() { return doseTimes; }
        public void setDoseTimes(String doseTimes) { this.doseTimes = doseTimes; }

        public String getSelectedDays() { return selectedDays; }
        public void setSelectedDays(String selectedDays) { this.selectedDays = selectedDays; }

        public InventoryDto getInventory() { return inventory; }
        public void setInventory(InventoryDto inventory) { this.inventory = inventory; }
    }

    public static class RefillRequest {
        @NotNull(message = "Additional quantity is required")
        @DecimalMin(value = "0.01", message = "Refill amount must be greater than zero")
        private BigDecimal additionalQuantity;

        public RefillRequest() {}

        public BigDecimal getAdditionalQuantity() { return additionalQuantity; }
        public void setAdditionalQuantity(BigDecimal additionalQuantity) { this.additionalQuantity = additionalQuantity; }
    }
}
