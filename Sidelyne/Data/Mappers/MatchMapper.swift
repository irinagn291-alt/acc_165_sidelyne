import Foundation

extension MatchModel {
    func toDomain() -> Match {
        Match(
            id: id,
            homeTeamName: homeTeamName,
            awayTeamName: awayTeamName,
            sport: SportType(rawValue: sportRaw) ?? .soccer,
            createdAt: createdAt,
            phase: MatchPhase(rawValue: phaseRaw) ?? .notStarted,
            currentPeriodIndex: currentPeriodIndex,
            clock: MatchClockState(accumulatedSeconds: clockAccumulatedSeconds, runStartedAt: clockRunStartedAt),
            homeScore: homeScore,
            awayScore: awayScore
        )
    }

    func update(from match: Match) {
        homeTeamName = match.homeTeamName
        awayTeamName = match.awayTeamName
        sportRaw = match.sport.rawValue
        phaseRaw = match.phase.rawValue
        currentPeriodIndex = match.currentPeriodIndex
        clockAccumulatedSeconds = match.clock.accumulatedSeconds
        clockRunStartedAt = match.clock.runStartedAt
        homeScore = match.homeScore
        awayScore = match.awayScore
    }
}

extension Match {
    func toModel() -> MatchModel {
        MatchModel(
            id: id,
            homeTeamName: homeTeamName,
            awayTeamName: awayTeamName,
            sportRaw: sport.rawValue,
            createdAt: createdAt,
            phaseRaw: phase.rawValue,
            currentPeriodIndex: currentPeriodIndex,
            clockAccumulatedSeconds: clock.accumulatedSeconds,
            clockRunStartedAt: clock.runStartedAt,
            homeScore: homeScore,
            awayScore: awayScore
        )
    }
}
