import Foundation

/// The dating coach. Rule-based and on device. It reads the actual conversation with whoever you
/// picked, so advice quotes real messages and drafts can be sent as they are.
enum CoachEngine {
    static let starters = ["Help me open", "What did they mean?", "Make my reply more fun", "Plan a first date", "Is this going well?"]

    static func greeting(for user: UserProfile) -> String {
        "Hi \(user.displayName). Tell me who's on your mind and I'll help with the next message, not the next ten."
    }

    /// Whose move it is, and what to do about it. Invitations first, then unanswered messages, then new matches.
    static func nudge(for person: MatchProfile, in conversation: Conversation) -> CoachNudge {
        guard let last = conversation.messages.last else {
            return CoachNudge(person: person, title: "Say hi to \(person.name)", detail: "You matched, and it's quiet. Ask about “\(person.prompts[0].answer)”", ask: "Help me open")
        }
        if last.sender == .me {
            return CoachNudge(person: person, title: "\(person.name)'s turn", detail: "You wrote last. Let it sit, there's nothing to fix.")
        }
        if last.content == person.voice.dateIdea {
            return CoachNudge(person: person, title: "\(person.name) asked you out", detail: last.content, ask: "Help me answer")
        }
        return CoachNudge(person: person, title: "\(person.name) is waiting", detail: last.content, ask: "Help me answer")
    }

    static func nextMove(_ matches: [MatchProfile], conversation: (UUID) -> Conversation?) -> CoachNudge? {
        func urgency(_ c: Conversation, _ p: MatchProfile) -> Int {
            guard let last = c.messages.last else { return 1 }
            return last.sender == .me ? 0 : last.content == p.voice.dateIdea ? 3 : 2
        }
        let open = matches.compactMap { p in conversation(p.id).map { (p, $0) } }.filter { urgency($0.1, $0.0) > 0 }
        return open.max { urgency($0.1, $0.0) < urgency($1.1, $1.0) }.map { nudge(for: $0.0, in: $0.1) }
    }

    /// The match someone is asking about, if the question names one.
    static func mentioned(in question: String, among matches: [MatchProfile]) -> MatchProfile? {
        let words = Set(question.lowercased().split { !$0.isLetter }.map(String.init))
        return matches.first { words.contains($0.name.lowercased()) }
    }

    static func answer(_ question: String, about person: MatchProfile?, conversation: Conversation?, user: UserProfile) -> CoachReply {
        let q = question.lowercased()
        func has(_ options: String...) -> Bool { options.contains(where: q.contains) }

        guard let person else {
            if has("nervous", "anxious", "scared", "confidence") { return nerves }
            if has("date", "first") {
                return CoachReply(text: "Pick something with a built-in end, like a coffee or one museum floor. If it's going well you'll both invent a reason to stay.", followUps: ["I'm nervous about it", "What should I talk about?"])
            }
            if has("talk about") { return topics }
            if has("mean", "decode") {
                return CoachReply(text: "Read the effort, not the wording. Did they answer, add something, and ask you back? Two out of three is interest. Paste a message here or match with someone and I'll read the real thing.", followUps: ["Make my reply more fun", "What should I talk about?"])
            }
            if has("fun", "playful", "rewrite") {
                return CoachReply(text: "Swap a statement for a tiny bet. “I like ramen” ends a chat. “I bet I can guess your ramen order” starts one. Here are two that work on almost anyone.", drafts: [CoachDraft(label: "A bet", text: "I bet I can guess your coffee order. Loser buys."), CoachDraft(label: "A choice", text: "Important: window seat or the table by the door?")], followUps: ["Help me open", "Plan a first date"])
            }
            if has("going well", "like me") {
                return CoachReply(text: "Three good signs: they ask questions back, they bring up something you said earlier, and they mention a day. Silence for an evening isn't a sign of anything.", followUps: ["What did they mean?", "Plan a first date"])
            }
            return CoachReply(text: "Good place to start: ask about one specific thing on their profile, and say why it caught you. Specific beats clever. Once you have a match, pick them above and I'll work from your real chat.", followUps: ["Plan a first date", "I'm nervous about it"])
        }

        let analysis = CompatibilityEngine.analyze(user, person)
        let last = conversation?.messages.last
        let lastTheirs = conversation?.messages.last { $0.sender == .them }

        if has("nervous", "anxious", "scared") { return nerves }
        if has("talk about") { return topics }
        if has("mean", "decode", "understand", "interested") {
            guard let lastTheirs else {
                return CoachReply(text: "\(person.name) hasn't written yet, so there's nothing to decode. Silence after a match usually means they're waiting for you.", followUps: ["Help me open"])
            }
            return decode(lastTheirs.content, person: person, conversation: conversation!, user: user)
        }
        if has("fun", "playful", "rewrite", "reword", "tone") {
            if let draft = conversation?.draft, !draft.trimmingCharacters(in: .whitespaces).isEmpty {
                return CoachReply(text: "I took the message you've half written to \(person.name) and turned it three ways. Keep the one that sounds most like you.", drafts: ReplyTone.allCases.map { CoachDraft(label: $0.title, text: ReplyEngine.rewrite(draft, tone: $0)) })
            }
            let ideas = ReplyEngine.suggestions(for: conversation?.messages ?? [], person: person, user: user)
            return CoachReply(text: "Play works best when it hands the other person a move. Here's one that gives \(person.name) something to push back on.", drafts: [CoachDraft(label: "Playful", text: ideas[1].text)], followUps: ["What did they mean?", "Plan a first date"])
        }
        if has("date", "meet", "ask out", "ask them out", "plan") {
            let topic = analysis.shared.first ?? person.interests[0]
            let count = conversation?.messages.count ?? 0
            let timing = count >= 6 ? "You've traded \(count) messages. That's enough, go ahead." : count == 0 ? "Say hello first, then ask within a handful of messages." : "You're \(count) messages in. A couple more and it'll feel natural."
            return CoachReply(text: "\(timing) Build it around \(topic.lowercased()), name a day, and keep it under two hours so yes is easy.", drafts: dateIdeas(topic), followUps: ["I'm nervous about it", "What should I talk about?"])
        }
        if has("going well", "score", "fit", "compatib", "good match") {
            let messages = conversation?.messages ?? []
            let theirs = messages.filter { $0.sender == .them }
            let asks = theirs.filter { $0.content.contains("?") }.count
            let pulse = theirs.isEmpty ? "No replies to read yet." : "\(person.name) has asked you \(asks) question\(asks == 1 ? "" : "s") in \(theirs.count) message\(theirs.count == 1 ? "" : "s")" + (asks * 2 >= theirs.count ? ". That's real interest." : ". Ask something easier to answer and see if it picks up.")
            return CoachReply(text: "\(pulse)\n\nYou two score \(analysis.score). \(analysis.headline). \(analysis.stretch)", followUps: ["Plan a first date", "What did they mean?"])
        }
        if has("open", "start", "first message", "say hi", "hello") || last == nil {
            return CoachReply(text: "Skip hey. \(person.name) wrote “\(person.prompts[0].answer)” Nobody writes that without wanting to be asked about it.", drafts: analysis.starters.prefix(2).enumerated().map { CoachDraft(label: $0.offset == 0 ? "From their answer" : "From what you share", text: $0.element) }, followUps: ["Make my reply more fun", "Is this going well?"])
        }
        let ideas = ReplyEngine.suggestions(for: conversation?.messages ?? [], person: person, user: user)
        return CoachReply(text: last?.sender == .me ? "It's \(person.name)'s turn, so you don't need to do anything yet. If a day goes by, send something new instead of a nudge." : "Answer the thing they said, then add one thing they didn't ask. That's the whole trick.", drafts: last?.sender == .me ? [] : ideas.map { CoachDraft(label: $0.tone.title, text: $0.text) }, followUps: ["What did they mean?", "Plan a first date"])
    }

