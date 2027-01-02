import PhotosUI
import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var app
    @State private var model = OnboardingViewModel()
    @State private var photoItem: PhotosPickerItem?
    @FocusState private var nameFocused: Bool

    var body: some View {
        ZStack {
            (model.step == .welcome ? AppColors.petal : AppColors.canvas).ignoresSafeArea()
            VStack(spacing: 0) {
                if model.step != .welcome { topBar }
                Group {
                    switch model.step {
                    case .welcome: WelcomeStep()
                    case .basics: basics
                    case .portrait: portrait
                    case .quiz: quiz
                    case .interests: interests
                    case .intention: intention
                    case .reveal: RevealStep(model: model)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .transition(slide)
                .id(model.step)

                if model.step != .quiz { footer }
            }
        }
        .foregroundStyle(AppColors.ink)
    }

    private var slide: AnyTransition {
        .asymmetric(
            insertion: .offset(x: model.goesForward ? 90 : -90).combined(with: .opacity),
            removal: .offset(x: model.goesForward ? -90 : 90).combined(with: .opacity)
        )
    }

    // MARK: Chrome

    /// The user's own shape sits at the top and changes with every answer.
    private var topBar: some View {
        HStack(spacing: 12) {
            IconButton(icon: "chevron.left", label: "Back", fill: AppColors.surface) { nameFocused = false; model.back() }
            GeometryReader { geo in
                let x = max(0, geo.size.width - 40) * model.progress
                ZStack(alignment: .leading) {
                    Capsule().fill(AppColors.raised).frame(height: 6)
                    Capsule().fill(AppColors.poppy).frame(width: x + 20, height: 6)
                    SoulprintShape(model.draft.soulprint)
                        .fill(AppColors.poppy)
                        .frame(width: 40, height: 40)
                        .rotationEffect(.degrees(model.progress * 300))
                        .offset(x: x)
                }
                .frame(maxHeight: .infinity)
            }
            .frame(height: 44)
            .accessibilityElement()
            .accessibilityLabel("Step \(model.step.rawValue) of \(OnboardingStep.allCases.count - 1)")
        }
        .padding(.horizontal, Space.page)
        .padding(.top, 6)
        .padding(.bottom, Space.l)
    }

    private var footer: some View {
        VStack(spacing: 10) {
            SoulButton(title: buttonTitle, kind: model.step == .reveal ? .yes : .primary) {
                nameFocused = false
                if model.step == .reveal {
                    app.completeOnboarding(model.draft, showMe: model.showMe)
                } else {
                    model.next(pace: app.pace)
                }
            }
            .disabled(!model.canContinue)
            .animation(Motion.snappy, value: model.canContinue)
            if model.step == .welcome {
                Text("You need to be 18 or over.").font(.footnote).foregroundStyle(AppColors.night.opacity(0.75))
            }
        }
        // The welcome screen keeps its paper colors in both appearances.
        .environment(\.colorScheme, .light, when: model.step == .welcome)
        .padding(.horizontal, Space.page)
        .padding(.vertical, 10)
    }

    private var buttonTitle: String {
        switch model.step {
        case .welcome: "Make your shape"
        case .interests where model.draft.interests.count < 3: "Pick \(3 - model.draft.interests.count) more"
        case .intention: "See my shape"
        case .reveal: "Meet them"
        default: "Continue"
        }
    }

    private func heading(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.poster(54))
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(detail).font(.body).foregroundStyle(AppColors.inkSoft)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Steps

    private var basics: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.l) {
                heading("First, hello", "This is what people see on your profile.")
                TextField("", text: $model.draft.name, prompt: Text("First name").foregroundStyle(AppColors.inkSoft.opacity(0.6)))
                    .textFieldStyle(.plain)
                    .font(.poster(44))
                    .focused($nameFocused)
                    .submitLabel(.done)
                    .padding(.horizontal, 20)
                    .frame(height: 80)
                    .paper()
                    .accessibilityLabel("First name")
                TextField("", text: $model.draft.occupation, prompt: Text("What do you do? (optional)").foregroundStyle(AppColors.inkSoft))
                    .textFieldStyle(.plain)
                    .font(.body)
                    .submitLabel(.done)
                    .padding(.horizontal, 20)
                    .frame(height: 58)
                    .paper(radius: 20)
                    .accessibilityLabel("What you do")
                VStack(spacing: 6) {
                    HStack {
                        IconButton(icon: "minus", label: "Younger", fill: AppColors.raised) { model.draft.age = max(18, model.draft.age - 1) }
                        Spacer()
                        Text("\(model.draft.age)")
                            .font(.poster(72))
                            .contentTransition(.numericText(value: Double(model.draft.age)))
                            .animation(Motion.snappy, value: model.draft.age)
                            .accessibilityLabel("\(model.draft.age) years old")
                        Spacer()
                        IconButton(icon: "plus", label: "Older", fill: AppColors.raised) { model.draft.age = min(80, model.draft.age + 1) }
                    }
                    Slider(value: Binding(get: { Double(model.draft.age) }, set: { model.draft.age = Int($0) }), in: 18...80, step: 1)
                        .tint(AppColors.poppy)
                        .accessibilityLabel("Age")
                }
                .padding(18)
                .paper()
            }
            .padding(.horizontal, Space.page)
        }
        .hideKeyboardBar()
    }

    private var portrait: some View {
        let hasPhoto = app.photo != nil
        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.l) {
                heading("Your portrait", "Add a photo, or borrow a face for now.")
                HStack(spacing: 14) {
                    Group {
                        if let photo = app.photo { Color.clear.overlay { photo.resizable().scaledToFill() }.clipped() }
                        else { PortraitView(spec: model.draft.portrait, focus: .bust) }
                    }
                    .frame(height: 250)
                    .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                    VStack(alignment: .leading, spacing: 10) {
                        Text(model.draft.displayName).font(.poster(44)).lineLimit(1).minimumScaleFactor(0.5)
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label(hasPhoto ? "Change photo" : "Add photo", systemImage: "photo")
                                .font(.system(.subheadline, weight: .bold))
                                .foregroundStyle(AppColors.onAction)
                                .padding(.horizontal, 16)
                                .frame(height: 46)
                                .background(AppColors.action, in: Capsule())
                        }
                        .buttonStyle(PressStyle())
                        Text("Stays on this phone.").font(.footnote).foregroundStyle(AppColors.inkSoft)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                    ForEach(Array(MockDataProvider.userPortraits.enumerated()), id: \.offset) { i, spec in
                        let on = app.photo == nil && model.draft.portrait == spec
                        Button {
                            Haptics.select()
                            withAnimation(Motion.bouncy) {
                                app.setPhoto(nil)
                                photoItem = nil
                                model.draft.portrait = spec
                            }
                        } label: {
                            PortraitView(spec: spec, focus: .face)
                                .aspectRatio(1, contentMode: .fit)
                                .clipShape(SoulprintShape(Soulprint(0.8, 0.5, 0.8, 0.5, 0.8, 0.5), softness: on ? 0.45 : 0.95))
                                .scaleEffect(on ? 1.06 : 0.92)
                                .padding(4)
                                .background { if on { SoulprintShape(Soulprint(0.8, 0.5, 0.8, 0.5, 0.8, 0.5), softness: 0.45).stroke(AppColors.poppy, lineWidth: 8) } }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Portrait \(i + 1)")
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
            .padding(.horizontal, Space.page)
        }
        .onChange(of: photoItem) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self) else { return }
                withAnimation(Motion.settle) { app.setPhoto(data) }
            }
        }
    }

    private var quiz: some View {
        let item = QuizQuestion.all[model.question]
        let ready = !model.answers.isEmpty
        return VStack(spacing: Space.m) {
            LivingSoulprint(print: model.draft.soulprint, color: AppColors.poppy)
                .frame(height: 168)
                .opacity(ready ? 1 : 0.55)
                .accessibilityLabel("Your shape so far")
            VStack(spacing: Space.m) {
                Text(item.prompt)
                    .font(.poster(46))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, minHeight: 104)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 12) {
                    ForEach(Array(item.options.enumerated()), id: \.offset) { i, option in
                        quizCard(option, index: i, question: item.id)
                    }
                }
                .layoutPriority(1)
            }
            .id(item.id)
            .transition(slide)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Space.page)
    }

    private func quizCard(_ option: QuizQuestion.Option, index: Int, question: Int) -> some View {
        let chosen = model.answers[question] == index
        let colors: (Color, Color, Color, Color) = index == 0
            ? (AppColors.butter, AppColors.bottle, AppColors.poppy, AppColors.petal)
            : (AppColors.petal, AppColors.cobalt, AppColors.poppy, AppColors.butter)
        return Button { model.answer(index, pace: app.pace) } label: {
            VStack(spacing: 0) {
                SceneView(kind: option.scene, back: colors.0, a: colors.1, b: colors.2, c: colors.3)
                    .frame(minHeight: 150, maxHeight: 290)
                Text(option.text)
                    .font(.system(.title3, weight: .heavy).width(.condensed))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(chosen ? AppColors.onAction : AppColors.ink)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: 92)
                    .background(chosen ? AppColors.action : AppColors.surface)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .rotationEffect(.degrees(chosen ? (index == 0 ? -3 : 3) : 0))
            .scaleEffect(chosen ? 1.03 : 1)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private var interests: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.l) {
                heading("What are you into?", "Pick three or more. Shared ones raise your fit.")
                FlowLayout(spacing: 9) {
                    ForEach(Interests.all, id: \.self) { interest in
                        TagPillView(title: interest, isSelected: model.draft.interests.contains(interest)) { model.toggle(interest) }
                    }
                }
            }
            .padding(.horizontal, Space.page)
            .padding(.bottom, Space.m)
        }
    }

    private var intention: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: Space.l) {
                heading("What would be great?", "Shown on your profile, so nobody has to guess.")
                VStack(spacing: 10) {
                    ForEach(DatingIntention.allCases) { option in
                        let on = model.draft.intention == option
                        Button {
                            Haptics.select()
                            withAnimation(Motion.bouncy) { model.draft.intention = option }
                        } label: {
                            HStack(spacing: 14) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(option.title).font(.rowTitle)
                                    Text(option.detail).font(.subheadline).opacity(0.8)
                                }
                                Spacer(minLength: 0)
                                SoulprintShape(on ? Soulprint(0.9, 0.9, 0.9, 0.9, 0.9, 0.9) : Soulprint(0.1, 0.1, 0.1, 0.1, 0.1, 0.1), softness: on ? 0 : 0.9)
                                    .fill(on ? AppColors.poppy : AppColors.raised)
                                    .frame(width: 30, height: 30)
                                    .rotationEffect(.degrees(on ? 90 : 0))
                            }
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(on ? AppColors.onAction : AppColors.ink)
                            .padding(.horizontal, 20)
                            .frame(minHeight: 74)
                            .paper(on ? AppColors.action : AppColors.surface)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text("Show me").font(.sectionTitle)
                    HStack(spacing: 8) {
                        ForEach(ShowMe.allCases) { option in
                            TagPillView(title: option.title, isSelected: model.showMe == option) { model.showMe = option }
                        }
                    }
                }
            }
            .padding(.horizontal, Space.page)
            .padding(.bottom, Space.m)
        }
    }
}

