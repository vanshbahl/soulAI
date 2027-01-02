import Foundation

/// Scores two people from their soulprints, interests and intentions. Runs on device, same inputs give the same answer.
enum CompatibilityEngine {
    static func score(_ user: UserProfile, _ person: MatchProfile) -> Int {
        let closeness = Trait.allCases.map { 1 - abs(user.soulprint[$0] - person.soulprint[$0]) }.reduce(0, +) / 6
        let traits = min(1, max(0, (closeness - 0.5) / 0.45))
        let shared = min(1, Double(sharedInterests(user, person).count) / 3)
        let intent = intentionFit(user.intention, person.intention)
        return Int((50 + 49 * (0.55 * traits + 0.27 * shared + 0.18 * intent)).rounded())
    }

    static func sharedInterests(_ user: UserProfile, _ person: MatchProfile) -> [String] {
        person.interests.filter(user.interests.contains)
    }

    private static func intentionFit(_ a: DatingIntention, _ b: DatingIntention) -> Double {
        if a == b { return 1 }
        let order: [DatingIntention] = [.longTerm, .deepConnection, .thoughtful, .open]
        let gap = abs(order.firstIndex(of: a)! - order.firstIndex(of: b)!)
        return gap == 1 ? 0.7 : gap == 2 ? 0.35 : 0.1
    }

    static func analyze(_ user: UserProfile, _ person: MatchProfile) -> MatchAnalysis {
        let fits = Trait.allCases.map { MatchAnalysis.TraitFit(trait: $0, mine: user.soulprint[$0], theirs: person.soulprint[$0]) }
        let shared = sharedInterests(user, person)
        // Common ground is a trait you both have plenty of, not one you both lack.
        let common = fits.max { $0.closeness + min($0.mine, $0.theirs) * 0.8 < $1.closeness + min($1.mine, $1.theirs) * 0.8 }!
        let widest = fits.min { $0.closeness < $1.closeness }!
        return MatchAnalysis(
            score: score(user, person),
            headline: headline(common.trait),
            reason: reason(common.trait, shared: shared, name: person.name),
            stretch: stretch(widest, name: person.name),
            shared: shared,
            traits: fits,
            starters: starters(person, shared: shared)
        )
    }

    private static func headline(_ trait: Trait) -> String {
        switch trait {
        case .curiosity: "You both ask the second question"
        case .warmth: "You both look after people"
        case .play: "You'll laugh at the same dumb thing"
        case .calm: "You both like it quiet"
        case .drive: "You both have a project going"
        case .romance: "You both mean it"
        }
    }

    private static func reason(_ trait: Trait, shared: [String], name: String) -> String {
        let base = switch trait {
        case .curiosity: "Neither of you stops at small talk, so first dates should run long."
        case .warmth: "You notice how people are doing. \(name) does too."
        case .play: "You both use humor to get close, not to dodge."
        case .calm: "A slow morning counts as a plan for both of you."
        case .drive: "You'll understand each other's late nights, and why they matter."
        case .romance: "Neither of you plays it cool for long."
        }
        guard let first = shared.first else { return base + " Different interests mean you'll each have something to teach." }
        let list = shared.count > 1 ? "\(first.lowercased()) and \(shared[1].lowercased())" : first.lowercased()
        return base + " And there's always \(list)."
    }

    private static func stretch(_ fit: MatchAnalysis.TraitFit, name: String) -> String {
        guard fit.closeness < 0.82 else { return "Nothing big. You're close on all six, so look for what surprises you." }
        let theyHaveMore = fit.theirs > fit.mine
        return switch (fit.trait, theyHaveMore) {
        case (.curiosity, true): "\(name) will want to know why. Give the long answer once in a while."
        case (.curiosity, false): "\(name) goes deep on a few things. Ask about those before jumping ahead."
        case (.warmth, true): "\(name) says the soft thing out loud. Say one back."
        case (.warmth, false): "\(name) shows care by doing. Watch for it, it counts."
        case (.play, true): "\(name) jokes first and explains later. Play along before you decode."
        case (.play, false): "\(name)'s humor is dry and takes a minute. Give it one."
        case (.calm, true): "\(name) needs quiet time to recharge. It isn't about you."
        case (.calm, false): "\(name) keeps a full calendar. Book the date, don't float it."
        case (.drive, true): "\(name) works hard. Ask what they're building and mean it."
        case (.drive, false): "\(name) protects their evenings. Leave the laptop at home."
        case (.romance, true): "\(name) loves a gesture. A small one goes a long way."
        case (.romance, false): "\(name) prefers steady to sweeping. Consistency will land best."
        }
    }

    private static func starters(_ person: MatchProfile, shared: [String]) -> [String] {
        var lines = person.prompts.prefix(1).map { "“\($0.answer)” I need the story behind that." }
        if let topic = shared.first ?? person.interests.first { lines.append(question(about: topic)) }
        if let moment = person.moments.first { lines.append("Okay, \(moment.caption.prefix(1).lowercased() + moment.caption.dropFirst()). How did that start?") }
        return lines
    }

    static func question(about interest: String) -> String {
        switch interest {
        case "Coffee": "Serious question: best coffee within walking distance of you?"
        case "Architecture": "What's a building you'd cross town just to stand in?"
        case "Live music": "Last show that actually gave you chills?"
        case "Ceramics": "What's the wonkiest thing you've made and kept?"
        case "Hiking": "Sunrise hike or sunset hike? There's a right answer."
        case "Books": "What book do you push on everyone?"
        case "Vinyl": "First record you'd save in a fire?"
        case "Cooking": "What do you cook when you want to impress someone?"
        case "Film photography": "What's the best accident you've had on a roll of film?"
        case "Surfing": "How cold is too cold to paddle out?"
        case "Cinema": "What film do you refuse to hear a bad word about?"
        case "Plants": "Which of your plants has a name? Be honest."
        case "Night drives": "What's track one on the night drive playlist?"
        case "Museums": "Which room in which museum would you sleep in?"
        case "Running": "Do you run toward something or away from something?"
        case "Ramen": "Rank the city's ramen. I'm taking notes."
        case "Astronomy": "What's the best sky you've ever stood under?"
        case "Dancing": "What song gets you on the floor every single time?"
        case "Cycling": "Favorite route when you've got nowhere to be?"
        case "Languages": "What's a word you love that doesn't translate?"
        default: "What's been the best part of your week?"
        }
    }
}
