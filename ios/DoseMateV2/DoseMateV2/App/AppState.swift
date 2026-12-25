import SwiftUI

enum UndoType {
    case taken
    case skipped
}

struct UndoActionState {
    let doseId: Int64
    let type: UndoType
    let medicineName: String
    var remainingSeconds: Int = 5
}

@MainActor
final class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User? = nil
    @Published var selectedTab: Int = 0
    @Published var activeToastMessage: String? = nil
    @Published var activeToastIsError: Bool = false
    @Published var currentUndo: UndoActionState? = nil
    
    private var undoTimer: Timer? = nil

    init() {
        checkExistingAuth()
    }

    func checkExistingAuth() {
        if let _ = KeychainService.shared.getToken() {
            self.isAuthenticated = true
            Task {
                await fetchCurrentUser()
            }
        } else {
            self.isAuthenticated = false
        }
    }

    func fetchCurrentUser() async {
        do {
            let user: User = try await APIClient.shared.request(endpoint: "/api/v1/user/profile")
            self.currentUser = user
            self.isAuthenticated = true
        } catch {
            print("Failed to fetch current user profile: \(error)")
        }
    }

    func setAuthenticated(user: User, token: String) {
        KeychainService.shared.saveToken(token)
        self.currentUser = user
        self.isAuthenticated = true
    }

    func logout() {
        KeychainService.shared.deleteToken()
        self.currentUser = nil
        self.isAuthenticated = false
        self.selectedTab = 0
        clearUndo()
    }

    func showToast(_ message: String, isError: Bool = false) {
        self.activeToastMessage = message
        self.activeToastIsError = isError
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            if self.activeToastMessage == message {
                self.activeToastMessage = nil
            }
        }
    }

    // 5-Second Floating Undo Banner Management
    func scheduleUndo(doseId: Int64, type: UndoType, medicineName: String) {
        undoTimer?.invalidate()
        let state = UndoActionState(doseId: doseId, type: type, medicineName: medicineName, remainingSeconds: 5)
        self.currentUndo = state

        undoTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            Task { @MainActor in
                if var undo = self.currentUndo {
                    if undo.remainingSeconds > 1 {
                        undo.remainingSeconds -= 1
                        self.currentUndo = undo
                    } else {
                        self.clearUndo()
                    }
                } else {
                    timer.invalidate()
                }
            }
        }
    }

    func clearUndo() {
        undoTimer?.invalidate()
        undoTimer = nil
        currentUndo = nil
    }

    func executeUndo(onComplete: @escaping () -> Void) {
        guard let undo = currentUndo else { return }
        let doseId = undo.doseId
        let type = undo.type
        clearUndo()

        Task {
            do {
                let endpoint = type == .taken ? "/api/v1/doses/\(doseId)/undo-take" : "/api/v1/doses/\(doseId)/undo-skip"
                let _: ActionDoseResponse = try await APIClient.shared.request(endpoint: endpoint, method: "POST")
                HapticService.shared.notification(.warning)
                self.showToast("Action undone successfully.")
                onComplete()
            } catch {
                self.showToast("Failed to undo: \(error.localizedDescription)", isError: true)
            }
        }
    }
}
