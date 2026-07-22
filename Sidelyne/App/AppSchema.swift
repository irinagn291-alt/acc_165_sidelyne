import SwiftData

/// Central registry of SwiftData model types for Sidelyne.
/// Add each new @Model type to `allModels` as it is implemented.
enum AppSchema {
    static let allModels: [any PersistentModel.Type] = [
        MatchModel.self,
        MatchEventModel.self,
        PlayerModel.self,
    ]
}
