import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}

extension Color {
    init(hex: String) {
        self.init(uiColor: UIColor(hex: hex))
    }
    
    static func adaptive(light: String, dark: String) -> Color {
        Color(UIColor { traitCollection in
            return traitCollection.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }
}

struct Theme {
    // Top Level
    static let background = Color.adaptive(light: "F9F8F4", dark: "121212") // Warm off-white vs Matte Black
    static let primaryText = Color.adaptive(light: "2C2C2C", dark: "F2F2F7") // Soft black vs Soft white
    static let secondaryText = Color.adaptive(light: "686868", dark: "98989D") // Muted grey
    
    struct Colors {
        static let sand = Color.adaptive(light: "E3DCD2", dark: "2C2A28") // Light Sand vs Dark Clay
        
        // Backgrounds (Pastels -> Dark Pastels)
        static let peach = Color.adaptive(light: "FFDAC1", dark: "5E4435")
        static let lavender = Color.adaptive(light: "E2D1F9", dark: "4A3B52")
        static let mintBg = Color.adaptive(light: "D4EDDA", dark: "1E3324")
        static let roseBg = Color.adaptive(light: "F8D7DA", dark: "3E1F21")
        
        // Text / Interactive (High Contrast)
        // In dark mode, we turn these lighter to pop against the dark backgrounds
        static let successGreen = Color.adaptive(light: "2A7A4B", dark: "81C784")
        static let dangerRed = Color.adaptive(light: "A83232", dark: "E57373")
        static let peachText = Color.adaptive(light: "B87A5E", dark: "FFCCBC")
        
        // Structural
        static let cardBackground = Color.adaptive(light: "FFFFFF", dark: "1C1C1E")
        static let selectedButton = Color.adaptive(light: "2C2C2C", dark: "E3DCD2") // Dark Charcoal vs Sand
    }
    
    // Gradients need to use the adaptive colors
    static var mainGradient: LinearGradient {
        LinearGradient(
            colors: [Colors.peach, Colors.lavender, Colors.sand],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var calmingGradient: LinearGradient {
         LinearGradient(
            colors: [Theme.background, Colors.sand.opacity(0.3)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    struct Typography {
        static func headline(_ text: String) -> Text {
            Text(text)
                .font(.headline)
                .foregroundColor(primaryText)
        }
        
        static func subheadline(_ text: String) -> some View {
            Text(text)
                .font(.subheadline)
                .foregroundColor(secondaryText)
        }
        
        static func number(_ value: String) -> Text {
            Text(value)
                .font(.body.monospacedDigit())
                .foregroundColor(primaryText)
        }
    }
}

class Haptics {
    static func micro() {
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.impactOccurred(intensity: 0.6)
    }
    
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
    
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    static func heavy() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
}
