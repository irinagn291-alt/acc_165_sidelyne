import Foundation
import Observation

@Observable
@MainActor
final class ReflexCallViewModel {
    static let shotClockSeconds = 4

    private let playUseCase: PlayReflexCallUseCase
    private let loadProgressUseCase: LoadReflexCallProgressUseCase
    private let challenges: [ReflexCallChallenge]
    private var roundStartedAt = Date()
    private var shotClockTask: Task<Void, Never>?

    private(set) var currentChallengeIndex = 0
    private(set) var progress = ReflexCallProgress.empty
    private(set) var streak = 0
    private(set) var roundsInSession = 0
    private(set) var lastResult: ReflexCallResult?
    private(set) var remainingShotClock = ReflexCallViewModel.shotClockSeconds
    var errorMessage: String?

    init(
        playUseCase: PlayReflexCallUseCase,
        loadProgressUseCase: LoadReflexCallProgressUseCase,
        challenges: [ReflexCallChallenge] = ReflexCallViewModel.defaultChallenges
    ) {
        self.playUseCase = playUseCase
        self.loadProgressUseCase = loadProgressUseCase
        self.challenges = challenges
    }

    var challenge: ReflexCallChallenge {
        challenges[currentChallengeIndex % challenges.count]
    }

    var sessionIsComplete: Bool {
        roundsInSession >= 5
    }

    func load() async {
        do {
            progress = try await loadProgressUseCase.execute()
        } catch {
            errorMessage = "Progress could not be loaded."
        }
    }

    func startSession() {
        roundsInSession = 0
        streak = 0
        lastResult = nil
        currentChallengeIndex = Int.random(in: 0..<challenges.count)
        beginRoundClock()
    }

    func select(_ event: MatchEventType) async {
        guard !sessionIsComplete, lastResult == nil else { return }
        shotClockTask?.cancel()
        let milliseconds = Int(Date().timeIntervalSince(roundStartedAt) * 1_000)
        await resolve(selectedEvent: event, reactionMilliseconds: milliseconds)
    }

    func advance() {
        guard !sessionIsComplete else { return }
        currentChallengeIndex = (currentChallengeIndex + 1) % challenges.count
        lastResult = nil
        beginRoundClock()
    }

    private func beginRoundClock() {
        shotClockTask?.cancel()
        remainingShotClock = Self.shotClockSeconds
        roundStartedAt = Date()
        shotClockTask = Task { [weak self] in
            guard let self else { return }
            for remaining in stride(from: Self.shotClockSeconds - 1, through: 0, by: -1) {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                remainingShotClock = remaining
            }
            guard !Task.isCancelled, lastResult == nil else { return }
            await resolve(
                selectedEvent: challenge.options.first(where: { $0 != challenge.correctEvent })
                    ?? challenge.options[0],
                reactionMilliseconds: Self.shotClockSeconds * 1_000
            )
        }
    }

    private func resolve(selectedEvent: MatchEventType, reactionMilliseconds: Int) async {
        do {
            let result = try await playUseCase.execute(
                challenge: challenge,
                selectedEvent: selectedEvent,
                reactionMilliseconds: reactionMilliseconds,
                currentStreak: streak
            )
            lastResult = result
            progress = result.updatedProgress
            streak = result.isCorrect ? streak + 1 : 0
            roundsInSession += 1
        } catch {
            errorMessage = "The call could not be recorded."
        }
    }

    static let defaultChallenges: [ReflexCallChallenge] = [
        ReflexCallChallenge(
            prompt: "Net ripple. Crowd erupts.",
            detail: "The ball fully crossed the line before the keeper recovered it.",
            options: [.goal, .foul, .substitution],
            correctEvent: .goal
        ),
        ReflexCallChallenge(
            prompt: "Late sliding contact.",
            detail: "Play stops after a reckless challenge near midfield.",
            options: [.foul, .yellowCard, .goal],
            correctEvent: .yellowCard
        ),
        ReflexCallChallenge(
            prompt: "Number board raised.",
            detail: "One player leaves as a teammate waits at the touchline.",
            options: [.substitution, .redCard, .foul],
            correctEvent: .substitution
        ),
        ReflexCallChallenge(
            prompt: "Denial of a clear chance.",
            detail: "A defender deliberately stops the final attacker outside the box.",
            options: [.redCard, .yellowCard, .goal],
            correctEvent: .redCard
        ),
        ReflexCallChallenge(
            prompt: "Whistle after a push.",
            detail: "Possession changes, but no card is shown.",
            options: [.foul, .substitution, .yellowCard],
            correctEvent: .foul
        )
    ]
}
