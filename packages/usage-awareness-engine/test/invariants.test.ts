import { describe, expect, it } from "vitest";

import { estimateDailyCost } from "../src/estimateDailyCost";
import { USAGE_MODELS } from "../src/catalog";

describe("invariants", () => {
  it("keeps ranges ordered for every catalog model", () => {
    for (const model of Object.values(USAGE_MODELS)) {
      const result = estimateDailyCost(20, model);

      expect(result.dailyCost.min).toBeLessThanOrEqual(result.dailyCost.median);
      expect(result.dailyCost.median).toBeLessThanOrEqual(result.dailyCost.max);
    }
  });

  it("preserves confidence without increasing it", () => {
    for (const model of Object.values(USAGE_MODELS)) {
      const result = estimateDailyCost(20, model);

      expect(result.confidence).toBe(model.confidence);
    }
  });

  it("always returns non-empty assumptions", () => {
    for (const model of Object.values(USAGE_MODELS)) {
      const result = estimateDailyCost(20, model);

      expect(result.assumptions.length).toBeGreaterThan(0);
    }
  });

  it("keeps catalog metadata consistent", () => {
    for (const model of Object.values(USAGE_MODELS)) {
      expect(model.version).toBe("v1");
      expect(model.maturity === "stable" || model.maturity === "experimental").toBe(
        true
      );
      expect(model.assumptions.length).toBeGreaterThan(0);
      for (const assumption of model.assumptions) {
        expect(assumption.id.length).toBeGreaterThan(0);
        expect(assumption.description.length).toBeGreaterThan(0);
      }
    }
  });
});
