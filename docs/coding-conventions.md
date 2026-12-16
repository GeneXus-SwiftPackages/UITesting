# Coding Conventions

> Conventions and patterns specific to this repository. For the component map see
> [architecture.md](architecture.md).

## Language / tooling
- Swift (swift-tools **5.9**). Deployment target **iOS 15.0+**.
- Indentation is **tabs**. Match the style of the file you edit.

## iOS version gating
- Behavior that differs on newer iOS (notably iOS 26 "Liquid Glass") is guarded with
  `if #available(iOS 26, tvOS 26, watchOS 26, visionOS 26, *)`.
- Keep the iOS 15 baseline working; add new-OS behavior **behind an availability check** rather than
  replacing the old path.

## GeneXus accessibility conventions (load-bearing)
- Control identifiers use `_applyControlNameCasing` ("first char uppercased, rest lowercased").
- Attribute controls are wrapped in a `<control>:-gx:Root:-:` container that also holds the control's
  label `StaticText`.
- The app window's `value` carries `gx.data` (safe-area / status-bar metadata).
- Reuse `ElementSearchIdentifier` / `GXAccessibilityTag` instead of hardcoding predicates or `:-gx:`
  magic strings.

## Element finding
- Prefer the **accessibility hierarchy over geometry**. Avoid coordinate math or assumptions about
  layout direction/position (e.g. "the label is to the left", LTR-only) — these break with RTL and
  alternate label positions.
- **Scope searches to the correct container**, never the whole app, so a same-named control elsewhere
  can't be matched by mistake.
- Note that `XCUIApplication.menus` refers to the macOS menu bar, **not** iOS context menus; don't use
  it to find iOS popovers/menus.

## Failures and structure
- Report failures via `XCTFail("...")` with a descriptive message (follow the wording of existing
  commands). Wrap command bodies in `runActivity(...)`.

## Visibility
- Helpers are mostly `fileprivate`/`internal`. If a pure helper needs to be unit tested, widen it to
  `internal` (so `@testable import GXUITest` can reach it). Do not make things `public` just for tests,
  and do not change the public `SdtUITestSD` command signatures (they are the GeneXus EO contract)
  without a deliberate reason.

## Do / avoid (quick reference for contributors and agents)
Do:
- Read [architecture.md](architecture.md) and understand `_findElement` / `ElementSearchIdentifier`
  before changing a command — most commands are thin wrappers over that engine.
- Keep changes robust to label position and LTR/RTL.
- Add/extend unit tests for pure logic you touch (see [build-and-testing.md](build-and-testing.md)).

Avoid:
- Building/testing for macOS.
- Searching the whole app when the target lives in a specific container.
- Coordinate/geometry assumptions (fixed positions, label-to-the-left, LTR-only).
- Making things `public` solely to test them, or changing public command signatures without reason.

## Files that need special attention
- `GXUITestingAPI.swift`: `_findElement`, `_findApplicationBarElement`, `_findContextElement`,
  `_applyControlNameCasing`, the element-type sets — central and widely depended upon.
- `HelperExtensions.swift`: `repaceText`, `tapContextMenuItem`, `dismissKeyboard` — timing- and
  iOS-version-sensitive; small changes can regress real GeneXus apps that the sample app does not
  reproduce.
- `VisualTestingProvider.swift` and the image-comparison code — server contract and
  Metal/CoreImage specifics.
