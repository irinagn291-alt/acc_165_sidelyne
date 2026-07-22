import Foundation

/// A single logged statistical event: who, what, when (minute and team).
struct MatchEvent: Identifiable, Hashable, Sendable {
    let id: UUID
    var matchID: UUID
    var type: MatchEventType
    var team: MatchTeamSide
    var playerID: UUID?
    var playerName: String?
    var minute: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        matchID: UUID,
        type: MatchEventType,
        team: MatchTeamSide,
        playerID: UUID? = nil,
        playerName: String? = nil,
        minute: Int,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.matchID = matchID
        self.type = type
        self.team = team
        self.playerID = playerID
        self.playerName = playerName
        self.minute = minute
        self.createdAt = createdAt
    }
}
