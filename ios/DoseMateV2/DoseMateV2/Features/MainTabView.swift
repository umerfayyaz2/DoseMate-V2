import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $appState.selectedTab) {
                DashboardView()
                    .tabItem {
                        Label("Today", systemImage: "calendar")
                    }
                    .tag(0)

                MedicinesListView()
                    .tabItem {
                        Label("Medicines", systemImage: "pills.fill")
                    }
                    .tag(1)

                HistoryView()
                    .tabItem {
                        Label("History", systemImage: "clock.fill")
                    }
                    .tag(2)

                ProfileView()
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
                    .tag(3)
            }
            .accentColor(DesignTokens.Colors.primaryTeal)

            // Floating 5-Second Undo Snackbar
            if let undo = appState.currentUndo {
                undoSnackbar(undo: undo)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 60)
            }

            // Floating Toast Alert
            if let toast = appState.activeToastMessage {
                ToastBannerView(message: toast, isError: appState.activeToastIsError)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 20)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: appState.currentUndo?.remainingSeconds)
        .animation(.easeInOut(duration: 0.25), value: appState.activeToastMessage)
    }

    private func undoSnackbar(undo: UndoActionState) -> some View {
        HStack(spacing: 12) {
            Image(systemName: undo.type == .taken ? "checkmark.circle.fill" : "forward.fill")
                .foregroundColor(DesignTokens.Colors.successGreen)

            VStack(alignment: .leading, spacing: 2) {
                Text(undo.type == .taken ? "Took \(undo.medicineName)" : "Skipped \(undo.medicineName)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                Text("Undo available for \(undo.remainingSeconds)s")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()

            Button(action: {
                appState.executeUndo {
                    // Refreshed via global toast/state
                }
            }) {
                Text("UNDO")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(DesignTokens.Colors.warningAmber)
                    .foregroundColor(.black)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(red: 30/255, green: 41/255, blue: 59/255)) // slate-800
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
    }
}
