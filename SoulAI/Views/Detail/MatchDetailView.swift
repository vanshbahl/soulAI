import SwiftUI

/// The full profile. Grows out of whichever card or tile was tapped and folds back into it.
struct MatchDetailView: View {
    @Environment(AppState.self) private var app
    @Environment(\.heroNamespace) private var namespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let context: HeroContext
    @State private var isOpen = false
    @State private var showsContent = false
    @State private var overscroll: CGFloat = 0
    @State private var isClosing = false
    @State private var replyTarget: ReplyTarget?

    struct ReplyTarget: Identifiable {
        let quoted: String
        let suggestion: String
        var id: String { quoted }
    }

    private var person: MatchProfile { context.person }
    private var analysis: MatchAnalysis { CompatibilityEngine.analyze(app.user, person) }

    var body: some View {
        GeometryReader { screen in
            ZStack(alignment: .topLeading) {
                Color.clear
                    .heroTarget("full-\(context.sourceID)", in: namespace)
                page(screen)
                    .clipShape(RoundedRectangle(cornerRadius: isOpen ? 0 : Radius.poster, style: .continuous))
                    .heroFollower(isOpen ? "full-\(context.sourceID)" : context.sourceID, in: namespace)
            }
            .ignoresSafeArea()
        }
        .overlay(alignment: .bottom) { if showsContent { bottomBar.transition(.move(edge: .bottom).combined(with: .opacity)) } }
        .overlay(alignment: .topTrailing) {
            if showsContent {
                IconButton(icon: "chevron.down", label: "Close profile", fill: AppColors.ink, tint: AppColors.canvas) { close() }
                    .padding(.trailing, Space.m)
                    .padding(.top, 4)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .accessibilityAction(.escape) { close() }
        .onAppear {
            withAnimation(reduceMotion ? .easeOut(duration: 0.2) : Motion.hero) { isOpen = true }
            withAnimation(Motion.settle.delay(0.18)) { showsContent = true }
        }
        .sheet(item: $replyTarget) { target in
            CommentSheet(person: person, quoted: target.quoted, suggestion: target.suggestion) { text in
                replyTarget = nil
                if app.isMatched(person) {
                    app.send(text, to: person.id, quoted: target.quoted)
                    close { app.openChat(person) }
                } else {
                    close { app.decide(.like, on: person, comment: text, about: target.quoted) }
                }
            }
        }
    }

    private func close(then action: (() -> Void)? = nil) {
        guard !isClosing else { return }
        isClosing = true
        withAnimation(.easeOut(duration: 0.15)) { showsContent = false }
        withAnimation(reduceMotion ? .easeOut(duration: 0.2) : Motion.hero) {
            isOpen = false
        } completion: {
            app.hero = nil
            action?()
        }
    }

    // MARK: Page

    private func page(_ screen: GeometryProxy) -> some View {
        GeometryReader { geo in
            let headerHeight = isOpen ? (screen.size.height + screen.safeAreaInsets.top) * 0.79 : geo.size.height
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    PosterView(person: person, bottomInset: isOpen ? 26 : 58)
                        .overlay(alignment: .topLeading) {
                            FitBadge(person: person)
                                .padding(16)
                                .padding(.top, isOpen ? screen.safeAreaInsets.top - 12 : 0)
                        }
                        .frame(height: headerHeight + max(0, overscroll))
                        .offset(y: -max(0, overscroll))
                        .padding(.bottom, -max(0, overscroll))
                    details
                        .opacity(showsContent ? 1 : 0)
                }
                .background {
                    GeometryReader { inner in
                        Color.clear.preference(key: ScrollOffsetKey.self, value: inner.frame(in: .named("profile")).minY)
                    }
                }
            }
            .coordinateSpace(name: "profile")
            .scrollDisabled(!isOpen)
            .onPreferenceChange(ScrollOffsetKey.self) { value in
                MainActor.assumeIsolated {
                    overscroll = value
                    // Pulling the page down past the top puts it back where it came from.
                    if value > 96, showsContent { Haptics.threshold(); close() }
                }
            }
        }
        .background(AppColors.canvas)
    }

