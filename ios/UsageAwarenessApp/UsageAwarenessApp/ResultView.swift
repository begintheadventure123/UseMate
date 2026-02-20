import SwiftUI
import EngineSwift
import UIKit

struct ResultView: View {
    @StateObject var viewModel: NewItemFlowViewModel
    let onSaveSnapshot: (InsightSnapshot) -> Void

    @State private var exportText: String = ""
    @State private var isShowingShareSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                inputSection
                aiSection
                detailsSection
                perspectiveSection
                insightSection
                adjustmentSection
                compareSection
                navigationDetailsSection
                exportSection
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("New Item")
        .onAppear {
            viewModel.refreshAdvisory()
        }
        .onChange(of: viewModel.settings.aiAssistanceEnabled) { _ in
            viewModel.refreshAdvisory()
        }
        .sheet(isPresented: $isShowingShareSheet) {
            ShareSheet(activityItems: [exportText])
        }
    }

    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("1. Describe item")
                .font(.headline)
            TextField("Item description", text: $viewModel.itemDescription)
                .textFieldStyle(.roundedBorder)
            Toggle("AI Assistance", isOn: $viewModel.settings.aiAssistanceEnabled)
                .onChange(of: viewModel.settings.aiAssistanceEnabled) { _ in
                    viewModel.refreshAdvisory()
                }
            Text("This is an estimate. Based on typical usage.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .cardStyle()
    }

    @ViewBuilder
    private var aiSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("2. Category suggestion")
                .font(.headline)

            if viewModel.settings.aiAssistanceEnabled {
                if let suggestion = viewModel.aiSuggestion {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("AI suggestion: \(formatCategory(suggestion.suggestedCategoryId))")
                            .font(.subheadline.weight(.semibold))
                        ConfidenceBadge(title: suggestion.aiConfidence.rawValue, color: .blue)
                        Text(suggestion.reasoning)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button("Use AI Suggestion") {
                            viewModel.applySuggestedCategory()
                            viewModel.refreshAdvisory()
                        }
                        .buttonStyle(.bordered)
                    }
                } else {
                    Text("AI has no strong category suggestion yet.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if let error = viewModel.aiReasoningError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                if !viewModel.missingInputQuestions.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Missing-input questions")
                            .font(.subheadline.weight(.semibold))
                        ForEach(viewModel.missingInputQuestions, id: \.self) { question in
                            Text("- \(question)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } else {
                Text("AI assistance is off. Manual flow remains fully available.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Picker("Category", selection: $viewModel.confirmedCategory) {
                ForEach(viewModel.categories, id: \.self) { key in
                    Text(formatCategory(key)).tag(key)
                }
            }
            .pickerStyle(.menu)
            .onChange(of: viewModel.confirmedCategory) { _ in
                viewModel.refreshAdvisory()
            }

            Text("Model maturity: \(viewModel.categoryMaturityLabel)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .cardStyle()
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("3. Item details")
                .font(.headline)
            TextField("Price", text: $viewModel.priceText)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .onChange(of: viewModel.priceText) { _ in
                    viewModel.refreshAdvisory()
                }

            TextField("Package size (optional)", text: $viewModel.sizeText)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)

            if viewModel.perspective == .dailyQuantity || viewModel.perspective == .dailyFrequency {
                Text("Optional: your daily frequency range")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                HStack {
                    TextField("Min", text: $viewModel.frequencyMinText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    TextField("Median", text: $viewModel.frequencyMedianText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    TextField("Max", text: $viewModel.frequencyMaxText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }
            }
        }
        .cardStyle()
    }

    private var perspectiveSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("4. Perspective")
                .font(.headline)
            Picker("Perspective", selection: $viewModel.perspective) {
                Text("Daily Cost").tag(UsagePerspective.dailyCost)
                Text("Daily Quantity").tag(UsagePerspective.dailyQuantity)
                Text("Daily Frequency").tag(UsagePerspective.dailyFrequency)
            }
            .pickerStyle(.segmented)
            .onChange(of: viewModel.perspective) { _ in
                viewModel.refreshAdvisory()
            }
        }
        .cardStyle()
    }

    @ViewBuilder
    private var insightSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("5. Insight")
                .font(.headline)
            switch viewModel.currentEstimation {
            case let .success(result):
                Text(viewModel.rangeText(for: result))
                    .font(.title3.weight(.semibold))
                RangeBar(range: result.valueRange)
                ConfidenceBadge(title: result.confidence.rawValue, color: color(for: result.confidence))
                Text("This is an estimate")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("Based on typical usage")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                AssumptionsList(assumptions: result.assumptions)
            case let .failure(message):
                Text(message)
                    .foregroundStyle(.red)
            }
        }
        .cardStyle()
    }

    private var adjustmentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("6. Adjust")
                .font(.headline)
            HStack {
                Button("More") {
                    viewModel.setAdjustment(.more)
                }
                .buttonStyle(.borderedProminent)

                Button("Less") {
                    viewModel.setAdjustment(.less)
                }
                .buttonStyle(.borderedProminent)

                Button("Clear") {
                    viewModel.setAdjustment(nil)
                }
                .buttonStyle(.bordered)
            }
            Text("Adjustment: \(viewModel.adjustment?.rawValue ?? "none")")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .cardStyle()
    }

    @ViewBuilder
    private var compareSection: some View {
        if let adjustment = viewModel.adjustment,
           case let .success(before) = viewModel.baselineEstimation,
           case let .success(after) = viewModel.estimation(using: adjustment) {
            CompareCard(
                title: "Before vs After",
                before: viewModel.rangeText(for: before),
                after: viewModel.rangeText(for: after)
            )
        }
    }

    private var navigationDetailsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("7. Explore details")
                .font(.headline)
            if let model = viewModel.activeUsageModel,
               case let .success(result) = viewModel.currentEstimation {
                NavigationLink("Model details") {
                    ModelDetailsView(model: model)
                }
                NavigationLink("Assumptions") {
                    AssumptionsDetailView(
                        assumptions: result.assumptions,
                        aiExplanation: viewModel.assumptionExplanation
                    )
                }
                NavigationLink("Confidence meaning") {
                    ConfidenceMeaningView()
                }
            }
        }
        .cardStyle()
    }

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("8. Save or export")
                .font(.headline)
            HStack {
                Button("Export") {
                    guard let summary = viewModel.exportSummary() else {
                        return
                    }
                    exportText = summary
                    isShowingShareSheet = true
                }
                .buttonStyle(.bordered)

                Button("Save to Home") {
                    guard let snapshot = viewModel.makeSnapshot() else {
                        return
                    }
                    onSaveSnapshot(snapshot)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .cardStyle()
    }

    private func formatCategory(_ category: String) -> String {
        category.replacingOccurrences(of: "_", with: " ")
    }

    private func color(for confidence: Confidence) -> Color {
        switch confidence {
        case .high:
            return .green
        case .medium:
            return .orange
        case .low:
            return .red
        }
    }
}

