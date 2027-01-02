import PhotosUI
import SwiftUI

struct ProfileView: View {
    @Environment(AppState.self) private var app
    @State private var model = ProfileViewModel()
    @State private var photoItem: PhotosPickerItem?

    private static let palette = PosterPalette(ground: 0x0F4A38, lettering: 0xFFB7D0, pop: 0xFFD054)

    var body: some View {
        @Bindable var app = app
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                poster
                shape
                bio
                answers
                interests
                settings
            }
            .padding(.horizontal, 14)
            .padding(.top, Space.s)
            .padding(.bottom, Space.tabBar + Space.l)
        }
        .foregroundStyle(AppColors.ink)
        .sheet(item: $model.sheet) { sheet in
            switch sheet {
            case .edit: EditProfileSheet(draft: app.user)
            case .shape: TuneShapeSheet(soulprint: app.user.soulprint)
            }
        }
        .onChange(of: photoItem) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self) else { return }
                withAnimation(Motion.settle) { app.setPhoto(data) }
            }
        }
        .confirmationDialog("Erase everything and start over?", isPresented: $model.confirmsReset, titleVisibility: .visible) {
            Button("Erase and start over", role: .destructive) { withAnimation(Motion.settle) { app.reset() } }
        } message: {
            Text("Your profile, matches and chats on this phone will be deleted.")
        }
    }

    /// Exactly what other people see on their deck.
    private var poster: some View {
        PosterView(
            name: app.user.displayName, age: app.user.age,
            line: [app.user.occupation, app.user.location].filter { !$0.isEmpty }.joined(separator: ", "),
            tagline: app.user.soulprint.nickname, palette: Self.palette
        ) { UserPortrait() }
            .frame(height: 470)
            .clipShape(RoundedRectangle(cornerRadius: Radius.poster, style: .continuous))
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 8) {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(AppColors.chalk)
                            .frame(width: 44, height: 44)
                            .background(AppColors.night, in: Circle())
                    }
                    .buttonStyle(PressStyle(scale: 0.88))
                    .accessibilityLabel("Change photo")
                    Button { model.sheet = .edit } label: {
                        Text("Edit")
                            .font(.system(.subheadline, weight: .bold))
                            .foregroundStyle(AppColors.chalk)
                            .padding(.horizontal, 20)
                            .frame(height: 44)
                            .background(AppColors.night, in: Capsule())
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(14)
            }
    }

    private var shape: some View {
        let soul = app.user.soulprint
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Your shape").font(.sectionTitle)
                Spacer()
                Button { model.sheet = .shape } label: {
                    Text("Adjust")
                        .font(.system(.subheadline, weight: .bold))
                        .foregroundStyle(AppColors.night)
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(AppColors.chalk.opacity(0.75), in: Capsule())
                }
                .buttonStyle(PressStyle())
            }
            LabeledSoulprint(soulprint: soul, color: AppColors.poppy)
                .frame(height: 276)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(soul.ranked.prefix(2)) { trait in
                    line(trait.name, trait.high)
                }
                if let last = soul.ranked.last { line("Less \(last.name.lowercased())", last.low) }
            }
        }
        .foregroundStyle(AppColors.night)
        .padding(20)
        .paper(AppColors.petal)
    }

    private func line(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.rowTitle)
            Text(detail).font(.subheadline)
        }
    }

    private var bio: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Your bio").font(.sectionTitle)
            Group {
                if model.isWriting {
                    VStack(alignment: .leading, spacing: 9) {
                        ForEach([300.0, 280, 170], id: \.self) { width in
                            RoundedRectangle(cornerRadius: 6).fill(AppColors.raised).frame(maxWidth: width, minHeight: 15, maxHeight: 15)
                        }
                    }
                    .shimmer()
                    .accessibilityLabel("Writing")
                } else {
                    Text(app.user.bio.isEmpty ? "Nothing here yet. Pick a tone and we'll draft one from your answers." : app.user.bio)
                        .font(.body)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 66, alignment: .topLeading)
            HStack(spacing: 8) {
                ForEach(ReplyTone.allCases) { tone in
                    Button {
                        model.tone = tone
                        model.rewriteBio(app)
                    } label: {
                        Text(tone.title)
                            .font(.system(.subheadline, weight: .bold))
                            .foregroundStyle(model.tone == tone ? AppColors.onAction : AppColors.ink)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(model.tone == tone ? AppColors.action : AppColors.raised, in: Capsule())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Rewrite my bio, \(tone.title.lowercased())")
                }
            }
        }
        .padding(20)
        .paper()
    }

    private var answers: some View {
        VStack(spacing: 14) {
            ForEach(app.user.prompts) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.question).font(.system(.subheadline, weight: .semibold)).opacity(0.75)
                    Text(item.answer).font(.system(.title2, weight: .heavy).width(.condensed))
                }
                .foregroundStyle(AppColors.night)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .paper(AppColors.butter)
            }
            if app.user.prompts.count < 2 {
                Button { model.sheet = .edit } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.user.prompts.isEmpty ? "Answer a question" : "Answer one more").font(.rowTitle)
                            Text("It gives people something to reply to.").font(.subheadline).opacity(0.85)
                        }
                        Spacer()
                        Image(systemName: "plus").font(.system(size: 18, weight: .heavy))
                    }
                    .foregroundStyle(AppColors.night)
                    .padding(20)
                    .paper(AppColors.butter)
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    private var interests: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Into").font(.sectionTitle)
            FlowLayout { ForEach(app.user.interests, id: \.self) { TagPillView(title: $0) } }
            Text("Looking for").font(.sectionTitle).padding(.top, 4)
            Text(app.user.intention.title).font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
    }

    private var settings: some View {
        @Bindable var app = app
        return VStack(alignment: .leading, spacing: 14) {
            Text("Appearance").font(.sectionTitle)
            HStack(spacing: 8) {
                ForEach(Appearance.allCases) { option in
                    TagPillView(title: option.title, isSelected: app.appearance == option) { app.appearance = option }
                }
            }
            Button { model.confirmsReset = true } label: {
                Text("Erase and start over")
                    .font(.system(.subheadline, weight: .bold))
                    .foregroundStyle(AppColors.danger)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.top, 6)
    }
}