    private var details: some View {
        let analysis = analysis
        return VStack(alignment: .leading, spacing: 14) {
            FitPanel(person: person, analysis: analysis)
            prompt(person.prompts[0], color: AppColors.petal)
            moment(person.moments[0])
            about
            if person.prompts.count > 1 { prompt(person.prompts[1], color: AppColors.butter) }
            if person.moments.count > 1 { moment(person.moments[1]) }
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
        .padding(.bottom, 130)
        .foregroundStyle(AppColors.ink)
    }

    private func prompt(_ item: PromptAnswer, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(item.question).font(.system(.subheadline, weight: .semibold)).opacity(0.75)
            Text(item.answer)
                .font(.system(.title, weight: .heavy).width(.condensed))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(AppColors.night)
        .padding(22)
        .padding(.bottom, 44)
        .paper(color)
        .overlay(alignment: .bottomTrailing) { replyButton(quoted: item.answer, suggestion: "I need the story behind this.") }
    }

    private func moment(_ item: Moment) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SceneView(kind: item.scene, back: Color(hex: person.portrait.backdrop), a: person.palette.groundColor, b: Color(hex: person.portrait.top == person.portrait.backdrop ? person.portrait.shapeA : person.portrait.top), c: person.palette.popColor)
                .frame(height: 230)
            Text(item.caption)
                .font(.rowTitle)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.trailing, 64)
                .padding(18)
        }
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
        .overlay(alignment: .bottomTrailing) { replyButton(quoted: item.caption, suggestion: "Okay, how did this start?", fill: AppColors.ink, tint: AppColors.canvas) }
    }

    private func replyButton(quoted: String, suggestion: String, fill: Color = AppColors.night, tint: Color = AppColors.petal) -> some View {
        CutoutButton(icon: app.isMatched(person) ? "bubble.fill" : "heart.fill", label: "Reply to “\(quoted)”", size: 54, fill: fill, tint: tint, turn: 10) {
            Haptics.tap()
            replyTarget = ReplyTarget(quoted: quoted, suggestion: suggestion)
        }
        .padding(14)
        .opacity(app.decisions[person.id] == nil || app.isMatched(person) ? 1 : 0)
    }

    private var about: some View {
        let shared = Set(CompatibilityEngine.sharedInterests(app.user, person))
        return VStack(alignment: .leading, spacing: 14) {
            Text("Into").font(.sectionTitle)
            FlowLayout {
                ForEach(person.interests, id: \.self) { TagPillView(title: $0, isShared: shared.contains($0)) }
            }
            if !shared.isEmpty {
                Text("Yellow means you're into it too.").font(.footnote).foregroundStyle(AppColors.inkSoft)
            }
            Text("Looking for").font(.sectionTitle).padding(.top, 6)
            Text(person.intention.title).font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
    }

    // MARK: Bottom bar

    @ViewBuilder
    private var bottomBar: some View {
        Group {
            if app.isMatched(person) {
                SoulButton(title: "Message \(person.name)", icon: "bubble.fill") { close { app.openChat(person) } }
            } else if app.decisions[person.id] != nil {
                Text("You liked \(person.name). We'll tell you if it's mutual.")
                    .font(.system(.subheadline, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AppColors.ink)
                    .padding(.horizontal, 22)
                    .frame(minHeight: 52)
                    .background(AppColors.surface, in: Capsule())
            } else {
                HStack(spacing: 24) {
                    CutoutButton(icon: "xmark", label: "Pass on \(person.name)", size: 62, fill: AppColors.chalk, tint: AppColors.night, turn: -8) { Haptics.pass(); close { app.decide(.pass, on: person) } }
                    CutoutButton(icon: "bolt.fill", label: "Send \(person.name) a spark", size: 52, fill: AppColors.butter, tint: AppColors.night, turn: 12) { Haptics.like(); close { app.decide(.spark, on: person) } }
                    CutoutButton(icon: "heart.fill", label: "Like \(person.name)", size: 74, fill: AppColors.poppy, tint: AppColors.night, turn: 5) { Haptics.like(); close { app.decide(.like, on: person) } }
                }
            }
        }
        .padding(.horizontal, Space.page)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .padding(.top, 30)
        .background {
            LinearGradient(stops: [.init(color: AppColors.canvas.opacity(0), location: 0), .init(color: AppColors.canvas.opacity(0.92), location: 0.5), .init(color: AppColors.canvas, location: 1)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
    }
}

private struct ScrollOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

private extension View {
    @ViewBuilder
    func heroTarget(_ id: String, in namespace: Namespace.ID?) -> some View {
        if let namespace { matchedGeometryEffect(id: id, in: namespace, isSource: true) } else { self }
    }

    @ViewBuilder
    func heroFollower(_ id: String, in namespace: Namespace.ID?) -> some View {
        if let namespace { matchedGeometryEffect(id: id, in: namespace, isSource: false) } else { self }
    }
}

/// Why this score: both soulprints overlaid, then each trait side by side.
struct FitPanel: View {
    @Environment(AppState.self) private var app
    let person: MatchProfile
    let analysis: MatchAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 18) {
                FitMark(mine: app.user.soulprint, theirs: person.soulprint)
                    .frame(width: 124)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(analysis.score) fit").font(.poster(44))
                    HStack(spacing: 12) {
                        key("You", AppColors.petal)
                        key(person.name, AppColors.butter)
                    }
                    key("Overlap", AppColors.poppy)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.headline).font(.sectionTitle)
                Text(analysis.reason).font(.body).opacity(0.85)
            }
            VStack(spacing: 11) {
                ForEach(analysis.traits) { TraitRow(fit: $0, name: person.name) }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Where you differ").font(.rowTitle)
                Text(analysis.stretch).font(.body).opacity(0.85)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(AppColors.chalk)
        .padding(22)
        .paper(AppColors.bottle)
    }

    private func key(_ text: String, _ color: Color) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(text).font(.system(.footnote, weight: .medium))
        }
    }
}

