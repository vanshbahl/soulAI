import SwiftUI

struct AIChatView: View {
    @Environment(AppState.self) private var app
    @State private var model: AIChatViewModel
    @State private var dragX: CGFloat = 0
    @State private var reactingTo: UUID?
    @State private var confirmsUnmatch = false
    @FocusState private var focused: Bool
    let person: MatchProfile

    init(person: MatchProfile) {
        self.person = person
        _model = State(initialValue: AIChatViewModel(person: person))
    }

    private var messages: [ChatMessage] { app.conversation(person.id)?.messages ?? [] }
    private var isTyping: Bool { app.typing.contains(person.id) }

    var body: some View {
        VStack(spacing: 0) {
            header
            thread
            composer
        }
        .background(AppColors.canvas.ignoresSafeArea())
        .offset(x: dragX)
        .overlay(alignment: .leading) { backSwipe }
        .foregroundStyle(AppColors.ink)
        .onAppear {
            model.text = app.conversation(person.id)?.draft ?? ""
            app.markRead(person.id)
        }
        .onChange(of: model.text) { _, text in app.setDraft(text, for: person.id) }
        .accessibilityAction(.escape) { app.closeChat() }
        .confirmationDialog("Unmatch \(person.name)?", isPresented: $confirmsUnmatch, titleVisibility: .visible) {
            Button("Unmatch", role: .destructive) { withAnimation(Motion.settle) { app.unmatch(person.id) } }
        } message: {
            Text("This deletes the chat for good.")
        }
    }

