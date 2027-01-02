import SwiftUI

struct MatchListView: View {
    @Environment(AppState.self) private var app
    @State private var model = MatchViewModel()

    var body: some View {
        let matches = model.sorted(app.matches, score: app.score)
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.l) {
                HStack {
                    Text("Matches").font(.poster(52)).accessibilityAddTraits(.isHeader)
                    Spacer()
                    if matches.count > 1 { sortMenu }
                }
                .padding(.horizontal, Space.page)

                if !app.admirers.isEmpty { admirers }

                if matches.isEmpty {
                    EmptyStateView(
                        art: app.user.soulprint,
                        title: "No matches yet",
                        message: app.admirers.isEmpty ? "When someone you like likes you back, they'll be here." : "You've got a head start. The people above already said yes.",
                        actionTitle: "Go to Discover"
                    ) { withAnimation(Motion.bouncy) { app.selectedTab = .discover } }
                    .padding(.top, Space.l)
                } else {
                    grid(matches)
                }

                if !app.waiting.isEmpty { waiting }
            }
            .padding(.top, Space.s)
            .padding(.bottom, Space.tabBar + Space.l)
        }
        .foregroundStyle(AppColors.ink)
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort", selection: $model.sort.animation(Motion.settle)) {
                ForEach(MatchSort.allCases) { Text($0.title).tag($0) }
            }
        } label: {
            HStack(spacing: 5) {
                Text(model.sort.title)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 11, weight: .bold))
            }
            .font(.system(.subheadline, weight: .bold))
            .foregroundStyle(AppColors.ink)
            .padding(.horizontal, 15)
            .frame(height: 44)
            .background(AppColors.surface, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Sort by \(model.sort.title)")
    }

    /// People who already like you. Tap to see the whole profile and answer.
    private var admirers: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(app.admirers.count == 1 ? "1 person likes you" : "\(app.admirers.count) people like you").font(.sectionTitle)
                Text("Like them back and it's a match.").font(.subheadline)
            }
            .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(app.admirers) { person in
                        Button { open(person, "admirer") } label: {
                            PortraitView(spec: person.portrait, focus: .bust)
                                .frame(width: 112, height: 138)
                                .overlay(alignment: .bottomLeading) {
                                    Text(person.name)
                                        .font(.poster(28))
                                        .foregroundStyle(person.palette.letteringColor)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 5)
                                        .background(person.palette.groundColor, in: UnevenRoundedRectangle(topTrailingRadius: 16, style: .continuous))
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                .heroSource("admirer-\(person.id)", open: app.hero)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("\(person.name) likes you")
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .foregroundStyle(AppColors.night)
        .padding(.vertical, 20)
        .background(AppColors.petal)
        .clipShape(RoundedRectangle(cornerRadius: Radius.panel, style: .continuous))
        .padding(.horizontal, 14)
    }

    /// Two columns of uneven tiles, like posters pasted on a wall.
    private func grid(_ matches: [MatchProfile]) -> some View {
        let heights: [CGFloat] = [258, 214, 236, 262]
        // Each tile goes on top of whichever column is shorter.
        var columns: [[(person: MatchProfile, height: CGFloat)]] = [[], []]
        for (i, person) in matches.enumerated() {
            let filled = columns.map { $0.reduce(0) { $0 + $1.height } }
            columns[filled[0] <= filled[1] ? 0 : 1].append((person, heights[i % heights.count]))
        }
        return HStack(alignment: .top, spacing: 12) {
            ForEach(0..<2, id: \.self) { column in
                VStack(spacing: 12) {
                    ForEach(columns[column], id: \.person.id) { tile($0.person, height: $0.height) }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 14)
    }

    private func tile(_ person: MatchProfile, height: CGFloat) -> some View {
        Button { open(person, "grid") } label: {
            PortraitView(spec: person.portrait, focus: .poster)
                .frame(height: height - 46)
                .frame(height: height, alignment: .top)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .bottomLeading) {
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text(person.name).font(.poster(40)).lineLimit(1).minimumScaleFactor(0.7)
                        Text("\(person.age)").font(.poster(20)).foregroundStyle(person.palette.popColor)
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(person.palette.letteringColor)
                    .padding(.horizontal, 14)
                    .padding(.top, 24)
                    .padding(.bottom, 8)
                    .background(PaperEdge().fill(person.palette.groundColor))
                }
                .overlay(alignment: .topLeading) { FitBadge(person: person, compact: true).padding(10) }
                .overlay(alignment: .topTrailing) {
                    if app.conversation(person.id)?.isNew == true {
                        Text("New")
                            .font(.system(.caption, weight: .heavy))
                            .foregroundStyle(AppColors.night)
                            .padding(.horizontal, 9)
                            .frame(height: 26)
                            .background(AppColors.poppy, in: Capsule())
                            .padding(12)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .heroSource("grid-\(person.id)", open: app.hero)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(person.name), \(person.age), \(person.occupation), \(app.score(person)) fit")
    }

    private var waiting: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Waiting to hear back").font(.sectionTitle)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(app.waiting) { person in
                        Button { open(person, "waiting") } label: {
                            VStack(spacing: 6) {
                                SoulAvatar(person: person, size: 72).opacity(0.75)
                                Text(person.name).font(.system(.footnote, weight: .semibold))
                            }
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
        }
        .padding(.horizontal, Space.page)
    }

    private func open(_ person: MatchProfile, _ source: String) {
        Haptics.tap()
        app.hero = HeroContext(person: person, sourceID: "\(source)-\(person.id)")
    }
}
