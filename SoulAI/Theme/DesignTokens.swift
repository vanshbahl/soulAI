import SwiftUI

enum Space {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 36
    /// Side margin shared by every screen.
    static let page: CGFloat = 20
    /// Room the floating tab bar takes at the bottom of a screen.
    static let tabBar: CGFloat = 78
}

enum Radius {
    static let poster: CGFloat = 36
    static let panel: CGFloat = 24
    static let field: CGFloat = 16
}

enum Motion {
    static let snappy = Animation.spring(response: 0.3, dampingFraction: 0.78)
    static let settle = Animation.spring(response: 0.45, dampingFraction: 0.8)
    static let hero = Animation.spring(response: 0.5, dampingFraction: 0.86)
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.58)
    static let morph = Animation.spring(response: 0.7, dampingFraction: 0.62)
}

extension Font {
    /// Compressed black capitals-height type used for names and screen titles, like lettering on a poster.
    static func poster(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed)
    }

    static let screenTitle = Font.system(.largeTitle, weight: .black).width(.compressed)
    static let sectionTitle = Font.system(.title2, weight: .heavy).width(.condensed)
    static let rowTitle = Font.system(.headline, weight: .bold)
    static let action = Font.system(.headline, weight: .bold)
}

extension View {
    /// A sheet of paper lying on the canvas.
    func paper(_ color: Color = AppColors.surface, radius: CGFloat = Radius.panel) -> some View {
        background(color, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    @ViewBuilder
    func hideKeyboardBar() -> some View {
        #if os(iOS)
        scrollDismissesKeyboard(.interactively)
        #else
        self
        #endif
    }
}
