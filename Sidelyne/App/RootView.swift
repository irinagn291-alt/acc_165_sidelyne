import SwiftData
import SwiftUI

/// Coordinates onboarding and the main broadcast console.
struct RootView: View {
    @State private var coordinator = AppCoordinator()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Group {
            if coordinator.hasCompletedOnboarding {
                MainTabView(
                    dependencies: AppDependencies(modelContext: modelContext),
                    onReplayOnboarding: coordinator.replayOnboarding
                )
            } else {
                OnboardingView(onFinish: coordinator.completeOnboarding)
                    .adaptiveReadableWidth(680)
            }
        }
        .tint(AppColor.accent)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewSupport.modelContainer)
}
