import Foundation

/// A drift-free stopwatch: elapsed time is always derived from a stored start
/// instant plus previously accumulated seconds, never by summing timer ticks.
struct MatchClockState: Codable, Hashable, Sendable {
    var accumulatedSeconds: TimeInterval
    var runStartedAt: Date?

    init(accumulatedSeconds: TimeInterval = 0, runStartedAt: Date? = nil) {
        self.accumulatedSeconds = accumulatedSeconds
        self.runStartedAt = runStartedAt
    }

    var isRunning: Bool { runStartedAt != nil }

    /// Elapsed seconds as of the given instant (defaults to now). Safe to call
    /// repeatedly from a UI timer without accumulating any error.
    func elapsedSeconds(asOf now: Date = Date()) -> TimeInterval {
        guard let runStartedAt else { return accumulatedSeconds }
        return accumulatedSeconds + now.timeIntervalSince(runStartedAt)
    }

    mutating func start(at date: Date = Date()) {
        guard runStartedAt == nil else { return }
        runStartedAt = date
    }

    mutating func pause(at date: Date = Date()) {
        guard let startedAt = runStartedAt else { return }
        accumulatedSeconds += date.timeIntervalSince(startedAt)
        runStartedAt = nil
    }

    mutating func reset() {
        accumulatedSeconds = 0
        runStartedAt = nil
    }
}
