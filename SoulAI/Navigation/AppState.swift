import SwiftUI
import Observation

enum AppTab: String, CaseIterable, Identifiable {
    case discover, matches, chats, coach, you
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

/// A profile being opened from a card or tile, and where to fly it back to.
struct HeroContext: Equatable {
    let person: MatchProfile
    let sourceID: String
}

struct Toast: Equatable {
    let person: MatchProfile
    let text: String
}

@MainActor
@Observable
final class AppState {
    // MARK: Saved state
    private(set) var isOnboarded = false
    var user = UserProfile() { didSet { scheduleSave() } }
    var filters = DiscoverFilters() { didSet { scheduleSave() } }
    var appearance = Appearance.system { didSet { scheduleSave() } }
    private(set) var decisions: [UUID: SwipeDecision] = [:]
    private(set) var swipeOrder: [UUID] = []
    private(set) var conversations: [UUID: Conversation] = [:]
    var coach: [CoachMessage] = [] { didSet { scheduleSave() } }
    private(set) var photo: Image?

    // MARK: What's on screen
    var selectedTab: AppTab = .discover
    var hero: HeroContext?
    var openChatID: UUID?
    var celebration: MatchProfile?
    var toast: Toast?
    var hidesTabBar = false
    var coachPersonID: UUID?
    private(set) var typing: Set<UUID> = []

    /// Multiplies every simulated delay. Tests set it near zero.
    @ObservationIgnored var pace = 1.0
    @ObservationIgnored private let store: PersistenceStore
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var replyTasks: [UUID: Task<Void, Never>] = [:]

    init(store: PersistenceStore = PersistenceStore()) {
        self.store = store
        if let saved = store.load() { apply(saved) }
        photo = store.loadPhoto().flatMap(ImageData.image)
    }

    // MARK: People

    /// Everyone not yet decided on who passes the filters, best fit first.
    var deck: [MatchProfile] {
        MockDataProvider.people
            .filter { decisions[$0.id] == nil && passesFilters($0) }
            .map { ($0, score($0)) }
            .sorted { $0.1 > $1.1 }
            .map(\.0)
    }

    var hiddenByFilters: Int {
        MockDataProvider.people.filter { decisions[$0.id] == nil && !passesFilters($0) }.count
    }

    /// People who already said yes and are waiting on you.
    var admirers: [MatchProfile] {
        MockDataProvider.people.filter { $0.likesYou && decisions[$0.id] == nil }
    }

    /// Likes that haven't been returned yet.
    var waiting: [MatchProfile] {
        swipeOrder.reversed().compactMap { id in
            guard let decision = decisions[id], decision != .pass, conversations[id] == nil else { return nil }
            return MockDataProvider.person(id)
        }
    }

    var matches: [MatchProfile] {
        conversations.values.sorted { $0.matchedAt > $1.matchedAt }.compactMap { MockDataProvider.person($0.id) }
    }

    var unreadCount: Int { conversations.values.reduce(0) { $0 + $1.unread } }
    var canUndo: Bool { swipeOrder.last.map { conversations[$0] == nil } ?? false }

    func score(_ person: MatchProfile) -> Int { CompatibilityEngine.score(user, person) }
    func isMatched(_ person: MatchProfile) -> Bool { conversations[person.id] != nil }

    private func passesFilters(_ person: MatchProfile) -> Bool {
        filters.showMe.includes(person.gender)
            && Double(person.distanceMiles) <= filters.maxDistance
            && Double(person.age) >= filters.minAge && Double(person.age) <= filters.maxAge
            && Double(score(person)) >= filters.minFit
    }

    // MARK: Swiping

    /// Records a decision. A like on someone who already likes you opens the match moment.
    func decide(_ decision: SwipeDecision, on person: MatchProfile, comment: String? = nil, about quoted: String? = nil) {
        guard decisions[person.id] == nil else { return }
        decisions[person.id] = decision
        swipeOrder.append(person.id)
        defer { scheduleSave() }
        guard decision != .pass else { return }

        if person.likesYou {
            startMatch(person)
            if let comment { send(comment, to: person.id, quoted: quoted) }
            celebration = person
        } else if decision == .spark || comment != nil {
            // A spark or a comment stands out enough to get noticed.
            Task { [weak self] in
                guard let self else { return }
                try? await Task.sleep(for: .seconds(9 * pace))
                guard decisions[person.id] == decision, conversations[person.id] == nil else { return }
                startMatch(person)
                if let comment { send(comment, to: person.id, quoted: quoted) }
                show(Toast(person: person, text: "\(person.name) likes you back"))
            }
        }
    }

    /// Takes back the last swipe, unless it already became a match.
    @discardableResult
    func undo() -> (MatchProfile, SwipeDecision)? {
        guard canUndo, let id = swipeOrder.popLast(), let decision = decisions.removeValue(forKey: id) else { return nil }
        scheduleSave()
        return MockDataProvider.person(id).map { ($0, decision) }
    }

    /// Gives passed people another chance. Likes and matches stay.
    func revisitPasses() {
        let passed = decisions.filter { $0.value == .pass }.map(\.key)
        passed.forEach { decisions[$0] = nil }
        swipeOrder.removeAll(where: passed.contains)
        scheduleSave()
    }

