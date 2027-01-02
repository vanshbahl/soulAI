import Foundation

enum Trait: Int, CaseIterable, Codable, Identifiable, Sendable {
    case curiosity, warmth, play, calm, drive, romance

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .curiosity: "Curiosity"
        case .warmth: "Warmth"
        case .play: "Play"
        case .calm: "Calm"
        case .drive: "Drive"
        case .romance: "Romance"
        }
    }

    /// What a long petal says about someone.
    var high: String {
        switch self {
        case .curiosity: "Asks the second question"
        case .warmth: "Remembers how you take your tea"
        case .play: "Turns errands into bits"
        case .calm: "Happy in a comfortable silence"
        case .drive: "Always has a project going"
        case .romance: "Writes the note, buys the flowers"
        }
    }

    /// What a short petal says. Never a flaw, just a different setting.
    var low: String {
        switch self {
        case .curiosity: "Goes deep on a few things"
        case .warmth: "Shows care by doing, not saying"
        case .play: "Dry, slow-burn humor"
        case .calm: "Runs on a full calendar"
        case .drive: "Protects free time fiercely"
        case .romance: "Prefers steady over sweeping"
        }
    }
}

/// Six traits from 0 to 1. Drawn as a six-petalled paper cut-out that is unique to each person.
struct Soulprint: Codable, Hashable, Sendable {
    var values: [Double]

    init(_ curiosity: Double, _ warmth: Double, _ play: Double, _ calm: Double, _ drive: Double, _ romance: Double) {
        values = [curiosity, warmth, play, calm, drive, romance]
    }

    static let blank = Soulprint(0.35, 0.35, 0.35, 0.35, 0.35, 0.35)

    subscript(trait: Trait) -> Double {
        get { values[trait.rawValue] }
        set { values[trait.rawValue] = min(1, max(0, newValue)) }
    }

    var strongest: Trait { Trait.allCases.max { self[$0] < self[$1] } ?? .curiosity }

    var ranked: [Trait] { Trait.allCases.sorted { self[$0] > self[$1] } }

    /// Two-word nickname from the two longest petals.
    var nickname: String {
        let adjective = switch ranked[1] {
        case .curiosity: "Curious"
        case .warmth: "Warm"
        case .play: "Playful"
        case .calm: "Quiet"
        case .drive: "Restless"
        case .romance: "Tender"
        }
        let noun = switch ranked[0] {
        case .curiosity: "explorer"
        case .warmth: "host"
        case .play: "instigator"
        case .calm: "harbor"
        case .drive: "builder"
        case .romance: "romantic"
        }
        return "\(adjective) \(noun)"
    }
}
