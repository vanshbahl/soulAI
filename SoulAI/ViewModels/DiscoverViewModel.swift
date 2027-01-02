import SwiftUI
import Observation

/// Card physics. Tracks the finger, decides when a pull counts, and throws the card the way it was flicked.
@MainActor
@Observable
final class DiscoverViewModel {
    enum Phase { case loading, ready }

    private(set) var phase: Phase = .loading
    private(set) var offset: CGSize = .zero
    private(set) var isLeaving = false
    /// Where the card was grabbed: 1 at the top edge, -1 at the bottom. Decides which way it swings.
    private(set) var grip: Double = 1
    private(set) var armed: SwipeDecision?
    var showsFilters = false

    static let sideThreshold: CGFloat = 105
    static let liftThreshold: CGFloat = 120

    /// 0 at rest, 1 once letting go would count.
    var pull: Double {
        min(1, max(abs(offset.width) / Self.sideThreshold, -offset.height / Self.liftThreshold * 0.9))
    }

    var rotation: Angle { .degrees(Double(offset.width) / 19 * grip) }

    /// The decision the current position points at, before it is committed.
    var leaning: SwipeDecision? { Self.decision(for: offset, slack: 0.18) }

    func load(pace: Double) async {
        guard phase == .loading else { return }
        try? await Task.sleep(for: .seconds(1.1 * pace))
        withAnimation(Motion.settle) { phase = .ready }
    }

    func drag(_ translation: CGSize, startY: CGFloat, height: CGFloat) {
        guard !isLeaving else { return }
        if offset == .zero { grip = startY < height * 0.6 ? 1 : -1 }
        // Downward pulls stretch instead of moving freely: there's nothing down there.
        let y = translation.height > 0 ? 40 * (1 - exp(-translation.height / 90)) : translation.height
        offset = CGSize(width: translation.width, height: y)

        let now = Self.decision(for: offset, slack: 1)
        if now != armed {
            now == nil ? Haptics.release() : Haptics.threshold()
            armed = now
        }
    }

    /// Returns the decision if the card was let go past the line, or flicked hard enough to get there.
    func release(predicted: CGSize) -> SwipeDecision? {
        let flick = Self.decision(for: predicted, slack: 2.3)
        let result = armed ?? (flick == leaning ? flick : nil)
        if result == nil {
            withAnimation(.interpolatingSpring(stiffness: 210, damping: 17)) { offset = .zero }
        }
        armed = nil
        return result
    }

    /// Throws the card off screen, then calls `done` once it's gone.
    func throwCard(_ decision: SwipeDecision, predicted: CGSize = .zero, pace: Double = 1, done: @escaping () -> Void) {
        guard !isLeaving else { return }
        isLeaving = true
        let fromButton = predicted == .zero
        switch decision {
        case .pass: Haptics.pass()
        case .like, .spark: Haptics.like()
        }
        var target: CGSize
        switch decision {
        case .pass: target = CGSize(width: -560, height: fromButton ? 60 : predicted.height * 0.8)
        case .like: target = CGSize(width: 560, height: fromButton ? 60 : predicted.height * 0.8)
        case .spark: target = CGSize(width: predicted.width * 0.4, height: -980)
        }
        target.height = min(500, max(-980, target.height))
        if fromButton { grip = 1 }
        // A faster flick leaves faster.
        let speed = max(abs(predicted.width), abs(predicted.height))
        let duration = fromButton ? 0.4 : max(0.2, 0.36 - speed / 6000)
        withAnimation(fromButton ? .easeIn(duration: duration) : .easeOut(duration: duration)) { offset = target }
        Task {
            try? await Task.sleep(for: .seconds(duration * pace))
            done()
            offset = .zero
            isLeaving = false
        }
    }

    /// Brings an undone card back from the side it left.
    func flyBack(from decision: SwipeDecision) {
        Haptics.tap()
        grip = 1
        offset = switch decision {
        case .pass: CGSize(width: -560, height: 40)
        case .like: CGSize(width: 560, height: 40)
        case .spark: CGSize(width: 0, height: -980)
        }
        isLeaving = true
        // The card has to exist off screen for a frame before it can travel back.
        Task {
            try? await Task.sleep(for: .milliseconds(40))
            withAnimation(.interpolatingSpring(stiffness: 120, damping: 15)) { offset = .zero }
            isLeaving = false
        }
    }

    static func decision(for offset: CGSize, slack: CGFloat) -> SwipeDecision? {
        if -offset.height > liftThreshold * slack, -offset.height > abs(offset.width) * 1.2 { return .spark }
        if offset.width > sideThreshold * slack { return .like }
        if offset.width < -sideThreshold * slack { return .pass }
        return nil
    }
}