    /// Drag from the left edge to go back, like a pushed screen.
    private var backSwipe: some View {
        Color.clear
            .frame(width: 22)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 8, coordinateSpace: .global)
                    .onChanged { dragX = max(0, $0.translation.width) }
                    .onEnded { value in
                        if value.predictedEndTranslation.width > 180 {
                            app.closeChat()
                        } else {
                            withAnimation(Motion.settle) { dragX = 0 }
                        }
                    }
            )
            .accessibilityHidden(true)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 10) {
            IconButton(icon: "chevron.left", label: "Back", fill: .clear) { focused = false; app.closeChat() }
            Button {
                focused = false
                app.hero = nil
                profileFromChat()
            } label: {
                HStack(spacing: 10) {
                    SoulAvatar(person: person, size: 46)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(person.name).font(.poster(27))
                        Text(isTyping ? "Writing back" : person.isOnline ? "Here now" : "Here earlier today")
                            .font(.footnote)
                            .foregroundStyle(AppColors.inkSoft)
                            .contentTransition(.opacity)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Opens \(person.name)'s profile")
            Spacer()
            Menu {
                Button("Ask the coach", systemImage: "questionmark.bubble") { askCoach() }
                Button("See profile", systemImage: "person.crop.rectangle") { profileFromChat() }
                Button("Unmatch", systemImage: "hand.raised", role: .destructive) { confirmsUnmatch = true }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(AppColors.ink)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("More")
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
        .background(AppColors.canvas)
        .overlay(alignment: .bottom) { Rectangle().fill(AppColors.hairline).frame(height: 1) }
    }

    private func profileFromChat() {
        app.closeChat()
        app.hero = HeroContext(person: person, sourceID: "none")
    }

    private func askCoach() {
        app.coachPersonID = person.id
        app.selectedTab = .coach
        app.closeChat()
    }

    // MARK: Thread

    private var thread: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    intro
                    ForEach(Array(messages.enumerated()), id: \.element.id) { i, message in
                        let previous = i > 0 ? messages[i - 1] : nil
                        let next = i + 1 < messages.count ? messages[i + 1] : nil
                        if needsStamp(message, after: previous) {
                            Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(AppColors.inkSoft)
                                .padding(.vertical, 12)
                        }
                        MessageBubble(
                            message: message, person: person,
                            endsGroup: next?.sender != message.sender,
                            showsStatus: message.sender == .me && next == nil,
                            isReacting: reactingTo == message.id,
                            onHold: { Haptics.threshold(); withAnimation(Motion.bouncy) { reactingTo = reactingTo == message.id ? nil : message.id } },
                            onReact: { emoji in
                                Haptics.select()
                                withAnimation(Motion.bouncy) { app.react(emoji, to: message.id, in: person.id); reactingTo = nil }
                            }
                        )
                        .id(message.id)
                        .zIndex(reactingTo == message.id ? 1 : 0)
                        .padding(.top, previous?.sender == message.sender ? 3 : 12)
                        .transition(.asymmetric(
                            insertion: .scale(scale: 0.6, anchor: message.sender == .me ? .bottomTrailing : .bottomLeading).combined(with: .opacity).combined(with: .offset(y: 18)),
                            removal: .opacity))
                    }
                    if isTyping {
                        HStack {
                            TypingIndicator()
                                .frame(width: 66, height: 42)
                                .background(AppColors.surface, in: Capsule())
                            Spacer()
                        }
                        .padding(.top, 10)
                        .transition(.scale(scale: 0.5, anchor: .bottomLeading).combined(with: .opacity))
                    }
                    Color.clear.frame(height: 14).id("end")
                }
                .padding(.horizontal, 14)
                .animation(Motion.bouncy, value: messages.count)
                .animation(Motion.bouncy, value: isTyping)
            }
            .defaultScrollAnchor(.bottom)
            .hideKeyboardBar()
            .onTapGesture {
                focused = false
                withAnimation(Motion.snappy) { reactingTo = nil }
            }
            .onChange(of: messages.count) { toEnd(proxy); app.markRead(person.id) }
            .onChange(of: isTyping) { toEnd(proxy) }
            .onChange(of: focused) { toEnd(proxy) }
            .onChange(of: model.showsHelp) { toEnd(proxy) }
        }
    }

    private func toEnd(_ proxy: ScrollViewProxy) {
        withAnimation(Motion.settle) { proxy.scrollTo("end", anchor: .bottom) }
    }

    private func needsStamp(_ message: ChatMessage, after previous: ChatMessage?) -> Bool {
        guard let previous else { return true }
        return message.timestamp.timeIntervalSince(previous.timestamp) > 1800
    }

    private var intro: some View {
        let analysis = CompatibilityEngine.analyze(app.user, person)
        return VStack(spacing: 10) {
            FitMark(mine: app.user.soulprint, theirs: person.soulprint).frame(width: 104)
            Text(analysis.headline).font(.sectionTitle)
            Text(analysis.shared.isEmpty ? "You matched with \(person.name)." : "You're both into \(analysis.shared.prefix(2).joined(separator: " and ").lowercased()).")
                .font(.subheadline)
                .foregroundStyle(AppColors.inkSoft)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 26)
        .padding(.bottom, 10)
    }

    // MARK: Composer

    private var composer: some View {
        let isEmpty = model.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return VStack(spacing: 10) {
            if model.showsHelp { helpPanel.transition(.move(edge: .bottom).combined(with: .opacity)) }
            HStack(alignment: .bottom, spacing: 8) {
                Button {
                    Haptics.tap()
                    model.toggleHelp(app)
                } label: {
                    LivingSoulprint(print: Soulprint(0.95, 0.6, 0.8, 0.7, 0.9, 0.55), color: AppColors.night, speed: model.isThinking ? 5 : 1)
                        .frame(width: 25, height: 25)
                        .frame(width: 48, height: 48)
                        .background(AppColors.butter, in: Circle())
                }
                .buttonStyle(PressStyle(scale: 0.85))
                .accessibilityLabel(model.showsHelp ? "Close writing help" : isEmpty ? "Help me reply" : "Reword my message")

                HStack(alignment: .bottom, spacing: 0) {
                    TextField("", text: $model.text, prompt: Text("Message \(person.name)").foregroundStyle(AppColors.inkSoft), axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(1...5)
                        .focused($focused)
                        .padding(.leading, 18)
                        .padding(.vertical, 13)
                    Button { model.send(app) } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 17, weight: .heavy))
                            .foregroundStyle(isEmpty ? AppColors.inkSoft : AppColors.onAction)
                            .frame(width: 40, height: 40)
                            .background(isEmpty ? AppColors.raised : AppColors.action, in: Circle())
                            .scaleEffect(isEmpty ? 0.88 : 1)
                            .animation(Motion.bouncy, value: isEmpty)
                    }
                    .buttonStyle(PressStyle(scale: 0.8))
                    .disabled(isEmpty)
                    .padding(4)
                    .accessibilityLabel("Send")
                }
                .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
            .padding(.horizontal, 12)
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(AppColors.canvas.ignoresSafeArea())
    }

    private var helpPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(model.isRewrite ? "Your message, three ways" : "Three ways to answer")
                    .font(.rowTitle)
                Spacer()
                IconButton(icon: "xmark", label: "Close", fill: .clear) { model.closeHelp() }
            }
            .frame(height: 32)
            .padding(.leading, 18)
            .padding(.trailing, 8)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    if model.isThinking {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(AppColors.raised)
                                .frame(width: 236, height: 128)
                                .shimmer()
                        }
                    } else {
                        ForEach(Array(model.suggestions.enumerated()), id: \.element) { i, suggestion in
                            Button { model.use(suggestion); focused = true } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(suggestion.tone.title).font(.poster(24))
                                    Text(suggestion.text)
                                        .font(.subheadline)
                                        .multilineTextAlignment(.leading)
                                        .minimumScaleFactor(0.85)
                                    Spacer(minLength: 0)
                                }
                                .foregroundStyle(AppColors.night)
                                .padding(16)
                                .frame(width: 236, height: 128, alignment: .topLeading)
                                .paper([AppColors.petal, AppColors.butter, Color(hex: 0xBFE8DD)][i % 3], radius: 22)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityHint("Puts this in the message field so you can edit it")
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            .accessibilityLabel(model.isThinking ? "Writing suggestions" : "Suggestions")
        }
    }
}

