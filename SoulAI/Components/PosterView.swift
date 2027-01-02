import SwiftUI

/// The torn paper edge that carries the lettering on a poster.
struct PaperEdge: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            let w = rect.width, top = rect.minY
            p.move(to: CGPoint(x: rect.minX, y: top + 26))
            p.addCurve(to: CGPoint(x: rect.minX + w * 0.46, y: top + 16), control1: CGPoint(x: w * 0.14, y: top + 2), control2: CGPoint(x: w * 0.3, y: top + 6))
            p.addCurve(to: CGPoint(x: rect.maxX, y: top + 12), control1: CGPoint(x: w * 0.64, y: top + 28), control2: CGPoint(x: w * 0.82, y: top - 10))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            p.closeSubpath()
        }
    }
}

/// A person as a poster: portrait, torn paper, and their name as big as it will go.
struct PosterView<Portrait: View>: View {
    let name: String
    let age: Int
    let line: String
    let tagline: String
    let palette: PosterPalette
    /// Space kept clear under the text for buttons that overlap the poster.
    var bottomInset: CGFloat = 24
    var lettering: CGFloat = 1
    @ViewBuilder let portrait: () -> Portrait

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let size = min(150, max(84, 1.6 * w / CGFloat(max(3, name.count)))) * lettering
            // Keep the face above the torn edge whatever shape the poster is.
            let lettersHeight = size * 0.84 + 92 + bottomInset
            ZStack(alignment: .bottomLeading) {
                portrait()
                    .frame(width: w, height: max(120, geo.size.height - lettersHeight + 64))
                    .frame(width: w, height: geo.size.height, alignment: .top)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(name).font(.poster(size)).lineLimit(1).minimumScaleFactor(0.6)
                        Text("\(age)").font(.poster(size * 0.42)).foregroundStyle(palette.popColor)
                    }
                    .frame(height: size * 0.84)
                    Text(tagline)
                        .font(.system(.title3, weight: .semibold))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(line)
                        .font(.system(.subheadline, weight: .medium))
                        .opacity(0.82)
                        .lineLimit(1)
                        .padding(.top, 2)
                }
                .foregroundStyle(palette.letteringColor)
                .padding(.horizontal, 22)
                .padding(.top, 34)
                .padding(.bottom, bottomInset)
                .frame(width: w, alignment: .leading)
                .background {
                    PaperEdge()
                        .fill(palette.groundColor)
                        .shadow(color: .black.opacity(0.28), radius: 5, y: -2)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name), \(age). \(tagline). \(line)")
    }
}

extension PosterView where Portrait == PortraitView {
    init(person: MatchProfile, parallax: CGSize = .zero, bottomInset: CGFloat = 24, lettering: CGFloat = 1) {
        self.init(
            name: person.name, age: person.age,
            line: "\(person.occupation), \(person.distanceMiles) mi away",
            tagline: person.tagline, palette: person.palette,
            bottomInset: bottomInset, lettering: lettering
        ) { PortraitView(spec: person.portrait, parallax: parallax) }
    }
}

/// Fit score with the two soulprints that produced it.
struct FitBadge: View {
    @Environment(AppState.self) private var app
    let person: MatchProfile
    var compact = false

    var body: some View {
        HStack(spacing: compact ? 4 : 7) {
            FitMark(mine: app.user.soulprint, theirs: person.soulprint)
                .frame(width: compact ? 24 : 38)
            Text("\(app.score(person))")
                .font(.poster(compact ? 20 : 30))
            if !compact { Text("fit").font(.system(.subheadline, weight: .semibold)) }
        }
        .foregroundStyle(AppColors.chalk)
        .padding(.leading, compact ? 6 : 8)
        .padding(.trailing, compact ? 9 : 15)
        .frame(height: compact ? 32 : 50)
        .background(AppColors.night, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(app.score(person)) out of 100 fit")
    }
}
