import type { Assumption } from "../models/types";
import type { AiAssumptionExplainOptions, AiAssumptionExplanationResult } from "./types";
import { resolveAssistance, disabledStatus } from "./aiToggle";
import { normalizeAssumptions } from "../assumptions";

function explanationFor(assumption: Assumption): string {
  return `This assumes that ${assumption.description.replace(/\.$/, "")}.`;
}

export function explainAssumptions(
  assumptions: Assumption[] | string[],
  options: AiAssumptionExplainOptions = {}
): AiAssumptionExplanationResult {
  const assistance = resolveAssistance(options.assistance);
  if (!assistance.enabled) {
    return {
      ...disabledStatus("AI assistance is disabled."),
      explanations: [],
    };
  }

  const normalized = normalizeAssumptions(assumptions, "system");
  return {
    enabled: true,
    reason: "AI assistance enabled.",
    explanations: normalized.map((assumption) => ({
      id: assumption.id,
      explanation: explanationFor(assumption),
    })),
  };
}
