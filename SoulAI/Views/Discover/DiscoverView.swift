import SwiftUI

struct DiscoverView: View {
    @Environment(AppState.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model = DiscoverViewModel()

    var body: some View {
        let deck = app.deck
        VStack(spacing: 10) {
            header
            ZStack {
                if model.phase == .loading {
                    LoadingPoster().transition(.opacity)
                } else if deck.isEmpty {
                    emptyDeck.transition(.opacity)
                } else {
                    cards(deck)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                if model.phase == .ready, let top = deck.first {
                    actions(top).offset(y: 16)
                }
            }
            .padding(.bottom, Space.tabBar + 22)
        }
        .padding(.horizontal, 14)
        .task { await model.load(pace: app.pace) }
        .sheet(isPresented: $model.showsFilters) { FilterSheet() }
    }

    // MARK: Header

    private var header: some View {
        HStack {
            Text("SoulAI")
                .font(.poster(38))
                .foregroundStyle(AppColors.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if app.canUndo {
                IconButton(icon: "arrow.uturn.backward", label: "Undo last swipe") { undo() }
                    .transition(.scale.combined(with: .opacity))
            }
            IconButton(icon: "slider.horizontal.3", label: "Filters", fill: app.filters == .standard ? AppColors.surface : AppColors.butter, tint: app.filters == .standard ? AppColors.ink : AppColors.night) {
                model.showsFilters = true
            }
        }
        .frame(height: 46)
        .padding(.horizontal, 6)
        .animation(Motion.snappy, value: app.canUndo)
    }

    // MARK: Cards

    private func cards(_ deck: [MatchProfile]) -> some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(deck.prefix(3).enumerated()).reversed(), id: \.element.id) { index, person in
                    card(person, index: index, height: geo.size.height)
                        .zIndex(Double(3 - index))
                }
            }
        }
    }

    @ViewBuilder
    private func card(_ person: MatchProfile, index: Int, height: CGFloat) -> some View {
        let isTop = index == 0
        // Cards behind rise as the top one is pulled away.
        let depth = Double(index) - (isTop ? 0 : model.pull)
        let offset = isTop ? model.offset : .zero
        let lean = isTop ? model.leaning : nil

        PosterView(
            person: person,
            parallax: reduceMotion ? .zero : CGSize(width: max(-16, min(16, offset.width * 0.07)), height: max(-10, min(10, offset.height * 0.05))),
            bottomInset: 58
        )
        .overlay(alignment: .topLeading) { FitBadge(person: person).padding(16) }
        .overlay { if isTop { SwipeStamp(decision: lean, progress: model.pull) } }
        .clipShape(RoundedRectangle(cornerRadius: Radius.poster, style: .continuous))
        .saturation(lean == .pass ? 1 - model.pull * 0.75 : 1)
        .heroSource("deck-\(person.id)", open: app.hero)
        .shadow(color: .black.opacity(isTop ? 0.2 : 0.1), radius: isTop ? 14 : 6, y: 6)
        .scaleEffect(1 - depth * 0.05)
        .offset(y: -depth * 15)
        .rotationEffect(.degrees(isTop || reduceMotion ? 0 : (index == 1 ? 2.2 : -2.2) * min(1, depth)))
        .offset(offset)
        .rotationEffect(isTop && !reduceMotion ? model.rotation : .zero, anchor: model.grip > 0 ? .bottom : .top)
        .onTapGesture { if isTop { open(person) } }
        .gesture(isTop ? swipe(person, height: height) : nil)
        .allowsHitTesting(isTop)
        .transition(.identity)
        .accessibilityHidden(!isTop)
        .accessibilityHint("Opens the full profile")
        .accessibilityAction(named: "Like") { commit(.like, person) }
        .accessibilityAction(named: "Pass") { commit(.pass, person) }
        .accessibilityAction(named: "Send a spark") { commit(.spark, person) }
    }

    private func swipe(_ person: MatchProfile, height: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { model.drag($0.translation, startY: $0.startLocation.y, height: height) }
            .onEnded { value in
                if let decision = model.release(predicted: value.predictedEndTranslation) {
                    commit(decision, person, predicted: value.predictedEndTranslation)
                }
            }
    }

    private func commit(_ decision: SwipeDecision, _ person: MatchProfile, predicted: CGSize = .zero) {
        model.throwCard(decision, predicted: predicted, pace: app.pace) {
            app.decide(decision, on: person)
        }
    }

    private func undo() {
        guard !model.isLeaving, let (_, decision) = app.undo() else { return }
        model.flyBack(from: decision)
    }

    private func open(_ person: MatchProfile) {
        guard !model.isLeaving, model.offset == .zero else { return }
        Haptics.tap()
        app.hero = HeroContext(person: person, sourceID: "deck-\(person.id)")
    }

    // MARK: Buttons

    private func actions(_ person: MatchProfile) -> some View {
        HStack(alignment: .center, spacing: 22) {
            CutoutButton(icon: "xmark", label: "Pass on \(person.name)", size: 62, fill: AppColors.chalk, tint: AppColors.night, turn: -8) { commit(.pass, person) }
                .scaleEffect(model.leaning == .pass ? 1 + model.pull * 0.25 : 1)
            CutoutButton(icon: "bolt.fill", label: "Send \(person.name) a spark", size: 52, fill: AppColors.butter, tint: AppColors.night, turn: 12) { commit(.spark, person) }
                .scaleEffect(model.leaning == .spark ? 1 + model.pull * 0.3 : 1)
            CutoutButton(icon: "heart.fill", label: "Like \(person.name)", size: 74, fill: AppColors.poppy, tint: AppColors.night, turn: 5) { commit(.like, person) }
                .scaleEffect(model.leaning == .like ? 1 + model.pull * 0.25 : 1)
        }
        .disabled(model.isLeaving)
    }

    // MARK: Empty

    private var emptyDeck: some View {
        let hidden = app.hiddenByFilters
        return EmptyStateView(
            art: app.user.soulprint,
            title: hidden > 0 ? "\(hidden) more outside your filters" : "That's everyone for now",
            message: hidden > 0 ? "Widen your distance, age or fit to see them." : "You can take a second look at people you passed on.",
            actionTitle: hidden > 0 ? "Show everyone" : "Look again"
        ) {
            withAnimation(Motion.settle) {
                if hidden > 0 { app.filters = .standard } else { app.revisitPasses() }
            }
        }
    }
}

