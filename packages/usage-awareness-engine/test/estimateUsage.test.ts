import { describe, expect, it } from "vitest";

import { estimateUsage } from "../src/estimateUsage";
import { USAGE_MODELS } from "../src/catalog";

describe("estimateUsage", () => {
  it("returns daily frequency ranges from the usage model", () => {
    const result = estimateUsage("daily_frequency", USAGE_MODELS.face_cleanser);

    expect(result.value).toEqual(
      USAGE_MODELS.face_cleanser.typicalUsage.frequencyPerDay
    );
    expect(result.perspective).toBe("daily_frequency");
  });

  it("returns daily quantity with a system assumption", () => {
    const result = estimateUsage("daily_quantity", USAGE_MODELS.shampoo);

    expect(result.perspective).toBe("daily_quantity");
    expect(result.assumptions.some((assumption) => assumption.type === "system")).toBe(true);
  });

  it("requires a price for daily cost", () => {
    expect(() => estimateUsage("daily_cost", USAGE_MODELS.nuts)).toThrow();
  });

  it("throws when frequency is invalid", () => {
    const badModel = {
      ...USAGE_MODELS.nuts,
      typicalUsage: {
        ...USAGE_MODELS.nuts.typicalUsage,
        frequencyPerDay: { min: 0, median: 0.5, max: 1 },
      },
    };

    expect(() => estimateUsage("daily_frequency", badModel)).toThrow();
  });

  it("throws when duration is invalid", () => {
    const badModel = {
      ...USAGE_MODELS.nuts,
      typicalUsage: {
        ...USAGE_MODELS.nuts.typicalUsage,
        durationDays: { min: 1, median: Number.POSITIVE_INFINITY, max: 2 },
      },
    };

    expect(() => estimateUsage("daily_cost", badModel, 10)).toThrow();
  });
});
