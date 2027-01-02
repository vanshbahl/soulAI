import SwiftUI
import Observation

enum OnboardingStep: Int, CaseIterable {
    case welcome, basics, portrait, quiz, interests, intention, reveal
}

struct QuizQuestion: Identifiable, Sendable {
    struct Option: Sendable {
        let text: String
        let scene: SceneKind
        let shift: [Trait: Double]
    }
    let id: Int
    let prompt: String
    let options: [Option]

    static let all: [QuizQuestion] = [
        QuizQuestion(id: 0, prompt: "Friday, 9 p.m.", options: [
            .init(text: "Out, somewhere loud", scene: .record, shift: [.play: 0.25, .calm: -0.25, .drive: 0.1]),
            .init(text: "In, something simmering", scene: .ramen, shift: [.calm: 0.25, .warmth: 0.2])
        ]),
        QuizQuestion(id: 1, prompt: "First day in a new city", options: [
            .init(text: "I made a map", scene: .building, shift: [.drive: 0.3, .curiosity: 0.1]),
            .init(text: "I'll follow my nose", scene: .nightDrive, shift: [.curiosity: 0.3, .play: 0.15])
        ]),
        QuizQuestion(id: 2, prompt: "A friend is having a bad week", options: [
            .init(text: "I bring flowers", scene: .vase, shift: [.warmth: 0.35, .romance: 0.15]),
            .init(text: "I make them laugh", scene: .camera, shift: [.play: 0.3, .warmth: 0.1])
        ]),
        QuizQuestion(id: 3, prompt: "An empty afternoon", options: [
            .init(text: "Finish the project", scene: .books, shift: [.drive: 0.3, .curiosity: 0.1]),
            .init(text: "Do nothing, well", scene: .plants, shift: [.calm: 0.3, .drive: -0.2])
        ]),
        QuizQuestion(id: 4, prompt: "You like someone", options: [
            .init(text: "I tell them", scene: .wave, shift: [.romance: 0.4, .warmth: 0.1]),
            .init(text: "I let it build", scene: .hills, shift: [.romance: 0.05, .calm: 0.15, .curiosity: 0.1])
        ])
    ]
}

@MainActor
@Observable
final class OnboardingViewModel {
    var step: OnboardingStep = .welcome
    var goesForward = true
    var draft = UserProfile()
    var showMe: ShowMe = .everyone
    private(set) var answers: [Int: Int] = [:]
    private(set) var question = 0
    private(set) var isReading = true
    private(set) var readingLine = 0
    /// Set while the chosen card is highlighted, before the next question slides in.
    private(set) var isAdvancing = false

    static let readingLines = ["Reading your answers", "Cutting your shape", "Seeing who fits"]

    var canContinue: Bool {
        switch step {
        case .basics: !draft.name.trimmingCharacters(in: .whitespaces).isEmpty
        case .quiz: answers.count == QuizQuestion.all.count
        case .interests: draft.interests.count >= 3
        case .reveal: !isReading
        default: true
        }
    }

    /// 0 on the welcome screen, 1 at the reveal. The quiz moves it a little per answer.
    var progress: Double {
        let quiz = step == .quiz ? Double(answers.count) / Double(QuizQuestion.all.count) * 0.9 : 0
        return (Double(step.rawValue) + quiz) / Double(OnboardingStep.allCases.count - 1)
    }

    func next(pace: Double = 1) {
        guard canContinue, let next = OnboardingStep(rawValue: step.rawValue + 1) else { return }
        goesForward = true
        withAnimation(Motion.settle) { step = next }
        if next == .reveal { Task { await read(pace: pace) } }
    }

    func back() {
        goesForward = false
        if step == .quiz, question > 0 {
            withAnimation(Motion.settle) { question -= 1 }
        } else if let previous = OnboardingStep(rawValue: step.rawValue - 1) {
            withAnimation(Motion.settle) { step = previous }
        }
    }

    func answer(_ option: Int, pace: Double = 1) {
        guard !isAdvancing else { return }
        isAdvancing = true
        Haptics.select()
        withAnimation(Motion.morph) {
            answers[question] = option
            draft.soulprint = Self.soulprint(from: answers)
        }
        Task {
            try? await Task.sleep(for: .seconds(0.55 * pace))
            isAdvancing = false
            goesForward = true
            if question < QuizQuestion.all.count - 1 {
                withAnimation(Motion.settle) { question += 1 }
            } else {
                next(pace: pace)
            }
        }
    }

    func toggle(_ interest: String) {
        if let i = draft.interests.firstIndex(of: interest) { draft.interests.remove(at: i) } else { draft.interests.append(interest) }
    }

    static func soulprint(from answers: [Int: Int]) -> Soulprint {
        var result = Soulprint(0.45, 0.45, 0.4, 0.45, 0.4, 0.4)
        for (question, option) in answers.sorted(by: { $0.key < $1.key }) {
            for (trait, amount) in QuizQuestion.all[question].options[option].shift { result[trait] += amount }
        }
        return result
    }

    private func read(pace: Double) async {
        isReading = true
        for line in Self.readingLines.indices {
            withAnimation(Motion.settle) { readingLine = line }
            try? await Task.sleep(for: .seconds(0.9 * pace))
        }
        draft.name = draft.name.trimmingCharacters(in: .whitespaces)
        draft.bio = BioWriter.write(for: draft, tone: .warm)
        Haptics.success()
        withAnimation(Motion.morph) { isReading = false }
    }
}
