import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        ZStack {
            if app.isOnboarded {
                MainTabView().transition(.opacity)
            } else {
                OnboardingView().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: app.isOnboarded)
        .tint(AppColors.action)
        .preferredColorScheme(app.appearance == .system ? nil : app.appearance == .dark ? .dark : .light)
    }
}

struct MainTabView: View {
    @Environment(AppState.self) private var app
    @Namespace private var heroSpace

    var body: some View {
        @Bindable var app = app
        ZStack(alignment: .bottom) {
            AppColors.canvas.ignoresSafeArea()

            Group {
                switch app.selectedTab {
                case .discover: DiscoverView()
                case .matches: MatchListView()
                case .chats: ConversationsListView()
                case .coach: DatingCoachView()
                case .you: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity)

            if !app.hidesTabBar {
                FloatingTabBar(selectedTab: $app.selectedTab, unread: app.unreadCount, waiting: app.admirers.count)
                    .padding(.horizontal, Space.page)
                    .padding(.bottom, 2)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if let hero = app.hero {
                MatchDetailView(context: hero)
                    .id(hero.sourceID)
                    .zIndex(2)
                    .transition(.identity)
            }

            if let id = app.openChatID, let person = MockDataProvider.person(id) {
                AIChatView(person: person)
                    .id(id)
                    .zIndex(3)
                    .transition(.move(edge: .trailing))
            }

            if let person = app.celebration {
                MatchCelebrationModal(person: person)
                    .zIndex(4)
                    .transition(.opacity)
            }

            if let toast = app.toast {
                ToastView(toast: toast)
                    .zIndex(5)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .environment(\.heroNamespace, heroSpace)
        .animation(Motion.snappy, value: app.hidesTabBar)
    }
}

extension AppState {
    func openChat(_ person: MatchProfile) {
        withAnimation(Motion.settle) {
            openChatID = person.id
            toast = nil
        }
        markRead(person.id)
    }

    func closeChat() {
        withAnimation(Motion.settle) { openChatID = nil }
    }
}
