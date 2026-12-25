import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentStep: Int = 0

    private let steps: [(icon: String, title: String, description: String)] = [
        (
            "pills.fill",
            "Never Miss a Dose",
            "DoseMate tracks your medication schedules in your exact local timezone with rolling reminders."
        ),
        (
            "hand.draw.fill",
            "Drag-the-Pill Gesture",
            "Enjoy our signature interactive slider: gently slide the pill across the track to confirm taking your dose."
        ),
        (
            "archivebox.fill",
            "Automated Inventory",
            "Track decimal tablet stock automatically. When stock runs low, DoseMate alerts you in advance."
        )
    ]

    var body: some View {
        VStack(spacing: 32) {
            HStack {
                Spacer()
                Button("Skip") {
                    isPresented = false
                }
                .foregroundColor(.secondary)
                .padding()
            }

            TabView(selection: $currentStep) {
                ForEach(0..<steps.count, id: \.self) { index in
                    VStack(spacing: 24) {
                        ZStack {
                            Circle()
                                .fill(DesignTokens.Colors.primaryTeal.opacity(0.12))
                                .frame(width: 140, height: 140)
                            
                            Image(systemName: steps[index].icon)
                                .font(.system(size: 60))
                                .foregroundColor(DesignTokens.Colors.primaryTeal)
                        }
                        
                        Text(steps[index].title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(steps[index].description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))

            VStack(spacing: 12) {
                if currentStep < steps.count - 1 {
                    PrimaryButton(title: "Next", icon: "arrow.right") {
                        withAnimation {
                            currentStep += 1
                        }
                    }
                } else {
                    PrimaryButton(title: "Get Started", icon: "checkmark") {
                        isPresented = false
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
    }
}
