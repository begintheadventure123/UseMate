# Usage Awareness Engine — Week 5 Plan

## Major Goal (Summary)

- Turn the existing iOS SwiftUI app into a **product-quality experience**.
- Improve clarity, flow, and trust **without adding new core features**.
- Ensure the app communicates uncertainty clearly and calmly.
- Prepare the product for first-time user testing.

---

## Definition of Done (Week 5)

Week 5 is complete when all conditions below are met:

- The iOS app clearly communicates that:
  - all outputs are estimates
  - values are ranges, not precise facts
  - assumptions and confidence are first-class and always visible
- The interaction flow feels:
  - fluid
  - reversible
  - safe (no commitment pressure)
- SwiftUI views contain no business logic.
- All calculations come exclusively from the deterministic engine port.
- The app is ready for lightweight user testing without adding accounts,
  backend services, or automation.

---

## Core Goals

### 1. UX Clarity (No New Functionality)

- Make it immediately obvious that results are estimates.
- Reduce cognitive load while keeping uncertainty explicit.
- Present assumptions and confidence in a scannable, understandable way.

### 2. Interaction Flow Refinement

- Input → Result → Adjustment → Re-evaluation feels continuous.
- Adjustments are reversible and non-destructive.
- Avoid “commitment” language such as save, confirm, or submit.

### 3. Boundary Hardening

- SwiftUI views must not contain business or calculation logic.
- The engine remains deterministic and UI-agnostic.
- AI (if present) remains optional and advisory only.

### 4. User Testing Readiness

- Add lightweight copy where users tend to get confused.
- Provide basic empty and error states (still deterministic).
- Do not introduce accounts, backend, sync, camera, AR, or community features.

---

## Scope

### In Scope
- UX and information architecture improvements
- Copywriting for clarity and trust
- Adjustment UX refinements
- Empty and error states
- Code structure cleanup (no semantic changes)

### Out of Scope
- New engine capabilities
- New estimation dimensions
- Personalization or learning
- Backend services or accounts
- AI-driven automation
- Camera, AR, or social features

---

## Exit Criteria

- A first-time user can understand the product in under 5 minutes.
- The app never misrepresents estimates as facts.
- Uncertainty is visible, explainable, and respected.
- The product feels calm, honest, and non-judgmental.

---

## Daily Log (Week 5)

### Day 1
- Done: Moved all engine calls and validation into SwiftUI view models to keep views UI-only.
- Done: Added clearer trust copy, range/assumption presentation, and explicit estimate reminders.
- Done: Added empty/error states and reversible adjustment messaging.
- Blockers: None.
- Next: Run the iOS app in Xcode and validate flow clarity with a first-time user.

(extend as needed)
