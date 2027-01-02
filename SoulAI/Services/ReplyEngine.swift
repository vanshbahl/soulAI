import Foundation

/// Writes the other side of the conversation. Rule-based and on device: reads what you said,
/// answers in that person's voice, and never repeats itself within a chat.
enum ReplyEngine {
    enum Intent: Equatable {
        case greeting, work, date, yes, no, compliment, laugh, askBack, question, thanks, interest(String), story, short
    }

    static func intent(of text: String, for person: MatchProfile) -> Intent {
        let t = text.lowercased()
        let words = Set(t.split { !$0.isLetter && $0 != "'" }.map(String.init))
        func has(_ options: String...) -> Bool { options.contains { $0.contains(" ") ? t.contains($0) : words.contains($0) } }

        // A day or a meal only counts as an invitation when it's offered, not when it's part of a story.
        let plan = has("tonight", "tomorrow", "weekend", "saturday", "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "this week", "next week", "drinks", "dinner", "lunch", "brunch", "coffee", "date")
        let offers = has("want to", "wanna", "let's", "lets", "how about", "shall we", "should we", "are you free", "you free", "can i take", "could we", "we could", "would you like", "up for")
        if has("meet up", "meet you", "meet in person", "take you out", "join me", "see you", "are you free", "you free", "on a date") || (plan && offers) { return .date }
        if words.count <= 6, has("what about you", "how about you", "and you", "what's yours", "you?") || t == "you?" { return .askBack }
        if has("count me in", "i'm in", "i'll be there", "it's a date", "see you then") || (words.contains("yes") && !t.contains("?")) { return .yes }
        if has("haha", "hahaha", "lol", "lmao", "hilarious") { return .laugh }
        if has("work", "job", "shift", "for a living", "rehearsal") { return .work }
        if let topic = Interests.all.first(where: { interest in
            let key = interest.lowercased()
            return t.contains(key) || (topicWords[interest] ?? []).contains(where: words.contains)
        }) { return .interest(topic) }
        if has("beautiful", "cute", "gorgeous", "handsome", "you're lovely", "you're amazing", "love your", "like your", "great smile") { return .compliment }
        if has("thanks", "thank") { return .thanks }
        if words.count <= 4, has("hi", "hey", "hello", "hiya", "morning", "evening", "how are you") { return .greeting }
        if words.count <= 6, has("yes", "yeah", "yep", "sure", "definitely", "perfect", "deal", "absolutely", "sounds good") { return .yes }
        if words.count <= 6, has("no", "nope", "nah", "can't", "sorry") { return .no }
        if t.contains("?") { return .question }
        return words.count > 12 ? .story : .short
    }

    private static let topicWords: [String: [String]] = [
        "Coffee": ["espresso", "cafe", "latte", "flat"], "Architecture": ["buildings", "architect", "skylight"],
        "Live music": ["concert", "gig", "band", "cello", "shows"], "Ceramics": ["clay", "pottery", "mug", "bowl", "kiln"],
        "Hiking": ["hike", "trail", "mountain"], "Books": ["book", "reading", "novel", "read"], "Vinyl": ["record", "records", "album"],
        "Cooking": ["cook", "recipe", "food", "eat"], "Film photography": ["photo", "photos", "camera", "film"],
        "Surfing": ["surf", "ocean", "waves", "sea"], "Cinema": ["movie", "movies", "films"], "Plants": ["plant", "garden", "flowers"],
        "Night drives": ["drive", "driving", "car"], "Museums": ["museum", "gallery", "exhibit"], "Running": ["run", "marathon"],
        "Ramen": ["noodles"], "Astronomy": ["stars", "sky", "planet"], "Dancing": ["dance", "salsa"],
        "Cycling": ["bike", "ride"], "Languages": ["language", "word", "translate"]
    ]

    /// One or two bubbles, sent in order.
    static func reply(to text: String, from person: MatchProfile, history: [ChatMessage]) -> [String] {
        let used = Set(history.filter { $0.sender == .them }.map(\.content))
        func fresh(_ options: [String]) -> String? { options.first { !used.contains($0) } }
        let question = fresh(person.voice.questions + sharedQuestions)
        let dateIsSet = used.contains(person.voice.dateIdea) || used.contains(where: { dateYes.contains($0) })

        switch intent(of: text, for: person) {
        case .greeting:
            return [fresh(["Hey you. Good timing, I was just about to put the kettle on.", "Hi again!"]) ?? "Hey!", question].compactMap { $0 }
        case .work:
            return [fresh(person.voice.aboutWork) ?? "Work's work. I'd rather hear about you.", fresh(["What about you, what's your day like?", "Do you like what you do?"])].compactMap { $0 }
        case .date:
            if dateIsSet { return [fresh(dateYes) ?? "It's a plan. Can't wait.", fresh(["I'll be the one pretending not to be early."])].compactMap { $0 } }
            return [fresh(["Yes. I was hoping you'd ask.", "I'd like that a lot."]) ?? "I'm in.", person.voice.dateIdea]
        case .yes:
            return dateIsSet ? [fresh(dateYes) ?? "Perfect."] : [fresh(["Good answer.", "Excellent. We agree."]) ?? "Good.", question].compactMap { $0 }
        case .no:
            return [fresh(["Fair enough! No pressure at all.", "Noted. I respect a clear no."]) ?? "That's okay!", question].compactMap { $0 }
        case .compliment:
            return [fresh(["Okay, I'm blushing. Thank you.", "That's really kind. You're not so bad yourself."]) ?? "Stop it. (Don't stop.)"]
        case .laugh:
            return [fresh(person.voice.banter) ?? "I'm glad somebody gets my jokes.", question].compactMap { $0 }
        case .thanks:
            return [fresh(["Anytime. I meant it.", "Of course."]) ?? "You're welcome!"]
        case .interest(let topic):
            let line = person.interests.contains(topic) ? knows[topic] : learning[abs(topic.count) % learning.count].replacingOccurrences(of: "%@", with: topic.lowercased())
            return [fresh([line].compactMap { $0 }) ?? fresh(person.voice.banter) ?? "You really do love this, don't you? I like it.", question].compactMap { $0 }
        case .askBack:
            // Answers in their own words, from the profile they wrote.
            let mine = person.prompts.map { "Me? \($0.answer)" } + person.moments.map { "Lately? \($0.caption)." }
            return [fresh(mine) ?? "Ask me in person. It's a better story with hands.", question].compactMap { $0 }
        case .question:
            return [fresh(honest) ?? "Hmm. Ask me that one in person.", fresh(["You first next time. What's your answer?"])].compactMap { $0 }
        case .story:
            return [fresh(listening) ?? "I could listen to you tell stories all day.", question].compactMap { $0 }
        case .short:
            return [fresh(person.voice.banter + listening) ?? "Tell me more.", question].compactMap { $0 }
        }
    }

    private static let sharedQuestions = ["What are you looking forward to?", "What's been the best part of your week?", "What should I ask you that nobody does?"]
    private static let dateYes = ["Done. It's in my calendar with a little star.", "Locked in. I'm already looking forward to it."]
    private static let honest = [
        "Honest answer? I go back and forth on it. Lately I lean yes.",
        "Ooh. I'd need a walk and a snack to answer that properly.",
        "Good question. I think it depends on who's asking, and I don't mind that it's you."
    ]
    private static let listening = [
        "I love that. You tell it like you were just there.",
        "Wait, that's really lovely. I didn't expect that.",
        "Okay, now I have follow-up questions."
    ]
    private static let learning = [
        "I know nothing about %@ and I'm ready to be taught.",
        "You might be the one who finally gets me into %@.",
        "Tell me where to start with %@. Pretend I'm five."
    ]
    private static let knows: [String: String] = [
        "Coffee": "Yes, finally. I have a list. It's ranked. It has footnotes.",
        "Architecture": "You had me at buildings. I'll walk three blocks out of my way for a good staircase.",
        "Live music": "There's a moment when the whole room breathes in. I live for that.",
        "Ceramics": "Clay keeps you honest. You can't rush it and it always knows.",
        "Hiking": "Early trail, thermos, no phone signal. That's the good stuff.",
        "Books": "I always have three going. One for the train, one for bed, one to feel bad about.",
        "Vinyl": "The crackle before the first song is my favorite part. Is that sad?",
        "Cooking": "My love language is asking if you've eaten.",
        "Film photography": "Thirty-six frames and no delete button. It makes you look properly.",
        "Surfing": "Mostly it's sitting in the cold waiting. Then four perfect seconds.",
        "Cinema": "Front third, aisle seat, stay for the credits. Those are my terms.",
        "Plants": "I talk to mine. They're better listeners than most people.",
        "Night drives": "Windows down, heater on. It makes no sense and it's perfect.",
        "Museums": "I'm a one-room-really-slowly person. You?",
        "Running": "I hate the first mile every time. Then I forget to hate it.",
        "Ramen": "I've got a spreadsheet. We should probably discuss it over a bowl.",
        "Astronomy": "Out past the city lights you can see your own shadow from the Milky Way. Almost.",
        "Dancing": "I have exactly four moves and total confidence in them.",
        "Cycling": "Bridge at sunset. I'd do that ride every day.",
        "Languages": "There's a word in Portuguese for missing something that never happened. I think about it weekly."
    ]

    // MARK: Helping the user write

    /// Three ways to answer the last message, one per tone.
    static func suggestions(for history: [ChatMessage], person: MatchProfile, user: UserProfile) -> [ReplySuggestion] {
        let shared = CompatibilityEngine.sharedInterests(user, person).first ?? person.interests[0]
        guard let last = history.last(where: { $0.sender == .them }) else {
            let prompt = person.prompts[0]
            return [
                ReplySuggestion(tone: .warm, text: "Hi \(person.name)! Your answer about “\(prompt.question.lowercased())” made me smile. How did you get there?"),
                ReplySuggestion(tone: .playful, text: "I've read your profile twice and I have notes. Mostly good ones. Mostly."),
                ReplySuggestion(tone: .direct, text: CompatibilityEngine.question(about: shared))
            ]
        }
        let asked = last.content
        if asked == person.voice.dateIdea || ["?"].contains(where: { asked.contains($0) && intent(of: asked, for: person) == .date }) {
            return [
                ReplySuggestion(tone: .warm, text: "That sounds lovely. Yes, count me in."),
                ReplySuggestion(tone: .playful, text: "Yes, on the condition that you're as good company in person."),
                ReplySuggestion(tone: .direct, text: "Yes. Send me the address and I'll be there.")
            ]
        }
        if asked.contains("?") {
            return [
                ReplySuggestion(tone: .warm, text: "I like that you asked. For me it's \(shared.lowercased()), every time. What about you?"),
                ReplySuggestion(tone: .playful, text: "I'll answer that, but you have to go first. Those are the rules."),
                ReplySuggestion(tone: .direct, text: "Easy, \(shared.lowercased()). I'd rather show you than explain it. Free this week?")
            ]
        }
        return [
            ReplySuggestion(tone: .warm, text: "I really like how you put that. What made you think of it?"),
            ReplySuggestion(tone: .playful, text: "Okay, that's annoyingly charming. Do you practice?"),
            ReplySuggestion(tone: .direct, text: "I'd love to hear the rest of that in person. Are you free this weekend?")
        ]
    }

    /// Rewrites the user's own words in a tone, keeping what they meant.
    static func rewrite(_ draft: String, tone: ReplyTone) -> String {
        var text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return text }
        let endsWithQuestion = text.hasSuffix("?")
        while let last = text.last, ".!?".contains(last) { text.removeLast() }
        let lowered = text.hasPrefix("I ") || text.hasPrefix("I'") ? text : text.prefix(1).lowercased() + text.dropFirst()
        let capital = text.prefix(1).uppercased() + text.dropFirst()
        let end = endsWithQuestion ? "?" : "."
        switch tone {
        case .warm: return endsWithQuestion ? "I've been wondering, \(lowered)?" : "\(capital)\(end) It's been really nice talking to you."
        case .playful: return endsWithQuestion ? "Important question, answer carefully: \(lowered)?" : "\(capital)\(end) I rest my case."
        case .direct:
            let trimmed = ["i was just wondering if ", "i was wondering if ", "i just wanted to say ", "maybe ", "i think ", "just "].reduce(text) { value, filler in
                value.lowercased().hasPrefix(filler) ? String(value.dropFirst(filler.count)) : value
            }
            return trimmed.prefix(1).uppercased() + trimmed.dropFirst() + end
        }
    }
}