/// The soulprint with each petal named.
struct LabeledSoulprint: View {
    let soulprint: Soulprint
    let color: Color

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height) - 56
            ZStack {
                LivingStill(soulprint: soulprint, color: color).frame(width: side, height: side)
                ForEach(Trait.allCases) { trait in
                    let angle = Double(trait.rawValue) / 6 * 2 * .pi - .pi / 2
                    Text(trait.name)
                        .font(.system(.footnote, weight: .bold))
                        .offset(x: cos(angle) * (side / 2 + 32), y: sin(angle) * (side / 2 + 15))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Trait.allCases.map { "\($0.name) \(Int(soulprint[$0] * 100))" }.joined(separator: ", "))
    }

    /// Wobbles without turning, so petals stay next to their labels.
    private struct LivingStill: View {
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        let soulprint: Soulprint
        let color: Color
        var body: some View {
            TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { t in
                SoulprintShape(soulprint, phase: reduceMotion ? 0 : t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000)).fill(color)
            }
        }
    }
}

/// Six sliders that reshape the soulprint as you drag.
struct TuneShapeSheet: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State var soulprint: Soulprint

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Adjust your shape").font(.screenTitle)
            LabeledSoulprint(soulprint: soulprint, color: AppColors.poppy).frame(height: 234)
            ForEach(Trait.allCases) { trait in
                HStack(spacing: 12) {
                    Text(trait.name).font(.system(.subheadline, weight: .semibold)).frame(width: 82, alignment: .leading)
                    Slider(value: Binding(get: { soulprint[trait] }, set: { soulprint[trait] = $0 }), in: 0.1...1)
                        .tint(AppColors.poppy)
                        .accessibilityLabel(trait.name)
                }
                .frame(height: 38)
            }
            Spacer(minLength: 0)
            Text("Your fit with everyone updates when you save.").font(.footnote).foregroundStyle(AppColors.inkSoft)
            SoulButton(title: "Save shape") {
                withAnimation(Motion.morph) { app.user.soulprint = soulprint }
                dismiss()
            }
        }
        .foregroundStyle(AppColors.ink)
        .padding(Space.l)
        .padding(.top, Space.s)
        .background(AppColors.canvas.ignoresSafeArea())
        .presentationDetents([.height(690)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(34)
    }
}

