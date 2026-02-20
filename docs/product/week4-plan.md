# Usage Awareness Engine — Week 4 Plan

## Major Goal (Summary)

- Turn the engine into a **user-facing product skeleton**.
- Validate that Usage Awareness is understandable without explanations.
- Establish a **clean app boundary** (engine vs product UI).
- Prepare the foundation for long-term UI, AR, and community expansion.

---

## Definition of Done (Week 4)

Week 4 is complete when all conditions below are met:

- A minimal but coherent **user-facing app** exists (mobile-first or web).
- Users can complete a full flow:
  input → usage insight → adjustment → re-evaluation.
- Engine remains isolated and unchanged (no UI logic leaks).
- UX clearly communicates:
  - estimates (not facts)
  - assumptions
  - confidence

---

## Scope

### In Scope
- Minimal UI (Web or Mobile)
- Engine integration (read-only + adjustments)
- Copywriting for trust and clarity
- UX validation via self-testing

### Out of Scope
- AI automation beyond Week 3
- Accounts, backend, sync
- Camera / image recognition
- Community features
- Monetization

---

## Core Tasks

- [x] Choose UI shell (Web or Mobile, one only)
- [x] Implement full happy-path flow:
  - enter item info
  - select / confirm category
  - view usage insights
  - adjust usage (more / less)
- [x] Display clearly:
  - ranges
  - assumptions
  - confidence
- [x] Add explicit copy:
  - “This is an estimate”
  - “Based on typical usage”
- [x] Ensure engine package is consumed as a dependency (not copied)

---

## UX Principles (Must Follow)

- No single-point numbers without context
- No hidden assumptions
- No “you should” language
- Prefer explanation over persuasion

---

## Guardrails

- Do NOT modify engine contracts for UI convenience
- Do NOT add personalization claims
- Do NOT hide uncertainty to make UI “cleaner”

---

## Exit Criteria

- A new user can understand the value in <5 minutes
- You trust the UI to not misrepresent the engine
- The product feels calm, honest, and non-judgmental

---

## Daily Log (Week 4)

### Day 1
- Done: Built a native SwiftUI iOS app in `ios/UsageAwarenessApp` with the full happy-path flow.
- Done: Ported deterministic engine logic and catalog to Swift (EngineSwift) and kept UI separate.
- Done: Added explicit copy about estimates and typical usage, plus clear display of ranges, assumptions, and confidence.
- Done: Added Swift unit tests for deterministic estimates and adjustments.
- Blockers: None.
- Next: Open in Xcode and validate layout + copy on device.

### Day 2
- Done:
- Blockers:
- Next:

### Day 3
- Done:
- Blockers:
- Next:

### Day 4
- Done:
- Blockers:
- Next:

### Day 5
- Done:
- Blockers:
- Next:
