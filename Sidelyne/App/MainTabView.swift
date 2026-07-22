import SwiftUI

/// Root tab navigation shown once onboarding has been completed.
struct MainTabView: View {
    let dependencies: AppDependencies
    let onReplayOnboarding: () -> Void

    init(dependencies: AppDependencies, onReplayOnboarding: @escaping () -> Void = {}) {
        self.dependencies = dependencies
        self.onReplayOnboarding = onReplayOnboarding
    }

    var body: some View {
        TabView {
            MatchListView(dependencies: dependencies)
                .tabItem { Label("Matches", systemImage: "sportscourt.fill") }

            DashboardView(dependencies: dependencies)
                .tabItem { Label("Insights", systemImage: "waveform.path.ecg") }

            ReflexCallView(dependencies: dependencies)
                .tabItem { Label("Reflex Call", systemImage: "bolt.horizontal.circle.fill") }

            SettingsView(dependencies: dependencies, onReplayOnboarding: onReplayOnboarding)
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .tint(AppColor.accent)
    }
}

#Preview {
    MainTabView(dependencies: PreviewSupport.dependencies)
}
