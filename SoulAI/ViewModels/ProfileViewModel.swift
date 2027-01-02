import SwiftUI
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    var tone: ReplyTone = .warm
    private(set) var isWriting = false
    var confirmsReset = false
    var sheet: Sheet?
    private var task: Task<Void, Never>?

    enum Sheet: String, Identifiable { case edit, shape; var id: String { rawValue } }

    /// Rewrites the bio, typing it out as it goes.
    func rewriteBio(_ app: AppState) {
        task?.cancel()
        Haptics.tap()
        withAnimation(Motion.snappy) { isWriting = true }
        let result = BioWriter.write(for: app.user, tone: tone)
        task = Task {
            try? await Task.sleep(for: .seconds(0.8 * app.pace))
            guard !Task.isCancelled else { return }
            withAnimation(Motion.settle) {
                app.user.bio = result
                isWriting = false
            }
            Haptics.success()
        }
    }
}
