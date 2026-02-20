import type { UsageModel } from "../models/types";
import type { AiMatchOptions, AiMatchResult } from "./types";
import { resolveAssistance, disabledStatus } from "./aiToggle";
import { normalizeAssumptions } from "../assumptions";

function tokenize(input: string): string[] {
  return input
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, " ")
    .split(/\s+/)
    .filter(Boolean);
}

function scoreModel(queryTokens: string[], model: UsageModel): { score: number; matches: string[] } {
  const assumptions = normalizeAssumptions(model.assumptions, "catalog");
  const searchable = [model.category, model.unit, ...assumptions.map((a) => a.description)].join(" ");
  const haystack = tokenize(searchable);
  const matches = queryTokens.filter((token) => haystack.includes(token));
  return { score: matches.length, matches };
}

function confidenceFromScore(score: number): "low" | "medium" | "high" {
  if (score >= 4) {
    return "high";
  }
  if (score >= 2) {
    return "medium";
  }
  return "low";
}

export function matchUsageModel(query: string, options: AiMatchOptions): AiMatchResult {
  const assistance = resolveAssistance(options.assistance);
  if (!assistance.enabled) {
    return {
      ...disabledStatus("AI assistance is disabled."),
      suggestions: [],
    };
  }

  const queryTokens = tokenize(query);
  const suggestions = Object.entries(options.usageModels)
    .map(([category, model]) => {
      const { score, matches } = scoreModel(queryTokens, model);
      return {
        category,
        score,
        matches,
      };
    })
    .filter((entry) => entry.score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, options.limit ?? 3)
    .map((entry) => ({
      category: entry.category,
      confidence: confidenceFromScore(entry.score),
      reasoning: entry.matches.length
        ? `Matched terms: ${entry.matches.join(", ")}.`
        : "Matched by category keywords.",
    }));

  return {
    enabled: true,
    reason: "AI assistance enabled.",
    suggestions,
  };
}
