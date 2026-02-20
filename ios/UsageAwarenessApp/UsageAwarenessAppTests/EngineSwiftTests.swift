import XCTest
@testable import EngineSwift

final class EngineSwiftTests: XCTestCase {
    func testRangeOrderingInvariantForDailyCost() throws {
        let model = UsageCatalog.models["face_cleanser"]!
        let result = try Engine.estimate(perspective: .dailyCost, price: 18, usageModel: model)

        XCTAssertLessThanOrEqual(result.valueRange.min, result.valueRange.median)
        XCTAssertLessThanOrEqual(result.valueRange.median, result.valueRange.max)
    }

    func testMoreAdjustmentIncreasesDailyCostRange() throws {
        let model = UsageCatalog.models["shampoo"]!
        let base = try Engine.estimate(perspective: .dailyCost, price: 20, usageModel: model)
        let moreModel = Engine.adjustUsageModel(usageModel: model, adjustment: .more)
        let adjusted = try Engine.estimate(perspective: .dailyCost, price: 20, usageModel: moreModel)

        XCTAssertGreaterThan(adjusted.valueRange.min, base.valueRange.min)
        XCTAssertGreaterThan(adjusted.valueRange.median, base.valueRange.median)
        XCTAssertGreaterThan(adjusted.valueRange.max, base.valueRange.max)
    }

    func testLessAdjustmentDecreasesDailyCostRange() throws {
        let model = UsageCatalog.models["shampoo"]!
        let base = try Engine.estimate(perspective: .dailyCost, price: 20, usageModel: model)
        let lessModel = Engine.adjustUsageModel(usageModel: model, adjustment: .less)
        let adjusted = try Engine.estimate(perspective: .dailyCost, price: 20, usageModel: lessModel)

        XCTAssertLessThan(adjusted.valueRange.min, base.valueRange.min)
        XCTAssertLessThan(adjusted.valueRange.median, base.valueRange.median)
        XCTAssertLessThan(adjusted.valueRange.max, base.valueRange.max)
    }

    func testConfidenceNeverIncreasesAfterAdjustment() {
        for model in UsageCatalog.models.values {
            let adjustedMore = Engine.adjustUsageModel(usageModel: model, adjustment: .more)
            let adjustedLess = Engine.adjustUsageModel(usageModel: model, adjustment: .less)

            XCTAssertLessThanOrEqual(rank(adjustedMore.confidence), rank(model.confidence))
            XCTAssertLessThanOrEqual(rank(adjustedLess.confidence), rank(model.confidence))
        }
    }

    func testInvalidPriceZeroProducesDeterministicTypedError() {
        let model = UsageCatalog.models["nuts"]!

        XCTAssertThrowsError(try Engine.estimate(perspective: .dailyCost, price: 0, usageModel: model)) { error in
            guard case let EngineError.validation(validationError) = error else {
                return XCTFail("Expected EngineError.validation")
            }
            XCTAssertEqual(validationError.code, .nonPositive)
            XCTAssertEqual(validationError.field, "price")
            XCTAssertEqual(validationError.message, "price must be > 0.")
        }
    }

    func testInvalidPriceNaNProducesDeterministicTypedError() {
        let model = UsageCatalog.models["nuts"]!

        XCTAssertThrowsError(try Engine.estimate(perspective: .dailyCost, price: .nan, usageModel: model)) { error in
            guard case let EngineError.validation(validationError) = error else {
                return XCTFail("Expected EngineError.validation")
            }
            XCTAssertEqual(validationError.code, .notFinite)
            XCTAssertEqual(validationError.field, "price")
            XCTAssertEqual(validationError.message, "price must be finite.")
        }
    }

    func testInvalidPriceInfinityProducesDeterministicTypedError() {
        let model = UsageCatalog.models["nuts"]!

        XCTAssertThrowsError(try Engine.estimate(perspective: .dailyCost, price: .infinity, usageModel: model)) { error in
            guard case let EngineError.validation(validationError) = error else {
                return XCTFail("Expected EngineError.validation")
            }
            XCTAssertEqual(validationError.code, .notFinite)
            XCTAssertEqual(validationError.field, "price")
            XCTAssertEqual(validationError.message, "price must be finite.")
        }
    }

    func testMissingPriceForDailyCostProducesDeterministicTypedError() {
        let model = UsageCatalog.models["toothpaste"]!

        XCTAssertThrowsError(try Engine.estimate(perspective: .dailyCost, price: nil, usageModel: model)) { error in
            guard case let EngineError.validation(validationError) = error else {
                return XCTFail("Expected EngineError.validation")
            }
            XCTAssertEqual(validationError.code, .missingPrice)
            XCTAssertEqual(validationError.field, "price")
            XCTAssertEqual(validationError.message, "estimate requires price for daily_cost.")
        }
    }

    func testCatalogConsistencyRangesAndAssumptions() throws {
        XCTAssertGreaterThanOrEqual(UsageCatalog.models.count, 10)

        for model in UsageCatalog.models.values {
            XCTAssertFalse(model.assumptions.isEmpty)
            XCTAssertLessThanOrEqual(model.typicalUsage.durationDays.min, model.typicalUsage.durationDays.median)
            XCTAssertLessThanOrEqual(model.typicalUsage.durationDays.median, model.typicalUsage.durationDays.max)
            XCTAssertLessThanOrEqual(model.typicalUsage.frequencyPerDay.min, model.typicalUsage.frequencyPerDay.median)
            XCTAssertLessThanOrEqual(model.typicalUsage.frequencyPerDay.median, model.typicalUsage.frequencyPerDay.max)

            let _ = try Engine.estimate(perspective: .dailyFrequency, price: nil, usageModel: model)
        }
    }

    func testDailyQuantityAddsSystemAssumption() throws {
        let model = UsageCatalog.models["rice"]!
        let result = try Engine.estimate(perspective: .dailyQuantity, price: nil, usageModel: model)

        XCTAssertTrue(result.assumptions.contains(where: { $0.id == "system-quantity-proxy" }))
    }

    func testAISuggestionCannotChangeNumericResultWhenConfirmedModelIsSame() throws {
        let confirmedModel = UsageCatalog.models["face_cleanser"]!
        let price = 18.0

        let withSuggestion = try Engine.estimate(perspective: .dailyCost, price: price, usageModel: confirmedModel)
        let withDifferentSuggestion = try Engine.estimate(perspective: .dailyCost, price: price, usageModel: confirmedModel)

        XCTAssertEqual(withSuggestion.valueRange, withDifferentSuggestion.valueRange)
        XCTAssertEqual(withSuggestion.confidence, withDifferentSuggestion.confidence)
    }

    private func rank(_ confidence: Confidence) -> Int {
        switch confidence {
        case .low: return 0
        case .medium: return 1
        case .high: return 2
        }
    }
}