private extension View {
    @ViewBuilder
    func environment(_ key: WritableKeyPath<EnvironmentValues, ColorScheme>, _ value: ColorScheme, when condition: Bool) -> some View {
        if condition { environment(key, value) } else { self }
    }
}

/// The idea in one picture: two shapes drift, find each other, and fit.
private struct WelcomeStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let a = Soulprint(0.95, 0.55, 0.85, 0.65, 0.95, 0.6)
    private let b = Soulprint(0.6, 0.95, 0.6, 0.9, 0.55, 0.95)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimelineView(.animation(paused: reduceMotion)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                // Eases between apart and together, resting a moment at each end.
                let wave = (sin(t * 0.8) + 1) / 2
                let near = reduceMotion ? 1 : wave * wave * (3 - 2 * wave)
                GeometryReader { geo in
                    let size = min(geo.size.width * 0.74, geo.size.height * 0.62)
                    let gap = size * (0.2 + 0.24 * (1 - near))
                    ZStack {
                        SoulprintShape(a, phase: t)
                            .fill(AppColors.bottle)
                            .rotationEffect(.degrees(-20 + near * 20))
                            .frame(width: size, height: size)
                            .offset(x: -gap * 0.7, y: -gap)
                        SoulprintShape(b, phase: t + 4)
                            .fill(AppColors.butter)
                            .rotationEffect(.degrees(25 - near * 25))
                            .frame(width: size, height: size)
                            .offset(x: gap * 0.7, y: gap)
                        SoulprintShape(a, phase: t)
                            .fill(AppColors.poppy)
                            .rotationEffect(.degrees(-20 + near * 20))
                            .frame(width: size, height: size)
                            .offset(x: -gap * 0.7, y: -gap)
                            .mask {
                                SoulprintShape(b, phase: t + 4)
                                    .rotationEffect(.degrees(25 - near * 25))
                                    .frame(width: size, height: size)
                                    .offset(x: gap * 0.7, y: gap)
                            }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 10) {
                Text("SoulAI").font(.poster(32))
                Text("Everyone has a shape. Find the one that fits yours.")
                    .font(.poster(58))
                    .lineSpacing(-6)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            .foregroundStyle(AppColors.night)
            .padding(.horizontal, Space.page)
            .padding(.bottom, Space.m)
        }
    }
}

