import Foundation

public enum UsageCatalog {
    public static let models: [String: UsageModel] = [
        "face_cleanser": UsageModel(
            category: "face_cleanser",
            unit: .ml,
            maturity: .stable,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 1, median: 2, max: 3),
                durationDays: Range(min: 20, median: 45, max: 90)
            ),
            confidence: .medium,
            assumptions: [
                Assumption(id: "catalog-face_cleanser-1", type: .catalog, description: "Used for a standard face wash routine."),
                Assumption(id: "catalog-face_cleanser-2", type: .catalog, description: "Applied in small amounts per use."),
                Assumption(id: "catalog-face_cleanser-3", type: .catalog, description: "Usage varies with personal routine changes.")
            ]
        ),
        "shampoo": UsageModel(
            category: "shampoo",
            unit: .ml,
            maturity: .stable,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.3, median: 0.6, max: 1),
                durationDays: Range(min: 20, median: 50, max: 120)
            ),
            confidence: .medium,
            assumptions: [
                Assumption(id: "catalog-shampoo-1", type: .catalog, description: "Used for routine hair washing."),
                Assumption(id: "catalog-shampoo-2", type: .catalog, description: "Amount per wash varies by hair length."),
                Assumption(id: "catalog-shampoo-3", type: .catalog, description: "Washing frequency varies by week.")
            ]
        ),
        "nuts": UsageModel(
            category: "nuts",
            unit: .g,
            maturity: .experimental,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.1, median: 0.5, max: 1),
                durationDays: Range(min: 5, median: 14, max: 30)
            ),
            confidence: .low,
            assumptions: [
                Assumption(id: "catalog-nuts-1", type: .catalog, description: "Consumed as a snack or ingredient."),
                Assumption(id: "catalog-nuts-2", type: .catalog, description: "Portion size varies by person."),
                Assumption(id: "catalog-nuts-3", type: .catalog, description: "Some days are skipped.")
            ]
        ),
        "coffee_beans": UsageModel(
            category: "coffee_beans",
            unit: .g,
            maturity: .experimental,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.2, median: 0.7, max: 2),
                durationDays: Range(min: 10, median: 25, max: 60)
            ),
            confidence: .low,
            assumptions: [
                Assumption(id: "catalog-coffee_beans-1", type: .catalog, description: "Used for home-brewed coffee."),
                Assumption(id: "catalog-coffee_beans-2", type: .catalog, description: "Dose per cup varies by preference."),
                Assumption(id: "catalog-coffee_beans-3", type: .catalog, description: "Some days have no brewing.")
            ]
        ),
        "toothpaste": UsageModel(
            category: "toothpaste",
            unit: .ml,
            maturity: .stable,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 1, median: 2, max: 3),
                durationDays: Range(min: 25, median: 50, max: 90)
            ),
            confidence: .medium,
            assumptions: [
                Assumption(id: "catalog-toothpaste-1", type: .catalog, description: "Used for regular tooth brushing."),
                Assumption(id: "catalog-toothpaste-2", type: .catalog, description: "Amount per brush is consistent but small."),
                Assumption(id: "catalog-toothpaste-3", type: .catalog, description: "Some days include extra brushing.")
            ]
        ),
        "body_lotion": UsageModel(
            category: "body_lotion",
            unit: .ml,
            maturity: .stable,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.2, median: 0.6, max: 1.2),
                durationDays: Range(min: 15, median: 40, max: 90)
            ),
            confidence: .medium,
            assumptions: [
                Assumption(id: "catalog-body_lotion-1", type: .catalog, description: "Applied after showering or as needed."),
                Assumption(id: "catalog-body_lotion-2", type: .catalog, description: "Amount used varies by body area."),
                Assumption(id: "catalog-body_lotion-3", type: .catalog, description: "Usage increases during dry seasons.")
            ]
        ),
        "hand_soap": UsageModel(
            category: "hand_soap",
            unit: .ml,
            maturity: .stable,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 1, median: 4, max: 8),
                durationDays: Range(min: 10, median: 30, max: 60)
            ),
            confidence: .medium,
            assumptions: [
                Assumption(id: "catalog-hand_soap-1", type: .catalog, description: "Used for routine hand washing."),
                Assumption(id: "catalog-hand_soap-2", type: .catalog, description: "Amount per wash varies by dispenser."),
                Assumption(id: "catalog-hand_soap-3", type: .catalog, description: "Usage varies by household size.")
            ]
        ),
        "laundry_detergent": UsageModel(
            category: "laundry_detergent",
            unit: .ml,
            maturity: .experimental,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.1, median: 0.35, max: 0.8),
                durationDays: Range(min: 20, median: 60, max: 120)
            ),
            confidence: .low,
            assumptions: [
                Assumption(id: "catalog-laundry_detergent-1", type: .catalog, description: "Used per laundry load."),
                Assumption(id: "catalog-laundry_detergent-2", type: .catalog, description: "Load frequency varies by household."),
                Assumption(id: "catalog-laundry_detergent-3", type: .catalog, description: "Dose per load varies by machine settings.")
            ]
        ),
        "rice": UsageModel(
            category: "rice",
            unit: .g,
            maturity: .experimental,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.1, median: 0.4, max: 1.2),
                durationDays: Range(min: 5, median: 20, max: 45)
            ),
            confidence: .low,
            assumptions: [
                Assumption(id: "catalog-rice-1", type: .catalog, description: "Consumed as a staple or side dish."),
                Assumption(id: "catalog-rice-2", type: .catalog, description: "Serving sizes vary by meal."),
                Assumption(id: "catalog-rice-3", type: .catalog, description: "Some days include no rice.")
            ]
        ),
        "toilet_paper": UsageModel(
            category: "toilet_paper",
            unit: .item,
            maturity: .experimental,
            typicalUsage: UsagePattern(
                frequencyPerDay: Range(min: 0.05, median: 0.15, max: 0.4),
                durationDays: Range(min: 7, median: 21, max: 45)
            ),
            confidence: .low,
            assumptions: [
                Assumption(id: "catalog-toilet_paper-1", type: .catalog, description: "Usage measured in rolls per day."),
                Assumption(id: "catalog-toilet_paper-2", type: .catalog, description: "Household size affects consumption."),
                Assumption(id: "catalog-toilet_paper-3", type: .catalog, description: "Some days use more than others.")
            ]
        )
    ]
}