/// The word that lands on a card as you pull it.
private struct SwipeStamp: View {
    let decision: SwipeDecision?
    let progress: Double

    var body: some View {
        ZStack {
            stamp(.like, "Yes", AppColors.poppy, Soulprint(0.9, 0.95, 0.85, 0.9, 1, 0.9), -12, .topLeading)
            stamp(.pass, "Pass", AppColors.chalk, Soulprint(0.5, 0.7, 0.5, 0.65, 0.5, 0.7), 12, .topTrailing)
            stamp(.spark, "Spark", AppColors.butter, Soulprint(1, 0.8, 1, 0.8, 1, 0.8), -5, .center)
        }
        .accessibilityHidden(true)
    }

    private func stamp(_ kind: SwipeDecision, _ word: String, _ color: Color, _ shape: Soulprint, _ angle: Double, _ alignment: Alignment) -> some View {
        let amount = decision == kind ? progress : 0
        let armed = amount >= 1
        return Text(word)
            .font(.poster(58))
            .foregroundStyle(AppColors.night)
            .frame(width: 176, height: 176)
            .background {
                SoulprintShape(shape, softness: 0.55)
                    .fill(color)
                    .rotationEffect(.degrees(armed ? 14 : 0))
                    .shadow(color: .black.opacity(0.25), radius: 5, y: 3)
            }
            .rotationEffect(.degrees(angle))
            .scaleEffect(armed ? 1.1 : 0.35 + amount * 0.55)
            .opacity(min(1, amount * 2.2))
            .animation(Motion.bouncy, value: armed)
            .padding(.top, alignment == .center ? 0 : 66)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
    }
}

/// Stand-in poster while the deck is being sorted.
private struct LoadingPoster: View {
    @Environment(AppState.self) private var app

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AppColors.raised
            LivingSoulprint(print: app.user.soulprint, color: AppColors.petal, speed: 2.4)
                .frame(width: 190, height: 190)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 150)
            VStack(alignment: .leading, spacing: 12) {
                RoundedRectangle(cornerRadius: 14).frame(width: 190, height: 74)
                RoundedRectangle(cornerRadius: 8).frame(width: 250, height: 20)
                RoundedRectangle(cornerRadius: 8).frame(width: 150, height: 16)
            }
            .foregroundStyle(AppColors.inkSoft.opacity(0.35))
            .shimmer()
            .padding(24)
            .padding(.top, 20)
            .padding(.bottom, 40)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PaperEdge().fill(AppColors.surface))
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.poster, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Finding people who fit you")
    }
}
