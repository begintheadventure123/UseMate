import type { Assumption, AssumptionType } from "./models/types";

export function normalizeAssumptions(
  assumptions: Assumption[] | string[],
  source: AssumptionType = "catalog"
): Assumption[] {
  if (assumptions.length === 0) {
    return [];
  }
  if (typeof assumptions[0] === "string") {
    return (assumptions as string[]).map((description, index) => ({
      id: `legacy-${source}-${index + 1}`,
      type: source,
      description,
    }));
  }
  return assumptions as Assumption[];
}

export function addAssumption(
  assumptions: Assumption[],
  assumption: Assumption
): Assumption[] {
  return [...assumptions, assumption];
}

export function assumptionDescriptions(assumptions: Assumption[]): string[] {
  return assumptions.map((assumption) => assumption.description);
}