private struct RevealStep: View {
    let model: OnboardingViewModel

    private var fits: [(MatchProfile, Int)] {
        MockDataProvider.people
            .filter { model.showMe.includes($0.gender) }
            .map { ($0, CompatibilityEngine.score(model.draft, $0)) }
            .sorted { $0.1 > $1.1 }
    }

    var body: some View {
        let soul = model.draft.soulprint
        ScrollView(showsIndicators: false) {
            VStack(spacing: Space.m) {
                LivingSoulprint(print: soul, color: AppColors.poppy, speed: model.isReading ? 6 : 1)
                    .frame(height: model.isReading ? 210 : 218)
                    .scaleEffect(model.isReading ? 0.72 : 1)
                    .padding(.top, model.isReading ? 110 : 0)
                if model.isReading {
                    Text(OnboardingViewModel.readingLines[model.readingLine])
                        .font(.sectionTitle)
                        .id(model.readingLine)
                        .transition(.asymmetric(insertion: .offset(y: 12).combined(with: .opacity), removal: .identity))
                } else {
                    VStack(spacing: 6) {
                        Text(soul.nickname)
                            .font(.poster(58))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.7)
                            .accessibilityAddTraits(.isHeader)
                        Text(model.draft.bio)
                            .font(.body)
                            .foregroundStyle(AppColors.inkSoft)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
                    VStack(spacing: 14) {
                        HStack(spacing: -14) {
                            ForEach(fits.prefix(4), id: \.0.id) { person, _ in SoulAvatar(person: person, size: 76) }
                        }
                        Text("Your closest fit is \(fits.first?.0.name ?? ""), at \(fits.first?.1 ?? 0).").font(.rowTitle)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .paper()
                    .transition(.offset(y: 60).combined(with: .opacity))
                }
            }
            .padding(.horizontal, Space.page)
        }
    }
}
