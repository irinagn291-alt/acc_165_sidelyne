import Foundation
import SwiftData

/// In-memory dependency graph reused by every `#Preview`.
@MainActor
enum PreviewSupport {
    static let modelContainer: ModelContainer = {
        let schema = Schema(AppSchema.allModels)
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create preview ModelContainer: \(error)")
        }
    }()

    static let dependencies = AppDependencies(modelContext: modelContainer.mainContext)
}
