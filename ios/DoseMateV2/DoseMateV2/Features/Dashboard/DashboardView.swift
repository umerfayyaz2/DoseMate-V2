import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if viewModel.isLoading && viewModel.dashboardData == nil {
                        ProgressView("Loading your schedule...")
                            .padding(.top, 60)
                    } else if let error = viewModel.errorMessage, viewModel.dashboardData == nil {
                        EmptyStateView(
                            icon: "wifi.exclamationmark",
                            title: "Unable to load schedule",
                            message: error,
                            actionTitle: "Try Again"
                        ) {
                            Task { await viewModel.loadDashboard() }
                        }
                    } else if let data = viewModel.dashboardData {
                        // 1. Header Greeting & Date
                        headerSection(data: data)

                        // 1b. Needs Attention / Missed Doses Banner (if any)
                        if let missed = data.missedDoses, !missed.isEmpty {
                            missedDosesBanner(doses: missed)
                        }

                        // 2. Low Stock Alerts Banner (if any)
                        if !data.lowStockMedicines.isEmpty {
                            lowStockBanner(medicines: data.lowStockMedicines)
                        }

                        // 3. Adherence Summary Card
                        adherenceCard(data: data)

                        // 4. Hero Card: Next Upcoming Dose
                        if let nextDose = data.nextDose {
                            nextDoseHeroCard(dose: nextDose)
                        }

                        // 5. Today's Doses Schedule
                        todayDosesSection(doses: data.todayDoses)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 80) // bottom padding for floating undo bar
            }
            .background(DesignTokens.Colors.screenBackground.ignoresSafeArea())
            .navigationTitle("Today")
            .refreshable {
                await viewModel.loadDashboard()
            }
            .onAppear {
                Task { await viewModel.loadDashboard() }
            }
            .sheet(item: $viewModel.selectedDoseForTakeModal) { dose in
                TakeDoseView(dose: dose) {
                    Task {
                        await viewModel.takeDose(dose: dose, appState: appState)
                    }
                }
            }
        }
    }

    // MARK: - Subviews

    private func headerSection(data: DashboardResponse) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(data.todayDate)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Text("Hello, \(data.userName) 👋")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            Spacer()
        }
        .padding(.top, 8)
    }

    private func missedDosesBanner(doses: [DoseRecord]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(DesignTokens.Colors.accentCoral)
                Text("Needs Attention: Missed Doses")
                    .font(.headline)
                    .foregroundColor(DesignTokens.Colors.accentCoral)
            }
            ForEach(doses) { dose in
                HStack {
                    Text("• \(dose.medicineName) (\(dose.dosage) \(dose.dosageUnit)) was scheduled for \(dose.formattedTime).")
                        .font(.caption)
                        .foregroundColor(.primary)
                    Spacer()
                    Button("Log Now") {
                        viewModel.selectedDoseForTakeModal = dose
                    }
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(DesignTokens.Colors.accentCoral.opacity(0.15))
                    .foregroundColor(DesignTokens.Colors.accentCoral)
                    .cornerRadius(6)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(DesignTokens.Colors.accentCoral.opacity(0.1))
        .cornerRadius(DesignTokens.Dimensions.cornerRadius)
    }

    private func lowStockBanner(medicines: [Inventory]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(DesignTokens.Colors.warningAmber)
                Text("Low Stock Warning")
                    .font(.headline)
                    .foregroundColor(DesignTokens.Colors.warningAmber)
            }
            ForEach(medicines, id: \.medicineId) { item in
                Text("• \(item.medicineName ?? "Medication"): only \(String(format: "%.1f", item.currentQuantity)) \(item.unit) remaining.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(DesignTokens.Colors.warningAmber.opacity(0.12))
        .cornerRadius(DesignTokens.Dimensions.cornerRadius)
    }

    private func adherenceCard(data: DashboardResponse) -> some View {
        HStack(spacing: 20) {
            AdherenceRingView(percentage: data.adherencePercentage, size: 84)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Daily Adherence")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text("\(data.takenDosesCount) of \(data.totalDosesCount) doses taken today")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if data.totalDosesCount > 0 && data.takenDosesCount == data.totalDosesCount {
                    Text("All done for today! 🎉")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(DesignTokens.Colors.successGreen)
                }
            }
            Spacer()
        }
        .padding()
        .background(DesignTokens.Colors.cardBackground)
        .cornerRadius(DesignTokens.Dimensions.cornerRadius)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
    }

    private func nextDoseHeroCard(dose: DoseRecord) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("UP NEXT")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(DesignTokens.Colors.primaryTeal)
                Spacer()
                Text(dose.formattedTime)
                    .font(.headline)
                    .foregroundColor(DesignTokens.Colors.primaryDark)
            }

            HStack(spacing: 14) {
                MedicineShapeView(type: dose.medicineType, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(dose.medicineName)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("\(dose.dosage) \(dose.dosageUnit) • \(String(format: "%.1f", dose.unitsPerDose)) unit per dose")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            // Interactive Drag-the-Pill Slider
            DragPillSlider {
                Task {
                    await viewModel.takeDose(dose: dose, appState: appState)
                }
            }
            .padding(.top, 4)
        }
        .padding()
        .background(DesignTokens.Colors.cardBackground)
        .cornerRadius(DesignTokens.Dimensions.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.Dimensions.cornerRadius)
                .stroke(DesignTokens.Colors.primaryTeal.opacity(0.3), lineWidth: 1.5)
        )
        .shadow(color: DesignTokens.Colors.primaryTeal.opacity(0.08), radius: 8, x: 0, y: 4)
    }

    private func todayDosesSection(doses: [DoseRecord]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Schedule")
                .font(.headline)
                .fontWeight(.bold)
                .padding(.top, 8)

            if doses.isEmpty {
                EmptyStateView(
                    icon: "calendar.badge.checkmark",
                    title: "No Doses Scheduled Today",
                    message: "You have no doses scheduled for today."
                )
            } else {
                ForEach(doses) { dose in
                    doseRow(dose: dose)
                }
            }
        }
    }

    private func doseRow(dose: DoseRecord) -> some View {
        HStack(spacing: 12) {
            MedicineShapeView(type: dose.medicineType, size: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(dose.medicineName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text("\(dose.dosage) \(dose.dosageUnit) at \(dose.formattedTime)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if dose.status.uppercased() == "PENDING" {
                HStack(spacing: 8) {
                    Button(action: {
                        Task { await viewModel.skipDose(dose: dose, appState: appState) }
                    }) {
                        Text("Skip")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(DesignTokens.Colors.warningAmber.opacity(0.12))
                            .foregroundColor(DesignTokens.Colors.warningAmber)
                            .cornerRadius(8)
                    }

                    Button(action: {
                        viewModel.selectedDoseForTakeModal = dose
                    }) {
                        Text("Take")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(DesignTokens.Colors.primaryTeal)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
            } else {
                StatusBadge(status: dose.status)
            }
        }
        .padding()
        .background(DesignTokens.Colors.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 1)
    }
}
