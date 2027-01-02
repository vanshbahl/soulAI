import Foundation

/// Drafts a short bio from someone's answers, in one of three tones.
enum BioWriter {
    static func write(for user: UserProfile, tone: ReplyTone) -> String {
        let loves = user.interests.prefix(2).map { $0.lowercased() }
        let first = loves.first ?? "long walks", second = loves.dropFirst().first ?? "good company"
        let job = user.occupation.trimmingCharacters(in: .whitespaces)
        let top = user.soulprint.ranked[0], next = user.soulprint.ranked[1]
        switch tone {
        case .warm:
            return "\(top.high), and \(lower(next.high)). Most happy around \(first), \(second) and people who stay for one more."
        case .playful:
            return "Will talk about \(first) until you beg for \(second). \(job.isEmpty ? "References available" : "\(job) by day, menace at trivia by night")."
        case .direct:
            return "\(job.isEmpty ? "" : "\(job). ")Into \(first) and \(second). Looking for \(lower(user.intention.title))."
        }
    }

    private static func lower(_ s: String) -> String { s.prefix(1).lowercased() + s.dropFirst() }
}
