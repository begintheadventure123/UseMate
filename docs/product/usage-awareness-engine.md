# Usage Awareness Engine - Product Specification

## Core Idea
Usage Awareness Engine helps users understand how things are used in daily life
by normalizing usage into a daily perspective and making uncertainty explicit.
The system focuses on usage, not ownership or purchase.

## Core Principles
1. The system does not aim to be precise. It aims to be reasonable,
   explainable, consistent, and adjustable by users.
2. All outputs are estimates, not facts.
   - Always output ranges (min / median / max), never single-point values.
   - Always include assumptions.
   - Always include a confidence level.
3. Uncertainty is a feature, not a flaw.
   - Do not hide uncertainty.
   - Do not fake precision.
   - Do not present estimates as authoritative truth.
4. This is a domain-driven design system. Core domain concepts define the
   language of the entire product and must not be casually changed for UI,
   convenience, or AI prompting.

## Core Domain Concepts (Shared Contracts)
These types describe real-world concepts and are used across engine logic, UI,
AI reasoning, persistence, and APIs. Breaking changes must be treated as
domain-level decisions.

- Range { min, median, max }
- UsageModel
- DailyCostEstimate
- Confidence ("low" | "medium" | "high")
- Unit ("item" | "ml" | "g")

## What the Engine Does
- Models typical usage patterns by category (UsageModel).
- Normalizes usage to a daily scale.
- Estimates daily cost or daily usage as a range.
- Makes assumptions explicit and visible.
- Allows user adjustment ("I use more / I use less").

## What the Engine Does Not Do
- Does not provide health, medical, or financial advice.
- Does not say "you should" or "you must."
- Does not claim correctness or authority.
- Does not try to be exact or personalized by default.
- Does not silently infer without explanation.

## Implementation Guidelines
- Prefer pure, deterministic functions.
- Same input must always produce the same output.
- Avoid randomness and hidden state.
- Logic must be explainable step-by-step.
- User input always has higher priority than defaults.

## Trust Model
The engine is trusted to be consistent and transparent, not to be authoritative.
Trust is earned through explicit assumptions and reproducible outputs.

## User Expectations and Product Promises
- The engine provides explainable, daily-normalized estimates.
- Assumptions are visible and adjustable.
- Outputs are ranges, not precise values.

## Explicit Boundaries (Health, Financial, Legal)
The engine does not provide health, financial, or legal guidance. Outputs must
not be represented as advice or compliance signals in these domains.

## Future-Compatible Outputs (Cost, Intake, Exposure)
The model is designed to support derived outputs such as cost, intake, or
exposure when additional inputs are provided. These outputs must remain
assumption-based and range-expressed.
