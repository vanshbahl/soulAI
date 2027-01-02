import SwiftUI

enum HairStyle: String, Codable, Sendable, CaseIterable {
    case waves, bob, bun, afro, crop, quiff, curls, braid, scarf, buzz
}

enum TopStyle: String, Codable, Sendable { case crew, turtleneck, collar, vneck, overalls }

enum BackdropStyle: String, Codable, Sendable { case sun, leaves, arches, waves, blocks, moon }

/// Everything needed to cut one person out of colored paper.
struct PortraitSpec: Codable, Hashable, Sendable {
    var skin: UInt32
    var shade: UInt32
    var lips: UInt32 = 0xC4453C
    var hair: UInt32
    var hairStyle: HairStyle
    var top: UInt32
    var topAccent: UInt32
    var topStyle: TopStyle
    var backdrop: UInt32
    var shapeA: UInt32
    var shapeB: UInt32
    var backdropStyle: BackdropStyle
    var glasses = false
    var beard = false
    var earrings = false
    /// -1 looks left, 1 looks right.
    var gaze: Double = 0
}

/// Which part of the artwork fills the frame.
enum PortraitFocus {
    case poster, bust, face

    /// Region in the 100 x 160 artwork that must stay visible.
    var region: CGRect {
        switch self {
        case .poster: CGRect(x: 0, y: 14, width: 100, height: 96)
        case .bust: CGRect(x: 10, y: 14, width: 80, height: 92)
        case .face: CGRect(x: 22, y: 30, width: 56, height: 66)
        }
    }
}

/// A person, drawn. Backdrop and figure are separate layers so they can slide apart during a swipe.
struct PortraitView: View {
    let spec: PortraitSpec
    var focus: PortraitFocus = .poster
    var parallax: CGSize = .zero

