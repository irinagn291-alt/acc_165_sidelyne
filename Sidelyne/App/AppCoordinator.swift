import Foundation
import Observation

/// Coordinates the application root flow and onboarding replay.
@Observable
@MainActor
final class AppCoordinator {
    private let defaults: UserDefaults
    private let onboardingKey = "hasCompletedOnboarding"

    private(set) var hasCompletedOnboarding: Bool

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.hasCompletedOnboarding = defaults.bool(forKey: onboardingKey)
    }

    func completeOnboarding() {
        defaults.set(true, forKey: onboardingKey)
        hasCompletedOnboarding = true
    }

    func replayOnboarding() {
        defaults.set(false, forKey: onboardingKey)
        hasCompletedOnboarding = false
    }
}

/// Coordinates the Reflex Call room state.
@Observable
@MainActor
final class GameCoordinator {
    enum Route {
        case briefing
        case playing
        case debrief
    }

    private(set) var route: Route = .briefing

    func start() {
        route = .playing
    }

    func showDebrief() {
        route = .debrief
    }

    func playAgain() {
        route = .playing
    }

    func returnToBriefing() {
        route = .briefing
    }
}
