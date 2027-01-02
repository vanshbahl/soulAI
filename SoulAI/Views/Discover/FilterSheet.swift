import SwiftUI

struct FilterSheet: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var filters = DiscoverFilters()

    private var count: Int {
        MockDataProvider.people.filter {
            app.decisions[$0.id] == nil && filters.showMe.includes($0.gender)
                && Double($0.distanceMiles) <= filters.maxDistance
                && Double($0.age) >= filters.minAge && Double($0.age) <= filters.maxAge
                && Double(app.score($0)) >= filters.minFit
        }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            HStack {
                Text("Who you'll see").font(.screenTitle)
                Spacer()
                Button("Reset") { withAnimation(Motion.snappy) { filters = .standard } }
                    .font(.system(.subheadline, weight: .bold))
                    .foregroundStyle(AppColors.inkSoft)
                    .buttonStyle(.plain)
                    .disabled(filters == .standard)
                    .opacity(filters == .standard ? 0.4 : 1)
            }
            HStack(spacing: Space.s) {
                ForEach(ShowMe.allCases) { option in
                    TagPillView(title: option.title, isSelected: filters.showMe == option) { filters.showMe = option }
                }
            }
            row("Distance", "Within \(Int(filters.maxDistance)) miles") {
                Slider(value: $filters.maxDistance, in: 2...30, step: 1)
            }
            row("Age", "\(Int(filters.minAge)) to \(Int(filters.maxAge))") {
                HStack(spacing: Space.m) {
                    Slider(value: Binding(get: { filters.minAge }, set: { filters.minAge = min($0, filters.maxAge - 1) }), in: 18...59, step: 1)
                        .accessibilityLabel("Youngest")
                    Slider(value: Binding(get: { filters.maxAge }, set: { filters.maxAge = max($0, filters.minAge + 1) }), in: 19...60, step: 1)
                        .accessibilityLabel("Oldest")
                }
            }
            row("Fit", filters.minFit <= 50 ? "Any" : "\(Int(filters.minFit)) and up") {
                Slider(value: $filters.minFit, in: 50...95, step: 5)
            }
            Spacer(minLength: 0)
            SoulButton(title: count == 1 ? "Show 1 person" : "Show \(count) people") {
                withAnimation(Motion.settle) { app.filters = filters }
                dismiss()
            }
            .contentTransition(.numericText())
        }
        .foregroundStyle(AppColors.ink)
        .tint(AppColors.poppy)
        .padding(Space.l)
        .padding(.top, Space.s)
        .background(AppColors.canvas.ignoresSafeArea())
        .presentationDetents([.height(560)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(34)
        .onAppear { filters = app.filters }
    }

    private func row(_ title: String, _ value: String, @ViewBuilder control: () -> some View) -> some View {
        VStack(spacing: Space.s) {
            HStack {
                Text(title).font(.rowTitle)
                Spacer()
                Text(value).font(.subheadline).foregroundStyle(AppColors.inkSoft).monospacedDigit()
            }
            control().accessibilityLabel(title).accessibilityValue(value)
        }
    }
}
