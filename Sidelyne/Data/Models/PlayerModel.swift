import Foundation
import SwiftData

/// SwiftData persistence mirror of the `Player` domain entity.
@Model
final class PlayerModel {
    @Attribute(.unique) var id: UUID
    var matchID: UUID
    var name: String
    var teamRaw: String
    var minutesPlayed: Int
    var match: MatchModel?

    init(
        id: UUID,
        matchID: UUID,
        name: String,
        teamRaw: String,
        minutesPlayed: Int
    ) {
        self.id = id
        self.matchID = matchID
        self.name = name
        self.teamRaw = teamRaw
        self.minutesPlayed = minutesPlayed
    }
}
