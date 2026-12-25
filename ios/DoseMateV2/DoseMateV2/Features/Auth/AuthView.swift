import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = AuthViewModel()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header Logo
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(DesignTokens.Colors.primaryTeal.opacity(0.15))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "cross.case.fill")
                            .font(.system(size: 38))
                            .foregroundColor(DesignTokens.Colors.primaryTeal)
                    }
                    .padding(.top, 40)
                    
                    Text("DoseMate V2")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Your intelligent, simple medication companion")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }

                // Picker for Login / Register
                Picker("Auth Mode", selection: $viewModel.isRegistering) {
                    Text("Log In").tag(false)
                    Text("Sign Up").tag(true)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .onChange(of: viewModel.isRegistering) { _ in
                    viewModel.errorMessage = nil
                }

                // Inputs
                VStack(spacing: 16) {
                    if viewModel.isRegistering {
                        DoseMateTextField(
                            title: "Full Name",
                            placeholder: "e.g., Alex Johnson",
                            text: $viewModel.fullName,
                            icon: "person.fill"
                        )
                    }

                    DoseMateTextField(
                        title: "Email Address",
                        placeholder: "e.g., alex@example.com",
                        text: $viewModel.email,
                        icon: "envelope.fill"
                    )
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)

                    DoseMateTextField(
                        title: "Password",
                        placeholder: "••••••••",
                        text: $viewModel.password,
                        isSecure: true,
                        icon: "lock.fill"
                    )

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(DesignTokens.Colors.accentCoral)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    PrimaryButton(
                        title: viewModel.isRegistering ? "Create Account" : "Sign In",
                        icon: viewModel.isRegistering ? "person.badge.plus" : "arrow.right.circle.fill",
                        isLoading: viewModel.isLoading
                    ) {
                        Task {
                            await viewModel.authenticate(appState: appState)
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal)

                Spacer()
            }
        }
        .background(DesignTokens.Colors.screenBackground.ignoresSafeArea())
    }
}
