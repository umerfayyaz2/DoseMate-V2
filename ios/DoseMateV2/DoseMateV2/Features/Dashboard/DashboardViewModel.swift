import SwiftUI

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var dashboardData: DashboardResponse? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    // Modal state for taking dose
    @Published var selectedDoseForTakeModal: DoseRecord? = nil

    func loadDashboard() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data: DashboardResponse = try await APIClient.shared.request(endpoint: "/api/v1/dashboard")
            self.dashboardData = data
            // Schedule local notifications for today's pending doses
            NotificationService.shared.scheduleDoseReminders(for: data.todayDoses)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func takeDose(dose: DoseRecord, appState: AppState) async {
        do {
            let res: ActionDoseResponse = try await APIClient.shared.request(
                endpoint: "/api/v1/doses/\(dose.id)/take",
                method: "POST"
            )
            HapticService.shared.notification(.success)
            appState.scheduleUndo(doseId: dose.id, type: .taken, medicineName: dose.medicineName)
            await loadDashboard()
        } catch {
            HapticService.shared.notification(.error)
            appState.showToast(error.localizedDescription, isError: true)
        }
    }

    func skipDose(dose: DoseRecord, appState: AppState) async {
        do {
            let res: ActionDoseResponse = try await APIClient.shared.request(
                endpoint: "/api/v1/doses/\(dose.id)/skip",
                method: "POST"
            )
            HapticService.shared.impact(.medium)
            appState.scheduleUndo(doseId: dose.id, type: .skipped, medicineName: dose.medicineName)
            await loadDashboard()
        } catch {
            HapticService.shared.notification(.error)
            appState.showToast(error.localizedDescription, isError: true)
        }
    }
}
