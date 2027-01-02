import SwiftUI

/// Lets SwiftUI interpolate all six petals at once, so one soulprint can morph into another.
struct PetalVector: VectorArithmetic, Sendable {
    var v: [Double]

    static var zero: PetalVector { PetalVector(v: Array(repeating: 0, count: 6)) }
    static func + (a: Self, b: Self) -> Self { PetalVector(v: zip(a.v, b.v).map(+)) }
    static func - (a: Self, b: Self) -> Self { PetalVector(v: zip(a.v, b.v).map(-)) }
    mutating func scale(by rhs: Double) { v = v.map { $0 * rhs } }
    var magnitudeSquared: Double { v.reduce(0) { $0 + $1 * $1 } }
}

struct SoulprintShape: Shape {
    var petals: PetalVector
    /// Advances the idle wobble. Leave at 0 for a still cut-out.
    var phase: Double
    /// 0 is the full expressive cut-out, 1 is rounded enough to crop a face.
    var softness: Double

    init(_ print: Soulprint, phase: Double = 0, softness: Double = 0) {
        petals = PetalVector(v: print.values)
        self.phase = phase
        self.softness = softness
    }

    var animatableData: AnimatablePair<PetalVector, Double> {
        get { AnimatablePair(petals, softness) }
        set { petals = newValue.first; softness = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let count = petals.v.count
        var points: [CGPoint] = []
        for i in 0..<count {
            let value = petals.v[i], next = petals.v[(i + 1) % count]
            let sharpTip = 0.36 + 0.64 * value
            // Strong neighbors fuse into one broad lobe, weak ones leave a deep cut.
            let sharpValley = 0.27 + 0.42 * value * next
            let softTip = 0.86 + 0.14 * value
            let softValley = 0.8 + 0.06 * (value + next) / 2
            let wobble = phase == 0 ? 0 : 0.035 * sin(phase * 1.3 + Double(i) * 1.9)
            let tip = sharpTip + (softTip - sharpTip) * softness + wobble
            let valley = sharpValley + (softValley - sharpValley) * softness - wobble * 0.6
            // Each petal leans a little, the way scissors drift on a curve.
            let lean = 0.1 * sin(Double(i) * 2.4) * (1 - softness)
            let angle = Double(i) / Double(count) * 2 * .pi - .pi / 2
            let half = Double.pi / Double(count)
            // Two points per tip keep petals round instead of pointed.
            let spread = half * ((0.3 + 0.24 * value) * (1 - softness) + 0.46 * softness)
            points.append(point(center, radius * tip * 0.97, angle + lean - spread))
            points.append(point(center, radius * tip * 0.97, angle + lean + spread))
            points.append(point(center, radius * valley, angle + half))
        }
        return Self.smooth(points)
    }

    private func point(_ c: CGPoint, _ r: Double, _ a: Double) -> CGPoint {
        CGPoint(x: c.x + r * cos(a), y: c.y + r * sin(a))
    }

    /// Closed Catmull-Rom curve through the points.
    static func smooth(_ p: [CGPoint], tension: CGFloat = 6) -> Path {
        var path = Path()
        guard p.count > 2 else { return path }
        path.move(to: p[0])
        for i in p.indices {
            let p0 = p[(i - 1 + p.count) % p.count], p1 = p[i]
            let p2 = p[(i + 1) % p.count], p3 = p[(i + 2) % p.count]
            path.addCurve(
                to: p2,
                control1: CGPoint(x: p1.x + (p2.x - p0.x) / tension, y: p1.y + (p2.y - p0.y) / tension),
                control2: CGPoint(x: p2.x - (p3.x - p1.x) / tension, y: p2.y - (p3.y - p1.y) / tension)
            )
        }
        path.closeSubpath()
        return path
    }
}

/// A soulprint that breathes. Stands still when Reduce Motion is on.
struct LivingSoulprint: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let print: Soulprint
    var color: Color
    var speed: Double = 1
    var softness: Double = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000)
            SoulprintShape(print, phase: time * speed, softness: softness)
                .fill(color)
                .rotationEffect(.degrees(reduceMotion ? 0 : sin(time * 0.25 * speed) * 8))
        }
    }
}

/// Two soulprints laid over each other. The more they coincide, the better the fit.
struct FitMark: View {
    let mine: Soulprint
    let theirs: Soulprint
    var myColor: Color = AppColors.petal
    var theirColor: Color = AppColors.butter
    var overlapColor: Color = AppColors.poppy

    var body: some View {
        ZStack {
            SoulprintShape(theirs).fill(theirColor)
            SoulprintShape(mine).fill(myColor)
            SoulprintShape(mine).fill(overlapColor).mask { SoulprintShape(theirs) }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
