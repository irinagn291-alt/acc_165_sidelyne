import Foundation

/// The lifecycle stage of a tracked match.
enum MatchPhase: String, Codable, Sendable {
    case notStarted
    case playing
    case onBreak
    case finished
}
