import type { UsageModel, UsageModelV1 } from "./models/types";
import { normalizeAssumptions } from "./assumptions";
import { ValidationError } from "./errors";
import { assertRange } from "./validation";

export function normalizeUsageModel(usageModel: UsageModel): UsageModelV1 {
  const model: UsageModelV1 = usageModel.version === "v1"
    ? usageModel
    : {
        version: "v1",
        category: usageModel.category,
        unit: usageModel.unit,
        maturity: usageModel.maturity ?? "experimental",
        typicalUsage: usageModel.typicalUsage,
        confidence: usageModel.confidence,
        assumptions: normalizeAssumptions(usageModel.assumptions, "catalog"),
      };

  assertRange(model.typicalUsage.frequencyPerDay, "frequencyPerDay");
  assertRange(model.typicalUsage.durationDays, "durationDays");

  const normalizedAssumptions = normalizeAssumptions(model.assumptions, "catalog");
  if (!normalizedAssumptions.length) {
    throw new ValidationError("UsageModel requires non-empty assumptions.");
  }

  return {
    ...model,
    assumptions: normalizedAssumptions,
  };
}
