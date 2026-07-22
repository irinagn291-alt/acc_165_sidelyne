import Foundation

extension MatchEventModel {
    func toDomain() -> MatchEvent {
        MatchEvent(
            id: id,
            matchID: matchID,
            type: MatchEventType(rawValue: typeRaw) ?? .foul,
            team: MatchTeamSide(rawValue: teamRaw) ?? .home,
            playerID: playerID,
            playerName: playerName,
            minute: minute,
            createdAt: createdAt
        )
    }
}

extension MatchEvent {
    func toModel() -> MatchEventModel {
        MatchEventModel(
            id: id,
            matchID: matchID,
            typeRaw: type.rawValue,
            teamRaw: team.rawValue,
            playerID: playerID,
            playerName: playerName,
            minute: minute,
            createdAt: createdAt
        )
    }
}
