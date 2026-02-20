import Foundation

public struct Range: Equatable {
    public let min: Double
    public let median: Double
    public let max: Double

    public init(min: Double, median: Double, max: Double) {
        self.min = min
        self.median = median
        self.max = max
    }
}

public enum Confidence: String, CaseIterable {
    case low
    case medium
    case high
}

public enum Unit: String, CaseIterable {
    case item
    case ml
    case g
}

public enum UsagePerspective: String, CaseIterable, Identifiable {
    case dailyCost = "daily_cost"
    case dailyQuantity = "daily_quantity"
    case dailyFrequency = "daily_frequency"

    public var id: String { rawValue }
}

public enum AssumptionType: String {
    case catalog
    case user
    case system
}

public struct Assumption: Identifiable, Equatable {
    public let id: String
    public let type: AssumptionType
    public let description: String

    public init(id: String, type: AssumptionType, description: String) {
        self.id = id
        self.type = type
        self.description = description
    }
}

public struct UsagePattern: Equatable {
    public let frequencyPerDay: Range
    public let durationDays: Range

    public init(frequencyPerDay: Range, durationDays: Range) {
        self.frequencyPerDay = frequencyPerDay
        self.durationDays = durationDays
    }
}

public enum UsageModelMaturity: String {
    case experimental
    case stable
}

public struct UsageModel: Equatable {
    public let version: String
    public let category: String
    public let unit: Unit
    public let maturity: UsageModelMaturity
    public let typicalUsage: UsagePattern
    public let confidence: Confidence
    public let assumptions: [Assumption]

    public init(
        version: String = "v1",
        category: String,
        unit: Unit,
        maturity: UsageModelMaturity,
        typicalUsage: UsagePattern,
        confidence: Confidence,
        assumptions: [Assumption]
    ) {
        self.version = version
        self.category = category
        self.unit = unit
        self.maturity = maturity
        self.typicalUsage = typicalUsage
        self.confidence = confidence
        self.assumptions = assumptions
    }
}

public struct UsageInputs: Equatable {
    public let frequencyPerDay: Range?

    public init(frequencyPerDay: Range? = nil) {
        self.frequencyPerDay = frequencyPerDay
    }
}

public struct EstimationResult: Equatable {
    public let version: String
    public let perspective: UsagePerspective
    public let valueRange: Range
    public let confidence: Confidence
    public let assumptions: [Assumption]
    public let notes: String?

    public init(
        version: String = "v1",
        perspective: UsagePerspective,
        valueRange: Range,
        confidence: Confidence,
        assumptions: [Assumption],
        notes: String? = nil
    ) {
        self.version = version
        self.perspective = perspective
        self.valueRange = valueRange
        self.confidence = confidence
        self.assumptions = assumptions
        self.notes = notes
    }
}

public struct DailyCostEstimate: Equatable {
    public let version: String
    public let dailyCost: Range
    public let confidence: Confidence
    public let assumptions: [Assumption]
    public let notes: String?

    public init(
        version: String = "v1",
        dailyCost: Range,
        confidence: Confidence,
        assumptions: [Assumption],
        notes: String? = nil
    ) {
        self.version = version
        self.dailyCost = dailyCost
        self.confidence = confidence
        self.assumptions = assumptions
        self.notes = notes
    }
}

public enum Adjustment: String {
    case more
    case less
}

public enum EngineValidationCode: String, Equatable {
    case nonPositive
    case notFinite
    case unorderedRange
    case missingPrice
    case emptyAssumptions
}

public struct EngineValidationError: Error, Equatable {
    public let code: EngineValidationCode
    public let field: String
    public let message: String

    public init(code: EngineValidationCode, field: String, message: String) {
        self.code = code
        self.field = field
        self.message = message
    }
}

public enum EngineError: Error, LocalizedError, Equatable {
    case validation(EngineValidationError)

    public var errorDescription: String? {
        switch self {
        case let .validation(error):
            return error.message
        }
    }
}
