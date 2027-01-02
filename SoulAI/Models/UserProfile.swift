import Foundation

enum DatingIntention: String, CaseIterable, Identifiable, Codable, Sendable {
    case longTerm, deepConnection, thoughtful, open

    var id: String { rawValue }

    var title: String {
        switch self {
        case .longTerm: "A long-term partner"
        case .deepConnection: "Something serious, no rush"
        case .thoughtful: "Good dates, see what grows"
        case .open: "Still figuring it out"
        }
    }

    var detail: String {
        switch self {
        case .longTerm: "You'll see people who want the same first"
        case .deepConnection: "Slow start, real intent"
        case .thoughtful: "Curious, not casual"
        case .open: "Honest is a good place to start"
        }
    }
}

enum Gender: String, Codable, Sendable { case woman, man, nonbinary }

enum ShowMe: String, CaseIterable, Identifiable, Codable, Sendable {
    case everyone, women, men
    var id: String { rawValue }
    var title: String { rawValue.capitalized }

    func includes(_ gender: Gender) -> Bool {
        switch self {
        case .everyone: true
        case .women: gender != .man
        case .men: gender != .woman
        }
    }
}

struct PromptAnswer: Codable, Hashable, Identifiable, Sendable {
    var question: String
    var answer: String
    var id: String { question }

    static let questions = [
        "A perfect slow Sunday",
        "I'll know it's going well when",
        "The hill I'll die on",
        "Ask me about",
        "We'll get along if",
        "My most useless skill"
    ]
}

struct UserProfile: Codable, Hashable, Sendable {
    var name = ""
    var age = 27
    var occupation = ""
    var location = "San Francisco"
    var bio = ""
    var interests: [String] = []
    var intention: DatingIntention = .deepConnection
    var soulprint: Soulprint = .blank
    var portrait: PortraitSpec = MockDataProvider.userPortraits[0]
    var prompts: [PromptAnswer] = []

    var displayName: String { name.trimmingCharacters(in: .whitespaces).isEmpty ? "You" : name }
}

enum Interests {
    static let all = [
        "Coffee", "Architecture", "Live music", "Ceramics", "Hiking", "Books", "Vinyl", "Cooking",
        "Film photography", "Surfing", "Cinema", "Plants", "Night drives", "Museums", "Running",
        "Ramen", "Astronomy", "Dancing", "Cycling", "Languages"
    ]
}
