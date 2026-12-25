import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showingGuideSheet: Bool = false
    @State private var showingLogoutAlert: Bool = false

    private let commonTimezones = [
        "UTC",
        "Asia/Karachi",
        "Asia/Dubai",
        "Asia/Tokyo",
        "Europe/London",
        "Europe/Paris",
        "America/New_York",
        "America/Chicago",
        "America/Denver",
        "America/Los_Angeles"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Account Information")) {
                    HStack {
                        Text("Email")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(appState.currentUser?.email ?? "Not logged in")
                            .foregroundColor(.secondary)
                    }

                    TextField("Full Name", text: $viewModel.fullName)
                }

                Section(header: Text("Timezone & Scheduling"), footer: Text("Updating your timezone will automatically recalculate future pending dose timestamps so they match your local schedule.")) {
                    Picker("Timezone", selection: $viewModel.timezone) {
                        ForEach(commonTimezones, id: \.self) { tz in
                            Text(tz).tag(tz)
                        }
                    }

                    Button("Save Profile Changes") {
                        Task { await viewModel.saveProfile(appState: appState) }
                    }
                    .disabled(viewModel.isLoading)
                }

                Section(header: Text("App Guide & Help")) {
                    Button(action: { showingGuideSheet = true }) {
                        HStack {
                            Image(systemName: "book.fill")
                                .foregroundColor(DesignTokens.Colors.primaryTeal)
                            Text("DoseMate User Guide")
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    Button(action: {
                        NotificationService.shared.requestAuthorization { granted in
                            appState.showToast(granted ? "Notifications enabled." : "Notifications denied.")
                        }
                    }) {
                        HStack {
                            Image(systemName: "bell.badge.fill")
                                .foregroundColor(DesignTokens.Colors.infoIndigo)
                            Text("Check Notification Permissions")
                                .foregroundColor(.primary)
                        }
                    }
                }

                Section {
                    Button(role: .destructive, action: { showingLogoutAlert = true }) {
                        HStack {
                            Spacer()
                            Text("Log Out")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .onAppear {
                viewModel.loadProfile(user: appState.currentUser)
            }
            .sheet(isPresented: $showingGuideSheet) {
                AppGuideView()
            }
            .alert("Log Out?", isPresented: $showingLogoutAlert) {
                Button("Log Out", role: .destructive) {
                    appState.logout()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to log out of DoseMate V2?")
            }
        }
    }
}
