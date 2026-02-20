import { describe, expect, it } from "vitest";

import {
  explainAssumptions,
  matchUsageModel,
  suggestMissingInputs,
} from "../src";
import { estimateUsage } from "../src/estimateUsage";
import { USAGE_MODELS } from "../src/catalog";

const AI_DISABLED = { enabled: false };

describe("ai modules", () => {
  it("matches usage models with reasoning", () => {
    const result = matchUsageModel("shampoo for hair", {
      usageModels: USAGE_MODELS,
      limit: 2,
    });

    expect(result.enabled).toBe(true);
    expect(result.suggestions.length).toBeGreaterThan(0);
    expect(result.suggestions[0].category).toBe("shampoo");
  });

  it("explains assumptions without adding new ones", () => {
    const assumptions = USAGE_MODELS.face_cleanser.assumptions;
    const result = explainAssumptions(assumptions);

    expect(result.explanations).toHaveLength(assumptions.length);
    expect(result.explanations[0].explanation.length).toBeGreaterThan(0);
  });

  it("suggests missing inputs as questions", () => {
    const result = suggestMissingInputs({
      perspective: "daily_cost",
      usageModel: USAGE_MODELS.nuts,
    });

    expect(result.missing.some((item) => item.id === "price")).toBe(true);
  });

  it("respects the AI enable/disable toggle", () => {
    const result = matchUsageModel("shampoo", {
      usageModels: USAGE_MODELS,
      assistance: AI_DISABLED,
    });

    expect(result.enabled).toBe(false);
    expect(result.suggestions).toHaveLength(0);
  });

  it("does not affect numeric outputs", () => {
    const base = estimateUsage("daily_cost", USAGE_MODELS.shampoo, 20);

    matchUsageModel("shampoo", { usageModels: USAGE_MODELS });
    explainAssumptions(USAGE_MODELS.shampoo.assumptions);
    suggestMissingInputs({ perspective: "daily_cost", usageModel: USAGE_MODELS.shampoo });

    const again = estimateUsage("daily_cost", USAGE_MODELS.shampoo, 20);

    expect(again).toEqual(base);
  });
});
