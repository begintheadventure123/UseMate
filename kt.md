# KT: Usage Awareness Engine v1 (iOS SwiftUI + deterministic engine + advisory AI)

Date: 2026-02-20
Repo: `DailyCostAPP` workspace at `/Users/jiahong.liu/hubgit/usemate`
Primary iOS project: `ios/UsageAwarenessApp/UsageAwarenessApp.xcodeproj`

## 1) What was implemented

This turn implemented the requested v1 final product shape in the iOS app and Swift engine, aligned to:
- `docs/product/usage-awareness-engine.md`
- `docs/product/week1-plan.md`
- `docs/product/week2-plan.md`
- `docs/product/wee3-plan.md`
- `docs/product/week4-plan.md`

### A. Engine finalization (Swift)

Engine domain/contracts now include:
- `Range(min, median, max)`
- `Confidence(low|medium|high)`
- `Unit(item|ml|g)`
- `Assumption(id,type,description)`
- `UsagePerspective(daily_cost|daily_quantity|daily_frequency)`
- `UsageModel` with `maturity` and `version`
- `EstimationResult(valueRange, confidence, assumptions, perspective, version)`
- typed deterministic validation errors (`EngineValidationCode`, `EngineValidationError`, `EngineError.validation`)

Engine functions now include:
- `Engine.estimate(perspective:price:usageModel:inputs:) -> EstimationResult`
- `Engine.estimateDailyCost(price:usageModel:) -> DailyCostEstimate` (compat wrapper)
- `Engine.adjustUsageModel(usageModel:adjustment:) -> UsageModel` (non-mutating)

Behavior/guardrails enforced:
- deterministic math only for numeric outputs
- no randomness/time-based logic
- range ordering validation
- price validation for daily cost (missing/non-finite/non-positive)
- confidence never increases on adjustment
- assumptions required; non-empty

Catalog:
- 10 categories available in Swift catalog with maturity metadata and structured assumptions

### B. AI advisory layer (Swift-side wrapper)

Added protocol + local advisory service:
- `AIService`
  - `suggestUsageModel(userText:metadata:)`
  - `explainAssumptions(_:)`
  - `suggestMissingInputs(_:)`
- `LocalAdvisoryAIService` implementation (deterministic keyword matching for local advisory UX)
- AI outputs are advisory only and clearly labeled in UI
- AI confidence (`AIConfidence`) is separate from engine confidence
- AI toggle exists in Settings + New Item flow
- If AI is off, no AI call path is executed (`refreshAdvisory` early return)

Important boundary:
- AI does not compute/alter numeric estimates
- confirmed category + deterministic engine inputs drive numeric outputs

### C. UI final flow (SwiftUI)

Flow now supports:
- Home screen with start-new + recent snapshots
- Settings with `AI Assistance` toggle
- New Item flow with guided sections:
  1. Item description
  2. AI suggestion card (optional) + manual category picker
  3. Item details (price, optional size, optional frequency override)
  4. Perspective switcher (`daily_cost`, `daily_quantity`, `daily_frequency`)
  5. Insight card (range, confidence, assumptions)
  6. Adjustment controls (more/less/clear)
  7. Before/after comparison card
  8. Detail screens (model details, assumptions, confidence meaning)
  9. Export via share sheet

UI components added:
- `RangeBar` (with basic VoiceOver label/value)
- `ConfidenceBadge`
- `AssumptionsList` (collapsible via `DisclosureGroup`)
- `CompareCard`
- `ShareSheet`

Copy guardrails reflected:
- explicit “This is an estimate” and “Based on typical usage” on output path
- no “you should” language added

Offline-first:
- core flow works without network
- advisory AI is local wrapper and non-blocking

### D. Tests added/expanded

`UsageAwarenessAppTests/EngineSwiftTests.swift` now covers:
- range ordering invariant
- adjustment monotonic behavior:
  - `more` increases daily cost range
  - `less` decreases daily cost range
- confidence never increases after adjustment
- deterministic typed errors for invalid inputs (0, NaN, Infinity, missing price)
- catalog consistency (>=10 models, ranges ordered, assumptions non-empty)
- daily quantity adds system assumption
- AI boundary check (same confirmed model + same inputs => same numeric result)

