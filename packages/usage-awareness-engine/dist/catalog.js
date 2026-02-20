export const USAGE_MODELS = {
    face_cleanser: {
        version: "v1",
        category: "face_cleanser",
        unit: "ml",
        maturity: "stable",
        typicalUsage: {
            frequencyPerDay: { min: 1, median: 2, max: 3 },
            durationDays: { min: 20, median: 45, max: 90 },
        },
        confidence: "medium",
        assumptions: [
            {
                id: "catalog-face_cleanser-1",
                type: "catalog",
                description: "Used for a standard face wash routine.",
            },
            {
                id: "catalog-face_cleanser-2",
                type: "catalog",
                description: "Applied in small amounts per use.",
            },
            {
                id: "catalog-face_cleanser-3",
                type: "catalog",
                description: "Usage varies with personal routine changes.",
            },
        ],
    },
    shampoo: {
        version: "v1",
        category: "shampoo",
        unit: "ml",
        maturity: "stable",
        typicalUsage: {
            frequencyPerDay: { min: 0.3, median: 0.6, max: 1 },
            durationDays: { min: 20, median: 50, max: 120 },
        },
        confidence: "medium",
        assumptions: [
            {
                id: "catalog-shampoo-1",
                type: "catalog",
                description: "Used for routine hair washing.",
            },
            {
                id: "catalog-shampoo-2",
                type: "catalog",
                description: "Amount per wash varies by hair length.",
            },
            {
                id: "catalog-shampoo-3",
                type: "catalog",
                description: "Washing frequency varies by week.",
            },
        ],
    },
    nuts: {
        version: "v1",
        category: "nuts",
        unit: "g",
        maturity: "experimental",
        typicalUsage: {
            frequencyPerDay: { min: 0.1, median: 0.5, max: 1 },
            durationDays: { min: 5, median: 14, max: 30 },
        },
        confidence: "low",
        assumptions: [
            {
                id: "catalog-nuts-1",
                type: "catalog",
                description: "Consumed as a snack or ingredient.",
            },
            {
                id: "catalog-nuts-2",
                type: "catalog",
                description: "Portion size varies by person.",
            },
            {
                id: "catalog-nuts-3",
                type: "catalog",
                description: "Some days are skipped.",
            },
        ],
    },
    coffee_beans: {
        version: "v1",
        category: "coffee_beans",
        unit: "g",
        maturity: "experimental",
        typicalUsage: {
            frequencyPerDay: { min: 0.2, median: 0.7, max: 2 },
            durationDays: { min: 10, median: 25, max: 60 },
        },
        confidence: "low",
        assumptions: [
            {
                id: "catalog-coffee_beans-1",
                type: "catalog",
                description: "Used for home-brewed coffee.",
            },
            {
                id: "catalog-coffee_beans-2",
                type: "catalog",
                description: "Dose per cup varies by preference.",
            },
            {
                id: "catalog-coffee_beans-3",
                type: "catalog",
                description: "Some days have no brewing.",
            },
        ],
    },
    toothpaste: {
        version: "v1",
        category: "toothpaste",
        unit: "ml",
        maturity: "stable",
        typicalUsage: {
            frequencyPerDay: { min: 1, median: 2, max: 3 },
            durationDays: { min: 25, median: 50, max: 90 },
        },
        confidence: "medium",
        assumptions: [
            {
                id: "catalog-toothpaste-1",
                type: "catalog",
                description: "Used for regular tooth brushing.",
            },
            {
                id: "catalog-toothpaste-2",
                type: "catalog",
                description: "Amount per brush is consistent but small.",
            },
            {
                id: "catalog-toothpaste-3",
                type: "catalog",
                description: "Some days include extra brushing.",
            },
        ],
    },
    body_lotion: {
        version: "v1",
        category: "body_lotion",
        unit: "ml",
        maturity: "stable",
        typicalUsage: {
            frequencyPerDay: { min: 0.2, median: 0.6, max: 1.2 },
            durationDays: { min: 15, median: 40, max: 90 },
        },
        confidence: "medium",
        assumptions: [
            {
                id: "catalog-body_lotion-1",
                type: "catalog",
                description: "Applied after showering or as needed.",
            },
            {
                id: "catalog-body_lotion-2",
                type: "catalog",
                description: "Amount used varies by body area.",
            },
            {
                id: "catalog-body_lotion-3",
                type: "catalog",
                description: "Usage increases during dry seasons.",
            },
        ],
    },
    hand_soap: {
        version: "v1",
        category: "hand_soap",
        unit: "ml",
        maturity: "stable",
        typicalUsage: {
            frequencyPerDay: { min: 1, median: 4, max: 8 },
            durationDays: { min: 10, median: 30, max: 60 },
        },
        confidence: "medium",
        assumptions: [
            {
                id: "catalog-hand_soap-1",
                type: "catalog",
                description: "Used for routine hand washing.",
            },
            {
                id: "catalog-hand_soap-2",
                type: "catalog",
                description: "Amount per wash varies by dispenser.",
            },
            {
                id: "catalog-hand_soap-3",
                type: "catalog",
                description: "Usage varies by household size.",
            },
        ],
    },
    laundry_detergent: {
        version: "v1",
        category: "laundry_detergent",
        unit: "ml",
        maturity: "experimental",
        typicalUsage: {
            frequencyPerDay: { min: 0.1, median: 0.35, max: 0.8 },
            durationDays: { min: 20, median: 60, max: 120 },
        },
        confidence: "low",
        assumptions: [
            {
                id: "catalog-laundry_detergent-1",
                type: "catalog",
                description: "Used per laundry load.",
            },
            {
                id: "catalog-laundry_detergent-2",
                type: "catalog",
                description: "Load frequency varies by household.",
            },
            {
                id: "catalog-laundry_detergent-3",
                type: "catalog",
                description: "Dose per load varies by machine settings.",
            },
        ],
    },
    rice: {
        version: "v1",
        category: "rice",
        unit: "g",
        maturity: "experimental",
        typicalUsage: {
            frequencyPerDay: { min: 0.1, median: 0.4, max: 1.2 },
            durationDays: { min: 5, median: 20, max: 45 },
        },
        confidence: "low",
        assumptions: [
            {
                id: "catalog-rice-1",
                type: "catalog",
                description: "Consumed as a staple or side dish.",
            },
            {
                id: "catalog-rice-2",
                type: "catalog",
                description: "Serving sizes vary by meal.",
            },
            {
                id: "catalog-rice-3",
                type: "catalog",
                description: "Some days include no rice.",
            },
        ],
    },
    toilet_paper: {
        version: "v1",
        category: "toilet_paper",
        unit: "item",
        maturity: "experimental",
        typicalUsage: {
            frequencyPerDay: { min: 0.05, median: 0.15, max: 0.4 },
            durationDays: { min: 7, median: 21, max: 45 },
        },
        confidence: "low",
        assumptions: [
            {
                id: "catalog-toilet_paper-1",
                type: "catalog",
                description: "Usage measured in rolls per day.",
            },
            {
                id: "catalog-toilet_paper-2",
                type: "catalog",
                description: "Household size affects consumption.",
            },
            {
                id: "catalog-toilet_paper-3",
                type: "catalog",
                description: "Some days use more than others.",
            },
        ],
    },
};
