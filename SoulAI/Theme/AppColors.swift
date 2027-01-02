import SwiftUI
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }

    /// A color that resolves per appearance, so every token works in light and dark.
    init(light: UInt32, dark: UInt32) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
        #else
        self.init(nsColor: NSColor(name: nil) {
            $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? NSColor(Color(hex: dark)) : NSColor(Color(hex: light))
        })
        #endif
    }
}

/// Cut-paper palette: bottle green and petal pink carry the brand, poppy means "yes".
enum AppColors {
    // Paper stock. Fixed hues used inside artwork, identical in both appearances.
    static let bottle = Color(hex: 0x0F4A38)
    static let petal = Color(hex: 0xFFB7D0)
    static let poppy = Color(hex: 0xF4452E)
    static let butter = Color(hex: 0xFFD054)
    static let cobalt = Color(hex: 0x2F4BD8)
    static let night = Color(hex: 0x0C2A20)
    static let chalk = Color(hex: 0xF6FAF3)

    // Semantic roles.
    static let canvas = Color(light: 0xE6EFE4, dark: 0x0C2A20)
    static let surface = Color(light: 0xF9FCF7, dark: 0x153B2E)
    static let raised = Color(light: 0xD3E1D1, dark: 0x21503F)
    static let ink = Color(light: 0x0C2A20, dark: 0xEDF5EA)
    static let inkSoft = Color(light: 0x466055, dark: 0xA6C2B4)
    static let hairline = Color(light: 0xC2D3C1, dark: 0x2C5E4B)

    /// Main buttons and the user's own messages.
    static let action = Color(light: 0x0F4A38, dark: 0xFFB7D0)
    static let onAction = Color(light: 0xFFDCE8, dark: 0x0C2A20)
    static let online = Color(light: 0x1E9E5A, dark: 0x5FE09A)
    static let danger = Color(light: 0xC22F1B, dark: 0xFF8A78)
}