## 2) Files modified

- `ios/UsageAwarenessApp/UsageAwarenessApp/EngineSwift/Models.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp/EngineSwift/Engine.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp/EngineSwift/Catalog.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp/ViewModels.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp/InputView.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp/ResultView.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp/UsageAwarenessAppApp.swift`
- `ios/UsageAwarenessApp/UsageAwarenessAppTests/EngineSwiftTests.swift`
- `ios/UsageAwarenessApp/UsageAwarenessApp.xcodeproj/project.pbxproj`

## 3) Current environment limitation (important)

This laptop does **not** have full Xcode active.
- `xcode-select -p` => `/Library/Developer/CommandLineTools`
- `xcodebuild -version` fails because full Xcode is missing

So I could not run full `xcodebuild test` here.

What I did verify locally:
- Engine Swift files type-check successfully:
  - `swiftc -typecheck ios/UsageAwarenessApp/UsageAwarenessApp/EngineSwift/Models.swift ios/UsageAwarenessApp/UsageAwarenessApp/EngineSwift/Catalog.swift ios/UsageAwarenessApp/UsageAwarenessApp/EngineSwift/Engine.swift`

## 4) What to do on the other laptop (with Xcode)

### Step 1: ensure Xcode toolchain is active

```bash
xcode-select -p
xcodebuild -version
```

If needed:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

### Step 2: open project

- Open: `ios/UsageAwarenessApp/UsageAwarenessApp.xcodeproj`
- Scheme: `UsageAwarenessApp`
- iOS target deployment is 16.0

### Step 3: run tests

From terminal (example):

```bash
xcodebuild \
  -project ios/UsageAwarenessApp/UsageAwarenessApp.xcodeproj \
  -scheme UsageAwarenessApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test
```

Expected: `EngineSwiftTests` pass.

### Step 4: manual smoke flow in simulator

Validate this end-to-end:
1. Home -> Start New Item
2. Enter item description
3. AI on: suggestion appears (if matched), manual override still possible
4. AI off: no advisory calls shown, flow still fully usable
5. Enter price and category
6. Switch perspectives (`daily_cost`, `daily_quantity`, `daily_frequency`)
7. Verify insight card always shows range + confidence + assumptions + estimate copy
8. Tap `More`/`Less` and verify before/after compare card changes as expected
9. Open detail screens: model details, assumptions, confidence meaning
10. Export and verify summary text includes range, confidence, assumptions, perspective, and non-authoritative wording

## 5) Architectural decisions worth preserving

1. Engine/UI boundary
- Deterministic numeric logic remains inside EngineSwift only.
- UI/view models consume engine APIs; no UI logic in engine module.

2. AI separation
- AI is advisory; no numeric authority.
- AI confidence is separate label from engine confidence.
- confirmed category selection controls final engine input.

3. Determinism policy
- Same inputs => same outputs.
- Avoid introducing time/random/network in engine math path.

## 6) Known simplifications / future polish opportunities

1. RangeBar visualization
- Current bar spans full range and marks median; could be enhanced with axis labels and richer scaling semantics.

2. Export format
- Text export is intentionally simple and non-assertive.

3. AI implementation
- Currently local deterministic advisory wrapper; can be swapped behind `AIService` protocol if remote AI is later introduced.
- Keep hard guardrails when swapping implementation.

4. UI decomposition
- `ResultView.swift` is large; can be split into separate files/components after stabilization.

## 7) Guardrails checklist (quick re-verify before merge)

- [ ] Numeric ranges are computed only by deterministic engine APIs
- [ ] Every estimate shown with range + confidence + assumptions
- [ ] AI cannot overwrite numeric outputs or confidence
- [ ] AI toggle off => no AI advisory call path used
- [ ] Adjustments are non-mutating and confidence does not increase
- [ ] Engine input validation remains typed and deterministic
- [ ] No time/random dependencies in engine

## 8) If something fails on Xcode laptop

- First check target membership in project file for:
  - `ViewModels.swift` in app target sources
  - Engine files in framework target sources
- Clean build folder and retry tests.
- Re-run only engine tests to isolate UI issues.

---

This KT captures all major implementation changes and the exact validation gap caused by lack of full Xcode on this machine.
