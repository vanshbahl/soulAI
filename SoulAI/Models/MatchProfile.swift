import SwiftUI

struct Moment: Codable, Hashable, Identifiable, Sendable {
    var scene: SceneKind
    var caption: String
    var id: String { caption }
}

/// Ink and highlight used on someone's poster, picked to sit with their portrait.
struct PosterPalette: Codable, Hashable, Sendable {
    var ground: UInt32
    var lettering: UInt32
    var pop: UInt32

    var groundColor: Color { Color(hex: ground) }
    var letteringColor: Color { Color(hex: lettering) }
    var popColor: Color { Color(hex: pop) }
}

/// How someone texts. Feeds `ReplyEngine`.
struct Voice: Codable, Hashable, Sendable {
    var opener: String
    var aboutWork: [String]
    var dateIdea: String
    var banter: [String]
    var questions: [String]
}

struct MatchProfile: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var name: String
    var age: Int
    var gender: Gender
    var occupation: String
    var location: String
    var distanceMiles: Int
    var tagline: String
    var interests: [String]
    var intention: DatingIntention
    var soulprint: Soulprint
    var portrait: PortraitSpec
    var palette: PosterPalette
    var prompts: [PromptAnswer]
    var moments: [Moment]
    var voice: Voice
    /// Already swiped right on the user, so a like becomes a match.
    var likesYou: Bool
    /// Sends the first message when the user doesn't.
    var writesFirst: Bool
    var isOnline: Bool

    static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
