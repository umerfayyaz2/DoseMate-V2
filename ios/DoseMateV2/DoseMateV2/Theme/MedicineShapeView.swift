import SwiftUI

struct MedicineShapeView: View {
    let type: String
    var size: CGFloat = 28
    var color: Color = DesignTokens.Colors.primaryTeal

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(0.15))
                .frame(width: size * 1.5, height: size * 1.5)
            
            iconForType
                .font(.system(size: size * 0.75, weight: .semibold))
                .foregroundColor(color)
        }
    }

    @ViewBuilder
    private var iconForType: some View {
        switch type.uppercased() {
        case "CAPSULE":
            Image(systemName: "pill.fill")
        case "TABLET":
            Image(systemName: "circle.grid.2x1.fill")
        case "SYRUP":
            Image(systemName: "cross.vial.fill")
        case "INJECTION":
            Image(systemName: "syringe.fill")
        case "DROPS":
            Image(systemName: "drop.fill")
        case "CREAM":
            Image(systemName: "hands.sparkles.fill")
        default:
            Image(systemName: "pills.fill")
        }
    }
}
