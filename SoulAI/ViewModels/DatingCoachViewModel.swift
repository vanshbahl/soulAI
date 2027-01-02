import SwiftUI
import Observation

@MainActor
@Observable
final class DatingCoachViewModel {
    var text = ""
    private(set) var isThinking = false
    /// The answer being written out right now, revealed word by word.
    private(set) var streaming: (id: UUID, shown: String)?
    private var task: Task<Void, Never>?

    var isBusy: Bool { isThinking || streaming != nil }

    func ask(_ question: String? = nil, app: AppState) {
        let question = (question ?? text).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isBusy else { return }
        Haptics.tap()
        text = ""
        if let named = CoachEngine.mentioned(in: question, among: app.matches) { app.coachPersonID = named.id }
        let person = app.coachPersonID.flatMap(MockDataProvider.person)
        withAnimation(Motion.settle) {
            app.coach.append(CoachMessage(isFromUser: true, text: question, personID: person?.id))
            isThinking = true
        }
        task = Task {
            try? await Task.sleep(for: .seconds(1.1 * app.pace))
            let reply = CoachEngine.answer(question, about: person, conversation: person.flatMap { app.conversation($0.id) }, user: app.user)
            let message = CoachMessage(isFromUser: false, text: reply.text, drafts: reply.drafts, followUps: reply.followUps, personID: person?.id)
            guard !Task.isCancelled else { return }
            streaming = (message.id, "")
            withAnimation(Motion.settle) {
                isThinking = false
                app.coach.append(message)
            }
            var shown = ""
            for word in reply.text.split(separator: " ", omittingEmptySubsequences: false) {
                shown += (shown.isEmpty ? "" : " ") + word
                streaming = (message.id, shown)
                try? await Task.sleep(for: .seconds(0.035 * app.pace))
                guard !Task.isCancelled else { break }
            }
            Haptics.messageIn()
            withAnimation(Motion.settle) { streaming = nil }
        }
    }

    func clear(_ app: AppState) {
        task?.cancel()
        streaming = nil
        isThinking = false
        withAnimation(Motion.settle) { app.coach = [] }
    }
}
