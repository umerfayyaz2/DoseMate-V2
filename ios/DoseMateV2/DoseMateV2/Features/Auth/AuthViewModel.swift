import SwiftUI

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isRegistering: Bool = false
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var fullName: String = ""
    @Published var timezone: String = TimeZone.current.identifier
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    func authenticate(appState: AppState) async {
        errorMessage = nil
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty,
              !password.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Email and password cannot be empty."
            return
        }

        if isRegistering && fullName.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "Please enter your full name."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let authResponse: AuthResponse
            if isRegistering {
                let req = RegisterRequest(
                    fullName: fullName.trimmingCharacters(in: .whitespaces),
                    email: email.trimmingCharacters(in: .whitespaces).lowercased(),
                    password: password,
                    timezone: timezone
                )
                authResponse = try await APIClient.shared.request(
                    endpoint: "/api/v1/auth/register",
                    method: "POST",
                    encodableBody: req,
                    requiresAuth: false
                )
            } else {
                let req = LoginRequest(
                    email: email.trimmingCharacters(in: .whitespaces).lowercased(),
                    password: password
                )
                authResponse = try await APIClient.shared.request(
                    endpoint: "/api/v1/auth/login",
                    method: "POST",
                    encodableBody: req,
                    requiresAuth: false
                )
            }

            HapticService.shared.notification(.success)
            appState.setAuthenticated(user: authResponse.user, token: authResponse.token)
        } catch {
            HapticService.shared.notification(.error)
            errorMessage = error.localizedDescription
        }
    }
}
