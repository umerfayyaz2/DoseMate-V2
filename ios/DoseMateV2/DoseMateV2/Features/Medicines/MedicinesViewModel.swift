import SwiftUI

@MainActor
final class MedicinesViewModel: ObservableObject {
    @Published var medicines: [Medicine] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var searchQuery: String = ""
    @Published var selectedTypeFilter: String = "ALL"

    var filteredMedicines: [Medicine] {
        medicines.filter { med in
            let matchesSearch = searchQuery.isEmpty || med.name.localizedCaseInsensitiveContains(searchQuery)
            let matchesType = selectedTypeFilter == "ALL" || med.medicineType.uppercased() == selectedTypeFilter.uppercased()
            return matchesSearch && matchesType
        }
    }

    func loadMedicines() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data: [Medicine] = try await APIClient.shared.request(endpoint: "/api/v1/medicines")
            self.medicines = data
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveMedicine(request: MedicineRequest, existingId: Int64? = nil, appState: AppState) async -> Bool {
        do {
            if let id = existingId {
                let _: Medicine = try await APIClient.shared.request(
                    endpoint: "/api/v1/medicines/\(id)",
                    method: "PUT",
                    encodableBody: request
                )
                appState.showToast("Medication updated.")
            } else {
                let _: Medicine = try await APIClient.shared.request(
                    endpoint: "/api/v1/medicines",
                    method: "POST",
                    encodableBody: request
                )
                appState.showToast("Medication added successfully.")
            }
            await loadMedicines()
            refreshReminders()
            return true
        } catch {
            appState.showToast(error.localizedDescription, isError: true)
            return false
        }
    }

    func togglePause(medicine: Medicine, appState: AppState) async {
        do {
            let endpoint = medicine.paused ? "/api/v1/medicines/\(medicine.id)/resume" : "/api/v1/medicines/\(medicine.id)/pause"
            let updated: Medicine = try await APIClient.shared.request(endpoint: endpoint, method: "PUT")
            appState.showToast(updated.paused ? "Medication paused." : "Medication resumed.")
            await loadMedicines()
            refreshReminders()
        } catch {
            appState.showToast(error.localizedDescription, isError: true)
        }
    }

    func deleteMedicine(id: Int64, appState: AppState) async -> Bool {
        do {
            try await APIClient.shared.requestVoid(endpoint: "/api/v1/medicines/\(id)", method: "DELETE")
            appState.showToast("Medication deleted. History preserved.")
            await loadMedicines()
            refreshReminders()
            return true
        } catch {
            appState.showToast(error.localizedDescription, isError: true)
            return false
        }
    }

    func refillStock(id: Int64, amount: Double, appState: AppState) async -> Bool {
        do {
            let req = RefillRequest(additionalQuantity: amount)
            let _: Inventory = try await APIClient.shared.request(
                endpoint: "/api/v1/medicines/\(id)/refill",
                method: "POST",
                encodableBody: req
            )
            appState.showToast("Inventory refilled successfully.")
            await loadMedicines()
            return true
        } catch {
            appState.showToast(error.localizedDescription, isError: true)
            return false
        }
    }

    private func refreshReminders() {
        Task {
            if let doses: [DoseRecord] = try? await APIClient.shared.request(endpoint: "/api/v1/doses/today") {
                NotificationService.shared.scheduleDoseReminders(for: doses)
            }
        }
    }
}
