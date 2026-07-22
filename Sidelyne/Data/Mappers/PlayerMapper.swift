import Foundation

extension PlayerModel {
    func toDomain() -> Player {
        Player(
            id: id,
            matchID: matchID,
            name: name,
            team: MatchTeamSide(rawValue: teamRaw) ?? .home,
            minutesPlayed: minutesPlayed
        )
    }
}

extension Player {
    func toModel() -> PlayerModel {
        PlayerModel(
            id: id,
            matchID: matchID,
            name: name,
            teamRaw: team.rawValue,
            minutesPlayed: minutesPlayed
        )
    }
}
