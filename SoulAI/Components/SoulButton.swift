import SwiftUI

/// Paper gives a little when you press it.
struct PressStyle: ButtonStyle {
    var scale = 0.95
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(Motion.snappy, value: configuration.isPressed)
    }
}

struct SoulButton: View {
    enum Kind { case primary, yes, quiet }

    @Environment(\.isEnabled) private var isEnabled
    let title: String
    var icon: String?
    var kind: Kind = .primary
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: Space.s) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.action)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(background, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .opacity(isEnabled ? 1 : 0.4)
    }

    private var foreground: Color {
        switch kind {
        case .primary: AppColors.onAction
        case .yes: AppColors.night
        case .quiet: AppColors.ink
        }
    }

    private var background: Color {
        switch kind {
        case .primary: AppColors.action
        case .yes: AppColors.poppy
        case .quiet: AppColors.raised
        }
    }
}

/// A round-ish icon button cut in the soulprint shape.
struct CutoutButton: View {
    let icon: String
    let label: String
    var size: CGFloat = 60
    var fill: Color = AppColors.surface
    var tint: Color = AppColors.ink
    var turn: Double = 0
    let action: () -> Void

    private static let outline = Soulprint(0.9, 0.7, 0.95, 0.75, 0.9, 0.7)

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.36, weight: .heavy))
                .foregroundStyle(tint)
                .frame(width: size, height: size)
                .background {
                    SoulprintShape(Self.outline, softness: 0.72)
                        .fill(fill)
                        .rotationEffect(.degrees(turn))
                        .shadow(color: .black.opacity(0.22), radius: 3, x: 1, y: 3)
                }
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle(scale: 0.86))
        .accessibilityLabel(label)
    }
}

/// Plain circular control for headers and toolbars.
struct IconButton: View {
    let icon: String
    let label: String
    var fill: Color = AppColors.surface
    var tint: Color = AppColors.ink
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(tint)
                .frame(width: 44, height: 44)
                .background(fill, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle(scale: 0.88))
        .accessibilityLabel(label)
    }
}
