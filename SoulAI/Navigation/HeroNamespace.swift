import SwiftUI

private struct HeroNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    /// Shared by cards, tiles and the profile page so one can grow into the other.
    var heroNamespace: Namespace.ID? {
        get { self[HeroNamespaceKey.self] }
        set { self[HeroNamespaceKey.self] = newValue }
    }
}

extension View {
    /// Marks a card or tile a profile can open from. Hidden while its profile is open, because the profile is drawn in its place.
    func heroSource(_ id: String, open: HeroContext?) -> some View {
        modifier(HeroSource(id: id, isOpen: open?.sourceID == id))
    }
}

private struct HeroSource: ViewModifier {
    @Environment(\.heroNamespace) private var namespace
    let id: String
    let isOpen: Bool

    func body(content: Content) -> some View {
        if let namespace {
            content
                .opacity(isOpen ? 0 : 1)
                .transaction(value: isOpen) { $0.animation = nil }
                .matchedGeometryEffect(id: id, in: namespace, isSource: true)
        } else {
            content
        }
    }
}
