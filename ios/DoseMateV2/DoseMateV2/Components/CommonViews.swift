import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.headline)
                    }
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(DesignTokens.Colors.primaryTeal)
            .foregroundColor(.white)
            .cornerRadius(DesignTokens.Dimensions.cornerRadius)
            .shadow(color: DesignTokens.Colors.primaryTeal.opacity(0.3), radius: 6, x: 0, y: 3)
        }
        .disabled(isLoading)
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(DesignTokens.Colors.primaryTeal.opacity(0.1))
            .foregroundColor(DesignTokens.Colors.primaryDark)
            .cornerRadius(DesignTokens.Dimensions.cornerRadius)
        }
    }
}

struct DoseMateTextField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var icon: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            HStack {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(DesignTokens.Colors.primaryTeal)
                        .frame(width: 20)
                }
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(DesignTokens.Colors.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

struct StatusBadge: View {
    let status: String

    var color: Color {
        switch status.uppercased() {
        case "TAKEN":
            return DesignTokens.Colors.successGreen
        case "SKIPPED":
            return DesignTokens.Colors.warningAmber
        case "MISSED":
            return DesignTokens.Colors.accentCoral
        default:
            return DesignTokens.Colors.infoIndigo
        }
    }

    var body: some View {
        Text(status.uppercased())
            .font(.system(size: 11, weight: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .cornerRadius(10)
    }
}

struct AdherenceRingView: View {
    let percentage: Int
    var size: CGFloat = 80
    var lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            Circle()
                .stroke(DesignTokens.Colors.primaryTeal.opacity(0.15), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: CGFloat(min(percentage, 100)) / 100.0)
                .stroke(
                    DesignTokens.Colors.primaryTeal,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.6), value: percentage)
            
            VStack(spacing: 2) {
                Text("\(percentage)%")
                    .font(.system(size: size * 0.24, weight: .bold))
                    .foregroundColor(.primary)
                Text("Adherence")
                    .font(.system(size: size * 0.12))
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: size, height: size)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(DesignTokens.Colors.primaryTeal.opacity(0.8))
                .padding()
                .background(DesignTokens.Colors.primaryTeal.opacity(0.1))
                .clipShape(Circle())
            
            Text(title)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 10)
                        .background(DesignTokens.Colors.primaryTeal)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.top, 8)
            }
        }
        .padding(.vertical, 40)
    }
}

struct ToastBannerView: View {
    let message: String
    var isError: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .foregroundColor(isError ? DesignTokens.Colors.accentCoral : DesignTokens.Colors.successGreen)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding()
        .background(DesignTokens.Colors.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
    }
}
