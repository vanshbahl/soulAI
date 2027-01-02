import SwiftUI
import Observation

/// Drives the writing helper in a chat. Suggests replies, or rewrites whatever is already typed.
@MainActor
@Observable
final class AIChatViewModel {
    let person: MatchProfile
    var text = ""
    private(set) var showsHelp = false
    private(set) var isThinking = false
    private(set) var suggestions: [ReplySuggestion] = []
    private(set) var isRewrite = false
    private var task: Task<Void, Never>?

    init(person: MatchProfile) { self.person = person }

    func toggleHelp(_ app: AppState) {
        showsHelp ? closeHelp() : refresh(app)
    }

    func refresh(_ app: AppState) {
        task?.cancel()
        let draft = text.trimmingCharacters(in: .whitespacesAndNewlines)
        isRewrite = !draft.isEmpty
        withAnimation(Motion.settle) { showsHelp = true; isThinking = true }
        task = Task {
            try? await Task.sleep(for: .seconds(0.85 * app.pace))
            guard !Task.isCancelled else { return }
            suggestions = isRewrite
                ? ReplyTone.allCases.map { ReplySuggestion(tone: $0, text: ReplyEngine.rewrite(draft, tone: $0)) }
                : ReplyEngine.suggestions(for: app.conversation(person.id)?.messages ?? [], person: person, user: app.user)
            withAnimation(Motion.settle) { isThinking = false }
        }
    }

    func closeHelp() {
        task?.cancel()
        withAnimation(Motion.settle) { showsHelp = false; isThinking = false }
    }

    func use(_ suggestion: ReplySuggestion) {
        Haptics.select()
        text = suggestion.text
        closeHelp()
    }

    func send(_ app: AppState) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        Haptics.tap()
        withAnimation(Motion.bouncy) { app.send(text, to: person.id) }
        text = ""
        closeHelp()
    }
}
