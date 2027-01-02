#if DEBUG
import SwiftUI

/// Filled-in states for previews and screenshots.
/// Launch with `-demo` and optionally `-tab chats`, `-chat Maya`, `-match Maya`, `-profile Theo` or `-dark`.
extension AppState {
    static func demo(matched: Bool = true) -> AppState {
        let app = AppState(store: .inMemory)
        var user = UserProfile()
        user.name = "Alex"
        user.age = 28
        user.occupation = "Product designer"
        user.bio = "I notice typefaces on menus and I'm usually the one who suggests dessert."
        user.interests = ["Architecture", "Coffee", "Vinyl", "Ramen", "Books"]
        user.soulprint = Soulprint(0.9, 0.72, 0.62, 0.7, 0.58, 0.66)
        user.prompts = [
            PromptAnswer(question: "A perfect slow Sunday", answer: "Flea market, flat white, one good find."),
            PromptAnswer(question: "We'll get along if", answer: "You also read the plaque.")
        ]
        var state = AppSnapshot()
        state.isOnboarded = true
        state.user = user
        if matched {
            let now = Date()
            func at(_ minutes: Double) -> Date { now.addingTimeInterval(-minutes * 60) }
            let maya = MockDataProvider.people[0], sam = MockDataProvider.people[9], amara = MockDataProvider.people[2]
            state.decisions = [maya.id: .like, sam.id: .like, amara.id: .like]
            state.swipeOrder = [maya.id, sam.id, amara.id]
            state.conversations[maya.id] = Conversation(id: maya.id, matchedAt: at(2000), messages: [
                ChatMessage(sender: .them, content: maya.voice.opener, timestamp: at(96)),
                ChatMessage(sender: .me, content: "The old mint. It looks like it's keeping a secret.", timestamp: at(90), status: .read, reaction: "❤️"),
                ChatMessage(sender: .them, content: "You had me at buildings. I'll walk three blocks out of my way for a good staircase.", timestamp: at(12)),
                ChatMessage(sender: .them, content: maya.voice.dateIdea, timestamp: at(11))
            ], unread: 1)
            state.conversations[sam.id] = Conversation(id: sam.id, matchedAt: at(3000), messages: [
                ChatMessage(sender: .them, content: sam.voice.opener, timestamp: at(300)),
                ChatMessage(sender: .me, content: "A man on the bus telling his dog they can't afford a house.", timestamp: at(260), status: .read)
            ])
            state.conversations[amara.id] = Conversation(id: amara.id, matchedAt: at(30))
        }
        app.apply(state)
        return app
    }

    static func demoFromLaunchArguments() -> AppState? {
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-demo") else { return nil }
        func value(_ flag: String) -> String? {
            args.firstIndex(of: flag).flatMap { args.indices.contains($0 + 1) ? args[$0 + 1] : nil }
        }
        func person(_ flag: String) -> MatchProfile? { value(flag).flatMap { name in MockDataProvider.people.first { $0.name == name } } }
        let app = demo()
        if let tab = value("-tab").flatMap(AppTab.init) { app.selectedTab = tab }
        if args.contains("-dark") { app.appearance = .dark }
        app.openChatID = person("-chat")?.id
        app.celebration = person("-match")
        app.hero = person("-profile").map { HeroContext(person: $0, sourceID: "none") }
        return app
    }
}

#Preview("App") {
    RootView().environment(AppState.demo())
}

#Preview("Onboarding") {
    RootView().environment(AppState(store: .inMemory))
}

#Preview("Dark") {
    RootView().environment(AppState.demo()).preferredColorScheme(.dark)
}
#endif
