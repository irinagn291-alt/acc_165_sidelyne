import Foundation

/// UserDefaults-backed storage for lightweight game progression.
final class UserDefaultsGameProgressRepository: GameProgressRepository, @unchecked Sendable {
    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = "reflexCallProgress") {
        self.defaults = defaults
        self.key = key
    }

    func loadProgress() async throws -> ReflexCallProgress {
        guard let data = defaults.data(forKey: key) else {
            return .empty
        }
        return try JSONDecoder().decode(ReflexCallProgress.self, from: data)
    }

    func saveProgress(_ progress: ReflexCallProgress) async throws {
        defaults.set(try JSONEncoder().encode(progress), forKey: key)
    }

    func resetProgress() async throws {
        defaults.removeObject(forKey: key)
    }
}
