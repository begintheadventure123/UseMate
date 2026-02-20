# Usage Awareness Engine

## What It Is
The Usage Awareness Engine provides a deterministic model for describing how
items are used over time and for producing daily-normalized estimates based on
explicit assumptions.

## Design Principles
- Assumptions are explicit and reviewable.
- Outputs are expressed as ranges, not single values.
- Estimates are stable for identical inputs.
- User input can override defaults.

## What the Engine Guarantees
- A structured representation of usage assumptions.
- Daily-normalized estimates derived from those assumptions.
- Reproducible outputs for the same inputs and versioned data.
- Transparent confidence labeling tied to assumptions.
 - Explicit versioning on usage models and estimation outputs.

## What the Engine Explicitly Does Not Guarantee
- Accuracy for a specific individual or context.
- Medical, financial, or legal correctness.
- Completeness for all product categories.
- Real-world outcomes beyond the input assumptions.

## Public API
```ts
export type Range = { min: number; median: number; max: number };
export type Confidence = "low" | "medium" | "high";
export type Unit = "item" | "ml" | "g";
export type UsagePerspective = "daily_cost" | "daily_quantity" | "daily_frequency";
export type AssumptionType = "catalog" | "user" | "system";
export type Assumption = {
  id: string;
  type: AssumptionType;
  description: string;
};
export type UsageModelV1 = {
  version: "v1";
  category: string;
  unit: Unit;
  maturity: "experimental" | "stable";
  typicalUsage: {
    frequencyPerDay: Range;
    durationDays: Range;
  };
  confidence: Confidence;
  assumptions: Assumption[];
};
export type UsageModel = UsageModelV1 | {
  category: string;
  unit: Unit;
  typicalUsage: {
    frequencyPerDay: Range;
    durationDays: Range;
  };
  confidence: Confidence;
  assumptions: string[];
  maturity?: "experimental" | "stable";
};
export type EstimationResult = {
  version: "v1";
  perspective: UsagePerspective;
  value: Range;
  confidence: Confidence;
  assumptions: Assumption[];
  notes?: string;
};
export type DailyCostEstimate = {
  version: "v1";
  dailyCost: Range;
  confidence: Confidence;
  assumptions: Assumption[];
  notes?: string;
};

export const USAGE_MODELS: Record<string, UsageModelV1>;
export function estimateUsage(
  perspective: UsagePerspective,
  usageModel: UsageModel,
  price?: number
): EstimationResult;
export function estimateDailyCost(
  price: number,
  usageModel: UsageModel
): DailyCostEstimate;
export function adjustUsageModel(
  usageModel: UsageModel,
  adjustment: "more" | "less"
): UsageModelV1;
export class ValidationError extends Error {
  readonly code: "INVALID_INPUT";
}

export type AiAssistanceConfig = { enabled: boolean };
export function matchUsageModel(
  query: string,
  options: { usageModels: Record<string, UsageModel>; assistance?: AiAssistanceConfig; limit?: number }
): {
  enabled: boolean;
  reason: string;
  suggestions: { category: string; confidence: Confidence; reasoning: string }[];
};
export function explainAssumptions(
  assumptions: Assumption[] | string[],
  options?: { assistance?: AiAssistanceConfig }
): {
  enabled: boolean;
  reason: string;
  explanations: { id: string; explanation: string }[];
};
export function suggestMissingInputs(options?: {
  assistance?: AiAssistanceConfig;
  usageModel?: UsageModel;
  perspective?: UsagePerspective;
  price?: number;
}): {
  enabled: boolean;
  reason: string;
  missing: { id: string; question: string; reason: string }[];
};
```

## Example Usage
```ts
import {
  USAGE_MODELS,
  estimateUsage,
  estimateDailyCost,
  adjustUsageModel,
  matchUsageModel
} from "@dailycost/usage-awareness-engine";

const baseModel = USAGE_MODELS.face_cleanser;
const estimate = estimateDailyCost(18, baseModel);
const frequency = estimateUsage("daily_frequency", baseModel);
const match = matchUsageModel("gentle face wash", { usageModels: USAGE_MODELS });

const adjustedModel = adjustUsageModel(baseModel, "more");
const adjustedEstimate = estimateDailyCost(18, adjustedModel);

console.log(estimate.dailyCost, estimate.confidence, estimate.assumptions);
console.log(frequency.value, frequency.confidence, frequency.assumptions);
console.log(match.suggestions);
console.log(
  adjustedEstimate.dailyCost,
  adjustedEstimate.confidence,
  adjustedEstimate.assumptions
);
```

## Determinism and Reproducibility
Given the same input data, assumptions, and engine version, the output is
deterministic. There is no stochastic behavior or external dependency in the
core logic.

## Why Outputs Are Ranges, Not Single Values
Usage behavior varies between individuals and contexts. Ranges communicate that
variation while preserving a consistent baseline for comparison and adjustment.

## Role of User Adjustments
User adjustments override defaults when provided. The engine must treat user
input as authoritative within the defined model.

## Confidence Rules
- Adjustments never increase confidence.
- Combining multiple uncertain inputs lowers confidence by one level (to a
  minimum of `low`).

## Error Semantics
- The engine throws `ValidationError` for invalid inputs (non-finite values,
  non-positive ranges, or missing required fields). These are recoverable if
  the caller can supply corrected inputs.
- Any unexpected error should be treated as fatal and investigated.

## AI Assistance (Advisory Only)
AI helpers return advisory outputs (match suggestions, assumption explanations,
and missing-input questions). They never change numeric outputs or confidence.
Disable AI assistance by passing `{ enabled: false }` to the helpers.

## Non-Goals
- Predicting user behavior or outcomes.
- Replacing measurement or direct observation.
- Performing optimization or recommendation.
- Integrating with external data sources.
