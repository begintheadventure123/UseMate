# Usage Awareness Engine — Phase 2 Implementation Plan
Goal: Trust, Extensibility, Product-Readiness

Owner: Jiahong  
Execution Model: Codex-driven, plan-as-source-of-truth  
Entry Criteria: Week 1 "Runnable v0" completed and verified

---

## 0. Phase 2 Definition of Done (Global)

Phase 2 is considered complete when ALL are true:

1) Engine supports MULTIPLE usage perspectives, not only Daily Cost  
   - DailyCost (money)  
   - DailyUsage (quantity or frequency)

2) UsageModel and estimation outputs are explicitly versioned  
   - Backward-compatible evolution  
   - Breaking changes are intentional and documented

3) Assumptions are first-class, structured data (not just strings)  
   - Still human-readable  
   - Also machine-consumable

4) Engine has a clear, stable public API surface  
   - Easy to embed into UI / AI / future services

5) Demo harness demonstrates:  
   - Switching perspectives  
   - User adjustments  
   - Confidence & assumption visibility

---

## 1. Phase 2 Core Themes

### Theme A — Usage Normalization as a First-Class Concept
Move from: “daily cost is one calculation”  
To: “daily normalization is the core capability”

### Theme B — Trust Through Transparency
Make it impossible for the engine to:
- hide assumptions
- output unexplained numbers
- silently change behavior

### Theme C — Engine Extensibility Without Refactor
Add new outputs without changing core logic.

---

## 2. Planned Work Areas

### Area 1 — Usage Perspective Framework (Core)

**Goal**: Generalize estimation so the engine can support multiple “views” of usage.

**New concepts (additive, not breaking)**

- `UsagePerspective`
  - `daily_cost`
  - `daily_quantity`
  - `daily_frequency`

- `EstimationResult<T>`
  - `value: Range`
  - `confidence`
  - `assumptions`

**Tasks**
- [x] Introduce `UsagePerspective` enum/type
- [x] Refactor estimation logic to share normalization logic and allow multiple outputs from the same `UsageModel`
- [x] Keep `estimateDailyCost` as a thin wrapper for backward compatibility

**DoD**
- Adding a new perspective does NOT require touching domain contracts
- Tests cover at least 2 perspectives

---

### Area 2 — Structured Assumptions (Trust Upgrade)

**Goal**: Assumptions move from plain strings → structured objects.

**New model (backward compatible)**

```ts
type Assumption = {
  id: string
  type: "catalog" | "user" | "system"
  description: string
}
```

**Tasks**
- [x] Introduce `Assumption` type (domain)
- [x] Update `UsageModel` and estimation outputs to use `Assumption[]`
- [x] Provide adapter to preserve existing `string[]` assumptions (for compatibility)

**DoD**
- Assumptions remain readable in the demo
- Machine-readable metadata exists (`type`, `id`)

---

### Area 3 — Confidence Semantics (Hardening)

**Goal**: Confidence is no longer a label; it has rules.

**Tasks**
- [x] Document confidence downgrade rules (README + code comments)
- [x] Enforce via code:
  - Adjustments cannot increase confidence
  - Combining uncertain inputs lowers confidence
- [x] Add invariant tests for confidence behavior

**DoD**
- Confidence behavior is predictable and test-covered
- No function can arbitrarily increase confidence

---

### Area 4 — Input Boundaries & Error Semantics

**Goal**: Make invalid states explicit and safe.

**Tasks**
- [x] Standardize input validation strategy:
  - either typed errors
  - or structured `Result<T, E>`
- [x] Document error semantics (recoverable vs fatal)
- [x] Add tests for invalid inputs (<=0, NaN, Infinity)

**DoD**
- Engine never fails silently
- Errors are deterministic and documented

---

### Area 5 — Catalog Evolution & Coverage

**Goal**: Expand coverage without pretending precision.

**Tasks**
- [x] Add 5–8 more categories (carefully chosen)
- [x] Introduce category metadata:
  - `maturity: "experimental" | "stable"`
- [x] Add tests ensuring catalog consistency (ranges valid, assumptions non-empty)

**DoD**
- Catalog expansion does not change engine behavior unexpectedly
- Experimental categories are clearly marked

---

### Area 6 — Demo Harness Upgrade (Product Feel)

**Goal**: Demo shows *why* this engine is valuable.

**Tasks**
- [x] Allow switching usage perspectives
- [x] Make assumptions & confidence visually explicit
- [x] Show before/after of user adjustments

**DoD**
- A new user understands “usage awareness” in <5 minutes

---

## 3. Phase 2 Execution Strategy (Codex)

### Daily Codex Routine (Reuse from Week 1)

Prompt template:

> Read the repo and `IMPLEMENTATION_PLAN_PHASE2.md`.  
> Summarize DONE / IN PROGRESS / NEXT.  
> Implement the NEXT unchecked tasks only.  
> Update checkboxes and add a Daily Log entry.

### Guardrails
- No breaking changes without updating this plan
- No new domain concepts without explicitly adding a new section
- Prefer adapters over refactors

---

## 4. Phase 2 Exit Criteria

Before moving to Phase 3 (AI / UI / AR):

- Engine must feel *boring but solid*
- You trust it not to surprise you
- You can explain every output in one sentence

---

## 5. Daily Log (Phase 2)

### 2026-02-03
- DONE: Added versioned usage models/estimates, structured assumptions with adapter, usage perspectives, and updated catalog with maturity metadata + new categories.
- DONE: Implemented normalized estimation API with validation, confidence downgrade rules, and new tests (including invalid inputs and catalog consistency).
- DONE: Updated demo harness to support perspective switching with explicit assumptions/confidence and before/after adjustments.
- IN PROGRESS: None.
- NEXT: Monitor for any feedback and extend usage perspectives with per-use quantity if needed.

### Day 1
- Done:
- Blockers:
- Next:

### Day 2
- Done:
- Blockers:
- Next:

(extend as needed)
