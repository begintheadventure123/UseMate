import { addAssumption } from "./assumptions";
import { combineConfidence } from "./confidence";
import { normalizeUsageModel } from "./normalizeUsageModel";
// Keep adjustments explicit so users can see how the model changed.
export function adjustUsageModel(usageModel, adjustment) {
    const model = normalizeUsageModel(usageModel);
    const factor = adjustment === "more" ? 0.8 : 1.2;
    const durationDays = model.typicalUsage.durationDays;
    return {
        ...model,
        typicalUsage: {
            ...model.typicalUsage,
            durationDays: {
                min: durationDays.min * factor,
                median: durationDays.median * factor,
                max: durationDays.max * factor,
            },
        },
        confidence: combineConfidence([model.confidence, model.confidence]),
        assumptions: addAssumption(model.assumptions, {
            id: `user-adjustment-${adjustment}`,
            type: "user",
            description: `Adjusted usage to \"${adjustment}\" to reflect a ${adjustment === "more" ? "faster" : "slower"} consumption pace.`,
        }),
    };
}