    private func startMatch(_ person: MatchProfile) {
        guard conversations[person.id] == nil else { return }
        conversations[person.id] = Conversation(id: person.id)
        if person.writesFirst {
            replyTasks[person.id] = Task { [weak self] in
                guard let self else { return }
                try? await Task.sleep(for: .seconds(14 * pace))
                guard !Task.isCancelled, conversations[person.id]?.messages.isEmpty == true else { return }
                await deliver([person.voice.opener], from: person)
            }
        }
    }

    // MARK: Chat

    func conversation(_ id: UUID) -> Conversation? { conversations[id] }

    func setDraft(_ text: String, for id: UUID) {
        guard conversations[id]?.draft != text else { return }
        conversations[id]?.draft = text
        scheduleSave()
    }

    func markRead(_ id: UUID) {
        guard conversations[id]?.unread ?? 0 > 0 else { return }
        conversations[id]?.unread = 0
        scheduleSave()
    }

    func react(_ emoji: String?, to messageID: UUID, in id: UUID) {
        guard let i = conversations[id]?.messages.firstIndex(where: { $0.id == messageID }) else { return }
        conversations[id]?.messages[i].reaction = emoji
        scheduleSave()
    }

    func send(_ text: String, to id: UUID, quoted: String? = nil) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, conversations[id] != nil, let person = MockDataProvider.person(id) else { return }
        let message = ChatMessage(sender: .me, content: text, quoted: quoted)
        conversations[id]?.messages.append(message)
        conversations[id]?.draft = ""
        scheduleSave()

        // A second message before they answer restarts their thinking, like it would with a person.
        replyTasks[id]?.cancel()
        typing.remove(id)
        replyTasks[id] = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(for: .seconds(0.5 * pace))
            guard !Task.isCancelled else { return }
            setStatus(.delivered, in: id)
            try? await Task.sleep(for: .seconds(0.9 * pace))
            guard !Task.isCancelled else { return }
            setStatus(.read, in: id)
            let reply = ReplyEngine.reply(to: text, from: person, history: conversations[id]?.messages ?? [])
            if ReplyEngine.intent(of: text, for: person) == .compliment || text.count > 90 {
                react("❤️", to: message.id, in: id)
            }
            await deliver(reply, from: person)
        }
    }

    private func setStatus(_ status: ChatMessage.Status, in id: UUID) {
        guard let messages = conversations[id]?.messages else { return }
        for i in messages.indices where messages[i].sender == .me && messages[i].status != .read {
            conversations[id]?.messages[i].status = status
        }
    }

    private func deliver(_ lines: [String], from person: MatchProfile) async {
        let id = person.id
        for line in lines {
            try? await Task.sleep(for: .seconds(0.45 * pace))
            guard !Task.isCancelled, conversations[id] != nil else { return }
            typing.insert(id)
            try? await Task.sleep(for: .seconds(min(3.2, 0.7 + Double(line.count) * 0.028) * pace))
            guard !Task.isCancelled, conversations[id] != nil else { return }
            typing.remove(id)
            conversations[id]?.messages.append(ChatMessage(sender: .them, content: line))
            if openChatID == id {
                Haptics.messageIn()
            } else {
                conversations[id]?.unread += 1
                show(Toast(person: person, text: line))
            }
            scheduleSave()
        }
    }

    func unmatch(_ id: UUID) {
        replyTasks[id]?.cancel()
        typing.remove(id)
        conversations[id] = nil
        decisions[id] = .pass
        if openChatID == id { openChatID = nil }
        if coachPersonID == id { coachPersonID = nil }
        scheduleSave()
    }

    private func show(_ toast: Toast) {
        guard celebration == nil else { return }
        Haptics.messageIn()
        withAnimation(Motion.settle) { self.toast = toast }
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(3.5))
            guard let self, self.toast == toast else { return }
            withAnimation(Motion.settle) { self.toast = nil }
        }
    }

    // MARK: Account

    func completeOnboarding(_ profile: UserProfile, showMe: ShowMe) {
        user = profile
        filters.showMe = showMe
        isOnboarded = true
        selectedTab = .discover
        saveNow()
    }

    func setPhoto(_ data: Data?) {
        let small = data.flatMap { ImageData.downscaled($0, maxPixels: 900) }
        photo = small.flatMap(ImageData.image)
        store.savePhoto(small)
    }

    /// Erases everything on this phone and returns to the welcome screen.
    func reset() {
        replyTasks.values.forEach { $0.cancel() }
        replyTasks = [:]
        typing = []
        photo = nil
        hero = nil; openChatID = nil; celebration = nil; toast = nil; coachPersonID = nil
        apply(AppSnapshot())
        saveTask?.cancel()
        store.clear()
    }

    // MARK: Saving

    var snapshot: AppSnapshot {
        AppSnapshot(isOnboarded: isOnboarded, user: user, decisions: decisions, swipeOrder: swipeOrder, conversations: conversations, coach: coach, filters: filters, appearance: appearance)
    }

    func apply(_ s: AppSnapshot) {
        isOnboarded = s.isOnboarded
        user = s.user
        decisions = s.decisions
        swipeOrder = s.swipeOrder
        conversations = s.conversations
        coach = s.coach
        filters = s.filters
        appearance = s.appearance
    }

    func saveNow() {
        saveTask?.cancel()
        store.save(snapshot)
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(0.4))
            guard !Task.isCancelled, let self else { return }
            store.save(snapshot)
        }
    }
}
