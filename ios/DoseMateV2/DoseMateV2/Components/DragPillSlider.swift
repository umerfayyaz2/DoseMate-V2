import SwiftUI

struct DragPillSlider: View {
    let onTake: () -> Void
    
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    @State private var isCompleted: Bool = false
    
    private let trackHeight: CGFloat = 60
    private let knobSize: CGFloat = 52
    private let padding: CGFloat = 4

    var body: some View {
        GeometryReader { geometry in
            let maxDrag = max(0, geometry.size.width - knobSize - (padding * 2))
            let progress = maxDrag > 0 ? min(max(0, dragOffset / maxDrag), 1.0) : 0
            
            ZStack(alignment: .leading) {
                // Background Track
                RoundedRectangle(cornerRadius: trackHeight / 2)
                    .fill(DesignTokens.Colors.primaryTeal.opacity(0.12))
                    .frame(height: trackHeight)
                
                // Active Progress Fill
                RoundedRectangle(cornerRadius: trackHeight / 2)
                    .fill(DesignTokens.Colors.primaryTeal.opacity(0.35))
                    .frame(width: max(trackHeight, dragOffset + knobSize + padding * 2), height: trackHeight)
                
                // Track Label
                HStack {
                    Spacer()
                    Text(isCompleted ? "Dose Taken!" : "Slide to take dose")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(DesignTokens.Colors.primaryDark.opacity(0.8 - progress * 0.7))
                    Spacer()
                }
                
                // Draggable Pill Knob
                ZStack {
                    Circle()
                        .fill(DesignTokens.Colors.primaryTeal)
                        .frame(width: knobSize, height: knobSize)
                        .shadow(color: DesignTokens.Colors.primaryTeal.opacity(0.4), radius: 6, x: 0, y: 3)
                    
                    Image(systemName: isCompleted ? "checkmark" : "pill.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                        .rotationEffect(.degrees(isDragging ? Double(progress * 45) : 0))
                        .scaleEffect(isDragging ? 1.15 : 1.0)
                }
                .offset(x: padding + dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            guard !isCompleted else { return }
                            isDragging = true
                            let newOffset = max(0, min(value.translation.width, maxDrag))
                            dragOffset = newOffset
                            
                            // Light haptic as drag progresses
                            if progress > 0.85 {
                                HapticService.shared.impact(.light)
                            }
                        }
                        .onEnded { value in
                            guard !isCompleted else { return }
                            isDragging = false
                            
                            if dragOffset >= maxDrag * 0.85 {
                                // Success! Complete action
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    dragOffset = maxDrag
                                    isCompleted = true
                                }
                                HapticService.shared.notification(.success)
                                onTake()
                            } else {
                                // Spring back to start
                                if progress > 0.3 {
                                    HapticService.shared.selection()
                                }
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                    dragOffset = 0
                                }
                            }
                        }
                )
            }
        }
        .frame(height: trackHeight)
        .overlay(alignment: .bottom) {
            Button(action: {
                HapticService.shared.notification(.success)
                withAnimation {
                    isCompleted = true
                }
                onTake()
            }) {
                Text("or tap here to mark taken")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .underline()
                    .padding(.top, trackHeight + 8)
            }
        }
        .padding(.bottom, 20)
    }
}
