import SwiftUI

struct FloatingTabBar: View {
    @Environment(AppState.self) private var app
    @Binding var selectedTab: AppTab
    let unread: Int
    let waiting: Int
    @Namespace private var space

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    guard selectedTab != tab else { return }
                    Haptics.select()
                    withAnimation(Motion.bouncy) { selectedTab = tab }
                } label: {
                    VStack(spacing: 1) {
                        ZStack {
                            if selectedTab == tab {
                                SoulprintShape(app.user.soulprint, softness: 0.6)
                                    .fill(AppColors.petal)
                                    .frame(width: 42, height: 42)
                                    .matchedGeometryEffect(id: "tab", in: space)
                            }
                            icon(tab)
                                .frame(width: 42, height: 36)
                                .overlay(alignment: .topTrailing) { badge(tab) }
                        }
                        .frame(height: 40)
                        Text(tab.title)
                            .font(.system(size: 11, weight: selectedTab == tab ? .bold : .medium))
                            .foregroundStyle(selectedTab == tab ? AppColors.ink : AppColors.inkSoft)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle(scale: 0.9))
                .accessibilityLabel(tab.title)
                .accessibilityValue(accessibilityValue(tab))
                .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 68)
        .background {
            Capsule().fill(AppColors.surface)
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        }
    }

    @ViewBuilder
    private func icon(_ tab: AppTab) -> some View {
        let on = selectedTab == tab
        let tint = on ? AppColors.night : AppColors.inkSoft
        switch tab {
        case .discover: Image(systemName: on ? "rectangle.portrait.on.rectangle.portrait.angled.fill" : "rectangle.portrait.on.rectangle.portrait.angled").font(.system(size: 18, weight: .semibold)).foregroundStyle(tint)
        case .matches: Image(systemName: on ? "heart.fill" : "heart").font(.system(size: 19, weight: .semibold)).foregroundStyle(tint)
        case .chats: Image(systemName: on ? "bubble.fill" : "bubble").font(.system(size: 18, weight: .semibold)).foregroundStyle(tint)
        case .coach: SoulprintShape(Soulprint(0.95, 0.6, 0.8, 0.7, 0.9, 0.55)).fill(tint).frame(width: 23, height: 23)
        case .you: UserPortrait(focus: .face).frame(width: 28, height: 28).clipShape(Circle())
        }
    }

    @ViewBuilder
    private func badge(_ tab: AppTab) -> some View {
        let count = tab == .chats ? unread : tab == .matches ? waiting : 0
        if count > 0 {
            Text("\(count)")
                .font(.system(size: 11, weight: .heavy))
                .foregroundStyle(AppColors.night)
                .frame(minWidth: 17, minHeight: 17)
                .background(AppColors.poppy, in: Circle())
        }
    }

    private func accessibilityValue(_ tab: AppTab) -> String {
        switch tab {
        case .chats where unread > 0: "\(unread) unread"
        case .matches where waiting > 0: "\(waiting) people like you"
        default: ""
        }
    }
}
