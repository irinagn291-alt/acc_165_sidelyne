import Foundation

/// The kinds of statistical events a coach or referee can log during a match.
enum MatchEventType: String, Codable, CaseIterable, Identifiable, Sendable {
    case goal
    case foul
    case yellowCard
    case redCard
    case substitution

    var id: String { rawValue }

    /// Short label used in the event feed.
    var label: String {
        switch self {
        case .goal: return "Goal"
        case .foul: return "Foul"
        case .yellowCard: return "Yellow card"
        case .redCard: return "Red card"
        case .substitution: return "Substitution"
        }
    }

    /// Label used on the large one-tap scoreboard buttons.
    var buttonTitle: String {
        switch self {
        case .goal: return "+ Goal"
        case .foul: return "Foul"
        case .yellowCard: return "YC"
        case .redCard: return "RC"
        case .substitution: return "Substitution"
        }
    }

    var symbolName: String {
        switch self {
        case .goal: return "sportscourt.fill"
        case .foul: return "exclamationmark.triangle.fill"
        case .yellowCard: return "rectangle.portrait.fill"
        case .redCard: return "rectangle.portrait.fill"
        case .substitution: return "arrow.left.arrow.right"
        }
    }
}
