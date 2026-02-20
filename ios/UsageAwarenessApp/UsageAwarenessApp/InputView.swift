import SwiftUI

struct InputView: View {
    @ObservedObject var homeViewModel: HomeViewModel
    @State private var isShowingSettings = false

    var body: some View {
        List {
            Section {
                NavigationLink {
                    ResultView(
                        viewModel: NewItemFlowViewModel(settings: homeViewModel.settings),
                        onSaveSnapshot: { snapshot in
                            homeViewModel.saveSnapshot(snapshot)
                        }
                    )
                } label: {
                    Label("Start New Item", systemImage: "plus.circle.fill")
                        .font(.headline)
                }
            } header: {
                Text("Usage Awareness")
            } footer: {
                Text("This is an estimate. Based on typical usage.")
            }

            Section("Recent Items") {
                if homeViewModel.recentSnapshots.isEmpty {
                    Text("No recent estimates yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(homeViewModel.recentSnapshots) { snapshot in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(snapshot.title)
                                .font(.headline)
                            Text(snapshot.perspective.rawValue.replacingOccurrences(of: "_", with: " "))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.2f - %.2f (median %.2f)", snapshot.range.min, snapshot.range.max, snapshot.range.median))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Home")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Settings") {
                    isShowingSettings = true
                }
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(settings: homeViewModel.settings)
        }
    }
}

struct SettingsView: View {
    @ObservedObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Assistance") {
                    Toggle("AI Assistance", isOn: $settings.aiAssistanceEnabled)
                    Text("AI only suggests categories, explains assumptions, and asks follow-up questions. Numeric estimates are deterministic engine outputs.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
