import SwiftUI

@main
struct DoseMateV2App: App {
    @StateObject private var appState = AppState()
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    @State private var showingOnboarding: Bool = false

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.isAuthenticated {
                    MainTabView()
                } else {
                    AuthView()
                }
            }
            .environmentObject(appState)
            .onAppear {
                if !hasSeenOnboarding {
                    showingOnboarding = true
                    hasSeenOnboarding = true
                }
            }
            .sheet(isPresented: $showingOnboarding) {
                OnboardingView(isPresented: $showingOnboarding)
            }
        }
    }
}
