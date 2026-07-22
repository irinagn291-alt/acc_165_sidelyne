import Foundation

/// A roster entry tracked for a single match.
struct Player: Identifiable, Hashable, Sendable {
    let id: UUID
    var matchID: UUID
    var name: String
    var team: MatchTeamSide
    var minutesPlayed: Int

    init(
        id: UUID = UUID(),
        matchID: UUID,
        name: String,
        team: MatchTeamSide,
        minutesPlayed: Int = 0
    ) {
        self.id = id
        self.matchID = matchID
        self.name = name
        self.team = team
        self.minutesPlayed = minutesPlayed
    }
}
