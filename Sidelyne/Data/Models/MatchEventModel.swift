import Foundation
import SwiftData

/// SwiftData persistence mirror of the `MatchEvent` domain entity.
@Model
final class MatchEventModel {
    @Attribute(.unique) var id: UUID
    var matchID: UUID
    var typeRaw: String
    var teamRaw: String
    var playerID: UUID?
    var playerName: String?
    var minute: Int
    var createdAt: Date
    var match: MatchModel?

    init(
        id: UUID,
        matchID: UUID,
        typeRaw: String,
        teamRaw: String,
        playerID: UUID?,
        playerName: String?,
        minute: Int,
        createdAt: Date
    ) {
        self.id = id
        self.matchID = matchID
        self.typeRaw = typeRaw
        self.teamRaw = teamRaw
        self.playerID = playerID
        self.playerName = playerName
        self.minute = minute
        self.createdAt = createdAt
    }
}