private struct MessageBubble: View {
    let message: ChatMessage
    let person: MatchProfile
    let endsGroup: Bool
    let showsStatus: Bool
    let isReacting: Bool
    let onHold: () -> Void
    let onReact: (String?) -> Void

    private var isMine: Bool { message.sender == .me }

    var body: some View {
        VStack(alignment: isMine ? .trailing : .leading, spacing: 4) {
            if let quoted = message.quoted {
                Text("“\(quoted)”")
                    .font(.system(.footnote, weight: .medium))
                    .foregroundStyle(AppColors.inkSoft)
                    .lineLimit(2)
                    .padding(.horizontal, 10)
            }
            Text(message.content)
                .font(.body)
                .foregroundStyle(isMine ? AppColors.onAction : AppColors.ink)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isMine ? AppColors.action : AppColors.surface, in: shape)
                .contentShape(shape)
                .onTapGesture(count: 2) { onReact(message.reaction == nil ? "❤️" : nil) }
                .onLongPressGesture(minimumDuration: 0.3, perform: onHold)
                .overlay(alignment: isMine ? .bottomLeading : .bottomTrailing) {
                    if let reaction = message.reaction {
                        Text(reaction)
                            .font(.system(size: 14))
                            .frame(width: 28, height: 28)
                            .background(AppColors.raised, in: Circle())
                            .overlay(Circle().stroke(AppColors.canvas, lineWidth: 2))
                            .offset(x: isMine ? -14 : 14, y: 10)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .overlay(alignment: isMine ? .topTrailing : .topLeading) {
                    if isReacting { reactionBar.fixedSize().offset(y: -50).transition(.scale(scale: 0.4, anchor: isMine ? .bottomTrailing : .bottomLeading).combined(with: .opacity)) }
                }
                .padding(.bottom, message.reaction == nil ? 0 : 10)
            if showsStatus {
                Text(message.status == .read ? "Read" : message.status == .delivered ? "Delivered" : "Sent")
                    .font(.caption)
                    .foregroundStyle(AppColors.inkSoft)
                    .padding(.trailing, 6)
                    .contentTransition(.opacity)
            }
        }
        .padding(isMine ? .leading : .trailing, 58)
        .frame(maxWidth: .infinity, alignment: isMine ? .trailing : .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(isMine ? "You" : person.name): \(message.content)\(message.reaction.map { ", reaction \($0)" } ?? "")")
        .accessibilityAction(named: "Love") { onReact("❤️") }
    }

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: 22,
            bottomLeadingRadius: !isMine && endsGroup ? 6 : 22,
            bottomTrailingRadius: isMine && endsGroup ? 6 : 22,
            topTrailingRadius: 22,
            style: .continuous
        )
    }

    private var reactionBar: some View {
        HStack(spacing: 2) {
            ForEach(["❤️", "😂", "😮", "🔥", "👏"], id: \.self) { emoji in
                Button { onReact(message.reaction == emoji ? nil : emoji) } label: {
                    Text(emoji).font(.system(size: 24)).frame(width: 42, height: 42)
                        .background(message.reaction == emoji ? AppColors.raised : .clear, in: Circle())
                }
                .buttonStyle(PressStyle(scale: 0.75))
            }
        }
        .padding(3)
        .background(AppColors.surface, in: Capsule())
        .shadow(color: .black.opacity(0.22), radius: 10, y: 4)
    }
}
