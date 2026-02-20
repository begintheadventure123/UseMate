import { describe, expect, it } from "vitest";

import { adjustUsageModel } from "../src/adjustUsageModel";
import { estimateDailyCost } from "../src/estimateDailyCost";
import { USAGE_MODELS } from "../src/catalog";

describe("adjustUsageModel", () => {
  it("increases daily cost when usage is adjusted to more", () => {
    const base = estimateDailyCost(20, USAGE_MODELS.shampoo);
    const adjustedModel = adjustUsageModel(USAGE_MODELS.shampoo, "more");
    const adjusted = estimateDailyCost(20, adjustedModel);

    expect(adjusted.dailyCost.min).toBeGreaterThan(base.dailyCost.min);
    expect(adjusted.dailyCost.median).toBeGreaterThan(base.dailyCost.median);
    expect(adjusted.dailyCost.max).toBeGreaterThan(base.dailyCost.max);
  });

  it("decreases daily cost when usage is adjusted to less", () => {
    const base = estimateDailyCost(20, USAGE_MODELS.shampoo);
    const adjustedModel = adjustUsageModel(USAGE_MODELS.shampoo, "less");
    const adjusted = estimateDailyCost(20, adjustedModel);

    expect(adjusted.dailyCost.min).toBeLessThan(base.dailyCost.min);
    expect(adjusted.dailyCost.median).toBeLessThan(base.dailyCost.median);
    expect(adjusted.dailyCost.max).toBeLessThan(base.dailyCost.max);
  });

  it("appends an adjustment assumption without mutating the original", () => {
    const original = USAGE_MODELS.nuts;
    const adjusted = adjustUsageModel(original, "more");

    expect(adjusted.assumptions.length).toBe(original.assumptions.length + 1);
    expect(original.assumptions).toEqual(USAGE_MODELS.nuts.assumptions);
    expect(adjusted.assumptions[adjusted.assumptions.length - 1].type).toBe(
      "user"
    );
  });

  it("lowers confidence when combining adjustment input", () => {
    const adjusted = adjustUsageModel(USAGE_MODELS.shampoo, "more");

    expect(adjusted.confidence).toBe("low");
  });
});
