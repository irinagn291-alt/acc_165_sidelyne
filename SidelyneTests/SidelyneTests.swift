import Foundation
import Testing
@testable import Sidelyne

@Suite("Broadcast Control Room domain")
struct SidelyneTests {

    @Test("Given timed calls, progress tracks accuracy and streak")
    func scoresReflexCallProgress() async throws {
        let repository = InMemoryGameProgressRepository()
        let useCase = PlayReflexCallUseCase(repository: repository)
        let challenge = ReflexCallChallenge(
            prompt: "Net ripple",
            detail: "Ball crossed the line",
            options: [.goal, .foul, .substitution],
            correctEvent: .goal
        )

        let first = try await useCase.execute(
            challenge: challenge,
            selectedEvent: .goal,
            reactionMilliseconds: 420,
            currentStreak: 0
        )
        let second = try await useCase.execute(
            challenge: challenge,
            selectedEvent: .foul,
            reactionMilliseconds: 900,
            currentStreak: 1
        )
        let third = try await useCase.execute(
            challenge: challenge,
            selectedEvent: .goal,
            reactionMilliseconds: 310,
            currentStreak: 0
        )

        #expect(first.isCorrect)
        #expect(!second.isCorrect)
        #expect(third.updatedProgress.roundsPlayed == 3)
        #expect(third.updatedProgress.correctCalls == 2)
        #expect(third.updatedProgress.bestStreak == 1)
        #expect(third.updatedProgress.fastestReactionMilliseconds == 310)
        #expect(abs(third.updatedProgress.accuracy - (2.0 / 3.0)) < 0.001)
    }

    @Test("Given match events, analytics compute momentum heat and impact")
    func computesBroadcastAnalytics() async throws {
        let matchID = UUID()
        let match = Match(
            id: matchID,
            homeTeamName: "Northside",
            awayTeamName: "City Eleven",
            sport: .soccer,
            phase: .finished,
            homeScore: 2,
            awayScore: 1
        )
        let events = [
            MatchEvent(matchID: matchID, type: .goal, team: .home, playerName: "Maya Chen", minute: 12),
            MatchEvent(matchID: matchID, type: .yellowCard, team: .away, playerName: "Alex Rivera", minute: 24),
            MatchEvent(matchID: matchID, type: .goal, team: .home, playerName: "Maya Chen", minute: 67),
            MatchEvent(matchID: matchID, type: .foul, team: .away, playerName: "Sam Okafor", minute: 71)
        ]
        let repository = InMemoryMatchRepository(matches: [match], events: events)
        let snapshot = try await ComputeBroadcastAnalyticsUseCase(matchRepository: repository).execute()

        #expect(snapshot.matchCount == 1)
        #expect(snapshot.momentum.last?.value == 10)
        #expect(snapshot.eventHeat.first(where: { $0.startMinute == 10 })?.eventCount == 1)
        #expect(snapshot.playerImpact.first?.playerName == "Maya Chen")
        #expect(snapshot.disciplineEvents == 2)
        #expect(snapshot.firstPeriodEvents == 2)
        #expect(snapshot.laterPeriodEvents == 2)
        #expect(snapshot.trends.first?.scoreMargin == 1)
    }

    @Test("Given UserDefaults store, progress round-trips")
    func persistsGameProgress() async throws {
        let suiteName = "sidelyne.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let repository = UserDefaultsGameProgressRepository(defaults: defaults, key: "progress")
        let progress = ReflexCallProgress(
            roundsPlayed: 4,
            correctCalls: 3,
            bestStreak: 2,
            fastestReactionMilliseconds: 280,
            totalReactionMilliseconds: 1600
        )

        try await repository.saveProgress(progress)
        let loaded = try await repository.loadProgress()

        #expect(loaded == progress)
        try await repository.resetProgress()
        let emptied = try await repository.loadProgress()
        #expect(emptied == .empty)
    }
}

private final class InMemoryGameProgressRepository: GameProgressRepository, @unchecked Sendable {
    private var progress = ReflexCallProgress.empty

    func loadProgress() async throws -> ReflexCallProgress { progress }

    func saveProgress(_ progress: ReflexCallProgress) async throws {
        self.progress = progress
    }

    func resetProgress() async throws {
        progress = .empty
    }
}

private final class InMemoryMatchRepository: MatchRepository, @unchecked Sendable {
    private var matches: [Match]
    private var events: [MatchEvent]

    init(matches: [Match], events: [MatchEvent]) {
        self.matches = matches
        self.events = events
    }

    func fetchAllMatches() async throws -> [Match] { matches }

    func fetchMatch(id: UUID) async throws -> Match? {
        matches.first { $0.id == id }
    }

    func save(_ match: Match) async throws {
        if let index = matches.firstIndex(where: { $0.id == match.id }) {
            matches[index] = match
        } else {
            matches.append(match)
        }
    }

    func delete(matchID: UUID) async throws {
        matches.removeAll { $0.id == matchID }
        events.removeAll { $0.matchID == matchID }
    }

    func fetchEvents(forMatch matchID: UUID) async throws -> [MatchEvent] {
        events.filter { $0.matchID == matchID }.sorted { $0.minute < $1.minute }
    }

    func addEvent(_ event: MatchEvent) async throws {
        events.append(event)
    }

    func deleteLastEvent(forMatch matchID: UUID) async throws -> MatchEvent? {
        guard let last = try await fetchEvents(forMatch: matchID).last else { return nil }
        events.removeAll { $0.id == last.id }
        return last
    }
}
