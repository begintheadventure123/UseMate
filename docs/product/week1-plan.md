# Usage Awareness Engine — Week 1 Implementation Plan (Runnable v0)

Owner: Jiahong (Dev)  
Cadence: Daily check-in + Codex implementation  
Goal: End of week => runnable demo + deterministic engine + basic trust mechanisms

## 0. Definition of "Runnable v0" (End-of-Week DoD)

A build is considered "Runnable v0" if ALL are true:

1) Engine package compiles (TypeScript) and exports a stable public API:
   - Domain contracts: Range, UsageModel, DailyCostEstimate, Confidence, Unit
   - Catalog: USAGE_MODELS
   - Estimation: estimateDailyCost()
   - Adjustment: adjustUsageModel()

2) Deterministic behavior:
   - Same input => same output (no randomness, no hidden state)
   - Output always contains:
     - daily cost RANGE (min/median/max)
     - assumptions (non-empty)
     - confidence

3) Minimal demo harness runs locally:
   - CLI or minimal web page (choose one) that allows:
     - select category (from catalog)
     - input price
     - view daily cost range + confidence + assumptions
     - apply "more/less" adjustment and see result update

4) Tests:
   - At least 10 snapshot-like tests for deterministic outputs
   - Tests cover invariants (range ordering, confidence rules, non-empty assumptions)

5) Docs:
   - README documents public API and non-goals
   - Plan file updated daily with progress

Non-goals (explicitly out of scope this week):
- Camera / photo capture
- AI prompts, web scraping, review reading
- Accounts, cloud sync, backend
- AR/VR
- Community features
- Comprehensive product taxonomy (only a few categories)

---

## 1. Working Agreements (How we build with Codex)

### 1.1 Single Source of Truth
- This file is the authoritative plan for Week 1.
- Codex must update progress checkboxes as work is completed.

### 1.2 Engineering Constraints (Must Follow)
- Pure deterministic functions only in the engine core
- No external API calls
- No runtime scraping
- Avoid premature abstractions
- No breaking changes to domain contracts without explicit note in this plan

### 1.3 Daily Routine (Use this every day)
1) Ask Codex to:
   - read current repo state
   - compare with this plan
   - summarize what is DONE / BLOCKED / NEXT
2) Then ask Codex to implement the NEXT tasks only.
3) After changes, Codex updates this plan file checkboxes + adds a short "Daily Log" note.

---

## 2. Repo Layout Targets (Week 1)

Monorepo (pnpm workspace)

packages/
  usage-awareness-engine/
    src/
      models/
        types.ts           # domain contracts (stable)
      catalog.ts           # USAGE_MODELS (single source of truth)
      estimateDailyCost.ts # estimation core
      adjustUsageModel.ts  # user adjustment (trust)
      index.ts             # public API exports
    test/
      estimateDailyCost.test.ts
      adjustUsageModel.test.ts
      invariants.test.ts
    README.md

demo/ (choose ONE)
  cli/  OR  web/
    (minimal runnable harness)

---

## 3. Week Plan (Day-by-Day)

### Day 1 — Contracts + Catalog (Foundation)
Goal: Stabilize domain language + a single catalog source of truth.

Tasks:
- [x] Confirm `packages/usage-awareness-engine/src/models/types.ts` includes:
  - Range
  - Confidence
  - Unit
  - UsageModel
  - DailyCostEstimate
- [x] Create/normalize `packages/usage-awareness-engine/src/catalog.ts`:
  - Export `USAGE_MODELS: Record<string, UsageModel>`
  - Include exactly 4 categories:
    - face_cleanser
    - shampoo
    - nuts
    - coffee_beans
- [x] Normalize naming / remove duplicates (only one catalog file)
- [x] Update `src/index.ts` exports for domain + catalog

Day 1 DoD:
- `pnpm -w lint` (or `pnpm -w -r build`) passes
- importing from package entry works:
  - `import { USAGE_MODELS, UsageModel } from "usage-awareness-engine"`

Notes:
- No logic beyond data and exports.

---

### Day 2 — Deterministic Estimation Core
Goal: Engine “speaks” for the first time with deterministic outputs.

Tasks:
- [x] Implement `src/estimateDailyCost.ts`:
  - `estimateDailyCost(price, usageModel) => DailyCostEstimate`
  - Rules:
    - dailyCost.min = price / durationDays.max
    - dailyCost.median = price / durationDays.median
    - dailyCost.max = price / durationDays.min
  - confidence inherited from usageModel
  - assumptions inherited from usageModel (non-empty)
- [x] Add simple input guards (choose ONE strategy, document it):
  - Strategy A (recommended): throw Error for invalid price/duration (<=0, NaN)
  - Strategy B: return notes with safe defaults (must be deterministic)

Day 2 DoD:
- Running a quick node script yields stable output for:
  - $18 face_cleanser
- Invariants hold:
  - min <= median <= max
  - assumptions non-empty

---

