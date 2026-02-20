import Foundation
import Combine
import EngineSwift

public enum AIConfidence: String, CaseIterable {
    case low
    case medium
    case high
}

public struct AISuggestion: Equatable {
    public let suggestedCategoryId: String
    public let aiConfidence: AIConfidence
    public let reasoning: String
}

public struct MissingInputContext: Equatable {
    public let perspective: UsagePerspective
    public let itemDescription: String
    public let confirmedCategory: String
    public let priceProvided: Bool
    public let frequencyOverrideProvided: Bool
}

public protocol AIService {
    func suggestUsageModel(userText: String, metadata: [String: String]?) throws -> AISuggestion?
    func explainAssumptions(_ assumptions: [Assumption]) throws -> String
    func suggestMissingInputs(_ currentState: MissingInputContext) throws -> [String]
}

public enum AIServiceError: Error {
    case unavailable
}

public struct LocalAdvisoryAIService: AIService {
    private let catalog: [String: UsageModel]

    public init(catalog: [String: UsageModel] = UsageCatalog.models) {
        self.catalog = catalog
    }

    public func suggestUsageModel(userText: String, metadata: [String: String]?) throws -> AISuggestion? {
        let text = normalize(userText)
        guard !text.isEmpty else {
            return nil
        }

        let scores = catalog.map { key, model in
            let searchable = [
                model.category.replacingOccurrences(of: "_", with: " "),
                model.unit.rawValue,
                model.assumptions.map(\.description).joined(separator: " "),
            ].joined(separator: " ")
            let tokens = normalize(searchable).split(separator: " ").map(String.init)
            let queryTokens = Set(text.split(separator: " ").map(String.init))
            let matches = queryTokens.intersection(tokens)
            return (key: key, score: matches.count, matches: Array(matches).sorted())
        }
        .sorted { lhs, rhs in
            if lhs.score == rhs.score {
                return lhs.key < rhs.key
            }
            return lhs.score > rhs.score
        }

        guard let top = scores.first, top.score > 0 else {
            return nil
        }

        let confidence: AIConfidence
        switch top.score {
        case 4...:
            confidence = .high
        case 2...:
            confidence = .medium
        default:
            confidence = .low
        }

        let reasoning: String
        if top.matches.isEmpty {
            reasoning = "Matched by category keywords."
        } else {
            reasoning = "Matched terms: \(top.matches.joined(separator: ", "))."
        }

        return AISuggestion(
            suggestedCategoryId: top.key,
            aiConfidence: confidence,
            reasoning: reasoning
        )
    }

    public func explainAssumptions(_ assumptions: [Assumption]) throws -> String {
        if assumptions.isEmpty {
            return "No assumptions are available for this model."
        }

        let parts = assumptions.prefix(2).map(\.description)
        return "These assumptions describe typical usage patterns. Key points: \(parts.joined(separator: " "))"
    }

    public func suggestMissingInputs(_ currentState: MissingInputContext) throws -> [String] {
        var questions: [String] = []

        if currentState.itemDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            questions.append("What item are you evaluating?")
        }

        if currentState.confirmedCategory.isEmpty {
            questions.append("Which category best matches this item?")
        }

        if currentState.perspective == .dailyCost && !currentState.priceProvided {
            questions.append("What is the item price?")
        }

        if (currentState.perspective == .dailyFrequency || currentState.perspective == .dailyQuantity) && !currentState.frequencyOverrideProvided {
            questions.append("Do you want to enter your own daily frequency range?")
        }

        return questions
    }

    private func normalize(_ text: String) -> String {
        text
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

final class AppSettings: ObservableObject {
    @Published var aiAssistanceEnabled: Bool = true
}

struct InsightSnapshot: Identifiable, Equatable {
    let title: String
    let perspective: UsagePerspective
    let range: Range
    let confidence: Confidence
    let assumptions: [Assumption]

    var id: String {
        "\(title)|\(perspective.rawValue)|\(range.min)|\(range.median)|\(range.max)|\(confidence.rawValue)"
    }
}

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var recentSnapshots: [InsightSnapshot] = []
    let settings = AppSettings()

    func saveSnapshot(_ snapshot: InsightSnapshot) {
        recentSnapshots.removeAll { $0.id == snapshot.id }
        recentSnapshots.insert(snapshot, at: 0)
        if recentSnapshots.count > 10 {
            recentSnapshots = Array(recentSnapshots.prefix(10))
        }
    }
}

@MainActor
final class NewItemFlowViewModel: ObservableObject {
    @Published var itemDescription: String = ""
    @Published var confirmedCategory: String
    @Published var perspective: UsagePerspective = .dailyCost
    @Published var priceText: String = ""
    @Published var sizeText: String = ""
    @Published var frequencyMinText: String = ""
    @Published var frequencyMedianText: String = ""
    @Published var frequencyMaxText: String = ""
    @Published var adjustment: Adjustment? = nil

    @Published private(set) var aiSuggestion: AISuggestion?
    @Published private(set) var aiReasoningError: String?
    @Published private(set) var assumptionExplanation: String?
    @Published private(set) var missingInputQuestions: [String] = []

    let settings: AppSettings
    private let aiService: AIService

