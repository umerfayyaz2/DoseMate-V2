import Foundation

enum MedicineType: String, CaseIterable, Identifiable, Codable {
    case tablet = "TABLET"
    case capsule = "CAPSULE"
    case syrup = "SYRUP"
    case injection = "INJECTION"
    case drops = "DROPS"
    case cream = "CREAM"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tablet: return "Tablet"
        case .capsule: return "Capsule"
        case .syrup: return "Syrup"
        case .injection: return "Injection"
        case .drops: return "Drops"
        case .cream: return "Cream"
        }
    }
}

struct Inventory: Codable {
    let medicineId: Int64
    var medicineName: String?
    var currentQuantity: Double
    var unit: String
    var lowStockThreshold: Double
    var lowStock: Bool
}

struct Medicine: Codable, Identifiable {
    let id: Int64
    var name: String
    var dosage: String
    var dosageUnit: String
    var medicineType: String
    var unitsPerDose: Double
    var startDate: String
    var endDate: String?
    var ongoing: Bool
    var paused: Bool
    var frequencyType: String?
    var timesPerDay: Int?
    var doseTimes: String?
    var selectedDays: String?
    var inventory: Inventory?
}

struct MedicineRequest: Codable {
    var name: String
    var dosage: String
    var dosageUnit: String
    var medicineType: String
    var unitsPerDose: Double = 1.00
    var startDate: String
    var endDate: String? = nil
    var ongoing: Bool = true
    var frequencyType: String = "ONCE_DAILY"
    var timesPerDay: Int = 1
    var doseTimes: String = "08:00"
    var selectedDays: String = "EVERY_DAY"
    var initialQuantity: Double = 30.00
    var lowStockThreshold: Double = 5.00
}

struct RefillRequest: Codable {
    let additionalQuantity: Double
}
