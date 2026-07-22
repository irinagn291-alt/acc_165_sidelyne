import UIKit

/// Stateless haptics wrapper — the only "singleton-like" shared service in the
/// app, injected everywhere rather than accessed globally.
@MainActor
final class HapticsService {
    /// Crisp, heavy tap feedback for the "moment of outcome" — every logged event.
    func eventLogged() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    func undoPerformed() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func selectionChanged() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
