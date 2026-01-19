import SwiftUI

struct PiggyBankView: View {
    let totalSaved: Double
    let currencyCode: String
    
    @State private var coinY: CGFloat = -100
    @State private var coinOpacity: Double = 0
    @State private var coinRotation: Double = 0
    
    var body: some View {
        ZStack {
            // Minimal Card Background
            RoundedRectangle(cornerRadius: 24)
                .fill(Theme.Colors.cardBackground)
                .shadow(color: Color.black.opacity(0.05), radius: 15, x: 0, y: 5)
            
            // Content
            VStack(spacing: 8) {
                Text("Total Saved")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Theme.secondaryText)
                    .textCase(.uppercase)
                    .tracking(1) // Minimal tracking
                
                Text(totalSaved.formatted(.currency(code: currencyCode)))
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.successGreen)
                    .contentTransition(.numericText())
                    .layoutPriority(1)
                    .minimumScaleFactor(0.4) // Allow shrinking down to 40% size
                    .lineLimit(1) // Force single line
            }
            .padding(32)
            
            // Subtle "Fill" Level (Minimal)
            // Just a bottom gradient bar to indicate progress? Or maybe remove if truly minimal.
            // User liked "piggy bank jar", so let's keep a subtle indicator of "fullness" 
            // but effectively invisible if not wanted.
            // I'll skip the fill level for pure minimalism, focusing on the coin drop.
            
            // Coin Drop Animation
            GeometryReader { geo in
                let center = geo.size.width / 2
                Image(systemName: "centsign.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 50, height: 50)
                    .foregroundColor(Theme.Colors.peach)
                    .position(x: center, y: coinY == -100 ? -50 : coinY) // Start above
                    .opacity(coinOpacity)
                    .rotationEffect(.degrees(coinRotation))
            }
        }
        .frame(height: 200) // Compact height
        .padding(.horizontal)
        .onChange(of: totalSaved) { oldValue, newValue in
            if newValue > oldValue {
                playCoinDrop()
            }
        }
    }
    
    private func playCoinDrop() {
        // Reset
        coinY = -150
        coinOpacity = 1
        coinRotation = 0
        
        // Drop
        withAnimation(.easeIn(duration: 0.4)) {
            coinY = 0
            coinRotation = 360
        }
        
        // Impact
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            Haptics.heavy() // Heavy coin drop feel
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                // Bounce?
            }
            
            // Fade out
            withAnimation(.easeOut(duration: 0.2)) {
                coinOpacity = 0
            }
        }
    }
}
