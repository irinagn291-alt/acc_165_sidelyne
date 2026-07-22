import Foundation
import Observation

@Observable
@MainActor
final class DashboardViewModel {
    private let teamStatisticsUseCase: ComputeTeamStatisticsUseCase
    private let matchRepository: MatchRepository
    private let playerStatisticsUseCase: ComputePlayerStatisticsUseCase
    private let broadcastAnalyticsUseCase: ComputeBroadcastAnalyticsUseCase

    private(set) var teamStatistics: [TeamStatistics] = []
    private(set) var topScorers: [PlayerStatistics] = []
    private(set) var analytics = BroadcastAnalyticsSnapshot.empty
    private(set) var isLoading = false
    var isShowingDemoData = false
    var errorMessage: String?

    init(
        teamStatisticsUseCase: ComputeTeamStatisticsUseCase,
        matchRepository: MatchRepository,
        playerStatisticsUseCase: ComputePlayerStatisticsUseCase,
        broadcastAnalyticsUseCase: ComputeBroadcastAnalyticsUseCase
    ) {
        self.teamStatisticsUseCase = teamStatisticsUseCase
        self.matchRepository = matchRepository
        self.playerStatisticsUseCase = playerStatisticsUseCase
        self.broadcastAnalyticsUseCase = broadcastAnalyticsUseCase
    }

    var displayedAnalytics: BroadcastAnalyticsSnapshot {
        isShowingDemoData ? Self.demoAnalytics : analytics
    }

    var hasData: Bool { displayedAnalytics.matchCount > 0 }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            teamStatistics = try await teamStatisticsUseCase.execute()

            let matches = try await matchRepository.fetchAllMatches()
            var allStatistics: [PlayerStatistics] = []
            for match in matches {
                allStatistics.append(contentsOf: try await playerStatisticsUseCase.execute(matchID: match.id))
            }
            topScorers = aggregatedTopScorers(from: allStatistics)
            analytics = try await broadcastAnalyticsUseCase.execute()
        } catch {
            errorMessage = "Broadcast analytics could not be loaded."
        }
    }

    /// Merges per-match statistics by player name so the same roster member
    /// across several matches is shown as a single bar in the chart.
    private func aggregatedTopScorers(from statistics: [PlayerStatistics]) -> [PlayerStatistics] {
        var statisticsByName: [String: PlayerStatistics] = [:]
        for statistic in statistics {
            if var existing = statisticsByName[statistic.player.name] {
                existing.goals += statistic.goals
                existing.yellowCards += statistic.yellowCards
                existing.redCards += statistic.redCards
                existing.fouls += statistic.fouls
                statisticsByName[statistic.player.name] = existing
            } else {
                statisticsByName[statistic.player.name] = statistic
            }
        }
        return Array(statisticsByName.values.sorted { $0.goals > $1.goals }.prefix(8))
    }

    private static let demoAnalytics = BroadcastAnalyticsSnapshot(
        matchCount: 6,
        momentum: [
            MomentumPoint(id: "m1", minute: 4, value: 1),
            MomentumPoint(id: "m2", minute: 18, value: 5),
            MomentumPoint(id: "m3", minute: 31, value: 3),
            MomentumPoint(id: "m4", minute: 54, value: -1),
            MomentumPoint(id: "m5", minute: 72, value: 4)
        ],
        eventHeat: stride(from: 0, through: 80, by: 10).map {
            EventHeatBucket(id: $0, startMinute: $0, eventCount: (($0 / 10) * 3 + 2) % 7)
        },
        playerImpact: [
            PlayerImpact(id: "Maya Chen", playerName: "Maya Chen", score: 12),
            PlayerImpact(id: "Alex Rivera", playerName: "Alex Rivera", score: 8),
            PlayerImpact(id: "Sam Okafor", playerName: "Sam Okafor", score: 5)
        ],
        disciplineEvents: 7,
        firstPeriodEvents: 13,
        laterPeriodEvents: 18,
        trends: [
            MatchTrendPoint(id: UUID(), date: Date().addingTimeInterval(-432_000), scoreMargin: 1),
            MatchTrendPoint(id: UUID(), date: Date().addingTimeInterval(-259_200), scoreMargin: -1),
            MatchTrendPoint(id: UUID(), date: Date().addingTimeInterval(-86_400), scoreMargin: 2)
        ]
    )
}
