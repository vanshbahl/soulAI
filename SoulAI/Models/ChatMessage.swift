import Foundation

enum MessageSender: String, Codable, Sendable { case me, them }

struct ChatMessage: Identifiable, Codable, Hashable, Sendable {
    enum Status: String, Codable, Sendable { case sent, delivered, read }

    var id = UUID()
    var sender: MessageSender
    var content: String
    var timestamp = Date()
    var status: Status = .sent
    var reaction: String?
    /// The prompt or moment this message was written about.
    var quoted: String?
}

struct Conversation: Identifiable, Codable, Sendable {
    /// Same as the match's profile id.
    let id: UUID
    var matchedAt = Date()
    var messages: [ChatMessage] = []
    var unread = 0
    var draft = ""

    var lastActivity: Date { messages.last?.timestamp ?? matchedAt }
    var isNew: Bool { messages.isEmpty }
    var isMyTurn: Bool { messages.last?.sender == .them }
}

enum ReplyTone: String, CaseIterable, Identifiable, Sendable {
    case warm, playful, direct
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct ReplySuggestion: Identifiable, Hashable, Sendable {
    let tone: ReplyTone
    let text: String
    var id: String { tone.rawValue + text }
}
