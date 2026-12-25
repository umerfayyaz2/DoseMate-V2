import SwiftUI

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published var historyRecords: [DoseRecord] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var selectedStatusFilter: String = "ALL"

    var filteredRecords: [DoseRecord] {
        if selectedStatusFilter == "ALL" {
            return historyRecords
        }
        return historyRecords.filter { $0.status.uppercased() == selectedStatusFilter.uppercased() }
    }

    func loadHistory() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let data: [DoseRecord] = try await APIClient.shared.request(endpoint: "/api/v1/doses/history")
            self.historyRecords = data
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateStatus(doseId: Int64, newStatus: String, appState: AppState) async {
        do {
            let req = StatusUpdateRequest(status: newStatus)
            let updated: DoseRecord = try await APIClient.shared.request(
                endpoint: "/api/v1/doses/\(doseId)/status",
                method: "PUT",
                encodableBody: req
            )
            appState.showToast("Dose status updated to \(newStatus).")
            await loadHistory()
        } catch {
            appState.showToast(error.localizedDescription, isError: true)
        }
    }
}
