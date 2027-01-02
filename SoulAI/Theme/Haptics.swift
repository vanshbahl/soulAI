import CoreHaptics
#if canImport(UIKit)
import UIKit
#endif

/// One place for every touch response, so the same event always feels the same.
@MainActor
enum Haptics {
    private static var engine: CHHapticEngine?

    static func tap() { impact(.light) }
    static func select() {
        #if canImport(UIKit)
        UISelectionFeedbackGenerator().selectionChanged()
        #endif
    }
    /// The card has been pulled far enough that letting go will count.
    static func threshold() { impact(.rigid, 0.9) }
    /// The card came back inside the safe zone.
    static func release() { impact(.soft, 0.5) }
    static func pass() { impact(.soft, 0.8) }
    static func like() { impact(.heavy) }
    static func messageIn() { impact(.soft, 0.7) }
    static func success() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    /// Two heartbeats that speed up, a hard landing, then a fading rumble. Timed to `MatchCelebrationModal`.
    static func match() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { success(); return }
        do {
            let engine = try self.engine ?? CHHapticEngine()
            self.engine = engine
            try engine.start()
            func beat(_ time: TimeInterval, _ intensity: Float, _ sharpness: Float) -> CHHapticEvent {
                CHHapticEvent(eventType: .hapticTransient, parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
                ], relativeTime: time)
            }
            let rumble = CHHapticEvent(eventType: .hapticContinuous, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.15),
                CHHapticEventParameter(parameterID: .decayTime, value: 0.5)
            ], relativeTime: MatchTiming.impact + 0.03, duration: 0.6)
            let pattern = try CHHapticPattern(events: [
                beat(0.05, 0.4, 0.2), beat(0.2, 0.6, 0.2),
                beat(0.45, 0.5, 0.2), beat(0.58, 0.75, 0.3),
                beat(MatchTiming.impact, 1, 0.7), rumble
            ], parameters: [])
            try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
        } catch {
            success()
        }
    }

    #if canImport(UIKit)
    private static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle, _ intensity: CGFloat = 1) {
        UIImpactFeedbackGenerator(style: style).impactOccurred(intensity: intensity)
    }
    #else
    private enum Style { case light, soft, rigid, heavy }
    private static func impact(_ style: Style, _ intensity: CGFloat = 1) {}
    #endif
}

/// Shared clock for the match animation and its haptics.
enum MatchTiming {
    static let impact: TimeInterval = 0.85
}
