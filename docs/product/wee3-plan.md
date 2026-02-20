# Usage Awareness Engine — Week 3 (Phase 3) Plan

## Major Goal (Summary)

- Introduce AI as an assistant, not a decision-maker.
- Use AI only for understanding, matching, and explaining.
- Keep all numeric results deterministic and engine-owned.
- Ensure the engine works fully with or without AI enabled.

---

## Definition of Done (Week 3)

Week 3 is complete when all conditions below are met:

- AI helps match user input to a UsageModel category with reasoning.
- AI explains existing assumptions in natural language (no new assumptions added).
- AI suggests missing inputs as questions, not guesses.
- Disabling AI does NOT break any core functionality.

---

## Scope (What AI Is Allowed to Do)

### Allowed
- Category / UsageModel matching (with confidence + reasoning)
- Assumption explanation (human-readable)
- Suggest missing inputs (questions only)

### Explicitly Disallowed
- Calculating daily cost or ranges
- Modifying UsageModel ranges
- Setting or increasing confidence
- Scraping live data or reviews
- Overwriting user input

---

## Planned Modules

ai/
  matchUsageModel.ts
  explainAssumptions.ts
  suggestMissingInputs.ts

All AI modules must return advisory outputs only.
Final decisions always belong to the deterministic engine.

---

## Tasks

- [x] Implement AI-assisted UsageModel matcher
- [x] Implement AI assumption explainer
- [x] Implement AI missing-input suggestion helper
- [x] Add toggle to enable/disable AI assistance
- [x] Add tests to ensure AI cannot affect numeric outputs

---

## Guardrails

- AI outputs must be treated as assumptions or suggestions
- Engine math and confidence logic must remain unchanged
- If AI fails, engine must still produce valid results

---

## Exit Criteria

- Engine remains stable and predictable
- AI improves usability without reducing trust
- You can clearly answer: “What does the engine do without AI?”

---

## Daily Log (Week 3)

### 2026-02-03
- DONE: Added AI advisory modules for usage model matching, assumption explanations, and missing input questions with an enable/disable toggle.
- DONE: Added AI tests including safeguards that AI calls do not impact deterministic numeric outputs.