private struct ModelDetailsView: View {
    let model: UsageModel

    var body: some View {
        List {
            Section("Category") {
                Text(model.category.replacingOccurrences(of: "_", with: " "))
                Text("Maturity: \(model.maturity.rawValue)")
                Text("Version: \(model.version)")
            }

            Section("Usage Model") {
                Text(String(format: "Frequency/day: %.2f - %.2f (median %.2f)", model.typicalUsage.frequencyPerDay.min, model.typicalUsage.frequencyPerDay.max, model.typicalUsage.frequencyPerDay.median))
                Text(String(format: "Duration days: %.2f - %.2f (median %.2f)", model.typicalUsage.durationDays.min, model.typicalUsage.durationDays.max, model.typicalUsage.durationDays.median))
            }
        }
        .navigationTitle("Model Details")
    }
}

private struct AssumptionsDetailView: View {
    let assumptions: [Assumption]
    let aiExplanation: String?

    var body: some View {
        List {
            if let aiExplanation {
                Section("AI explanation") {
                    Text(aiExplanation)
                }
            }

            Section("Structured assumptions") {
                ForEach(assumptions) { assumption in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("[\(assumption.type.rawValue)]")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(assumption.description)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .navigationTitle("Assumptions")
    }
}

private struct ConfidenceMeaningView: View {
    var body: some View {
        List {
            Section("Confidence levels") {
                Text("High: stable category patterns with narrower uncertainty.")
                Text("Medium: typical patterns are available but still variable.")
                Text("Low: limited certainty or broader variation.")
            }
            Section("Reminder") {
                Text("Confidence is about estimate reliability, not personal correctness.")
                Text("This is an estimate based on typical usage.")
            }
        }
        .navigationTitle("Confidence")
    }
}

struct RangeBar: View {
    let range: Range

    var body: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, 1)
            let span = max(range.max - range.min, 0.0001)
            let medianOffset = CGFloat((range.median - range.min) / span) * width

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 10)

                Capsule()
                    .fill(Color.accentColor.opacity(0.35))
                    .frame(width: width, height: 10)

                Rectangle()
                    .fill(Color.accentColor)
                    .frame(width: 2, height: 18)
                    .offset(x: min(max(medianOffset, 0), width) - 1, y: -4)
            }
        }
        .frame(height: 20)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Range bar")
        .accessibilityValue(String(format: "Minimum %.2f, median %.2f, maximum %.2f", range.min, range.median, range.max))
    }
}

struct ConfidenceBadge: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title.capitalized)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

struct AssumptionsList: View {
    let assumptions: [Assumption]
    @State private var expanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $expanded) {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(assumptions) { assumption in
                    HStack(alignment: .top, spacing: 6) {
                        Text("[\(assumption.type.rawValue)]")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(assumption.description)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.top, 4)
        } label: {
            Text("Assumptions")
                .font(.subheadline.weight(.semibold))
        }
    }
}

struct CompareCard: View {
    let title: String
    let before: String
    let after: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text("Before: \(before)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("After: \(after)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .cardStyle()
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

private extension View {
    func cardStyle() -> some View {
        padding(14)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
