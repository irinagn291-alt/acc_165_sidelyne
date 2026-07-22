import Foundation

/// Aggregated per-player statistics derived from logged match events.
struct PlayerStatistics: Identifiable, Hashable, Sendable {
    var player: Player
    var goals: Int
    var yellowCards: Int
    var redCards: Int
    var fouls: Int
    var substitutions: Int

    var id: UUID { player.id }

    init(
        player: Player,
        goals: Int = 0,
        yellowCards: Int = 0,
        redCards: Int = 0,
        fouls: Int = 0,
        substitutions: Int = 0
    ) {
        self.player = player
        self.goals = goals
        self.yellowCards = yellowCards
        self.redCards = redCards
        self.fouls = fouls
        self.substitutions = substitutions
    }
}

/// Aggregated per-team statistics across multiple finished matches.
struct TeamStatistics: Identifiable, Hashable, Sendable {
    let teamName: String
    var matchesPlayed: Int = 0
    var goalsScored: Int = 0
    var goalsConceded: Int = 0
    var wins: Int = 0
    var draws: Int = 0
    var losses: Int = 0

    var id: String { teamName }

    init(teamName: String) {
        self.teamName = teamName
    }

    mutating func accumulate(goalsScored: Int, goalsConceded: Int) {
        matchesPlayed += 1
        self.goalsScored += goalsScored
        self.goalsConceded += goalsConceded
        if goalsScored > goalsConceded {
            wins += 1
        } else if goalsScored == goalsConceded {
            draws += 1
        } else {
            losses += 1
        }
    }
}