### Day 3 — Tests + Invariants (Trust via determinism)
Goal: Lock behavior with tests to prevent regression.

Tasks:
- [x] Add test setup (vitest/jest—use existing repo conventions)
- [x] Add at least 10 tests for `estimateDailyCost` with fixed inputs/outputs
- [x] Add invariants tests:
  - range ordering
  - confidence inheritance (never increases)
  - assumptions non-empty

Day 3 DoD:
- `pnpm -w -r test` passes
- Tests are deterministic (no time/random dependence)

---

### Day 4 — User Adjustment Layer (Core trust mechanism)
Goal: Users can adjust the model; engine remains explainable.

Tasks:
- [x] Implement `src/adjustUsageModel.ts`:
  - `adjustUsageModel(usageModel, "more"|"less") => UsageModel`
  - Deterministic scaling factor (e.g., 20%):
    - "more": durationDays *= 0.8 (faster consumption)
    - "less": durationDays *= 1.2 (slower consumption)
  - Do NOT mutate original
  - Confidence rule: never increases
  - Assumptions must include a line describing the adjustment
- [x] Add tests for adjustments:
  - "more" => daily cost range increases (all else equal)
  - "less" => daily cost range decreases

Day 4 DoD:
- Adjustment works and is visible in assumptions
- Tests cover adjustment behavior

---

### Day 5 — Public API + Documentation (Make it usable)
Goal: Package feels like a real library.

Tasks:
- [x] Ensure `src/index.ts` exports:
  - types
  - USAGE_MODELS
  - estimateDailyCost
  - adjustUsageModel
- [x] Write `packages/usage-awareness-engine/README.md`:
  - What it is / what it is not
  - Public API
  - Example usage code
  - Determinism + uncertainty principles (ranges, assumptions, confidence)
  - Non-goals

Day 5 DoD:
- A consumer can install/import and run example exactly as README shows

---

### Day 6 — Minimal Demo Harness (Runnable)
Goal: A runnable, minimal UX for exercising the engine.

Choose ONE:
- Option A: CLI (fastest)
- Option B: Minimal web (React/Next) (more visual)

Tasks (CLI recommended):
- [x] Create `demo/cli` with:
  - select category from USAGE_MODELS
  - input price
  - print range + confidence + assumptions
  - apply "more"/"less" and re-print
- [x] Add `pnpm` script to run demo:
  - `pnpm demo:cli`

Day 6 DoD:
- Anyone can run the demo in <2 minutes and see meaningful outputs

---

### Day 7 — Polish the edges (Stability + sanity checks)
Goal: Ensure we have a coherent runnable v0 and a stable base for week 2.

Tasks:
- [x] Run “10 item self-check” using real items and note issues in this plan
- [x] Fix any obvious inconsistencies in catalog ranges/assumptions (without pretending precision)
- [x] Ensure errors are understandable and deterministic
- [x] Update this plan with final status

Day 7 DoD:
- All Week 1 DoD criteria satisfied
- Plan updated with final notes

---

## 4. Daily Log (Update every day)

### Day 1 Log
- Done: confirmed domain types, normalized catalog at `src/catalog.ts`, removed duplicate catalog, updated exports.
- Blockers: none.
- Next: add estimation input guards and document strategy.

### Day 2 Log
- Done: added deterministic input guards (Strategy A: throw on invalid price/duration) and enforced non-empty assumptions.
- Blockers: none.
- Next: add tests and invariants for deterministic outputs.

### Day 3 Log
- Done: added vitest setup, 10+ fixed-output estimate tests, and invariants coverage.
- Blockers: none.
- Next: implement adjustment layer and tests.

### Day 4 Log
- Done: implemented `adjustUsageModel` with deterministic scaling and assumption annotation; added adjustment tests.
- Blockers: none.
- Next: update README and public exports for usability.

### Day 5 Log
- Done: updated public API exports and expanded engine README with API and examples.
- Blockers: none.
- Next: create minimal CLI demo harness.

### Day 6 Log
- Done: added CLI demo and `pnpm demo:cli` script for runnable harness.
- Blockers: none.
- Next: run self-check and finalize plan status.

### Day 7 Log
- Done: ran 10-item self-check across catalog categories and price points, reviewed catalog ranges, and verified deterministic error messaging.
- Blockers: none.
- Next: none.

---

## 5. Codex Prompts (Reusable Templates)

### 5.1 Daily Check-in Prompt
Copy/paste each day:

"Read the current repo state. Compare it against IMPLEMENTATION_PLAN_WEEK1.md.
Summarize: DONE / IN PROGRESS / BLOCKED / NEXT.
Then implement ONLY the NEXT unchecked tasks needed for today's DoD.
After implementation, update the plan checkboxes and add a short entry in today's Daily Log."

### 5.2 Scope Guard Prompt (Use if Codex starts adding extra features)
"Stop. Re-check the Non-goals and Week 1 DoD. Remove any changes not required for Week 1 runnable v0.
Keep domain contracts stable and functions deterministic."
