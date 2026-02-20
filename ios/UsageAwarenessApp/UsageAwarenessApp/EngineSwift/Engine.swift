import Foundation

public enum Engine {
    private static let quantityProxyAssumption = Assumption(
        id: "system-quantity-proxy",
        type: .system,
        description: "Daily quantity uses frequency per day as a proxy; per-use quantity is not modeled."
    )

    public static func estimate(
        perspective: UsagePerspective,
        price: Double?,
        usageModel: UsageModel,
        inputs: UsageInputs? = nil
    ) throws -> EstimationResult {
        try assertRange(usageModel.typicalUsage.durationDays, label: "durationDays")
        try assertRange(usageModel.typicalUsage.frequencyPerDay, label: "frequencyPerDay")

        if usageModel.assumptions.isEmpty {
            throw EngineError.validation(
                EngineValidationError(
                    code: .emptyAssumptions,
                    field: "assumptions",
                    message: "estimate requires non-empty assumptions."
                )
            )
        }

        let frequencyRange = inputs?.frequencyPerDay ?? usageModel.typicalUsage.frequencyPerDay
        if inputs?.frequencyPerDay != nil {
            try assertRange(frequencyRange, label: "inputs.frequencyPerDay")
        }

        switch perspective {
        case .dailyCost:
            guard let price else {
                throw EngineError.validation(
                    EngineValidationError(
                        code: .missingPrice,
                        field: "price",
                        message: "estimate requires price for daily_cost."
                    )
                )
            }
            try assertPositiveFinite(price, label: "price")
            let duration = usageModel.typicalUsage.durationDays
            return EstimationResult(
                perspective: perspective,
                valueRange: Range(
                    min: price / duration.max,
                    median: price / duration.median,
                    max: price / duration.min
                ),
                confidence: usageModel.confidence,
                assumptions: usageModel.assumptions
            )
        case .dailyFrequency:
            return EstimationResult(
                perspective: perspective,
                valueRange: frequencyRange,
                confidence: usageModel.confidence,
                assumptions: usageModel.assumptions
            )
        case .dailyQuantity:
            return EstimationResult(
                perspective: perspective,
                valueRange: frequencyRange,
                confidence: usageModel.confidence,
                assumptions: usageModel.assumptions + [quantityProxyAssumption]
            )
        }
    }

    public static func estimateDailyCost(price: Double, usageModel: UsageModel) throws -> DailyCostEstimate {
        let estimation = try estimate(
            perspective: .dailyCost,
            price: price,
            usageModel: usageModel,
            inputs: nil
        )

        return DailyCostEstimate(
            version: estimation.version,
            dailyCost: estimation.valueRange,
            confidence: estimation.confidence,
            assumptions: estimation.assumptions,
            notes: estimation.notes
        )
    }

    public static func adjustUsageModel(usageModel: UsageModel, adjustment: Adjustment) -> UsageModel {
        let factor: Double = adjustment == .more ? 0.8 : 1.2
        let duration = usageModel.typicalUsage.durationDays

        let adjustedDuration = Range(
            min: duration.min * factor,
            median: duration.median * factor,
            max: duration.max * factor
        )

        let adjustedConfidence = lowerConfidence(usageModel.confidence)
        let adjustmentAssumption = Assumption(
            id: "user-adjustment-\(adjustment.rawValue)",
            type: .user,
            description: "Adjusted usage to \"\(adjustment.rawValue)\" to reflect a \(adjustment == .more ? "faster" : "slower") consumption pace."
        )

        return UsageModel(
            version: usageModel.version,
            category: usageModel.category,
            unit: usageModel.unit,
            maturity: usageModel.maturity,
            typicalUsage: UsagePattern(
                frequencyPerDay: usageModel.typicalUsage.frequencyPerDay,
                durationDays: adjustedDuration
            ),
            confidence: adjustedConfidence,
            assumptions: usageModel.assumptions + [adjustmentAssumption]
        )
    }

    public static func adjustUsageModel(model: UsageModel, adjustment: Adjustment) -> UsageModel {
        adjustUsageModel(usageModel: model, adjustment: adjustment)
    }

    private static func assertPositiveFinite(_ value: Double, label: String) throws {
        if !value.isFinite {
            throw EngineError.validation(
                EngineValidationError(
                    code: .notFinite,
                    field: label,
                    message: "\(label) must be finite."
                )
            )
        }

        if value <= 0 {
            throw EngineError.validation(
                EngineValidationError(
                    code: .nonPositive,
                    field: label,
                    message: "\(label) must be > 0."
                )
            )
        }
    }

    private static func assertRange(_ range: Range, label: String) throws {
        try assertPositiveFinite(range.min, label: "\(label).min")
        try assertPositiveFinite(range.median, label: "\(label).median")
        try assertPositiveFinite(range.max, label: "\(label).max")

        if range.min > range.median || range.median > range.max {
            throw EngineError.validation(
                EngineValidationError(
                    code: .unorderedRange,
                    field: label,
                    message: "\(label) must be ordered (min <= median <= max)."
                )
            )
        }
    }

    private static func lowerConfidence(_ confidence: Confidence) -> Confidence {
        switch confidence {
        case .high:
            return .medium
        case .medium:
            return .low
        case .low:
            return .low
        }
    }
}
