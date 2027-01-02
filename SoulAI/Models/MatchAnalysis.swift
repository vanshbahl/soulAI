import Foundation

/// The reasoning behind a fit score, in words a person would use.
struct MatchAnalysis: Sendable {
    struct TraitFit: Identifiable, Sendable {
        let trait: Trait
        let mine: Double
        let theirs: Double
        var id: Int { trait.rawValue }
        var closeness: Double { 1 - abs(mine - theirs) }
    }

    let score: Int
    let headline: String
    let reason: String
    let stretch: String
    let shared: [String]
    let traits: [TraitFit]
    let starters: [String]
}
