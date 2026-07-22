import Foundation

/// Identifies which of the two tracked teams an event or player belongs to.
enum MatchTeamSide: String, Codable, CaseIterable, Sendable {
    case home
    case away
}
