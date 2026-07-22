import Foundation
import SwiftData

/// Lightweight factory-style dependency container. Holds the shared
/// repositories and assembles use cases / view models on demand — no
/// global singletons besides the stateless `HapticsService`.
@MainActor
final class AppDependencies {
    let hapticsService: HapticsService
    private let matchRepository: MatchRepository
    private let playerRepository: PlayerRepository
    private let reportGenerator: MatchReportGenerating
    private let gameProgressRepository: GameProgressRepository

    init(modelContext: ModelContext) {
        self.hapticsService = HapticsService()
        self.matchRepository = SwiftDataMatchRepository(modelContext: modelContext)
        self.playerRepository = SwiftDataPlayerRepository(modelContext: modelContext)
        self.reportGenerator = PDFMatchReportGenerator()
        self.gameProgressRepository = UserDefaultsGameProgressRepository()
    }

    func makeMatchListViewModel() -> MatchListViewModel {
        MatchListViewModel(matchRepository: matchRepository)
    }

    func makeCreateMatchViewModel() -> CreateMatchViewModel {
        CreateMatchViewModel(createMatchUseCase: CreateMatchUseCase(matchRepository: matchRepository))
    }

    func makeScoreboardViewModel(match: Match) -> ScoreboardViewModel {
        let playerStatisticsUseCase = ComputePlayerStatisticsUseCase(
            matchRepository: matchRepository,
            playerRepository: playerRepository
        )
        return ScoreboardViewModel(
            match: match,
            matchRepository: matchRepository,
            playerRepository: playerRepository,
            logEventUseCase: LogMatchEventUseCase(matchRepository: matchRepository, hapticsService: hapticsService),
            undoEventUseCase: UndoLastMatchEventUseCase(matchRepository: matchRepository, hapticsService: hapticsService),
            clockUseCase: ManageMatchClockUseCase(matchRepository: matchRepository),
            playerStatisticsUseCase: playerStatisticsUseCase,
            reportUseCase: GenerateMatchReportUseCase(
                matchRepository: matchRepository,
                playerStatisticsUseCase: playerStatisticsUseCase,
                reportGenerator: reportGenerator
            ),
            hapticsService: hapticsService
        )
    }

    func makeDashboardViewModel() -> DashboardViewModel {
        DashboardViewModel(
            teamStatisticsUseCase: ComputeTeamStatisticsUseCase(matchRepository: matchRepository),
            matchRepository: matchRepository,
            playerStatisticsUseCase: ComputePlayerStatisticsUseCase(
                matchRepository: matchRepository,
                playerRepository: playerRepository
            ),
            broadcastAnalyticsUseCase: ComputeBroadcastAnalyticsUseCase(matchRepository: matchRepository)
        )
    }

    func makeReflexCallViewModel() -> ReflexCallViewModel {
        ReflexCallViewModel(
            playUseCase: PlayReflexCallUseCase(repository: gameProgressRepository),
            loadProgressUseCase: LoadReflexCallProgressUseCase(repository: gameProgressRepository)
        )
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(matchRepository: matchRepository)
    }
}
