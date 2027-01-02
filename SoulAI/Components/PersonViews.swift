import SwiftUI

/// The user's photo if they added one, otherwise their cut-paper portrait.
struct UserPortrait: View {
    @Environment(AppState.self) private var app
    var focus: PortraitFocus = .poster
    var parallax: CGSize = .zero

    var body: some View {
        if let photo = app.photo {
            Color.clear
                .overlay { photo.resizable().scaledToFill() }
                .clipped()
                .accessibilityHidden(true)
        } else {
            PortraitView(spec: app.user.portrait, focus: focus, parallax: parallax)
        }
    }
}

/// Avatars take the outline of the person's own soulprint instead of a circle.
struct SoulAvatar: View {
    let person: MatchProfile
    var size: CGFloat = 56
    var showsPresence = false

    var body: some View {
        PortraitView(spec: person.portrait, focus: .face)
            .frame(width: size, height: size)
            .clipShape(SoulprintShape(person.soulprint, softness: 0.66))
            .overlay(alignment: .bottomTrailing) {
                if showsPresence, person.isOnline {
                    Circle()
                        .fill(AppColors.online)
                        .frame(width: size * 0.22, height: size * 0.22)
                        .padding(size * 0.04)
                        .accessibilityHidden(true)
                }
            }
    }
}

struct ToastView: View {
    @Environment(AppState.self) private var app
    let toast: Toast

    var body: some View {
        Button { app.openChat(toast.person) } label: {
            HStack(spacing: 12) {
                SoulAvatar(person: toast.person, size: 44)
                VStack(alignment: .leading, spacing: 1) {
                    Text(toast.person.name).font(.rowTitle)
                    Text(toast.text).font(.subheadline).lineLimit(1).opacity(0.85)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(AppColors.onAction)
            .padding(10)
            .padding(.trailing, 8)
            .background(AppColors.action, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
        }
        .buttonStyle(PressStyle())
        .padding(.horizontal, Space.page)
        .padding(.top, 6)
        .accessibilityHint("Opens the chat")
    }
}

/// Shared layout for screens with nothing on them yet: what's going on, and what to do about it.
struct EmptyStateView: View {
    let art: Soulprint
    var artColor: Color = AppColors.petal
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: Space.m) {
            LivingSoulprint(print: art, color: artColor)
                .frame(width: 132, height: 132)
                .overlay {
                    LivingSoulprint(print: Soulprint(0.5, 0.9, 0.6, 0.8, 0.5, 0.9), color: AppColors.poppy, speed: 1.4)
                        .frame(width: 58, height: 58)
                }
                .accessibilityHidden(true)
            Text(title)
                .font(.screenTitle)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.body)
                .foregroundStyle(AppColors.inkSoft)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                SoulButton(title: actionTitle, action: action)
                    .frame(maxWidth: 260)
                    .padding(.top, Space.s)
            }
        }
        .foregroundStyle(AppColors.ink)
        .padding(.horizontal, Space.xl)
        .frame(maxWidth: .infinity)
    }
}

/// Three small cut-outs taking turns to hop.
struct TypingIndicator: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var color: Color = AppColors.inkSoft

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    let hop = reduceMotion ? 0 : max(0, sin(time * 5.5 - Double(i) * 0.9))
                    SoulprintShape(Soulprint(0.8, 0.6, 0.8, 0.6, 0.8, 0.6), softness: 0.3)
                        .fill(color)
                        .frame(width: 11, height: 11)
                        .rotationEffect(.degrees(hop * 60))
                        .offset(y: -hop * 5)
                }
            }
        }
        .accessibilityLabel("Typing")
    }
}

/// Pulls a light band across placeholder content while something is being worked out.
struct ShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.4) / 1.4
            content.overlay {
                GeometryReader { geo in
                    LinearGradient(colors: [.clear, .white.opacity(0.35), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: geo.size.width * 0.6)
                        .offset(x: geo.size.width * (t * 1.9 - 0.7))
                        .opacity(reduceMotion ? 0 : 1)
                }
                .mask(content)
            }
        }
    }
}

extension View {
    func shimmer() -> some View { modifier(ShimmerModifier()) }
}
