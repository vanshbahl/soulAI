import SwiftUI
import Observation

enum MatchSort: String, CaseIterable, Identifiable {
    case newest, fit, nearest
    var id: String { rawValue }
    var title: String {
        switch self {
        case .newest: "Newest"
        case .fit: "Best fit"
        case .nearest: "Nearest"
        }
    }
}

@MainActor
@Observable
final class MatchViewModel {
    var sort: MatchSort = .newest

    func sorted(_ matches: [MatchProfile], score: (MatchProfile) -> Int) -> [MatchProfile] {
        switch sort {
        case .newest: matches
        case .fit: matches.sorted { score($0) > score($1) }
        case .nearest: matches.sorted { $0.distanceMiles < $1.distanceMiles }
        }
    }
}
