import SwiftUI

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var fullName: String = ""
    @Published var email: String = ""
    @Published var timezone: String = TimeZone.current.identifier
    @Published var country: String = ""
    @Published var gender: String = ""
    @Published var isLoading: Bool = false

    func loadProfile(user: User?) {
        if let user = user {
            self.fullName = user.fullName
            self.email = user.email
            self.timezone = user.timezone
            self.country = user.country ?? ""
            self.gender = user.gender ?? ""
        }
    }

    func saveProfile(appState: AppState) async -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            let req = UpdateProfileRequest(
                fullName: fullName.trimmingCharacters(in: .whitespaces),
                timezone: timezone,
                dateOfBirth: nil,
                gender: gender.isEmpty ? nil : gender,
                country: country.isEmpty ? nil : country
            )
            let updatedUser: User = try await APIClient.shared.request(
                endpoint: "/api/v1/user/profile",
                method: "PUT",
                encodableBody: req
            )
            appState.currentUser = updatedUser
            appState.showToast("Profile and timezone updated.")
            return true
        } catch {
            appState.showToast(error.localizedDescription, isError: true)
            return false
        }
    }
}
