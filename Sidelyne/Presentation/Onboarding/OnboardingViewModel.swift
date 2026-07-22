import Foundation
import Observation

/// Drives the playable first-match broadcast rehearsal.
@Observable
@MainActor
final class OnboardingViewModel {
    enum Step: Int, CaseIterable {
        case teams
        case clock
        case events
        case report
    }

    var step: Step = .teams
    var homeTeamName = "Northside"
    var awayTeamName = "City Eleven"
    private(set) var clockStarted = false
    private(set) var loggedEvents: Set<MatchEventType> = []

    var canAdvance: Bool {
        switch step {
        case .teams:
            !homeTeamName.trimmingCharacters(in: .whitespaces).isEmpty &&
                !awayTeamName.trimmingCharacters(in: .whitespaces).isEmpty
        case .clock:
            clockStarted
        case .events:
            [.goal, .yellowCard, .substitution].allSatisfy(loggedEvents.contains)
        case .report:
            true
        }
    }

    var progress: Double {
        Double(step.rawValue + 1) / Double(Step.allCases.count)
    }

    func startClock() {
        clockStarted = true
    }

    func log(_ event: MatchEventType) {
        loggedEvents.insert(event)
    }

    func advance(onFinish: () -> Void) {
        guard canAdvance else { return }
        if step == .report {
            onFinish()
        } else if let next = Step(rawValue: step.rawValue + 1) {
            step = next
        }
    }

    func skipToReport() {
        step = .report
    }
}
