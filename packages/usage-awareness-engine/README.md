# Usage Awareness Engine

## Purpose of the Usage Awareness Engine
The Usage Awareness Engine defines a consistent model for describing how items
are used over time and for producing daily-normalized estimates based on explicit
assumptions.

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

## What the Engine Explicitly Does Not Guarantee
- Accuracy for a specific individual or context.
- Medical, financial, or legal correctness.
- Completeness for all product categories.
- Real-world outcomes beyond the input assumptions.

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

## Non-Goals
- Predicting user behavior or outcomes.
- Replacing measurement or direct observation.
- Performing optimization or recommendation.
- Integrating with external data sources.
