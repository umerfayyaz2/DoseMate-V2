import SwiftUI

enum ScheduleFrequency: String, CaseIterable, Identifiable {
    case onceDaily = "ONCE_DAILY"
    case twiceDaily = "TWICE_DAILY"
    case threeTimesDaily = "THREE_TIMES_DAILY"
    case custom = "CUSTOM"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .onceDaily: return "Once Daily"
        case .twiceDaily: return "Twice Daily"
        case .threeTimesDaily: return "Three Times Daily"
        case .custom: return "Custom Timings"
        }
    }

    var defaultTimesCount: Int {
        switch self {
        case .onceDaily: return 1
        case .twiceDaily: return 2
        case .threeTimesDaily: return 3
        case .custom: return 1
        }
    }
}

struct MedicineFormView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @ObservedObject var viewModel: MedicinesViewModel
    var existingMedicine: Medicine? = nil

    @State private var name: String = ""
    @State private var dosage: String = ""
    @State private var dosageUnit: String = "mg"
    @State private var selectedType: MedicineType = .tablet
    @State private var unitsPerDose: Double = 1.0
    @State private var startDate: Date = Date()
    @State private var ongoing: Bool = true
    @State private var endDate: Date = Date().addingTimeInterval(86400 * 30)

    // Advanced Scheduling State
    @State private var frequency: ScheduleFrequency = .onceDaily
    @State private var doseTimesList: [Date] = [
        Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()
    ]
    @State private var everyDay: Bool = true
    @State private var selectedWeekdays: Set<String> = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]

    @State private var initialQuantity: Double = 30.0
    @State private var lowStockThreshold: Double = 5.0

    @State private var isSaving: Bool = false

    private let dosageUnits = ["mg", "ml", "pills", "drops", "puffs", "mcg"]
    private let allDays = [
        ("MON", "Mon"), ("TUE", "Tue"), ("WED", "Wed"),
        ("THU", "Thu"), ("FRI", "Fri"), ("SAT", "Sat"), ("SUN", "Sun")
    ]

    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Medication Details
                Section(header: Text("Medication Details")) {
                    TextField("Medicine Name (e.g. Amoxicillin)", text: $name)

                    HStack {
                        TextField("Dosage (e.g. 500)", text: $dosage)
                            .keyboardType(.numberPad)

                        Picker("Unit", selection: $dosageUnit) {
                            ForEach(dosageUnits, id: \.self) { unit in
                                Text(unit).tag(unit)
                            }
                        }
                    }

                    Picker("Type", selection: $selectedType) {
                        ForEach(MedicineType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }

                    Stepper(value: $unitsPerDose, in: 0.25...10.0, step: 0.25) {
                        HStack {
                            Text("Units per dose:")
                            Spacer()
                            Text("\(String(format: "%.2f", unitsPerDose))")
                                .fontWeight(.semibold)
                        }
                    }
                }

                // Section 2: Frequency & Dosing Times
                Section(header: Text("Dose Frequency & Timings")) {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(ScheduleFrequency.allCases) { freq in
                            Text(freq.title).tag(freq)
                        }
                    }
                    .onChange(of: frequency) { newFreq in
                        adjustDoseTimesForFrequency(newFreq)
                    }

                    ForEach(0..<doseTimesList.count, id: \.self) { index in
                        HStack {
                            DatePicker(
                                "Dose \(index + 1) Time",
                                selection: Binding(
                                    get: { doseTimesList[index] },
                                    set: { doseTimesList[index] = $0 }
                                ),
                                displayedComponents: .hourAndMinute
                            )

                            if frequency == .custom && doseTimesList.count > 1 {
                                Button(role: .destructive, action: {
                                    doseTimesList.remove(at: index)
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(DesignTokens.Colors.accentCoral)
                                }
                                .buttonStyle(BorderlessButtonStyle())
                            }
                        }
                    }

                    if frequency == .custom {
                        Button(action: {
                            let nextHour = (doseTimesList.count * 4 + 8) % 24
                            let newTime = Calendar.current.date(bySettingHour: nextHour, minute: 0, second: 0, of: Date()) ?? Date()
                            doseTimesList.append(newTime)
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add Another Dose Time")
                            }
                            .foregroundColor(DesignTokens.Colors.primaryTeal)
                        }
                    }
                }

                // Section 3: Active Days
                Section(header: Text("Active Schedule Days")) {
                    Toggle("Take Every Day", isOn: $everyDay)

                    if !everyDay {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select Days:")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            HStack(spacing: 6) {
                                ForEach(allDays, id: \.0) { key, label in
                                    let isSelected = selectedWeekdays.contains(key)
                                    Button(action: {
                                        if isSelected {
                                            if selectedWeekdays.count > 1 {
                                                selectedWeekdays.remove(key)
                                            }
                                        } else {
                                            selectedWeekdays.insert(key)
                                        }
                                        HapticService.shared.selection()
                                    }) {
                                        Text(label)
                                            .font(.caption2)
                                            .fontWeight(.bold)
                                            .padding(.vertical, 8)
                                            .frame(maxWidth: .infinity)
                                            .background(isSelected ? DesignTokens.Colors.primaryTeal : Color(.tertiarySystemFill))
                                            .foregroundColor(isSelected ? .white : .primary)
                                            .cornerRadius(8)
                                    }
                                    .buttonStyle(BorderlessButtonStyle())
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Section 4: Treatment Dates
                Section(header: Text("Treatment Dates")) {
                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)

                    Toggle("Ongoing Treatment", isOn: $ongoing)

                    if !ongoing {
                        DatePicker("End Date", selection: $endDate, displayedComponents: .date)
                    }
                }

                // Section 5: Initial Inventory (Add Mode only)
                if existingMedicine == nil {
                    Section(header: Text("Initial Inventory Stock")) {
                        HStack {
                            Text("Starting Stock:")
                            Spacer()
                            TextField("30", value: $initialQuantity, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text(dosageUnit)
                                .foregroundColor(.secondary)
                        }

                        HStack {
                            Text("Low Stock Alert Level:")
                            Spacer()
                            TextField("5", value: $lowStockThreshold, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                            Text(dosageUnit)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(existingMedicine == nil ? "Add Medication" : "Edit Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || dosage.trimmingCharacters(in: .whitespaces).isEmpty || isSaving)
                }
            }
            .onAppear {
                populateIfEditing()
            }
        }
    }

    private func adjustDoseTimesForFrequency(_ freq: ScheduleFrequency) {
        let cal = Calendar.current
        let today = Date()
        switch freq {
        case .onceDaily:
            let t1 = doseTimesList.first ?? (cal.date(bySettingHour: 8, minute: 0, second: 0, of: today) ?? today)
            doseTimesList = [t1]
        case .twiceDaily:
            let t1 = doseTimesList.first ?? (cal.date(bySettingHour: 8, minute: 0, second: 0, of: today) ?? today)
            let t2 = doseTimesList.count > 1 ? doseTimesList[1] : (cal.date(bySettingHour: 20, minute: 0, second: 0, of: today) ?? today)
            doseTimesList = [t1, t2]
        case .threeTimesDaily:
            let t1 = cal.date(bySettingHour: 8, minute: 0, second: 0, of: today) ?? today
            let t2 = cal.date(bySettingHour: 14, minute: 0, second: 0, of: today) ?? today
            let t3 = cal.date(bySettingHour: 20, minute: 0, second: 0, of: today) ?? today
            doseTimesList = [t1, t2, t3]
        case .custom:
            if doseTimesList.isEmpty {
                doseTimesList = [cal.date(bySettingHour: 8, minute: 0, second: 0, of: today) ?? today]
            }
        }
    }

    private func populateIfEditing() {
        guard let med = existingMedicine else { return }
        name = med.name
        dosage = med.dosage
        dosageUnit = med.dosageUnit
        selectedType = MedicineType(rawValue: med.medicineType) ?? .tablet
        unitsPerDose = med.unitsPerDose
        ongoing = med.ongoing

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if let sDate = dateFormatter.date(from: med.startDate) {
            startDate = sDate
        }
        if let eStr = med.endDate, let eDate = dateFormatter.date(from: eStr) {
            endDate = eDate
        }

        // Frequency
        if let freqStr = med.frequencyType, let parsedFreq = ScheduleFrequency(rawValue: freqStr) {
            frequency = parsedFreq
        } else {
            frequency = .onceDaily
        }

        // Parse dose times (e.g. "08:00,20:00")
        if let timesStr = med.doseTimes {
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "HH:mm"
            let parsed = timesStr.split(separator: ",").compactMap { str -> Date? in
                var clean = str.trimmingCharacters(in: .whitespaces)
                if clean.count == 4 && clean.contains(":") { clean = "0" + clean }
                return timeFormatter.date(from: clean)
            }
            if !parsed.isEmpty {
                doseTimesList = parsed
            }
        }

        // Selected days
        if let daysStr = med.selectedDays, !daysStr.isEmpty && daysStr != "EVERY_DAY" {
            everyDay = false
            let parts = daysStr.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces).prefix(3).uppercased() }
            selectedWeekdays = Set(parts)
        } else {
            everyDay = true
        }
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"

        let formattedDoseTimes = doseTimesList.map { timeFormatter.string(from: $0) }.joined(separator: ",")
        let daysString = everyDay ? "EVERY_DAY" : Array(selectedWeekdays).sorted().joined(separator: ",")

        let req = MedicineRequest(
            name: name.trimmingCharacters(in: .whitespaces),
            dosage: dosage.trimmingCharacters(in: .whitespaces),
            dosageUnit: dosageUnit,
            medicineType: selectedType.rawValue,
            unitsPerDose: unitsPerDose,
            startDate: dateFormatter.string(from: startDate),
            endDate: ongoing ? nil : dateFormatter.string(from: endDate),
            ongoing: ongoing,
            frequencyType: frequency.rawValue,
            timesPerDay: doseTimesList.count,
            doseTimes: formattedDoseTimes,
            selectedDays: daysString,
            initialQuantity: initialQuantity,
            lowStockThreshold: lowStockThreshold
        )

        let success = await viewModel.saveMedicine(request: req, existingId: existingMedicine?.id, appState: appState)
        if success {
            dismiss()
        }
    }
}
