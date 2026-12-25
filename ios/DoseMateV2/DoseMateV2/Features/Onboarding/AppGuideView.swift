import SwiftUI

struct AppGuideView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Dose Tracking & Gestures")) {
                    GuideRow(
                        icon: "hand.draw.fill",
                        color: DesignTokens.Colors.primaryTeal,
                        title: "Drag-the-Pill Interaction",
                        description: "Slide the pill button horizontally across the track to mark a dose as TAKEN. You will feel a subtle haptic pulse when completed."
                    )
                    GuideRow(
                        icon: "arrow.uturn.backward.circle.fill",
                        color: DesignTokens.Colors.warningAmber,
                        title: "5-Second Instant Undo",
                        description: "Accidentally took or skipped a dose? A floating undo banner appears at the bottom of the screen for 5 seconds to instantly revert the action and restore inventory."
                    )
                }

                Section(header: Text("Inventory & Dosage")) {
                    GuideRow(
                        icon: "archivebox.fill",
                        color: DesignTokens.Colors.infoIndigo,
                        title: "Fractional Inventory",
                        description: "Supports decimal dosage units (e.g. 0.5 tablets). Inventory decrements automatically upon taking each dose and prevents negative stock."
                    )
                    GuideRow(
                        icon: "exclamationmark.triangle.fill",
                        color: DesignTokens.Colors.accentCoral,
                        title: "Low Stock Alerts",
                        description: "When remaining quantity hits your custom threshold, an alert appears on your home dashboard prompting a refill."
                    )
                }

                Section(header: Text("Timezones & History")) {
                    GuideRow(
                        icon: "clock.fill",
                        color: DesignTokens.Colors.primaryDark,
                        title: "Automatic Timezone Sync",
                        description: "Your medication schedule aligns with your local IANA timezone. If you travel or update your profile timezone, future doses safely recalculate without disturbing history."
                    )
                    GuideRow(
                        icon: "calendar.badge.clock",
                        color: DesignTokens.Colors.successGreen,
                        title: "Overdue Dose Detection",
                        description: "If a dose is pending for more than 2 hours after its scheduled time, DoseMate automatically flags it as MISSED."
                    )
                }
            }
            .navigationTitle("DoseMate Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

private struct GuideRow: View {
    let icon: String
    let color: Color
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
                .frame(width: 30)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
