package com.dosemate.v2.dto;

import java.util.ArrayList;
import java.util.List;

public class DashboardResponse {

    private String userName;
    private String todayDate;
    private int takenDosesCount;
    private int totalDosesCount;
    private int missedDosesCount;
    private int adherencePercentage;
    private DoseDtos.DoseRecordResponse nextDose;
    private List<DoseDtos.DoseRecordResponse> todayDoses = new ArrayList<>();
    private List<DoseDtos.DoseRecordResponse> missedDoses = new ArrayList<>();
    private List<MedicineDtos.InventoryDto> lowStockMedicines = new ArrayList<>();

    public DashboardResponse() {}

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getTodayDate() { return todayDate; }
    public void setTodayDate(String todayDate) { this.todayDate = todayDate; }

    public int getTakenDosesCount() { return takenDosesCount; }
    public void setTakenDosesCount(int takenDosesCount) { this.takenDosesCount = takenDosesCount; }

    public int getTotalDosesCount() { return totalDosesCount; }
    public void setTotalDosesCount(int totalDosesCount) { this.totalDosesCount = totalDosesCount; }

    public int getMissedDosesCount() { return missedDosesCount; }
    public void setMissedDosesCount(int missedDosesCount) { this.missedDosesCount = missedDosesCount; }

    public int getAdherencePercentage() { return adherencePercentage; }
    public void setAdherencePercentage(int adherencePercentage) { this.adherencePercentage = adherencePercentage; }

    public DoseDtos.DoseRecordResponse getNextDose() { return nextDose; }
    public void setNextDose(DoseDtos.DoseRecordResponse nextDose) { this.nextDose = nextDose; }

    public List<DoseDtos.DoseRecordResponse> getTodayDoses() { return todayDoses; }
    public void setTodayDoses(List<DoseDtos.DoseRecordResponse> todayDoses) { this.todayDoses = todayDoses; }

    public List<DoseDtos.DoseRecordResponse> getMissedDoses() { return missedDoses; }
    public void setMissedDoses(List<DoseDtos.DoseRecordResponse> missedDoses) { this.missedDoses = missedDoses; }

    public List<MedicineDtos.InventoryDto> getLowStockMedicines() { return lowStockMedicines; }
    public void setLowStockMedicines(List<MedicineDtos.InventoryDto> lowStockMedicines) { this.lowStockMedicines = lowStockMedicines; }
}
