# Usage Awareness Engine - Product Specification

## Problem Statement
Users want to understand how long items last and what their usage means when
normalized to a daily scale. Without a consistent model, usage comparisons are
inconsistent and assumptions remain implicit.

## Why "Usage" Is the Core Abstraction
Usage provides a shared unit for comparing items across categories. It captures
frequency and duration in a way that can be normalized and explained.

## Definition of Usage Awareness
Usage Awareness is the ability to represent item consumption as a set of explicit
assumptions, normalize those assumptions to a daily baseline, and express the
result as a range with a stated confidence level.

## Core Components of the Engine
### Usage Assumptions
A structured set of statements describing typical usage frequency and duration.

### Normalization to Daily Scale
A transformation that expresses usage in daily terms to enable comparison and
aggregation.

### Estimation (Ranges & Confidence)
Outputs are ranges with a confidence label. Ranges encode variability, and the
confidence label reflects the strength of assumptions.

### User Adjustment
User-provided inputs override default assumptions. The engine must accept these
inputs without reinterpretation.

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
