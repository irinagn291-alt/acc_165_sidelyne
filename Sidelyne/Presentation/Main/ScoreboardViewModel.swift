import Combine
import Foundation
import Observation

/// Drives the active-match screen: instant score/event updates, an undo
/// stack of one, a precise Combine-driven clock display, and report export.
@Observable
@MainActor
final class ScoreboardViewModel {
    private let matchRepository: MatchRepository
    private let playerRepository: PlayerRepository
    private let logEventUseCase: LogMatchEventUseCase
    private let undoEventUseCase: UndoLastMatchEventUseCase
    private let clockUseCase: ManageMatchClockUseCase
    private let playerStatisticsUseCase: ComputePlayerStatisticsUseCase
    private let reportUseCase: GenerateMatchReportUseCase
    private let hapticsService: HapticsService

    private(set) var match: Match
    private(set) var events: [MatchEvent] = []
    private(set) var players: [Player] = []
    private(set) var displayedElapsedSeconds: TimeInterval
    var showFinishPrompt = false
    var errorMessage: String?

    private var clockSubscription: AnyCancellable?

    init(
        match: Match,
        matchRepository: MatchRepository,
        playerRepository: PlayerRepository,
        logEventUseCase: LogMatchEventUseCase,
        undoEventUseCase: UndoLastMatchEventUseCase,
        clockUseCase: ManageMatchClockUseCase,
        playerStatisticsUseCase: ComputePlayerStatisticsUseCase,
        reportUseCase: GenerateMatchReportUseCase,
        hapticsService: HapticsService
    ) {
        self.match = match
        self.matchRepository = matchRepository
        self.playerRepository = playerRepository
        self.logEventUseCase = logEventUseCase
        self.undoEventUseCase = undoEventUseCase
        self.clockUseCase = clockUseCase
        self.playerStatisticsUseCase = playerStatisticsUseCase
        self.reportUseCase = reportUseCase
        self.hapticsService = hapticsService
        self.displayedElapsedSeconds = match.clock.elapsedSeconds()
    }

    var canUndo: Bool { !events.isEmpty }

    var formattedClock: String {
        let totalSeconds = Int(displayedElapsedSeconds)
        return String(format: "%02d:%02d", totalSeconds / 60, totalSeconds % 60)
    }

    func players(on side: MatchTeamSide) -> [Player] {
        players.filter { $0.team == side }
    }

    func onAppear() async {
        await loadEvents()
        await loadPlayers()
        startClockTicker()
    }

    func onDisappear() {
        stopClockTicker()
    }

    private func startClockTicker() {
        stopClockTicker()
        clockSubscription = Timer.publish(every: 0.2, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.refreshClockDisplay()
            }
    }

    private func stopClockTicker() {
        clockSubscription?.cancel()
        clockSubscription = nil
    }

    private func refreshClockDisplay() {
        displayedElapsedSeconds = match.clock.elapsedSeconds()
    }

    func startMatch() async {
        await runClockTransition { try await clockUseCase.start(match: $0) }
    }

    func togglePause() async {
        await runClockTransition { try await clockUseCase.togglePause(match: $0) }
    }

    func endPeriod() async {
        await runClockTransition { try await clockUseCase.endPeriod(match: $0) }
        if match.isFinished {
            hapticsService.success()
            showFinishPrompt = true
        }
    }

    func startNextPeriod() async {
        await runClockTransition { try await clockUseCase.startNextPeriod(match: $0) }
    }

    func finishMatchNow() async {
        await runClockTransition { try await clockUseCase.finishMatch(match: $0) }
        hapticsService.success()
        showFinishPrompt = true
    }

    private func runClockTransition(_ transition: (Match) async throws -> Match) async {
        do {
            match = try await transition(match)
            refreshClockDisplay()
        } catch {
            errorMessage = "Could not update the clock."
        }
    }

    func logEvent(type: MatchEventType, team: MatchTeamSide, player: Player?) async {
        let currentMinute = Int(match.clock.elapsedSeconds() / 60) + 1
        do {
            match = try await logEventUseCase.execute(
                match: match,
                type: type,
                team: team,
                player: player,
                currentMinute: currentMinute
            )
            await loadEvents()
        } catch {
            errorMessage = "Could not log the event."
        }
    }

    func undoLastEvent() async {
        do {
            if let updatedMatch = try await undoEventUseCase.execute(match: match) {
                match = updatedMatch
                await loadEvents()
            }
        } catch {
            errorMessage = "Could not undo the event."
        }
    }

    func addPlayer(name: String, team: MatchTeamSide) async {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        do {
            try await playerRepository.save(Player(matchID: match.id, name: trimmedName, team: team))
            await loadPlayers()
        } catch {
            errorMessage = "Could not add the player."
        }
    }

    func generateReport() async -> URL? {
        do {
            return try await reportUseCase.execute(match: match)
        } catch {
            errorMessage = "Could not generate the report."
            return nil
        }
    }

    private func loadEvents() async {
        do {
            events = try await matchRepository.fetchEvents(forMatch: match.id)
        } catch {
            errorMessage = "Could not load the event feed."
        }
    }

    private func loadPlayers() async {
        do {
            players = try await playerRepository.fetchPlayers(forMatch: match.id)
        } catch {
            errorMessage = "Could not load the roster."
        }
    }
}
