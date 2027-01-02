import SwiftUI

@main
struct SoulAIApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var app: AppState = {
        #if DEBUG
        if let demo = AppState.demoFromLaunchArguments() { return demo }
        #endif
        return AppState()
    }()

    var body: some Scene {
        WindowGroup {
            RootView().environment(app)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { app.saveNow() }
        }
    }
}
