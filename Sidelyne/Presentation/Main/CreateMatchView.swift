import SwiftUI

struct CreateMatchView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("defaultSportType") private var defaultSportTypeRaw = SportType.soccer.rawValue
    @State private var viewModel: CreateMatchViewModel
    let onCreated: (Match) -> Void

    init(dependencies: AppDependencies, onCreated: @escaping (Match) -> Void) {
        _viewModel = State(initialValue: dependencies.makeCreateMatchViewModel())
        self.onCreated = onCreated
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Teams") {
                    TextField("Home team", text: $viewModel.homeTeamName)
                    TextField("Away team", text: $viewModel.awayTeamName)
                }

                Section("Sport") {
                    Picker("Template", selection: $viewModel.selectedSport) {
                        ForEach(SportType.allCases) { sport in
                            Text(sport.displayName).tag(sport)
                        }
                    }
                    .pickerStyle(.menu)
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("New match")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Create") {
                        Task {
                            if let match = await viewModel.createMatch() {
                                onCreated(match)
                                dismiss()
                            }
                        }
                    }
                    .disabled(!viewModel.canCreate || viewModel.isSaving)
                }
            }
            .onAppear {
                if let savedSport = SportType(rawValue: defaultSportTypeRaw) {
                    viewModel.selectedSport = savedSport
                }
            }
        }
    }
}

#Preview {
    CreateMatchView(dependencies: PreviewSupport.dependencies, onCreated: { _ in })
}