    var body: some View {
        ZStack {
            Color(hex: spec.backdrop)
            Canvas { context, size in
                Self.place(&context, size, focus)
                PortraitPainter(spec: spec).backdrop(&context)
            }
            .scaleEffect(1.08)
            .offset(x: -parallax.width * 0.5, y: -parallax.height * 0.5)
            Canvas { context, size in
                Self.place(&context, size, focus)
                PortraitPainter(spec: spec).figure(&context)
            }
            .offset(parallax)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private static func place(_ context: inout GraphicsContext, _ size: CGSize, _ focus: PortraitFocus) {
        let r = focus.region
        // Posters may show the edges of the shoulders rather than crop a chin.
        let widthScale = size.width / r.width * (focus == .poster ? 0.84 : 1)
        let scale = max(widthScale, size.height / r.height)
        // Anchor to the top of the region: faces matter more than elbows.
        let extraY = max(0, r.height * scale - size.height)
        let y = focus == .poster ? 0 : -extraY / 2
        context.translateBy(x: size.width / 2 - r.midX * scale, y: y - r.minY * scale)
        context.scaleBy(x: scale, y: scale)
    }
}

/// Draws in a 100 x 160 space: head centered on (50, 62), shoulders from y 108 down.
struct PortraitPainter {
    let spec: PortraitSpec

    private var skin: Color { Color(hex: spec.skin) }
    private var shade: Color { Color(hex: spec.shade) }
    private var hair: Color { Color(hex: spec.hair) }
    private var top: Color { Color(hex: spec.top) }
    private var accent: Color { Color(hex: spec.topAccent) }

    // MARK: Backdrop

    func backdrop(_ c: inout GraphicsContext) {
        let a = Color(hex: spec.shapeA), b = Color(hex: spec.shapeB)
        var paper = c
        paper.addFilter(.shadow(color: .black.opacity(0.16), radius: 1.1, x: 0.5, y: 0.9))
        switch spec.backdropStyle {
        case .sun:
            paper.fill(blob(CGPoint(x: 74, y: 36), 30, [1, 0.94, 1.03, 0.96, 1, 0.95, 1.02]), with: .color(a))
            paper.fill(hill(y: 92, rise: 14, dip: 8), with: .color(b))
        case .moon:
            var moon = blob(CGPoint(x: 24, y: 32), 17, [1, 0.97, 1.02, 0.98, 1])
            moon.addPath(blob(CGPoint(x: 31, y: 28), 14, [1, 0.97, 1.02, 0.98, 1]))
            paper.fill(moon, with: .color(a), style: FillStyle(eoFill: true))
            let stars: [(x: Double, y: Double, r: Double)] = [(70, 20, 2.6), (84, 42, 1.9), (88, 22, 1.5), (12, 62, 1.8), (80, 62, 2.2)]
            for star in stars {
                let frame = CGRect(x: star.x - star.r, y: star.y - star.r, width: star.r * 2, height: star.r * 2)
                paper.fill(SoulprintShape(Soulprint(0.9, 0.9, 0.9, 0.9, 0.9, 0.9)).path(in: frame), with: .color(b))
            }
            paper.fill(hill(y: 100, rise: -6, dip: 12), with: .color(b))
        case .leaves:
            leaf(paper, at: CGPoint(x: 12, y: 84), length: 78, angle: -74, color: a)
            leaf(paper, at: CGPoint(x: 92, y: 96), length: 84, angle: -108, color: b)
            leaf(paper, at: CGPoint(x: 64, y: 30), length: 40, angle: -40, color: a)
        case .arches:
            for (i, color) in [a, b, Color(hex: spec.backdrop)].enumerated() {
                let inset = Double(i) * 10
                var p = Path()
                p.move(to: CGPoint(x: 14 + inset, y: 170))
                p.addLine(to: CGPoint(x: 14.6 + inset, y: 58))
                p.addCurve(to: CGPoint(x: 86 - inset, y: 57), control1: CGPoint(x: 16 + inset, y: 8 + inset * 1.25), control2: CGPoint(x: 85 - inset, y: 9 + inset * 1.25))
                p.addLine(to: CGPoint(x: 86.5 - inset, y: 170))
                p.closeSubpath()
                paper.fill(p, with: .color(color))
            }
        case .waves:
            for (i, y) in [22.0, 44, 66, 88].enumerated() {
                paper.fill(hill(y: y, rise: i.isMultiple(of: 2) ? 9 : -9, dip: 7), with: .color(i.isMultiple(of: 2) ? a : b))
            }
        case .blocks:
            paper.fill(quad(-10, -10, 41, -10, 38, 54, -10, 51), with: .color(a))
            paper.fill(quad(64, 26, 112, 23, 112, 88, 67, 84), with: .color(b))
            paper.fill(quad(-10, 78, 22, 80, 24, 170, -10, 170), with: .color(b))
        }
    }

    private func hill(y: Double, rise: Double, dip: Double) -> Path {
        Path { p in
            p.move(to: CGPoint(x: -40, y: y))
            p.addCurve(to: CGPoint(x: 52, y: y - rise * 0.3), control1: CGPoint(x: 0, y: y - rise), control2: CGPoint(x: 24, y: y + dip))
            p.addCurve(to: CGPoint(x: 140, y: y - rise * 0.6), control1: CGPoint(x: 78, y: y - dip * 1.4), control2: CGPoint(x: 104, y: y + dip))
            p.addLine(to: CGPoint(x: 140, y: 220))
            p.addLine(to: CGPoint(x: -40, y: 220))
            p.closeSubpath()
        }
    }

    private func quad(_ v: Double...) -> Path {
        Path { p in
            p.move(to: CGPoint(x: v[0], y: v[1]))
            for i in stride(from: 2, to: v.count, by: 2) { p.addLine(to: CGPoint(x: v[i], y: v[i + 1])) }
            p.closeSubpath()
        }
    }

    private func blob(_ center: CGPoint, _ radius: Double, _ wobble: [Double]) -> Path {
        SoulprintShape.smooth(wobble.enumerated().map { i, w in
            let a = Double(i) / Double(wobble.count) * 2 * .pi
            return CGPoint(x: center.x + cos(a) * radius * w, y: center.y + sin(a) * radius * w)
        }, tension: 5.2)
    }

    /// A Matisse-style frond: lobes stepping up both sides of a stem.
    private func leaf(_ context: GraphicsContext, at base: CGPoint, length: Double, angle: Double, color: Color) {
        var c = context
        c.translateBy(x: base.x, y: base.y)
        c.rotate(by: .degrees(angle))
        let lobes = 5
        var left: [CGPoint] = [], right: [CGPoint] = []
        for i in 0..<lobes {
            let t = Double(i) / Double(lobes)
            let x: Double = length * (0.08 + t * 0.8)
            let reach: Double = length * 0.25 * sin(Double.pi * (0.3 + t * 0.62))
            let steps: [(Double, Double)] = [(0, length * 0.035), (length * 0.1, reach), (length * 0.17, reach * 0.8)]
            for (dx, dy) in steps {
                left.append(CGPoint(x: x + dx, y: -dy))
                right.append(CGPoint(x: x + dx, y: dy))
            }
        }
        let points = [CGPoint(x: 0, y: 0)] + left + [CGPoint(x: length, y: 0)] + right.reversed()
        c.fill(SoulprintShape.smooth(points), with: .color(color))
    }

    // MARK: Figure

    func figure(_ c: inout GraphicsContext) {
        var paper = c
        paper.addFilter(.shadow(color: .black.opacity(0.2), radius: 1.3, x: 0.7, y: 1))

        hairBack(paper)
        neck(paper, flat: c)
        torso(paper, flat: c)
        if spec.hairStyle == .braid { braidOverShoulder(paper) }
        ears(paper)
        head(paper, flat: c)
        features(c)
        hairFront(paper)
        if spec.glasses { glasses(c) }
    }

    private var headPath: Path {
        Path { p in
            p.move(to: CGPoint(x: 33.5, y: 58))
            p.addCurve(to: CGPoint(x: 50, y: 35), control1: CGPoint(x: 33, y: 44), control2: CGPoint(x: 39, y: 35))
            p.addCurve(to: CGPoint(x: 66.5, y: 58), control1: CGPoint(x: 61, y: 35), control2: CGPoint(x: 67, y: 44))
            p.addCurve(to: CGPoint(x: 58, y: 84.5), control1: CGPoint(x: 66.5, y: 70), control2: CGPoint(x: 64, y: 79))
            p.addCurve(to: CGPoint(x: 42, y: 84.5), control1: CGPoint(x: 53.5, y: 89.6), control2: CGPoint(x: 46.5, y: 89.6))
            p.addCurve(to: CGPoint(x: 33.5, y: 58), control1: CGPoint(x: 36, y: 79), control2: CGPoint(x: 33.5, y: 70))
            p.closeSubpath()
        }
    }

    private func neck(_ paper: GraphicsContext, flat: GraphicsContext) {
        let neck = Path { p in
            p.move(to: CGPoint(x: 41.5, y: 76))
            p.addCurve(to: CGPoint(x: 37, y: 110), control1: CGPoint(x: 42, y: 92), control2: CGPoint(x: 42, y: 102))
            p.addLine(to: CGPoint(x: 50, y: 124))
            p.addLine(to: CGPoint(x: 63, y: 110))
            p.addCurve(to: CGPoint(x: 58.5, y: 76), control1: CGPoint(x: 58, y: 102), control2: CGPoint(x: 58, y: 92))
            p.closeSubpath()
        }
        paper.fill(neck, with: .color(skin))
        var clipped = flat
        clipped.clip(to: neck)
        clipped.fill(Path { p in
            p.move(to: CGPoint(x: 36, y: 74))
            p.addLine(to: CGPoint(x: 70, y: 74))
            p.addLine(to: CGPoint(x: 70, y: 126))
            p.addLine(to: CGPoint(x: 55, y: 126))
            p.addCurve(to: CGPoint(x: 36, y: 84), control1: CGPoint(x: 56, y: 104), control2: CGPoint(x: 48, y: 96))
            p.closeSubpath()
        }, with: .color(shade))
    }

    private func torso(_ paper: GraphicsContext, flat: GraphicsContext) {
        let depth: Double = switch spec.topStyle {
        case .crew, .overalls: 112
        case .turtleneck: 105
        case .collar: 116
        case .vneck: 124
        }
        let body = Path { p in
            p.move(to: CGPoint(x: 39.5, y: 102))
            p.addCurve(to: CGPoint(x: 11, y: 119), control1: CGPoint(x: 33, y: 109), control2: CGPoint(x: 19, y: 109))
            p.addCurve(to: CGPoint(x: 1, y: 200), control1: CGPoint(x: 2, y: 131), control2: CGPoint(x: 1, y: 160))
            p.addLine(to: CGPoint(x: 99, y: 200))
            p.addCurve(to: CGPoint(x: 89, y: 119), control1: CGPoint(x: 99, y: 160), control2: CGPoint(x: 98, y: 131))
            p.addCurve(to: CGPoint(x: 60.5, y: 102), control1: CGPoint(x: 81, y: 109), control2: CGPoint(x: 67, y: 109))
            if spec.topStyle == .vneck || spec.topStyle == .collar {
                p.addLine(to: CGPoint(x: 50, y: depth))
            } else {
                p.addQuadCurve(to: CGPoint(x: 39.5, y: 102), control: CGPoint(x: 50, y: depth + 5))
            }
            p.closeSubpath()
        }
        paper.fill(body, with: .color(top))

        var clipped = flat
        clipped.clip(to: body)
        switch spec.topStyle {
        case .crew:
            for i in 0..<9 {
                let y = 124 + Double(i) * 8
                clipped.stroke(Path { p in
                    p.move(to: CGPoint(x: -4, y: y + 3))
                    p.addQuadCurve(to: CGPoint(x: 104, y: y + 2), control: CGPoint(x: 50, y: y + 9))
                }, with: .color(accent), lineWidth: 2.6)
            }
        case .overalls:
            paper.fill(quad(30, 130, 70, 129, 78, 210, 22, 210), with: .color(accent))
            paper.fill(quad(27, 104, 34, 104.5, 38, 132, 31, 133), with: .color(accent))
            paper.fill(quad(66, 104.5, 73, 104, 69, 133, 62, 132), with: .color(accent))
            flat.fill(Path(ellipseIn: CGRect(x: 33, y: 127, width: 4, height: 4)), with: .color(Color(hex: 0xFFD054)))
            flat.fill(Path(ellipseIn: CGRect(x: 63, y: 127, width: 4, height: 4)), with: .color(Color(hex: 0xFFD054)))
        case .turtleneck:
            paper.fill(Path { p in
                p.move(to: CGPoint(x: 40, y: 92))
                p.addQuadCurve(to: CGPoint(x: 60, y: 92), control: CGPoint(x: 50, y: 96))
                p.addCurve(to: CGPoint(x: 64, y: 107), control1: CGPoint(x: 60, y: 99), control2: CGPoint(x: 62, y: 104))
                p.addQuadCurve(to: CGPoint(x: 36, y: 107), control: CGPoint(x: 50, y: 115))
                p.addCurve(to: CGPoint(x: 40, y: 92), control1: CGPoint(x: 38, y: 104), control2: CGPoint(x: 40, y: 99))
                p.closeSubpath()
            }, with: .color(accent))
        case .collar:
            paper.fill(quad(39, 98, 29, 107, 38, 122, 50, 116), with: .color(accent))
            paper.fill(quad(61, 98, 71, 107, 62, 122, 50, 116), with: .color(accent))
            for y in [126.0, 138, 150] {
                flat.fill(Path(ellipseIn: CGRect(x: 48.8, y: y, width: 2.4, height: 2.4)), with: .color(accent))
            }
        case .vneck:
            paper.fill(quad(39.5, 100, 33, 106, 50, 131, 50, 124), with: .color(accent))
            paper.fill(quad(60.5, 100, 67, 106, 50, 131, 50, 124), with: .color(accent))
        }
        // The same light that splits the face falls across the shoulder.
        clipped.fill(Path { p in
            p.move(to: CGPoint(x: 78, y: 100))
            p.addCurve(to: CGPoint(x: 70, y: 210), control1: CGPoint(x: 84, y: 132), control2: CGPoint(x: 72, y: 170))
            p.addLine(to: CGPoint(x: 110, y: 210))
            p.addLine(to: CGPoint(x: 110, y: 100))
            p.closeSubpath()
        }, with: .color(.black.opacity(0.14)))
    }

    private func ears(_ paper: GraphicsContext) {
        guard spec.hairStyle != .scarf else { return }
        paper.fill(Path(ellipseIn: CGRect(x: 30.2, y: 57.5, width: 6, height: 10.5)), with: .color(skin))
        paper.fill(Path(ellipseIn: CGRect(x: 63.8, y: 57.5, width: 6, height: 10.5)), with: .color(shade))
        if spec.earrings {
            for x in [31.0, 66.5] {
                paper.fill(SoulprintShape(Soulprint(0.8, 0.3, 0.8, 0.3, 0.8, 0.3)).path(in: CGRect(x: x - 1, y: 68.5, width: 5.5, height: 7)), with: .color(Color(hex: 0xFFD054)))
            }
        }
    }

    private func head(_ paper: GraphicsContext, flat: GraphicsContext) {
        paper.fill(headPath, with: .color(skin))
        var c = flat
        c.clip(to: headPath)
        c.fill(Path { p in
            p.move(to: CGPoint(x: 55, y: 30))
            p.addCurve(to: CGPoint(x: 52.5, y: 57), control1: CGPoint(x: 57, y: 42), control2: CGPoint(x: 54, y: 50))
            p.addCurve(to: CGPoint(x: 54.6, y: 70.5), control1: CGPoint(x: 52, y: 62), control2: CGPoint(x: 54, y: 66))
            p.addCurve(to: CGPoint(x: 50.4, y: 72.8), control1: CGPoint(x: 54.8, y: 72.6), control2: CGPoint(x: 52.6, y: 73))
            p.addCurve(to: CGPoint(x: 52.5, y: 92), control1: CGPoint(x: 52, y: 79), control2: CGPoint(x: 51, y: 84))
            p.addLine(to: CGPoint(x: 74, y: 92))
            p.addLine(to: CGPoint(x: 74, y: 30))
            p.closeSubpath()
        }, with: .color(shade))

        if spec.beard {
            c.fill(Path { p in
                p.move(to: CGPoint(x: 30, y: 62))
                p.addCurve(to: CGPoint(x: 42.5, y: 75), control1: CGPoint(x: 36, y: 66), control2: CGPoint(x: 37, y: 74.5))
                p.addCurve(to: CGPoint(x: 57.5, y: 75), control1: CGPoint(x: 46, y: 72.6), control2: CGPoint(x: 54, y: 72.6))
                p.addCurve(to: CGPoint(x: 70, y: 62), control1: CGPoint(x: 63, y: 74.5), control2: CGPoint(x: 64, y: 66))
                p.addLine(to: CGPoint(x: 72, y: 96))
                p.addLine(to: CGPoint(x: 28, y: 96))
                p.closeSubpath()
            }, with: .color(hair))
        }
    }

    private func features(_ c: GraphicsContext) {
        let ink = Color(hex: 0x1B1512)
        // Cheeks
        if !spec.beard {
            c.fill(Path(ellipseIn: CGRect(x: 35.2, y: 67.4, width: 7.4, height: 5.4)), with: .color(Color(hex: spec.lips).opacity(0.3)))
            c.fill(Path(ellipseIn: CGRect(x: 57.6, y: 67.4, width: 7.4, height: 5.4)), with: .color(Color(hex: spec.lips).opacity(0.3)))
        }
        for x in [41.9, 58.3] {
            let eye = Path { p in
                p.move(to: CGPoint(x: x - 4.3, y: 61.2))
                p.addQuadCurve(to: CGPoint(x: x + 4.3, y: 61.2), control: CGPoint(x: x, y: 56.4))
                p.addQuadCurve(to: CGPoint(x: x - 4.3, y: 61.2), control: CGPoint(x: x, y: 65))
            }
            c.fill(eye, with: .color(Color(hex: 0xFBF7EF)))
            var clipped = c
            clipped.clip(to: eye)
            let iris = x + spec.gaze * 1.5
            clipped.fill(Path(ellipseIn: CGRect(x: iris - 2.1, y: 58.3, width: 4.2, height: 4.4)), with: .color(ink))
            clipped.fill(Path(ellipseIn: CGRect(x: iris + 0.1, y: 59, width: 1.1, height: 1.1)), with: .color(.white))
            c.stroke(Path { p in
                p.move(to: CGPoint(x: x - 4.8, y: 61.6))
                p.addQuadCurve(to: CGPoint(x: x + 4.8, y: 61), control: CGPoint(x: x, y: 55.6))
            }, with: .color(ink), style: StrokeStyle(lineWidth: 1.15, lineCap: .round))
            let outer = x < 50 ? -1.0 : 1.0
            c.stroke(Path { p in
                p.move(to: CGPoint(x: x - outer * 4, y: 53.9))
                p.addQuadCurve(to: CGPoint(x: x + outer * 5.6, y: 54.1), control: CGPoint(x: x + outer * 1.6, y: 50.8))
            }, with: .color(spec.hairStyle == .scarf ? ink.opacity(0.85) : hair), style: StrokeStyle(lineWidth: 1.9, lineCap: .round))
        }
        // Nostril hint
        c.stroke(Path { p in
            p.move(to: CGPoint(x: 46.6, y: 70.6))
            p.addQuadCurve(to: CGPoint(x: 50.4, y: 72.9), control: CGPoint(x: 47.4, y: 73.4))
        }, with: .color(shade), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
        // Mouth
        let lips = Color(hex: spec.lips)
        c.fill(Path { p in
            p.move(to: CGPoint(x: 43.8, y: 78))
            p.addQuadCurve(to: CGPoint(x: 48.6, y: 76.7), control: CGPoint(x: 46.6, y: 76.6))
            p.addQuadCurve(to: CGPoint(x: 51.4, y: 76.7), control: CGPoint(x: 50, y: 77.7))
            p.addQuadCurve(to: CGPoint(x: 56.2, y: 78), control: CGPoint(x: 53.4, y: 76.6))
            p.addQuadCurve(to: CGPoint(x: 43.8, y: 78), control: CGPoint(x: 50, y: 87.4))
            p.closeSubpath()
        }, with: .color(lips))
        c.stroke(Path { p in
            p.move(to: CGPoint(x: 43.2, y: 77.7))
            p.addQuadCurve(to: CGPoint(x: 56.8, y: 77.7), control: CGPoint(x: 50, y: 81.4))
        }, with: .color(ink.opacity(0.55)), style: StrokeStyle(lineWidth: 0.7, lineCap: .round))
    }

    private func glasses(_ c: GraphicsContext) {
        let frame = Color(hex: 0x1B1512)
        for x in [41.6, 58.4] {
            let lens = Path(roundedRect: CGRect(x: x - 7.2, y: 53.8, width: 14.4, height: 12.6), cornerRadius: 5.8)
            c.fill(lens, with: .color(.white.opacity(0.14)))
            c.stroke(lens, with: .color(frame), lineWidth: 1.35)
        }
        c.stroke(Path { p in
            p.move(to: CGPoint(x: 48.6, y: 59)); p.addQuadCurve(to: CGPoint(x: 51.4, y: 59), control: CGPoint(x: 50, y: 57.6))
            p.move(to: CGPoint(x: 34.4, y: 58.5)); p.addLine(to: CGPoint(x: 31.4, y: 59.5))
            p.move(to: CGPoint(x: 65.6, y: 58.5)); p.addLine(to: CGPoint(x: 68.6, y: 59.5))
        }, with: .color(frame), lineWidth: 1.35)
    }

    // MARK: Hair

    private func hairBack(_ c: GraphicsContext) {
        switch spec.hairStyle {
        case .waves:
            c.fill(SoulprintShape.smooth([
                .init(x: 50, y: 25), .init(x: 68, y: 30), .init(x: 75, y: 46), .init(x: 74, y: 62), .init(x: 80, y: 78),
                .init(x: 77, y: 94), .init(x: 83, y: 110), .init(x: 74, y: 126), .init(x: 60, y: 122), .init(x: 50, y: 112),
                .init(x: 40, y: 122), .init(x: 25, y: 125), .init(x: 18, y: 110), .init(x: 23, y: 94), .init(x: 20, y: 78),
                .init(x: 26, y: 62), .init(x: 25, y: 46), .init(x: 32, y: 30)
            ]), with: .color(hair))
        case .bob:
            c.fill(SoulprintShape.smooth([
                .init(x: 50, y: 26), .init(x: 67, y: 31), .init(x: 74, y: 48), .init(x: 76, y: 68), .init(x: 77, y: 87),
                .init(x: 64, y: 91), .init(x: 50, y: 88), .init(x: 36, y: 91), .init(x: 23, y: 87), .init(x: 24, y: 68),
                .init(x: 26, y: 48), .init(x: 33, y: 31)
            ]), with: .color(hair))
        case .bun:
            c.fill(blob(CGPoint(x: 51, y: 24), 10.5, [1, 0.94, 1.04, 0.96, 1.02, 0.95]), with: .color(hair))
            c.fill(blob(CGPoint(x: 50, y: 49), 20.5, [0.98, 1, 0.9, 1, 1.02, 1, 1.03]), with: .color(hair))
        case .afro:
            c.fill(SoulprintShape.smooth((0..<14).flatMap { i -> [CGPoint] in
                let a = Double(i) / 14 * 2 * .pi
                let b = a + .pi / 14
                return [CGPoint(x: 50 + cos(a) * 32, y: 49 + sin(a) * 30), CGPoint(x: 50 + cos(b) * 29.5, y: 49 + sin(b) * 27.5)]
            }), with: .color(hair))
        case .curls:
            for p in [(33.0, 44.0, 9.0), (37, 34, 9.5), (48, 28, 10), (60, 30, 10), (67, 40, 9), (69, 51, 7), (31, 54, 7)] {
                c.fill(blob(CGPoint(x: p.0, y: p.1), p.2, [1, 0.92, 1.05, 0.94, 1.03]), with: .color(hair))
            }
        case .braid:
            c.fill(blob(CGPoint(x: 50, y: 51), 21.5, [1, 1.05, 0.95, 1.05, 1, 1.02, 1.06, 1.02]), with: .color(hair))
        case .scarf:
            c.fill(SoulprintShape.smooth([
                .init(x: 50, y: 25), .init(x: 68, y: 32), .init(x: 75, y: 52), .init(x: 74, y: 76), .init(x: 78, y: 104),
                .init(x: 66, y: 122), .init(x: 50, y: 126), .init(x: 30, y: 121), .init(x: 21, y: 104), .init(x: 26, y: 76),
                .init(x: 25, y: 52), .init(x: 32, y: 32)
            ]), with: .color(hair))
        case .crop, .quiff, .buzz:
            break
        }
    }

    private func hairFront(_ c: GraphicsContext) {
        switch spec.hairStyle {
        case .waves:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 55, y: 31))
                p.addCurve(to: CGPoint(x: 28, y: 66), control1: CGPoint(x: 38, y: 29), control2: CGPoint(x: 27, y: 42))
                p.addCurve(to: CGPoint(x: 28, y: 94), control1: CGPoint(x: 28, y: 76), control2: CGPoint(x: 23, y: 84))
                p.addCurve(to: CGPoint(x: 35.5, y: 68), control1: CGPoint(x: 37, y: 88), control2: CGPoint(x: 36, y: 78))
                p.addCurve(to: CGPoint(x: 55, y: 31), control1: CGPoint(x: 35, y: 54), control2: CGPoint(x: 50, y: 48))
            }, with: .color(hair))
            c.fill(Path { p in
                p.move(to: CGPoint(x: 53, y: 31))
                p.addCurve(to: CGPoint(x: 72, y: 66), control1: CGPoint(x: 68, y: 31), control2: CGPoint(x: 73, y: 46))
                p.addCurve(to: CGPoint(x: 72, y: 96), control1: CGPoint(x: 72, y: 78), control2: CGPoint(x: 78, y: 86))
                p.addCurve(to: CGPoint(x: 65, y: 66), control1: CGPoint(x: 63, y: 88), control2: CGPoint(x: 65, y: 76))
                p.addCurve(to: CGPoint(x: 53, y: 31), control1: CGPoint(x: 66, y: 52), control2: CGPoint(x: 57, y: 48))
            }, with: .color(hair))
        case .bob:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 50, y: 29))
                p.addCurve(to: CGPoint(x: 27, y: 62), control1: CGPoint(x: 34, y: 28), control2: CGPoint(x: 26, y: 42))
                p.addLine(to: CGPoint(x: 27, y: 82))
                p.addCurve(to: CGPoint(x: 34, y: 54), control1: CGPoint(x: 35, y: 78), control2: CGPoint(x: 34, y: 64))
                p.addCurve(to: CGPoint(x: 66, y: 53), control1: CGPoint(x: 42, y: 49), control2: CGPoint(x: 58, y: 50.5))
                p.addCurve(to: CGPoint(x: 73, y: 82), control1: CGPoint(x: 66, y: 64), control2: CGPoint(x: 65, y: 78))
                p.addLine(to: CGPoint(x: 73, y: 60))
                p.addCurve(to: CGPoint(x: 50, y: 29), control1: CGPoint(x: 74, y: 42), control2: CGPoint(x: 66, y: 28))
            }, with: .color(hair))
        case .bun, .braid:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 31, y: 60))
                p.addCurve(to: CGPoint(x: 50, y: 31), control1: CGPoint(x: 29, y: 42), control2: CGPoint(x: 37, y: 31))
                p.addCurve(to: CGPoint(x: 69, y: 60), control1: CGPoint(x: 63, y: 31), control2: CGPoint(x: 71, y: 42))
                p.addCurve(to: CGPoint(x: 47, y: 42), control1: CGPoint(x: 65, y: 48), control2: CGPoint(x: 56, y: 47))
                p.addCurve(to: CGPoint(x: 31, y: 60), control1: CGPoint(x: 40, y: 47), control2: CGPoint(x: 34, y: 50))
            }, with: .color(hair))
        case .afro:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 31.5, y: 60))
                p.addCurve(to: CGPoint(x: 50, y: 29), control1: CGPoint(x: 28, y: 42), control2: CGPoint(x: 36, y: 29))
                p.addCurve(to: CGPoint(x: 68.5, y: 60), control1: CGPoint(x: 64, y: 29), control2: CGPoint(x: 72, y: 42))
                p.addCurve(to: CGPoint(x: 50, y: 42.5), control1: CGPoint(x: 66, y: 47), control2: CGPoint(x: 60, y: 43))
                p.addCurve(to: CGPoint(x: 31.5, y: 60), control1: CGPoint(x: 40, y: 43), control2: CGPoint(x: 34, y: 47))
            }, with: .color(hair))
        case .curls:
            for p in [(37.0, 42.0, 6.2), (46, 38, 6.6), (55, 39, 6.2), (63, 44, 5.6)] {
                c.fill(blob(CGPoint(x: p.0, y: p.1), p.2, [1, 0.92, 1.05, 0.94, 1.03]), with: .color(hair))
            }
        case .crop:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 31.8, y: 61))
                p.addCurve(to: CGPoint(x: 50, y: 29.5), control1: CGPoint(x: 27, y: 42), control2: CGPoint(x: 35, y: 30))
                p.addCurve(to: CGPoint(x: 68.2, y: 61), control1: CGPoint(x: 65, y: 29), control2: CGPoint(x: 73, y: 42))
                p.addLine(to: CGPoint(x: 64.6, y: 50))
                p.addCurve(to: CGPoint(x: 36, y: 49), control1: CGPoint(x: 56, y: 45.5), control2: CGPoint(x: 43, y: 48.5))
                p.closeSubpath()
            }, with: .color(hair))
        case .quiff:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 32, y: 61))
                p.addCurve(to: CGPoint(x: 38, y: 29), control1: CGPoint(x: 27, y: 46), control2: CGPoint(x: 29, y: 34))
                p.addCurve(to: CGPoint(x: 70, y: 33), control1: CGPoint(x: 47, y: 20), control2: CGPoint(x: 66, y: 21))
                p.addCurve(to: CGPoint(x: 68, y: 61), control1: CGPoint(x: 73, y: 42), control2: CGPoint(x: 71, y: 52))
                p.addCurve(to: CGPoint(x: 63, y: 44), control1: CGPoint(x: 66, y: 54), control2: CGPoint(x: 66, y: 49))
                p.addCurve(to: CGPoint(x: 37, y: 46), control1: CGPoint(x: 55, y: 47), control2: CGPoint(x: 45, y: 42))
                p.addCurve(to: CGPoint(x: 32, y: 61), control1: CGPoint(x: 34, y: 50), control2: CGPoint(x: 34, y: 55))
            }, with: .color(hair))
        case .buzz:
            c.fill(Path { p in
                p.move(to: CGPoint(x: 32.6, y: 58))
                p.addCurve(to: CGPoint(x: 50, y: 32.6), control1: CGPoint(x: 31, y: 42), control2: CGPoint(x: 38, y: 32.6))
                p.addCurve(to: CGPoint(x: 67.4, y: 58), control1: CGPoint(x: 62, y: 32.6), control2: CGPoint(x: 69, y: 42))
                p.addCurve(to: CGPoint(x: 50, y: 43), control1: CGPoint(x: 64, y: 46), control2: CGPoint(x: 60, y: 43.5))
                p.addCurve(to: CGPoint(x: 32.6, y: 58), control1: CGPoint(x: 40, y: 43.5), control2: CGPoint(x: 36, y: 46))
            }, with: .color(hair))
        case .scarf:
            c.fill(SoulprintShape.smooth([
                .init(x: 36, y: 84), .init(x: 64, y: 84), .init(x: 72, y: 104), .init(x: 50, y: 122), .init(x: 28, y: 104)
            ]), with: .color(hair))
            var frame = SoulprintShape.smooth([
                .init(x: 50, y: 27), .init(x: 66, y: 33), .init(x: 72.5, y: 52), .init(x: 71, y: 74), .init(x: 62, y: 92),
                .init(x: 50, y: 97), .init(x: 38, y: 92), .init(x: 29, y: 74), .init(x: 27.5, y: 52), .init(x: 34, y: 33)
            ])
            frame.addPath(SoulprintShape.smooth([
                .init(x: 50, y: 41.5), .init(x: 60, y: 45), .init(x: 65, y: 57), .init(x: 63, y: 72), .init(x: 57, y: 83),
                .init(x: 50, y: 86.5), .init(x: 43, y: 83), .init(x: 37, y: 72), .init(x: 35, y: 57), .init(x: 40, y: 45)
            ]))
            c.fill(frame, with: .color(hair), style: FillStyle(eoFill: true))
            c.fill(Path { p in
                p.move(to: CGPoint(x: 30, y: 84))
                p.addCurve(to: CGPoint(x: 74, y: 100), control1: CGPoint(x: 42, y: 102), control2: CGPoint(x: 60, y: 104))
                p.addCurve(to: CGPoint(x: 28, y: 112), control1: CGPoint(x: 62, y: 118), control2: CGPoint(x: 42, y: 118))
                p.closeSubpath()
            }, with: .color(accent))
        }
    }

    private func braidOverShoulder(_ c: GraphicsContext) {
        for (i, p) in [(69.0, 78.0), (72, 88), (73, 99), (72, 110), (70, 121), (67.5, 131)].enumerated() {
            c.fill(blob(CGPoint(x: p.0, y: p.1), 7.4 - Double(i) * 0.6, [1, 0.86, 1.08, 0.9, 1.04, 0.88]), with: .color(hair))
        }
        c.fill(blob(CGPoint(x: 65.5, y: 138.5), 3.2, [1, 0.9, 1.1, 0.9]), with: .color(accent))
    }
}
