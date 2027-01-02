import SwiftUI

struct DatingCoachView: View {
    @Environment(AppState.self) private var app
    @State private var model = DatingCoachViewModel()
    @FocusState private var focused: Bool

    private var person: MatchProfile? { app.coachPersonID.flatMap(MockDataProvider.person) }

    var body: some View {
        VStack(spacing: 0) {
            header
            session
            composer
        }
        .foregroundStyle(AppColors.ink)
        .onChange(of: focused) { app.hidesTabBar = focused }
        .onDisappear { app.hidesTabBar = false }
    }

    private var header: some View {
        HStack(spacing: 12) {
            LivingSoulprint(print: Soulprint(0.95, 0.6, 0.8, 0.7, 0.9, 0.55), color: AppColors.butter, speed: model.isBusy ? 5 : 1)
                .frame(width: 54, height: 54)
                .accessibilityHidden(true)
            Text("Coach").font(.poster(52)).accessibilityAddTraits(.isHeader)
            Spacer()
            if !app.coach.isEmpty {
                IconButton(icon: "square.and.pencil", label: "Start over") { model.clear(app) }
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, Space.page)
        .padding(.top, Space.s)
        .padding(.bottom, 12)
    }

    // MARK: Session

    private var session: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    if !app.matches.isEmpty { peoplePicker }
                    if app.coach.isEmpty {
                        opening
                    } else {
                        ForEach(app.coach) { message in
                            entry(message, isLast: message.id == app.coach.last?.id)
                                .transition(.opacity.combined(with: .offset(y: 16)))
                        }
                        if model.isThinking {
                            HStack(spacing: 10) {
                                TypingIndicator()
                                Text(person.map { "Reading your chat with \($0.name)" } ?? "Thinking it over")
                                    .font(.subheadline)
                                    .foregroundStyle(AppColors.inkSoft)
                            }
                            .frame(height: 30)
                        }
                    }
                    Color.clear.frame(height: 4).id("end")
                }
                .padding(.horizontal, Space.page)
                .padding(.top, 4)
            }
            .hideKeyboardBar()
            .onChange(of: app.coach.count) { toEnd(proxy) }
            .onChange(of: model.isThinking) { toEnd(proxy) }
            .onChange(of: model.streaming?.shown) { toEnd(proxy) }
            .onChange(of: focused) { toEnd(proxy) }
        }
    }

    private func toEnd(_ proxy: ScrollViewProxy) {
        guard !app.coach.isEmpty else { return }
        withAnimation(Motion.settle) { proxy.scrollTo("end", anchor: .bottom) }
    }

    /// Picking a match gives the coach that chat to work from.
    private var peoplePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(app.matches) { match in
                    let on = person == match
                    Button {
                        Haptics.select()
                        withAnimation(Motion.bouncy) { app.coachPersonID = on ? nil : match.id }
                    } label: {
                        HStack(spacing: 8) {
                            SoulAvatar(person: match, size: 36)
                            Text("About \(match.name)").font(.system(.subheadline, weight: .bold))
                        }
                        .foregroundStyle(on ? AppColors.onAction : AppColors.ink)
                        .padding(.leading, 6)
                        .padding(.trailing, 15)
                        .frame(height: 48)
                        .background(on ? AppColors.action : AppColors.surface, in: Capsule())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.horizontal, Space.page)
        }
        .padding(.horizontal, -Space.page)
    }

    private var opening: some View {
        let nudge = person.flatMap { p in app.conversation(p.id).map { CoachEngine.nudge(for: p, in: $0) } }
            ?? CoachEngine.nextMove(app.matches, conversation: app.conversation)
        return VStack(alignment: .leading, spacing: 20) {
            if let nudge {
                nudgeCard(nudge)
                    .id(nudge.title)
                    .transition(.scale(scale: 0.94).combined(with: .opacity))
                Text("Or ask me anything").font(.sectionTitle).padding(.top, 4)
            } else {
                Text(CoachEngine.greeting(for: app.user))
                    .font(.system(.title, weight: .heavy).width(.condensed))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
            FlowLayout {
                ForEach(CoachEngine.starters, id: \.self) { prompt in
                    TagPillView(title: prompt) { model.ask(prompt, app: app) }
                }
            }
        }
    }

    /// The coach speaks first: one person, one thing to do.
    private func nudgeCard(_ nudge: CoachNudge) -> some View {
        let palette = nudge.person.palette
        return VStack(alignment: .leading, spacing: 10) {
            Text(nudge.title)
                .font(.poster(42))
                .lineSpacing(-6)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
                .foregroundStyle(palette.letteringColor)
                .accessibilityAddTraits(.isHeader)
            Text(nudge.detail)
                .font(.body)
                .foregroundStyle(AppColors.chalk)
                .fixedSize(horizontal: false, vertical: true)
            if let ask = nudge.ask {
                Button {
                    withAnimation(Motion.bouncy) { app.coachPersonID = nudge.person.id }
                    model.ask(ask, app: app)
                } label: {
                    Text(ask)
                        .font(.action)
                        .foregroundStyle(AppColors.night)
                        .padding(.horizontal, 20)
                        .frame(height: 48)
                        .background(palette.popColor, in: Capsule())
                }
                .buttonStyle(PressStyle())
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 190, alignment: .leading)
        .padding(20)
        .padding(.trailing, 124)
        .background(alignment: .trailing) {
            PortraitView(spec: nudge.person.portrait, focus: .bust)
                .frame(width: 150)
                .clipShape(SlantCut())
                .shadow(color: .black.opacity(0.25), radius: 5, x: -2)
        }
        .paper(palette.groundColor)
        .clipShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
    }

    @ViewBuilder
    private func entry(_ message: CoachMessage, isLast: Bool) -> some View {
        if message.isFromUser {
            Text(message.text)
                .font(.body)
                .foregroundStyle(AppColors.onAction)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AppColors.action, in: UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: 22, bottomTrailingRadius: 6, topTrailingRadius: 22, style: .continuous))
                .padding(.leading, 50)
                .frame(maxWidth: .infinity, alignment: .trailing)
        } else {
            let isStreaming = model.streaming?.id == message.id
            VStack(alignment: .leading, spacing: 14) {
                Text(isStreaming ? model.streaming?.shown ?? "" : message.text)
                    .font(.body)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(message.text)
                if !isStreaming {
                    ForEach(Array(message.drafts.enumerated()), id: \.element.id) { i, draft in
                        draftCard(draft, personID: message.personID, color: [AppColors.petal, Color(hex: 0xBFE8DD), AppColors.butter][i % 3])
                    }
                    if isLast, !message.followUps.isEmpty {
                        FlowLayout {
                            ForEach(message.followUps, id: \.self) { q in TagPillView(title: q) { model.ask(q, app: app) } }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func draftCard(_ draft: CoachDraft, personID: UUID?, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(draft.label).font(.poster(24))
            Text(draft.text).font(.body).fixedSize(horizontal: false, vertical: true)
            if let personID, let person = MockDataProvider.person(personID), app.isMatched(person) {
                Button {
                    Haptics.success()
                    app.setDraft(draft.text, for: personID)
                    app.openChat(person)
                } label: {
                    Text("Use in chat")
                        .font(.system(.subheadline, weight: .bold))
                        .foregroundStyle(AppColors.chalk)
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .background(AppColors.night, in: Capsule())
                }
                .buttonStyle(PressStyle())
                .padding(.top, 4)
                .accessibilityHint("Puts this in your message field to \(person.name)")
            }
        }
        .foregroundStyle(AppColors.night)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .paper(color)
    }

    // MARK: Composer

    private var composer: some View {
        let isEmpty = model.text.trimmingCharacters(in: .whitespaces).isEmpty
        return HStack(alignment: .bottom, spacing: 0) {
            TextField("", text: $model.text, prompt: Text(person.map { "Ask about \($0.name)" } ?? "Ask the coach").foregroundStyle(AppColors.inkSoft), axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(1...4)
                .focused($focused)
                .padding(.leading, 20)
                .padding(.vertical, 15)
            Button { model.ask(app: app) } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundStyle(isEmpty ? AppColors.inkSoft : AppColors.onAction)
                    .frame(width: 42, height: 42)
                    .background(isEmpty ? AppColors.raised : AppColors.action, in: Circle())
            }
            .buttonStyle(PressStyle(scale: 0.8))
            .disabled(isEmpty || model.isBusy)
            .padding(5)
            .accessibilityLabel("Ask")
        }
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, app.hidesTabBar ? 8 : Space.tabBar + 4)
    }
}

/// A strip of paper cut at an angle down its left side.
private struct SlantCut: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.minX + 26, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}
