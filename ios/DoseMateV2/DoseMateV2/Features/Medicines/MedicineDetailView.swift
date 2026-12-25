import SwiftUI

struct MedicineDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    let medicine: Medicine
    @ObservedObject var viewModel: MedicinesViewModel

    @State private var showingEditSheet: Bool = false
    @State private var showingRefillSheet: Bool = false
    @State private var showingDeleteAlert: Bool = false
    @State private var refillAmount: Double = 30.0

    private var currentMed: Medicine {
        viewModel.medicines.first(where: { $0.id == medicine.id }) ?? medicine
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Hero Card
                VStack(spacing: 12) {
                    MedicineShapeView(type: currentMed.medicineType, size: 40)
                    
                    Text(currentMed.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("\(currentMed.dosage) \(currentMed.dosageUnit) • \(currentMed.medicineType.capitalized)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if currentMed.paused {
                        Text("PAUSED")
                            .font(.caption)
                            .fontWeight(.bold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.secondary.opacity(0.2))
                            .foregroundColor(.secondary)
                            .cornerRadius(8)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(DesignTokens.Colors.cardBackground)
                .cornerRadius(DesignTokens.Dimensions.cornerRadius)

                // Inventory Card
                if let inv = currentMed.inventory {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Inventory Stock")
                                .font(.headline)
                            Spacer()
                            Button("Refill Stock") {
                                showingRefillSheet = true
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(DesignTokens.Colors.primaryTeal)
                        }

                        HStack(alignment: .firstTextBaseline) {
                            Text(String(format: "%.1f", inv.currentQuantity))
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(inv.lowStock ? DesignTokens.Colors.accentCoral : DesignTokens.Colors.primaryDark)
                            Text(inv.unit)
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Spacer()
                            if inv.lowStock {
                                StatusBadge(status: "LOW STOCK")
                            }
                        }

                        Text("Alerts when remaining stock reaches \(String(format: "%.1f", inv.lowStockThreshold)) \(inv.unit).")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(DesignTokens.Colors.cardBackground)
                    .cornerRadius(DesignTokens.Dimensions.cornerRadius)
                }

                // Schedule Details Card
                VStack(alignment: .leading, spacing: 14) {
                    Text("Schedule Information")
                        .font(.headline)

                    detailRow(title: "Dose Times", value: currentMed.doseTimes ?? "Not specified")
                    detailRow(title: "Units Per Dose", value: "\(String(format: "%.2f", currentMed.unitsPerDose)) \(currentMed.dosageUnit)")
                    detailRow(title: "Treatment Start", value: currentMed.startDate)
                    detailRow(title: "Duration", value: currentMed.ongoing ? "Ongoing" : (currentMed.endDate ?? "Ended"))
                }
                .padding()
                .background(DesignTokens.Colors.cardBackground)
                .cornerRadius(DesignTokens.Dimensions.cornerRadius)

                // Actions Section
                VStack(spacing: 12) {
                    SecondaryButton(
                        title: currentMed.paused ? "Resume Medication" : "Pause Medication",
                        icon: currentMed.paused ? "play.circle.fill" : "pause.circle.fill"
                    ) {
                        Task { await viewModel.togglePause(medicine: currentMed, appState: appState) }
                    }

                    Button(role: .destructive, action: { showingDeleteAlert = true }) {
                        HStack {
                            Image(systemName: "trash")
                            Text("Delete Medication")
                        }
                        .font(.subheadline)
                        .foregroundColor(DesignTokens.Colors.accentCoral)
                        .padding(.vertical, 8)
                    }
                }
                .padding(.top, 8)
            }
            .padding()
        }
        .background(DesignTokens.Colors.screenBackground.ignoresSafeArea())
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showingEditSheet = true }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            MedicineFormView(viewModel: viewModel, existingMedicine: currentMed)
        }
        .sheet(isPresented: $showingRefillSheet) {
            refillSheet
        }
        .alert("Delete Medication?", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                Task {
                    let success = await viewModel.deleteMedicine(id: currentMed.id, appState: appState)
                    if success { dismiss() }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Deleting this medicine will remove future pending doses, but your historical dose logs will be preserved safely.")
        }
    }

    private func detailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }

    private var refillSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Enter the quantity of \(currentMed.name) to add to your existing stock.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                HStack {
                    TextField("30", value: $refillAmount, format: .number)
                        .font(.system(size: 32, weight: .bold))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .frame(width: 140)
                    Text(currentMed.inventory?.unit ?? "")
                        .font(.title2)
                        .foregroundColor(.secondary)
                }

                PrimaryButton(title: "Confirm Refill", icon: "plus.circle.fill") {
                    Task {
                        let success = await viewModel.refillStock(id: currentMed.id, amount: refillAmount, appState: appState)
                        if success { showingRefillSheet = false }
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .padding(.top, 32)
            .navigationTitle("Refill Stock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingRefillSheet = false }
                }
            }
        }
        .presentationDetents([.height(300)])
    }
}