    init(settings: AppSettings, aiService: AIService = LocalAdvisoryAIService()) {
        self.settings = settings
        self.aiService = aiService
        self.confirmedCategory = UsageCatalog.models.keys.sorted().first ?? ""
    }

    var categories: [String] {
        UsageCatalog.models.keys.sorted()
    }

    var categoryMaturityLabel: String {
        UsageCatalog.models[confirmedCategory]?.maturity.rawValue ?? "unknown"
    }

    var canEstimate: Bool {
        if perspective == .dailyCost {
            return (Double(priceText) ?? 0) > 0 && !confirmedCategory.isEmpty
        }
        return !confirmedCategory.isEmpty
    }

    var activeUsageModel: UsageModel? {
        guard let base = UsageCatalog.models[confirmedCategory] else {
            return nil
        }
        guard let adjustment else {
            return base
        }
        return Engine.adjustUsageModel(usageModel: base, adjustment: adjustment)
    }

    var baseUsageModel: UsageModel? {
        UsageCatalog.models[confirmedCategory]
    }

    var frequencyOverride: Range? {
        guard
            let min = Double(frequencyMinText),
            let median = Double(frequencyMedianText),
            let max = Double(frequencyMaxText)
        else {
            return nil
        }

        return Range(min: min, median: median, max: max)
    }

    func refreshAdvisory() {
        aiReasoningError = nil
        aiSuggestion = nil
        missingInputQuestions = []
        assumptionExplanation = nil

        guard settings.aiAssistanceEnabled else {
            return
        }

        do {
            aiSuggestion = try aiService.suggestUsageModel(
                userText: itemDescription,
                metadata: ["perspective": perspective.rawValue]
            )

            if let model = activeUsageModel {
                assumptionExplanation = try aiService.explainAssumptions(model.assumptions)
            }

            missingInputQuestions = try aiService.suggestMissingInputs(
                MissingInputContext(
                    perspective: perspective,
                    itemDescription: itemDescription,
                    confirmedCategory: confirmedCategory,
                    priceProvided: (Double(priceText) ?? 0) > 0,
                    frequencyOverrideProvided: frequencyOverride != nil
                )
            )
        } catch {
            aiReasoningError = "AI advice is unavailable right now."
        }
    }

    func applySuggestedCategory() {
        guard settings.aiAssistanceEnabled, let suggestion = aiSuggestion else {
            return
        }
        confirmedCategory = suggestion.suggestedCategoryId
    }

    func estimation(using explicitAdjustment: Adjustment?) -> Result<EstimationResult, String> {
        guard let model = baseUsageModel else {
            return .failure("Select a valid category.")
        }

        let modelToEstimate: UsageModel
        if let explicitAdjustment {
            modelToEstimate = Engine.adjustUsageModel(usageModel: model, adjustment: explicitAdjustment)
        } else {
            modelToEstimate = model
        }

        do {
            let result = try Engine.estimate(
                perspective: perspective,
                price: Double(priceText),
                usageModel: modelToEstimate,
                inputs: UsageInputs(frequencyPerDay: frequencyOverride)
            )
            return .success(result)
        } catch {
            return .failure(error.localizedDescription)
        }
    }

    var currentEstimation: Result<EstimationResult, String> {
        estimation(using: adjustment)
    }

    var baselineEstimation: Result<EstimationResult, String> {
        estimation(using: nil)
    }

    var adjustedEstimation: Result<EstimationResult, String>? {
        guard let adjustment else {
            return nil
        }
        return estimation(using: adjustment)
    }

    var perspectiveTitle: String {
        switch perspective {
        case .dailyCost:
            return "Daily Cost"
        case .dailyQuantity:
            return "Daily Quantity"
        case .dailyFrequency:
            return "Daily Frequency"
        }
    }

    func setAdjustment(_ value: Adjustment?) {
        adjustment = value
    }

    func rangeText(for result: EstimationResult) -> String {
        let range = result.valueRange
        switch result.perspective {
        case .dailyCost:
            return String(format: "$%.2f - $%.2f (median $%.2f)", range.min, range.max, range.median)
        case .dailyQuantity, .dailyFrequency:
            let suffix = result.perspective == .dailyQuantity ? "units/day" : "times/day"
            return String(format: "%.2f - %.2f %@ (median %.2f)", range.min, range.max, suffix, range.median)
        }
    }

    func exportSummary() -> String? {
        guard case let .success(result) = currentEstimation else {
            return nil
        }

        let title = itemDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? confirmedCategory : itemDescription
        let assumptionsText = result.assumptions.map { "- [\($0.type.rawValue)] \($0.description)" }.joined(separator: "\n")

        return """
        Usage Awareness Summary

        Item: \(title)
        Category: \(confirmedCategory)
        Perspective: \(result.perspective.rawValue)
        Estimate Range: \(rangeText(for: result))
        Confidence: \(result.confidence.rawValue)

        Assumptions:
        \(assumptionsText)

        This is an estimate based on typical usage.
        """
    }

    func makeSnapshot() -> InsightSnapshot? {
        guard case let .success(result) = currentEstimation else {
            return nil
        }

        let title = itemDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? confirmedCategory : itemDescription
        return InsightSnapshot(
            title: title,
            perspective: result.perspective,
            range: result.valueRange,
            confidence: result.confidence,
            assumptions: result.assumptions
        )
    }
}
