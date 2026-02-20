import type { AiMissingInputOptions, AiMissingInputResult } from "./types";
import { resolveAssistance, disabledStatus } from "./aiToggle";

export function suggestMissingInputs(
  options: AiMissingInputOptions = {}
): AiMissingInputResult {
  const assistance = resolveAssistance(options.assistance);
  if (!assistance.enabled) {
    return {
      ...disabledStatus("AI assistance is disabled."),
      missing: [],
    };
  }

  const missing: AiMissingInputResult["missing"] = [];

  if (!options.perspective) {
    missing.push({
      id: "perspective",
      question: "Which usage perspective should we use (daily_cost, daily_quantity, or daily_frequency)?",
      reason: "Perspective determines which output the engine should compute.",
    });
  }

  if (!options.usageModel) {
    missing.push({
      id: "category",
      question: "What product or category should we estimate?",
      reason: "The engine needs a usage model category to proceed.",
    });
  }

  if (options.perspective === "daily_cost" && options.price === undefined) {
    missing.push({
      id: "price",
      question: "What is the price of the item?",
      reason: "Daily cost requires a price input.",
    });
  }

  return {
    enabled: true,
    reason: "AI assistance enabled.",
    missing,
  };
}
