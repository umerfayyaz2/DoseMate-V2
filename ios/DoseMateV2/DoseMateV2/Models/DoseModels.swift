import Foundation

enum DoseStatus: String, CaseIterable, Identifiable, Codable {
    case pending = "PENDING"
    case taken = "TAKEN"
    case skipped = "SKIPPED"
    case missed = "MISSED"

    var id: String { rawValue }
}

struct DoseRecord: Codable, Identifiable {
    let id: Int64
    var medicineId: Int64?
    var medicineName: String
    var dosage: String
    var dosageUnit: String
    var medicineType: String
    var unitsPerDose: Double
    var scheduledTime: Date
    var status: String
    var takenAt: Date?
    var actedAt: Date?

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: scheduledTime)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: scheduledTime)
    }
}

struct ActionDoseResponse: Codable {
    let message: String
    let dose: DoseRecord
    let inventory: Inventory?
}

struct DashboardResponse: Codable {
    var userName: String
    var todayDate: String
    var takenDosesCount: Int
    var totalDosesCount: Int
    var missedDosesCount: Int? = 0
    var adherencePercentage: Int
    var nextDose: DoseRecord?
    var todayDoses: [DoseRecord]
    var missedDoses: [DoseRecord]? = []
    var lowStockMedicines: [Inventory]
}

struct StatusUpdateRequest: Codable {
    let status: String
}
