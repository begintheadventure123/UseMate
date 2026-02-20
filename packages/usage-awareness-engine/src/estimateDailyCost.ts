import type { DailyCostEstimate, UsageModel } from "./models/types";
import { estimateUsage } from "./estimateUsage";

// Preserve uncertainty by deriving daily cost from the modeled duration range.
export function estimateDailyCost(
  price: number,
  usageModel: UsageModel
): DailyCostEstimate {
  const estimate = estimateUsage("daily_cost", usageModel, price);
  return {
    version: estimate.version,
    dailyCost: estimate.value,
    confidence: estimate.confidence,
    assumptions: estimate.assumptions,
  };
}
