import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = HistoryViewModel()
    @State private var doseForStatusCorrection: DoseRecord? = nil

    private let filterOptions = ["ALL", "TAKEN", "SKIPPED", "MISSED"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter Segment
                Picker("Filter", selection: $viewModel.selectedStatusFilter) {
                    ForEach(filterOptions, id: \.self) { filter in
                        Text(filter.capitalized).tag(filter)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                .background(Color(.systemBackground))

                Divider()

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if viewModel.isLoading && viewModel.historyRecords.isEmpty {
                            ProgressView("Loading history...")
                                .padding(.top, 40)
                        } else if viewModel.filteredRecords.isEmpty {
                            EmptyStateView(
                                icon: "clock.arrow.circlepath",
                                title: "No Dose History",
                                message: "Logged medication doses will appear here."
                            )
                        } else {
                            ForEach(viewModel.filteredRecords) { record in
                                historyCard(record: record)
                            }
                        }
                    }
                    .padding()
                }
                .background(DesignTokens.Colors.screenBackground)
            }
            .navigationTitle("Dose History")
            .refreshable {
                await viewModel.loadHistory()
            }
            .onAppear {
                Task { await viewModel.loadHistory() }
            }
            .confirmationDialog(
                "Correct Dose Status",
                isPresented: Binding(
                    get: { doseForStatusCorrection != nil },
                    set: { if !$0 { doseForStatusCorrection = nil } }
                ),
                titleVisibility: .visible
            ) {
                if let dose = doseForStatusCorrection {
                    Button("Mark as Taken") {
                        Task { await viewModel.updateStatus(doseId: dose.id, newStatus: "TAKEN", appState: appState) }
                    }
                    Button("Mark as Skipped") {
                        Task { await viewModel.updateStatus(doseId: dose.id, newStatus: "SKIPPED", appState: appState) }
                    }
                    Button("Mark as Missed") {
                        Task { await viewModel.updateStatus(doseId: dose.id, newStatus: "MISSED", appState: appState) }
                    }
                    Button("Reset to Pending") {
                        Task { await viewModel.updateStatus(doseId: dose.id, newStatus: "PENDING", appState: appState) }
                    }
                    Button("Cancel", role: .cancel) {}
                }
            } message: {
                if let dose = doseForStatusCorrection {
                    Text("Change status for \(dose.medicineName) on \(dose.formattedDate)?")
                }
            }
        }
    }

    private func historyCard(record: DoseRecord) -> some View {
        Button(action: {
            doseForStatusCorrection = record
        }) {
            HStack(spacing: 12) {
                MedicineShapeView(type: record.medicineType, size: 24)
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(record.medicineName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(record.dosage) \(record.dosageUnit) • \(record.formattedDate) at \(record.formattedTime)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                StatusBadge(status: record.status)
            }
            .padding()
            .background(DesignTokens.Colors.cardBackground)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
