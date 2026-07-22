import Foundation

/// A single tracked sporting fixture: two team names, a sport-type template,
/// the running score, and the current period/clock state.
struct Match: Identifiable, Hashable, Sendable {
    let id: UUID
    var homeTeamName: String
    var awayTeamName: String
    var sport: SportType
    var createdAt: Date
    var phase: MatchPhase
    var currentPeriodIndex: Int
    var clock: MatchClockState
    var homeScore: Int
    var awayScore: Int

    init(
        id: UUID = UUID(),
        homeTeamName: String,
        awayTeamName: String,
        sport: SportType,
        createdAt: Date = Date(),
        phase: MatchPhase = .notStarted,
        currentPeriodIndex: Int = 0,
        clock: MatchClockState = MatchClockState(),
        homeScore: Int = 0,
        awayScore: Int = 0
    ) {
        self.id = id
        self.homeTeamName = homeTeamName
        self.awayTeamName = awayTeamName
        self.sport = sport
        self.createdAt = createdAt
        self.phase = phase
        self.currentPeriodIndex = currentPeriodIndex
        self.clock = clock
        self.homeScore = homeScore
        self.awayScore = awayScore
    }

    var isFinished: Bool { phase == .finished }

    var isLastPeriod: Bool { currentPeriodIndex + 1 >= sport.periodCount }

    /// Human-readable status, e.g. "1st half", "Halftime", "Final".
    var periodStatusLabel: String {
        switch phase {
        case .notStarted: return "Not started"
        case .onBreak: return "Halftime"
        case .finished: return "Final"
        case .playing: return sport.periodLabel(forIndex: currentPeriodIndex)
        }
    }

    func name(for side: MatchTeamSide) -> String {
        switch side {
        case .home: return homeTeamName
        case .away: return awayTeamName
        }
    }

    func score(for side: MatchTeamSide) -> Int {
        switch side {
        case .home: return homeScore
        case .away: return awayScore
        }
    }
}
