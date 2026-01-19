import SwiftUI

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let isDisabled: Bool
    let action: () -> Void
    
    init(_ title: String, icon: String? = nil, isDisabled: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isDisabled = isDisabled
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isDisabled ? Color.gray.opacity(0.3) : Theme.primaryText)
            .foregroundColor(Theme.background)
            .cornerRadius(16)
            .shadow(color: isDisabled ? .clear : Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
        }
        .disabled(isDisabled)
        .animation(.easeInOut(duration: 0.3), value: isDisabled)
    }
}

struct LiquidTimerView: View {
    let item: ImpulseItem
    let now: Date
    
    @State private var waveOffset: Double = 0
    
    var progress: Double {
        let elapsed = now.timeIntervalSince(item.startedAt)
        return min(max(elapsed / item.waitDuration, 0), 1)
    }
    
    var timeString: String {
        let remaining = item.waitDuration - now.timeIntervalSince(item.startedAt)
        if remaining <= 0 { return "00:00:00" }
        let h = Int(remaining) / 3600
        let m = Int(remaining) / 60 % 60
        let s = Int(remaining) % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
    
    var body: some View {
        ZStack {
            // Container Circle (Background)
            Circle()
                .fill(Theme.Colors.cardBackground)
                .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            
            // Liquid Fill - Clipped to Circle
            Circle()
                .fill(Color.clear)
                .overlay(
                    // The liquid wave, aligned to bottom, height based on progress
                    WaveShape(offset: waveOffset, percent: progress)
                        .fill(Theme.mainGradient)
                )
                .clipShape(Circle()) // THIS is the key - clip liquid to circle
            
            // Outline
            Circle()
                .stroke(Theme.Colors.sand.opacity(0.4), lineWidth: 3)
            
            // Text Overlay
            VStack(spacing: 4) {
                Text("Time Remaining")
                    .font(.caption.weight(.medium))
                    .textCase(.uppercase)
                    .foregroundColor(progress > 0.6 ? .white.opacity(0.9) : Theme.secondaryText)
                
                Text(timeString)
                    .font(.title.bold().monospacedDigit())
                    .foregroundColor(progress > 0.6 ? .white : Theme.primaryText)
                    .shadow(color: progress > 0.6 ? Color.black.opacity(0.15) : .clear, radius: 1, y: 1)
                    .contentTransition(.numericText())
            }
        }
        .frame(width: 250, height: 250)
        .onAppear {
            // Animate wave movement
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                waveOffset = 360
            }
        }
    }
}

// Wave Shape that fills from bottom
struct WaveShape: Shape {
    var offset: Double // For animation (0-360)
    var percent: Double // 0.0 to 1.0 (how full)
    
    var animatableData: Double {
        get { offset }
        set { offset = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        let waveHeight: CGFloat = 8 // Amplitude of the wave
        let baseHeight = height * (1 - percent) // Y position of the water line (0% = at bottom, 100% = at top)
        
        // Start at bottom-left
        path.move(to: CGPoint(x: 0, y: height))
        
        // Draw line up to the wave starting point
        path.addLine(to: CGPoint(x: 0, y: baseHeight))
        
        // Draw the wave across the top
        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let radians = relativeX * .pi * 2 + (offset * .pi / 180)
            let y = baseHeight + sin(radians) * waveHeight
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        // Close the path: go down to bottom-right, then back to bottom-left
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()
        
        return path
    }
}
