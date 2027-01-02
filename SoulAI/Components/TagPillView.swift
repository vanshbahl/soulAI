import SwiftUI

struct TagPillView: View {
    let title: String
    var isSelected = false
    var isShared = false
    var action: (() -> Void)?

    var body: some View {
        if let action {
            Button {
                Haptics.select()
                action()
            } label: { pill }
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        } else {
            pill
        }
    }

    private var pill: some View {
        Text(title)
            .font(.system(.subheadline, weight: .semibold))
            .foregroundStyle(isSelected ? AppColors.onAction : isShared ? AppColors.night : AppColors.ink)
            .padding(.horizontal, 15)
            .frame(minHeight: action == nil ? 36 : 44)
            .background(isSelected ? AppColors.action : isShared ? AppColors.butter : AppColors.surface, in: Capsule())
            .contentShape(Capsule())
            .animation(Motion.snappy, value: isSelected)
    }
}

/// Lays children out left to right and wraps, like words on a page.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews)
        return CGSize(width: proposal.width ?? rows.width, height: rows.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, point) in zip(subviews, arrange(width: bounds.width, subviews).points) {
            view.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    private func arrange(width: CGFloat, _ subviews: Subviews) -> (points: [CGPoint], width: CGFloat, height: CGFloat) {
        var points: [CGPoint] = [], x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width { x = 0; y += row + spacing; row = 0 }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return (points, widest, y + row)
    }
}
