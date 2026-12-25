import SwiftUI

struct TakeDoseView: View {
    @Environment(\.dismiss) private var dismiss
    let dose: DoseRecord
    let onConfirm: () -> Void

    @State private var hasTaken: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer()

                // Medication Large Vector Shape
                MedicineShapeView(type: dose.medicineType, size: 54)
                    .scaleEffect(hasTaken ? 1.2 : 1.0)
                    .animation(.spring(response: 0.4, dampingFraction: 0.6), value: hasTaken)

                VStack(spacing: 8) {
                    Text(dose.medicineName)
                        .font(.title)
                        .fontWeight(.bold)

                    Text("\(dose.dosage) \(dose.dosageUnit)")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    Text("Scheduled for \(dose.formattedTime)")
                        .font(.subheadline)
                        .foregroundColor(DesignTokens.Colors.primaryTeal)
                        .fontWeight(.medium)
                        .padding(.top, 4)
                }

                // Dosage & Inventory Note
                VStack(spacing: 6) {
                    Text("Quantity to take: \(String(format: "%.1f", dose.unitsPerDose)) \(dose.dosageUnit)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Text("Taking this will automatically deduct from remaining inventory stock.")
                        .font(.caption2)
                        .foregroundColor(.secondary.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)

                Spacer()

                if hasTaken {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(DesignTokens.Colors.successGreen)
                        Text("Dose Recorded!")
                            .font(.headline)
                            .fontWeight(.bold)
                    }
                    .transition(.scale.combined(with: .opacity))
                } else {
                    // Drag the Pill Slider
                    DragPillSlider {
                        withAnimation {
                            hasTaken = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            onConfirm()
                            dismiss()
                        }
                    }
                    .padding(.horizontal, 24)
                }

                Spacer()
            }
            .navigationTitle("Confirm Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
