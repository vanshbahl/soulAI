import SwiftUI

struct ConversationsListView: View {
    @Environment(AppState.self) private var app
    @State private var unmatching: MatchProfile?

    private var threads: [(Conversation, MatchProfile)] {
        app.conversations.values.sorted { $0.lastActivity > $1.lastActivity }
            .compactMap { c in MockDataProvider.person(c.id).map { (c, $0) } }
    }

    var body: some View {
        let new = threads.filter { $0.0.isNew }
        let active = threads.filter { !$0.0.isNew }
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.l) {
                Text("Chats").font(.poster(52)).accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, Space.page)
                if threads.isEmpty {
                    EmptyStateView(
                        art: app.user.soulprint,
                        title: "Nobody to text yet",
                        message: "Chats open when you match. Like someone whose answers make you want to write back.",
                        actionTitle: "Find someone"
                    ) { withAnimation(Motion.bouncy) { app.selectedTab = .discover } }
                    .padding(.top, 70)
                }
                if !new.isEmpty { newMatches(new.map(\.1)) }
                if !active.isEmpty {
                    LazyVStack(spacing: 4) {
                        ForEach(active, id: \.0.id) { conversation, person in row(conversation, person) }
                    }
                    .padding(.horizontal, 10)
                }
            }
            .padding(.top, Space.s)
            .padding(.bottom, Space.tabBar + Space.l)
        }
        .foregroundStyle(AppColors.ink)
        .confirmationDialog("Unmatch \(unmatching?.name ?? "")?", isPresented: Binding(get: { unmatching != nil }, set: { if !$0 { unmatching = nil } }), titleVisibility: .visible, presenting: unmatching) { person in
            Button("Unmatch", role: .destructive) { withAnimation(Motion.settle) { app.unmatch(person.id) } }
        } message: { _ in
            Text("This deletes the chat for good.")
        }
    }

    private func newMatches(_ people: [MatchProfile]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Say hello").font(.sectionTitle).padding(.horizontal, Space.page)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(people) { person in
                        Button { app.openChat(person) } label: {
                            VStack(spacing: 6) {
                                SoulAvatar(person: person, size: 84)
                                    .background {
                                        SoulprintShape(person.soulprint, softness: 0.66)
                                            .stroke(AppColors.poppy, lineWidth: 7)
                                    }
                                Text(person.name).font(.system(.subheadline, weight: .bold))
                            }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("New match, \(person.name)")
                    }
                }
                .padding(.horizontal, Space.page)
                .padding(.vertical, 4)
            }
        }
    }

    private func row(_ conversation: Conversation, _ person: MatchProfile) -> some View {
        let isTyping = app.typing.contains(person.id)
        return Button { app.openChat(person) } label: {
            HStack(spacing: 14) {
                SoulAvatar(person: person, size: 66, showsPresence: true)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(person.name).font(.rowTitle)
                        Spacer()
                        Text(conversation.lastActivity.chatStamp)
                            .font(.footnote)
                            .foregroundStyle(AppColors.inkSoft)
                    }
                    HStack(alignment: .top, spacing: 10) {
                        if isTyping {
                            TypingIndicator().frame(height: 22)
                        } else {
                            Text(preview(conversation))
                                .font(.system(.subheadline, weight: conversation.unread > 0 ? .semibold : .regular))
                                .foregroundStyle(conversation.unread > 0 ? AppColors.ink : AppColors.inkSoft)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        if conversation.unread > 0 {
                            SoulprintShape(Soulprint(0.8, 0.6, 0.8, 0.6, 0.8, 0.6), softness: 0.5)
                                .fill(AppColors.poppy)
                                .frame(width: 15, height: 15)
                                .padding(.top, 2)
                        } else if conversation.isMyTurn {
                            Text("Your turn")
                                .font(.system(.caption, weight: .bold))
                                .foregroundStyle(AppColors.night)
                                .padding(.horizontal, 9)
                                .frame(height: 24)
                                .background(AppColors.butter, in: Capsule())
                        }
                    }
                }
            }
            .padding(12)
            .background(conversation.unread > 0 ? AppColors.surface : .clear, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .contextMenu {
            Button("See profile", systemImage: "person.crop.rectangle") { app.hero = HeroContext(person: person, sourceID: "none") }
            Button("Ask the coach", systemImage: "questionmark.bubble") {
                app.coachPersonID = person.id
                withAnimation(Motion.bouncy) { app.selectedTab = .coach }
            }
            Button("Unmatch", systemImage: "hand.raised", role: .destructive) { unmatching = person }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(conversation.unread > 0 ? "Unread" : "")
    }

    private func preview(_ conversation: Conversation) -> String {
        if !conversation.draft.isEmpty { return "Draft: \(conversation.draft)" }
        guard let last = conversation.messages.last else { return "" }
        return last.sender == .me ? "You: \(last.content)" : last.content
    }
}

extension Date {
    /// "now", "12m", "3h", then a weekday.
    var chatStamp: String {
        let seconds = Date().timeIntervalSince(self)
        if seconds < 60 { return "now" }
        if seconds < 3600 { return "\(Int(seconds / 60))m" }
        if seconds < 86_400 { return "\(Int(seconds / 3600))h" }
        return formatted(seconds < 604_800 ? .dateTime.weekday(.abbreviated) : .dateTime.day().month(.abbreviated))
    }
}
