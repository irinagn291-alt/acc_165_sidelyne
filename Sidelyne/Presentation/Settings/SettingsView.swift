import SwiftUI

private enum AppearanceOption: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct SettingsView: View {
    @AppStorage("appearanceOption") private var appearanceRaw = AppearanceOption.system.rawValue
    @AppStorage("defaultSportType") private var defaultSportTypeRaw = SportType.soccer.rawValue
    @State private var viewModel: SettingsViewModel
    @State private var isShowingResetConfirmation = false
    let onReplayOnboarding: () -> Void

    init(dependencies: AppDependencies, onReplayOnboarding: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: dependencies.makeSettingsViewModel())
        self.onReplayOnboarding = onReplayOnboarding
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $appearanceRaw) {
                        ForEach(AppearanceOption.allCases) { option in
                            Text(option.title).tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Default sport template") {
                    Picker("Default", selection: $defaultSportTypeRaw) {
                        ForEach(SportType.allCases) { sport in
                            Text(sport.displayName).tag(sport.rawValue)
                        }
                    }
                }

                Section("Control room") {
                    Button("Replay broadcast rehearsal") {
                        onReplayOnboarding()
                    }
                }

                Section("Data") {
                    Button("Reset all matches and stats", role: .destructive) {
                        isShowingResetConfirmation = true
                    }
                }

                Section("About") {
                    LabeledContent("Version", value: Bundle.main.appVersion)
                    Text("Sidelyne — live match control from the sideline. A clean tool for coaches and officials: no betting, odds, or money features.")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColor.text.opacity(0.6))
                }
            }
            .navigationTitle("Settings")
            .alert("Reset all data?", isPresented: $isShowingResetConfirmation) {
                Button("Reset", role: .destructive) {
                    Task { await viewModel.resetAllData() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("All matches, events, and player statistics will be permanently deleted.")
            }
            .alert("Data cleared", isPresented: $viewModel.didResetData) {
                Button("OK", role: .cancel) {}
            }
        }
        .preferredColorScheme(AppearanceOption(rawValue: appearanceRaw)?.colorScheme)
    }
}

private extension Bundle {
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsView(dependencies: PreviewSupport.dependencies)
}