    private static func decode(_ message: String, person: MatchProfile, conversation: Conversation, user: UserProfile) -> CoachReply {
        let asks = message.contains("?")
        let isDate = message == person.voice.dateIdea
        let reading = if isDate {
            "That's an invitation with a place and a day in it. People don't do that to be polite."
        } else if asks {
            "They ended on a question, so they want this to keep going. Answer it plainly, then ask one back."
        } else if message.count < 40 {
            "Short, but short isn't cold. \(person.soulprint[.play] > 0.7 ? "\(person.name) jokes when they're comfortable." : "\(person.name) tends to keep it brief.") Give them something easy to pick up."
        } else {
            "They gave you detail without being asked. That's someone letting you in a little."
        }
        let ideas = ReplyEngine.suggestions(for: conversation.messages, person: person, user: user)
        return CoachReply(text: "“\(message)”\n\n\(reading)", drafts: [CoachDraft(label: "Warm", text: ideas[0].text), CoachDraft(label: "Direct", text: ideas[2].text)], followUps: ["Make my reply more fun", "Is this going well?"])
    }

    private static func dateIdeas(_ topic: String) -> [CoachDraft] {
        let idea = switch topic {
        case "Coffee", "Books", "Languages": "I know a cafe with a good window seat. Saturday at 11, and I'll get the first round?"
        case "Architecture", "Museums", "Film photography": "Want to walk around and point at buildings on Sunday? There's pastry at the end."
        case "Live music", "Vinyl", "Dancing": "There's a small show on Friday I've been wanting to catch. Come with me?"
        case "Hiking", "Running", "Cycling", "Plants": "Short trail, big view, Saturday morning. I'll bring the coffee. In?"
        case "Cooking", "Ramen", "Ceramics": "I've been meaning to try the noodle place on Clement. Thursday at 7?"
        case "Surfing", "Astronomy", "Night drives": "The coast is meant to be clear on Saturday. Sunset, blankets, something hot to drink?"
        default: "I'd like to meet you properly. Are you free for an hour on Saturday?"
        }
        return [CoachDraft(label: "Ask with a plan", text: idea), CoachDraft(label: "Keep it light", text: "I think we'd be good at sitting across a table from each other. Want to test it this week?")]
    }

    private static let nerves = CoachReply(text: "Nerves mean you care how it goes. Before you leave, think of two things you actually want to know about them. Curiosity and panic can't run at the same time.", followUps: ["What should I talk about?", "Plan a first date"])
    private static let topics = CoachReply(text: "Three that never fail: what they're looking forward to, who they'd call with good news, and something they changed their mind about. Skip the job interview questions until you've laughed once.", followUps: ["I'm nervous about it", "Plan a first date"])
}