private struct TraitRow: View {
    let fit: MatchAnalysis.TraitFit
    let name: String

    var body: some View {
        HStack(spacing: 12) {
            Text(fit.trait.name)
                .font(.system(.subheadline, weight: .semibold))
                .frame(width: 78, alignment: .leading)
            GeometryReader { geo in
                let w = geo.size.width - 14
                let a = w * min(fit.mine, fit.theirs), b = w * max(fit.mine, fit.theirs)
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.16)).frame(height: 4)
                    Capsule().fill(AppColors.poppy).frame(width: b - a + 14, height: 4).offset(x: a)
                    Circle().fill(AppColors.butter).frame(width: 14, height: 14).offset(x: w * fit.theirs)
                    Circle().fill(AppColors.petal).frame(width: 14, height: 14).offset(x: w * fit.mine)
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 16)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(fit.trait.name): you \(Int(fit.mine * 100)), \(name) \(Int(fit.theirs * 100))")
    }
}

/// Like one specific thing, with a note.
struct CommentSheet: View {
    @Environment(AppState.self) private var app
    let person: MatchProfile
    let quoted: String
    let suggestion: String
    let onSend: (String) -> Void
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Space.m) {
            Text("“\(quoted)”")
                .font(.sectionTitle)
                .foregroundStyle(AppColors.night)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .paper(AppColors.petal)
            TextField("Say something to \(person.name)", text: $text, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.body)
                .lineLimit(2...4)
                .focused($focused)
                .padding(16)
                .paper(AppColors.surface, radius: Radius.field)
            if text.isEmpty {
                TagPillView(title: suggestion) { text = suggestion }
            }
            Spacer(minLength: 0)
            SoulButton(title: app.isMatched(person) ? "Send message" : "Send like with note", icon: app.isMatched(person) ? "paperplane.fill" : "heart.fill", kind: app.isMatched(person) ? .primary : .yes) { onSend(text) }
                .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .foregroundStyle(AppColors.ink)
        .padding(Space.l)
        .padding(.top, Space.s)
        .background(AppColors.canvas.ignoresSafeArea())
        .presentationDetents([.height(390)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(34)
        .onAppear { focused = true }
    }
}
