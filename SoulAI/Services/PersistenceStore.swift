import Foundation

/// Everything worth keeping between launches. Lives in UserDefaults; nothing leaves the phone.
struct AppSnapshot: Codable, Sendable {
    var isOnboarded = false
    var user = UserProfile()
    var decisions: [UUID: SwipeDecision] = [:]
    var swipeOrder: [UUID] = []
    var conversations: [UUID: Conversation] = [:]
    var coach: [CoachMessage] = []
    var filters = DiscoverFilters()
    var appearance: Appearance = .system
}

enum SwipeDecision: String, Codable, Sendable { case pass, like, spark }

enum Appearance: String, Codable, CaseIterable, Identifiable, Sendable {
    case system, light, dark
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct DiscoverFilters: Codable, Equatable, Sendable {
    var showMe: ShowMe = .everyone
    var maxDistance = 30.0
    var minAge = 21.0
    var maxAge = 45.0
    var minFit = 50.0

    static let standard = DiscoverFilters()
}

@MainActor
struct PersistenceStore {
    private let defaults: UserDefaults?
    private let stateKey = "soulai.state.v1"
    private let photoKey = "soulai.photo.v1"

    init(defaults: UserDefaults? = .standard) { self.defaults = defaults }

    /// Keeps state in memory only. Used by previews.
    static let inMemory = PersistenceStore(defaults: nil)

    func load() -> AppSnapshot? {
        guard let data = defaults?.data(forKey: stateKey) else { return nil }
        return try? JSONDecoder().decode(AppSnapshot.self, from: data)
    }

    func save(_ snapshot: AppSnapshot) {
        guard let defaults, let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: stateKey)
    }

    func loadPhoto() -> Data? { defaults?.data(forKey: photoKey) }
    func savePhoto(_ data: Data?) { defaults?.set(data, forKey: photoKey) }

    func clear() {
        defaults?.removeObject(forKey: stateKey)
        defaults?.removeObject(forKey: photoKey)
    }
}
