import SwiftUI

enum SceneKind: String, Codable, Sendable, CaseIterable {
    case coffee, building, cello, vase, hills, books, ramen, record, nightDrive, wave, camera, plants
}

/// A small still life from someone's week, cut from the same paper as their portrait.
struct SceneView: View {
    let kind: SceneKind
    let back: Color
    let a: Color
    let b: Color
    let c: Color

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(back))
            let scale = max(size.width / 100, size.height / 70)
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -50, y: -35)
            context.addFilter(.shadow(color: .black.opacity(0.18), radius: 0.9, x: 0.5, y: 0.8))
            draw(context)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private func poly(_ v: [Double]) -> Path {
        Path { p in
            p.move(to: CGPoint(x: v[0], y: v[1]))
            for i in stride(from: 2, to: v.count, by: 2) { p.addLine(to: CGPoint(x: v[i], y: v[i + 1])) }
            p.closeSubpath()
        }
    }
    private func round(_ x: Double, _ y: Double, _ r: Double) -> Path { Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)) }
    private func curve(_ v: [Double]) -> Path {
        SoulprintShape.smooth(stride(from: 0, to: v.count, by: 2).map { CGPoint(x: v[$0], y: v[$0 + 1]) })
    }

    private func draw(_ x: GraphicsContext) {
        switch kind {
        case .coffee:
            x.fill(poly([-20, 50, 120, 47, 120, 90, -20, 90]), with: .color(a))
            x.fill(Path(ellipseIn: CGRect(x: 24, y: 50, width: 52, height: 9)), with: .color(c))
            x.stroke(Path(ellipseIn: CGRect(x: 62, y: 29, width: 17, height: 15)), with: .color(b), lineWidth: 4)
            x.fill(curve([32, 24, 50, 23, 68, 24, 66, 42, 58, 53, 42, 53, 34, 42]), with: .color(b))
            x.fill(Path(ellipseIn: CGRect(x: 32, y: 20.5, width: 36, height: 7)), with: .color(Color(hex: 0x3A2117)))
            for dx in [43.0, 53] {
                x.stroke(Path { p in
                    p.move(to: CGPoint(x: dx, y: 17))
                    p.addCurve(to: CGPoint(x: dx + 2, y: 3), control1: CGPoint(x: dx - 6, y: 12), control2: CGPoint(x: dx + 8, y: 9))
                }, with: .color(c), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
        case .building:
            x.fill(round(76, 17, 9), with: .color(b))
            x.fill(poly([14, 80, 14, 24, 42, 12, 42, 80]), with: .color(a))
            x.fill(poly([42, 80, 42, 30, 74, 38, 74, 80]), with: .color(c))
            for i in 0..<4 { x.fill(poly([20, 28 + Double(i) * 11, 36, 21.5 + Double(i) * 12, 36, 27 + Double(i) * 12, 20, 33 + Double(i) * 11]), with: .color(back)) }
            x.fill(poly([52, 80, 52, 56, 64, 58, 64, 80]), with: .color(b))
        case .cello:
            x.fill(round(50, 36, 29), with: .color(a))
            x.fill(curve([50, 24, 58, 27, 57, 36, 62, 46, 61, 58, 50, 63, 39, 58, 38, 46, 43, 36, 42, 27]), with: .color(b))
            x.fill(poly([48.4, -4, 51.6, -4, 52, 46, 48, 46]), with: .color(Color(hex: 0x2A1B14)))
            x.stroke(Path { p in p.move(to: CGPoint(x: 16, y: 26)); p.addLine(to: CGPoint(x: 88, y: 50)) }, with: .color(c), lineWidth: 1.8)
        case .vase:
            x.fill(poly([-20, 56, 120, 54, 120, 90, -20, 90]), with: .color(a))
            x.fill(curve([46, 28, 54, 28, 54, 34, 64, 43, 62, 57, 50, 61, 38, 57, 36, 43, 46, 34]), with: .color(b))
            x.stroke(Path { p in
                p.move(to: CGPoint(x: 50, y: 30)); p.addQuadCurve(to: CGPoint(x: 36, y: 8), control: CGPoint(x: 48, y: 16))
                p.move(to: CGPoint(x: 51, y: 30)); p.addQuadCurve(to: CGPoint(x: 62, y: 9), control: CGPoint(x: 52, y: 18))
            }, with: .color(c), lineWidth: 1.6)
            x.fill(SoulprintShape(Soulprint(0.9, 0.7, 0.9, 0.8, 0.9, 0.7)).path(in: CGRect(x: 27, y: -2, width: 18, height: 18)), with: .color(c))
            x.fill(SoulprintShape(Soulprint(0.7, 0.9, 0.7, 0.9, 0.8, 0.9)).path(in: CGRect(x: 54, y: 0, width: 16, height: 16)), with: .color(c))
            x.fill(curve([74, 46, 84, 46, 86, 54, 79, 58, 72, 54]), with: .color(c))
        case .hills:
            x.fill(round(68, 20, 11), with: .color(c))
            x.fill(poly([-20, 62, 22, 14, 40, 36, 52, 24, 92, 66, 120, 60, 120, 90, -20, 90]), with: .color(a))
            x.fill(curve([-30, 58, 10, 50, 40, 58, 74, 48, 130, 56, 130, 110, -30, 110]), with: .color(b))
        case .books:
            x.fill(poly([-20, 57, 120, 56, 120, 90, -20, 90]), with: .color(a))
            x.fill(poly([24, 47, 76, 46, 76, 57, 24, 57.5]), with: .color(b))
            x.fill(poly([29, 37, 71, 37.5, 71, 46.5, 29, 46]), with: .color(c))
            x.fill(poly([26, 28, 66, 26.5, 66.5, 36.8, 26.5, 37]), with: .color(a))
            x.fill(curve([42, 15, 54, 14, 60, 21, 54, 27, 42, 27, 37, 21]), with: .color(b))
        case .ramen:
            x.fill(poly([-20, 54, 120, 52, 120, 90, -20, 90]), with: .color(a))
            x.fill(curve([20, 30, 50, 28, 80, 30, 74, 48, 60, 59, 40, 59, 26, 48]), with: .color(b))
            x.fill(Path(ellipseIn: CGRect(x: 20, y: 23, width: 60, height: 13)), with: .color(c))
            x.fill(round(40, 29, 5), with: .color(.white)); x.fill(round(40, 29, 2.4), with: .color(Color(hex: 0xFFB02E)))
            x.stroke(Path { p in
                p.move(to: CGPoint(x: 52, y: 30)); p.addLine(to: CGPoint(x: 84, y: 0))
                p.move(to: CGPoint(x: 57, y: 31)); p.addLine(to: CGPoint(x: 92, y: 4))
            }, with: .color(Color(hex: 0x3A2117)), lineWidth: 1.9)
        case .record:
            x.fill(poly([14, 10, 60, 8, 62, 60, 16, 62]), with: .color(a))
            x.fill(round(62, 36, 24), with: .color(Color(hex: 0x17130F)))
            x.stroke(round(62, 36, 18), with: .color(.white.opacity(0.14)), lineWidth: 0.7)
            x.stroke(round(62, 36, 13), with: .color(.white.opacity(0.14)), lineWidth: 0.7)
            x.fill(round(62, 36, 8), with: .color(b)); x.fill(round(62, 36, 1.4), with: .color(back))
            x.fill(SoulprintShape(Soulprint(1, 0.4, 0.8, 0.5, 1, 0.6)).path(in: CGRect(x: 18, y: 18, width: 24, height: 24)), with: .color(c))
        case .nightDrive:
            x.fill(round(24, 16, 8), with: .color(c))
            x.fill(poly([-20, 34, 120, 32, 120, 90, -20, 90]), with: .color(a))
            x.fill(poly([46, 33, 54, 33, 86, 90, 14, 90]), with: .color(Color(hex: 0x17202B)))
            for y in [38.0, 46, 58] { x.fill(poly([49.4, y, 50.6, y, 51.4 + (y - 38) * 0.03, y + 5, 48.6 - (y - 38) * 0.03, y + 5]), with: .color(c)) }
            x.fill(curve([58, 40, 62, 32, 68, 24, 80, 24, 86, 31, 94, 34, 94, 42, 60, 43]), with: .color(b))
            x.fill(poly([67, 32, 70, 27, 79, 27, 83, 32]), with: .color(back))
            x.fill(round(67, 43, 4), with: .color(Color(hex: 0x17130F))); x.fill(round(86, 42, 4), with: .color(Color(hex: 0x17130F)))
        case .wave:
            x.fill(round(26, 18, 10), with: .color(c))
            x.fill(curve([-30, 46, 20, 44, 40, 20, 66, 12, 84, 24, 78, 34, 66, 28, 62, 42, 90, 50, 130, 44, 130, 110, -30, 110]), with: .color(a))
            x.fill(curve([-30, 60, 20, 54, 60, 62, 130, 54, 130, 110, -30, 110]), with: .color(b))
        case .camera:
            x.fill(round(50, 36, 32), with: .color(a))
            x.fill(poly([36, 20, 42, 13, 58, 13, 62, 20]), with: .color(c))
            x.fill(Path(roundedRect: CGRect(x: 20, y: 19, width: 60, height: 38), cornerRadius: 5), with: .color(b))
            x.fill(round(50, 38, 13), with: .color(Color(hex: 0x17130F))); x.fill(round(50, 38, 8), with: .color(a)); x.fill(round(46.6, 34.6, 2.2), with: .color(.white))
        case .plants:
            x.fill(poly([-20, 58, 120, 56, 120, 90, -20, 90]), with: .color(a))
            for (px, s) in [(28.0, 0.9), (54, 1.15), (78, 0.8)] {
                for k in -2...2 {
                    x.fill(Path { p in
                        p.move(to: CGPoint(x: px, y: 44))
                        p.addQuadCurve(to: CGPoint(x: px + Double(k) * 9 * s, y: 44 - (32 - abs(Double(k)) * 7) * s), control: CGPoint(x: px + Double(k) * 9 * s - 5, y: 30))
                        p.addQuadCurve(to: CGPoint(x: px, y: 44), control: CGPoint(x: px + Double(k) * 6 * s + 5, y: 34))
                    }, with: .color(c))
                }
                x.fill(poly([px - 8 * s, 43, px + 8 * s, 43, px + 6 * s, 58, px - 6 * s, 58]), with: .color(b))
            }
        }
    }
}
