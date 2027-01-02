import SwiftUI

/// Two soulprints slide in, collide and become one shape. Haptics and confetti land on the same beat.
struct MatchCelebrationModal: View {
    @Environment(AppState.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let person: MatchProfile

    @State private var flooded = false
    @State private var approach: Double = 0
    @State private var landed: Date?
    @State private var showsTitle = false
    @State private var showsReply = false
    @State private var text = ""
    @FocusState private var focused: Bool

    private var analysis: MatchAnalysis { CompatibilityEngine.analyze(app.user, person) }
    private var ground: Color { person.palette.groundColor }

    var body: some View {
        ZStack {
            GeometryReader { geo in
                Circle()
                    .fill(ground)
                    .frame(width: geo.size.height * 2.3, height: geo.size.height * 2.3)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.45)
                    .scaleEffect(flooded ? 1 : 0.001, anchor: UnitPoint(x: 0.5, y: 0.45))
            }
            .ignoresSafeArea()

            if let landed, !reduceMotion {
                Confetti(start: landed, colors: [person.palette.popColor, person.palette.letteringColor, AppColors.poppy, AppColors.petal, AppColors.butter])
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    IconButton(icon: "xmark", label: "Keep looking", fill: .white.opacity(0.14), tint: person.palette.letteringColor) { dismiss() }
                }
                .opacity(showsReply ? 1 : 0)
                Spacer(minLength: 0)
                embrace
                    .frame(height: focused ? 190 : 300)
                    .scaleEffect(focused ? 0.62 : 1)
                title.padding(.top, focused ? -10 : 18)
                Spacer(minLength: 0)
                reply
                    .opacity(showsReply ? 1 : 0)
                    .offset(y: showsReply ? 0 : 50)
            }
            .padding(.horizontal, Space.page)
            .padding(.bottom, Space.s)
            .animation(Motion.settle, value: focused)
        }
        .foregroundStyle(person.palette.letteringColor)
        .contentShape(Rectangle())
        .accessibilityAddTraits(.isModal)
        .task { await play() }
    }

    private func play() async {
        Haptics.match()
        if reduceMotion {
            flooded = true; approach = 1
            withAnimation(.easeOut(duration: 0.4)) { showsTitle = true; showsReply = true }
            return
        }
        withAnimation(.easeOut(duration: 0.5)) { flooded = true }
        // Accelerate in, as if pulled together, then overshoot on contact.
        withAnimation(.timingCurve(0.7, 0, 0.9, 0.5, duration: MatchTiming.impact - 0.15).delay(0.15)) { approach = 0.86 }
        try? await Task.sleep(for: .seconds(MatchTiming.impact))
        landed = Date()
        withAnimation(Motion.bouncy) { approach = 1 }
        withAnimation(Motion.bouncy.delay(0.05)) { showsTitle = true }
        withAnimation(Motion.settle.delay(0.75)) { showsReply = true }
    }

    // MARK: The embrace

    private var embrace: some View {
        // Drawn in an overlay so shapes can start off screen without widening the layout.
        Color.clear.overlay {
            ZStack {
                MergingBlobs(approach: approach, left: app.user.soulprint, right: person.soulprint)
                    .frame(width: 900, height: 380)
                UserPortrait(focus: .face)
                    .frame(width: 176, height: 176)
                    .clipShape(SoulprintShape(app.user.soulprint, softness: 0.66))
                    .rotationEffect(.degrees(MergingBlobs.turn(-1, approach)))
                    .offset(MergingBlobs.center(-1, approach))
                PortraitView(spec: person.portrait, focus: .face)
                    .frame(width: 176, height: 176)
                    .clipShape(SoulprintShape(person.soulprint, softness: 0.66))
                    .background { SoulprintShape(person.soulprint, softness: 0.66).stroke(AppColors.poppy, lineWidth: 16) }
                    .rotationEffect(.degrees(MergingBlobs.turn(1, approach)))
                    .offset(MergingBlobs.center(1, approach))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("You and \(person.name) matched")
    }

    private var title: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                ForEach(Array("You & \(person.name)".enumerated()), id: \.offset) { i, letter in
                    Text(String(letter))
                        .font(.poster(min(104, 760 / CGFloat(person.name.count + 5))))
                        .scaleEffect(showsTitle ? 1 : 2.4)
                        .rotationEffect(.degrees(showsTitle ? 0 : (i.isMultiple(of: 2) ? -24 : 24)))
                        .opacity(showsTitle ? 1 : 0)
                        .animation(reduceMotion ? .easeOut : Motion.bouncy.delay(Double(i) * 0.035), value: showsTitle)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("You and \(person.name)")
            Text("\(analysis.headline).")
                .font(.system(.title3, weight: .semibold))
                .multilineTextAlignment(.center)
                .opacity(showsReply ? 1 : 0)
        }
    }

    // MARK: First message

    private var reply: some View {
        VStack(spacing: 12) {
            if !focused && text.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(analysis.starters.prefix(3), id: \.self) { line in
                            Button {
                                Haptics.select()
                                text = line
                            } label: {
                                Text(line)
                                    .font(.system(.subheadline, weight: .medium))
                                    .multilineTextAlignment(.leading)
                                    .lineLimit(3)
                                    .frame(width: 210, height: 66, alignment: .leading)
                                    .padding(14)
                                    .background(.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityHint("Uses this as your first message")
                        }
                    }
                    .padding(.horizontal, Space.page)
                }
                .padding(.horizontal, -Space.page)
            }
            HStack(alignment: .bottom, spacing: 8) {
                TextField("", text: $text, prompt: Text("Say hi to \(person.name)").foregroundStyle(AppColors.night.opacity(0.55)), axis: .vertical)
                    .textFieldStyle(.plain)
                    .lineLimit(1...4)
                    .focused($focused)
                    .foregroundStyle(AppColors.night)
                    .padding(.leading, 20)
                    .padding(.vertical, 16)
                Button(action: send) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .heavy))
                        .foregroundStyle(AppColors.night)
                        .frame(width: 44, height: 44)
                        .background(AppColors.poppy, in: Circle())
                }
                .buttonStyle(PressStyle(scale: 0.85))
                .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(text.trimmingCharacters(in: .whitespaces).isEmpty ? 0.35 : 1)
                .padding(6)
                .accessibilityLabel("Send")
            }
            .background(AppColors.chalk, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
    }

    private func send() {
        app.send(text, to: person.id)
        app.openChatID = person.id
        withAnimation(.easeInOut(duration: 0.35)) { app.celebration = nil }
    }

    private func dismiss() {
        withAnimation(.easeInOut(duration: 0.35)) { app.celebration = nil }
    }
}

