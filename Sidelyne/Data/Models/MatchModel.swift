import Foundation
import SwiftData

/// SwiftData persistence mirror of the `Match` domain entity.
@Model
final class MatchModel {
    @Attribute(.unique) var id: UUID
    var homeTeamName: String
    var awayTeamName: String
    var sportRaw: String
    var createdAt: Date
    var phaseRaw: String
    var currentPeriodIndex: Int
    var clockAccumulatedSeconds: Double
    var clockRunStartedAt: Date?
    var homeScore: Int
    var awayScore: Int

    @Relationship(deleteRule: .cascade, inverse: \MatchEventModel.match)
    var events: [MatchEventModel]?

    @Relationship(deleteRule: .cascade, inverse: \PlayerModel.match)
    var players: [PlayerModel]?

    init(
        id: UUID,
        homeTeamName: String,
        awayTeamName: String,
        sportRaw: String,
        createdAt: Date,
        phaseRaw: String,
        currentPeriodIndex: Int,
        clockAccumulatedSeconds: Double,
        clockRunStartedAt: Date?,
        homeScore: Int,
        awayScore: Int
    ) {
        self.id = id
        self.homeTeamName = homeTeamName
        self.awayTeamName = awayTeamName
        self.sportRaw = sportRaw
        self.createdAt = createdAt
        self.phaseRaw = phaseRaw
        self.currentPeriodIndex = currentPeriodIndex
        self.clockAccumulatedSeconds = clockAccumulatedSeconds
        self.clockRunStartedAt = clockRunStartedAt
        self.homeScore = homeScore
        self.awayScore = awayScore
    }
}
