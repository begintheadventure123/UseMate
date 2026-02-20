import { describe, expect, it } from "vitest";

import { estimateDailyCost } from "../src/estimateDailyCost";
import { USAGE_MODELS } from "../src/catalog";
import type { UsageModel } from "../src/models/types";

describe("estimateDailyCost", () => {
  it("derives daily cost from duration range (face_cleanser)", () => {
    const result = estimateDailyCost(18, USAGE_MODELS.face_cleanser);

    expect(result.dailyCost.min).toBeCloseTo(0.2);
    expect(result.dailyCost.median).toBeCloseTo(0.4);
    expect(result.dailyCost.max).toBeCloseTo(0.9);
  });

  it("derives daily cost from duration range (coffee_beans)", () => {
    const result = estimateDailyCost(15, USAGE_MODELS.coffee_beans);

    expect(result.dailyCost.min).toBeCloseTo(0.25);
    expect(result.dailyCost.median).toBeCloseTo(0.6);
    expect(result.dailyCost.max).toBeCloseTo(1.5);
  });

  it("inherits confidence from the usage model", () => {
    const result = estimateDailyCost(12, USAGE_MODELS.nuts);

    expect(result.confidence).toBe(USAGE_MODELS.nuts.confidence);
  });

  it("inherits assumptions from the usage model", () => {
    const result = estimateDailyCost(12, USAGE_MODELS.shampoo);

    expect(result.assumptions).toEqual(USAGE_MODELS.shampoo.assumptions);
  });

  it("returns a versioned estimate", () => {
    const result = estimateDailyCost(12, USAGE_MODELS.shampoo);

    expect(result.version).toBe("v1");
  });

  it("computes daily cost for shampoo with another price point", () => {
    const result = estimateDailyCost(12, USAGE_MODELS.shampoo);

    expect(result.dailyCost.min).toBeCloseTo(0.1);
    expect(result.dailyCost.median).toBeCloseTo(0.24);
    expect(result.dailyCost.max).toBeCloseTo(0.6);
  });

  it("computes daily cost for nuts with another price point", () => {
    const result = estimateDailyCost(9, USAGE_MODELS.nuts);

    expect(result.dailyCost.min).toBeCloseTo(0.3);
    expect(result.dailyCost.median).toBeCloseTo(0.642857, 5);
    expect(result.dailyCost.max).toBeCloseTo(1.8);
  });

  it("computes daily cost for face cleanser with another price point", () => {
    const result = estimateDailyCost(30, USAGE_MODELS.face_cleanser);

    expect(result.dailyCost.min).toBeCloseTo(0.333333, 5);
    expect(result.dailyCost.median).toBeCloseTo(0.666667, 5);
    expect(result.dailyCost.max).toBeCloseTo(1.5);
  });

  it("throws when price is invalid", () => {
    expect(() => estimateDailyCost(0, USAGE_MODELS.shampoo)).toThrow();
    expect(() => estimateDailyCost(-5, USAGE_MODELS.shampoo)).toThrow();
    expect(() => estimateDailyCost(Number.NaN, USAGE_MODELS.shampoo)).toThrow();
    expect(() => estimateDailyCost(Number.POSITIVE_INFINITY, USAGE_MODELS.shampoo)).toThrow();
  });

  it("throws when duration is invalid", () => {
    const badModel: UsageModel = {
      ...USAGE_MODELS.shampoo,
      typicalUsage: {
        ...USAGE_MODELS.shampoo.typicalUsage,
        durationDays: { min: 0, median: 10, max: 20 },
      },
    };

    expect(() => estimateDailyCost(10, badModel)).toThrow();
  });

  it("throws when assumptions are missing", () => {
    const badModel: UsageModel = {
      ...USAGE_MODELS.nuts,
      assumptions: [],
    };

    expect(() => estimateDailyCost(10, badModel)).toThrow();
  });
});