/// Liquid outline behind the portraits. Blurring then thresholding makes the shapes reach for each other before they touch.
private struct MergingBlobs: View, Animatable {
    var approach: Double
    let left: Soulprint
    let right: Soulprint

    nonisolated var animatableData: Double {
        get { approach }
        set { approach = newValue }
    }

    /// Where each shape sits. They end overlapping on a diagonal, one tucked behind the other.
    static func center(_ side: Double, _ approach: Double) -> CGSize {
        CGSize(width: side * (70 + (1 - approach) * 260), height: side * (34 + (1 - approach) * 30))
    }

    static func turn(_ side: Double, _ approach: Double) -> Double { side * (9 + (1 - approach) * 75) }

    var body: some View {
        Canvas { context, size in
            context.addFilter(.alphaThreshold(min: 0.5, color: AppColors.poppy))
            context.addFilter(.blur(radius: 13))
            context.drawLayer { layer in
                for (soul, side) in [(left, -1.0), (right, 1.0)] {
                    let r = 110.0
                    let center = Self.center(side, approach)
                    var c = layer
                    c.translateBy(x: size.width / 2 + center.width, y: size.height / 2 + center.height)
                    c.rotate(by: .degrees(Self.turn(side, approach)))
                    c.fill(SoulprintShape(soul, softness: 0.66).path(in: CGRect(x: -r, y: -r, width: r * 2, height: r * 2)), with: .color(.black))
                }
            }
        }
    }
}

/// Paper scraps thrown outward from the collision, then left to fall.
private struct Confetti: View {
    let start: Date
    let colors: [Color]

    private struct Scrap { let angle, speed, size, spin, sway: Double; let kind, color: Int }

    private static let scraps: [Scrap] = {
        var seed: UInt64 = 7
        func next() -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Double(seed >> 33) / Double(1 << 31)
        }
        return (0..<64).map { i in
            Scrap(angle: next() * 2 * .pi, speed: 260 + next() * 620, size: 9 + next() * 17, spin: next() * 9 - 4.5, sway: next() * 6, kind: i % 4, color: i)
        }
    }()

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSince(start)
            Canvas { context, size in
                guard t < 5 else { return }
                let origin = CGPoint(x: size.width / 2, y: size.height * 0.4)
                for s in Self.scraps {
                    // Air drag: fast at first, then gravity wins.
                    let reach = s.speed * (1 - exp(-t * 2.4)) / 2.4
                    let x = origin.x + cos(s.angle) * reach + sin(t * 2 + s.sway) * 12
                    let y = origin.y + sin(s.angle) * reach - 60 * min(t, 1) + 125 * t * t
                    guard y < size.height + 40 else { continue }
                    var c = context
                    c.translateBy(x: x, y: y)
                    c.rotate(by: .radians(s.spin * t + s.sway))
                    c.scaleBy(x: 1, y: 0.35 + 0.65 * abs(cos(t * 3 + s.sway)))
                    c.opacity = min(1, max(0, (4.2 - t) * 1.5))
                    let box = CGRect(x: -s.size / 2, y: -s.size / 2, width: s.size, height: s.size)
                    let path = switch s.kind {
                    case 0: SoulprintShape(Soulprint(0.9, 0.9, 0.9, 0.9, 0.9, 0.9)).path(in: box)
                    case 1: Path(ellipseIn: box.insetBy(dx: s.size * 0.28, dy: 0))
                    case 2: Path(box.insetBy(dx: 0, dy: s.size * 0.3))
                    default: SoulprintShape(Soulprint(0.3, 0.9, 0.3, 0.9, 0.3, 0.9)).path(in: box)
                    }
                    c.fill(path, with: .color(colors[s.color % colors.count]))
                }
            }
        }
    }
}
