import type { UsageModel, UsageModelV1 } from "./models/types";
import { addAssumption } from "./assumptions";
import { combineConfidence } from "./confidence";
import { normalizeUsageModel } from "./normalizeUsageModel";

type Adjustment = "more" | "less";

// Keep adjustments explicit so users can see how the model changed.
export function adjustUsageModel(
  usageModel: UsageModel,
  adjustment: Adjustment
): UsageModelV1 {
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
      description: `Adjusted usage to \"${adjustment}\" to reflect a ${
        adjustment === "more" ? "faster" : "slower"
      } consumption pace.`,
    }),
  };
}
