import SwiftUI

struct MedicinesListView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = MedicinesViewModel()
    @State private var showingAddSheet: Bool = false

    private let filterOptions = ["ALL", "TABLET", "CAPSULE", "SYRUP", "INJECTION", "DROPS", "CREAM"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search & Filter Bar
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("Search medication...", text: $viewModel.searchQuery)
                        if !viewModel.searchQuery.isEmpty {
                            Button(action: { viewModel.searchQuery = "" }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(10)
                    .padding(.horizontal)

                    // Filter Chips ScrollView
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(filterOptions, id: \.self) { filter in
                                Button(action: {
                                    viewModel.selectedTypeFilter = filter
                                    HapticService.shared.selection()
                                }) {
                                    Text(filter.capitalized)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 6)
                                        .background(viewModel.selectedTypeFilter == filter ? DesignTokens.Colors.primaryTeal : Color(.secondarySystemBackground))
                                        .foregroundColor(viewModel.selectedTypeFilter == filter ? .white : .primary)
                                        .cornerRadius(16)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 8)
                .background(Color(.systemBackground))

                Divider()

                // List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        if viewModel.isLoading && viewModel.medicines.isEmpty {
                            ProgressView("Loading medications...")
                                .padding(.top, 40)
                        } else if viewModel.filteredMedicines.isEmpty {
                            EmptyStateView(
                                icon: "pills",
                                title: "No Medications Found",
                                message: viewModel.searchQuery.isEmpty ? "Tap the '+' button to add your first medicine." : "No medicine matched your filter.",
                                actionTitle: viewModel.searchQuery.isEmpty ? "Add Medicine" : nil
                            ) {
                                showingAddSheet = true
                            }
                        } else {
                            ForEach(viewModel.filteredMedicines) { med in
                                NavigationLink(destination: MedicineDetailView(medicine: med, viewModel: viewModel)) {
                                    medicineCard(med: med)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding()
                }
                .background(DesignTokens.Colors.screenBackground)
            }
            .navigationTitle("Medicines")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(DesignTokens.Colors.primaryTeal)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                MedicineFormView(viewModel: viewModel)
            }
            .refreshable {
                await viewModel.loadMedicines()
            }
            .onAppear {
                Task { await viewModel.loadMedicines() }
            }
        }
    }

    private func medicineCard(med: Medicine) -> some View {
        HStack(spacing: 14) {
            MedicineShapeView(type: med.medicineType, size: 28)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(med.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if med.paused {
                        Text("PAUSED")
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.secondary.opacity(0.2))
                            .foregroundColor(.secondary)
                            .cornerRadius(6)
                    }
                }

                Text("\(med.dosage) \(med.dosageUnit) • \(med.doseTimes ?? "Daily")")
                    .font(.caption)
                    .foregroundColor(.secondary)

                if let inv = med.inventory {
                    HStack(spacing: 6) {
                        Text("Stock: \(String(format: "%.1f", inv.currentQuantity)) \(inv.unit)")
                            .font(.caption2)
                            .foregroundColor(inv.lowStock ? DesignTokens.Colors.accentCoral : .secondary)

                        if inv.lowStock {
                            Text("Low Stock")
                                .font(.system(size: 9, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(DesignTokens.Colors.accentCoral.opacity(0.15))
                                .foregroundColor(DesignTokens.Colors.accentCoral)
                                .cornerRadius(6)
                        }
                    }
                    .padding(.top, 2)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.6))
        }
        .padding()
        .background(DesignTokens.Colors.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 1)
    }
}
