import Foundation

/// Persistence boundary for Reflex Call progression.
protocol GameProgressRepository: Sendable {
    func loadProgress() async throws -> ReflexCallProgress
    func saveProgress(_ progress: ReflexCallProgress) async throws
    func resetProgress() async throws
}