struct EditProfileSheet: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State var draft: UserProfile

    private var canSave: Bool {
        !draft.name.trimmingCharacters(in: .whitespaces).isEmpty && draft.interests.count >= 3
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(AppColors.inkSoft)
                    .frame(minHeight: 44)
                Spacer()
                Button("Save") {
                    draft.name = draft.name.trimmingCharacters(in: .whitespaces)
                    draft.prompts.removeAll { $0.answer.trimmingCharacters(in: .whitespaces).isEmpty }
                    Haptics.success()
                    withAnimation(Motion.settle) { app.user = draft }
                    dismiss()
                }
                .disabled(!canSave)
                .opacity(canSave ? 1 : 0.4)
                .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .font(.system(.body, weight: .bold))
            .padding(.horizontal, Space.l)
            .padding(.top, Space.m)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Edit profile").font(.poster(48))
                    field("Name", text: $draft.name)
                    field("What you do", text: $draft.occupation)
                    field("Where you live", text: $draft.location)
                    field("Bio", text: $draft.bio, lines: 3...6)

                    Text("Answers").font(.sectionTitle).padding(.top, 8)
                    ForEach(draft.prompts.indices, id: \.self) { i in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(draft.prompts[i].question).font(.system(.subheadline, weight: .semibold))
                                Spacer()
                                IconButton(icon: "trash", label: "Remove answer", fill: .clear, tint: AppColors.night) {
                                    withAnimation(Motion.settle) { _ = draft.prompts.remove(at: i) }
                                }
                            }
                            TextField("", text: $draft.prompts[i].answer, prompt: Text("Your answer").foregroundStyle(AppColors.night.opacity(0.5)), axis: .vertical)
                                .textFieldStyle(.plain)
                                .font(.system(.title3, weight: .heavy).width(.condensed))
                                .lineLimit(1...4)
                        }
                        .foregroundStyle(AppColors.night)
                        .padding(18)
                        .paper(AppColors.butter)
                    }
                    if draft.prompts.count < 3 {
                        let unused = PromptAnswer.questions.filter { q in !draft.prompts.contains { $0.question == q } }
                        FlowLayout {
                            ForEach(unused.prefix(4), id: \.self) { question in
                                TagPillView(title: "+ \(question)") {
                                    withAnimation(Motion.settle) { draft.prompts.append(PromptAnswer(question: question, answer: "")) }
                                }
                            }
                        }
                    }

                    Text("Into").font(.sectionTitle).padding(.top, 8)
                    if draft.interests.count < 3 {
                        Text("Pick at least three.").font(.subheadline).foregroundStyle(AppColors.danger)
                    }
                    FlowLayout {
                        ForEach(Interests.all, id: \.self) { interest in
                            TagPillView(title: interest, isSelected: draft.interests.contains(interest)) {
                                if let i = draft.interests.firstIndex(of: interest) { draft.interests.remove(at: i) } else { draft.interests.append(interest) }
                            }
                        }
                    }

                    Text("Looking for").font(.sectionTitle).padding(.top, 8)
                    FlowLayout {
                        ForEach(DatingIntention.allCases) { option in
                            TagPillView(title: option.title, isSelected: draft.intention == option) { draft.intention = option }
                        }
                    }
                }
                .padding(Space.l)
            }
            .hideKeyboardBar()
        }
        .foregroundStyle(AppColors.ink)
        .background(AppColors.canvas.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(34)
    }

    private func field(_ title: String, text: Binding<String>, lines: ClosedRange<Int> = 1...1) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(.subheadline, weight: .semibold)).foregroundStyle(AppColors.inkSoft)
            TextField("", text: text, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(lines)
                .padding(16)
                .paper(radius: Radius.field)
                .accessibilityLabel(title)
        }
    }
}
