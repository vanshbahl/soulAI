import Foundation

/// A line the coach wrote that can be dropped straight into a chat.
struct CoachDraft: Codable, Hashable, Identifiable, Sendable {
    var label: String
    var text: String
    var id: String { label + text }
}

struct CoachMessage: Identifiable, Codable, Sendable {
    var id = UUID()
    var isFromUser: Bool
    var text: String
    var drafts: [CoachDraft] = []
    var followUps: [String] = []
    /// Who the advice is about, so drafts land in the right chat.
    var personID: UUID?
}

/// Something worth doing now, found by reading the user's chats.
struct CoachNudge: Identifiable, Sendable {
    let person: MatchProfile
    let title: String
    let detail: String
    /// Label and question for the button. Missing when the best move is to wait.
    var ask: String?
    var id: UUID { person.id }
}

struct CoachReply: Sendable {
    var text: String
    var drafts: [CoachDraft] = []
    var followUps: [String] = []
}
