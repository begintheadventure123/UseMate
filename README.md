# DailyCost

## Overview
DailyCost is a mobile-first project that models how items are used over time and
expresses that usage on a daily scale. The goal is to provide a consistent and
explainable way to reason about typical usage behavior for common items.

## Core Concept: Usage Awareness
Usage Awareness is the ability to represent how an item is typically consumed
over time using explicit assumptions, normalized to a daily baseline, and
expressed as a range rather than a single value.

## What This Project Is Not
DailyCost does not:
- Provide authoritative or clinical guidance
- Predict individual behavior or outcomes
- Perform financial, legal, or health evaluation
- Operate backend services or data pipelines (yet)
- Replace user judgment or direct measurement

## Repository Structure
- `packages/` contains reusable TypeScript packages, including the core engine.
- `services/` is reserved for future backend services (stub only).
- `docs/` contains product documentation and execution plans.
- `ios/UsageAwarenessApp` holds the native SwiftUI iOS app (Week 4).

## iOS App (SwiftUI)
The Week 4 product skeleton is a native SwiftUI app located at
`ios/UsageAwarenessApp`. It uses a Swift port of the deterministic engine so
the UI stays smooth, offline, and honest about uncertainty. The TypeScript
engine in `packages/usage-awareness-engine` remains the source of truth for
logic and catalog values.

## Current Status (Week 1 - Foundation)
Week 1 is focused on defining the Usage Awareness Engine contract, establishing
monorepo structure, and aligning product and engineering boundaries.
