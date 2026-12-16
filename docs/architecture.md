# Architecture

> Describes the components of `GXUITest` and how they relate. For conventions see
> [coding-conventions.md](coding-conventions.md); for build/test see
> [build-and-testing.md](build-and-testing.md).

## Purpose and ecosystem role

`GXUITest` is the iOS runtime behind **GeneXus UI Tests (SD)**. GeneXus generates XCUITest classes
from a Knowledge Base; the generated code subclasses `GXUIXCTestCase` and calls the commands of
`SdtUITestSD`. Those commands drive the app under test through **XCUITest**, matching on-screen
elements via the accessibility identifiers/labels and `gx.data` metadata that the GeneXus
FlexibleClient runtime exposes. The package also performs perceptual screenshot (visual) testing.

## `SdtUITestSD` — the command surface (`GXUITestingAPI.swift`)

`public class SdtUITestSD` is the GeneXus External-Object implementation. It exposes ~28 public
commands. Each command:
1. wraps its body in `runActivity(forAction:target:inContext:)` (an `XCTContext.runActivity`
   wrapper, for readable test reports),
2. locates the control(s) via the private `_findElement(...)` family,
3. performs the interaction/assertion, and
4. reports problems with `XCTFail(...)` — there is **no** custom logging/exception framework.

Commands (grouped):
- Navigation: `back`
- Interaction: `tap`, `longtap`, `doubletap`, `fill`, `selectvalue`, `swipe`, `pickdate`,
  `pickdatetime`, `picktime`
- Waiting: `wait`
- Assertions: `verifytext`, `verifycontrolvalue`, `verifycontrolenabled`, `verifycontrolvisible`,
  `verifycheckbox`, `verifygridrowscount`, `verifymsg`, `verifycondition`, `verifyscreenshot`
- Queries: `iscontrolvisible`, `iscontrolenabled`, `getcontrolvalue`, `getcheckboxvalue`,
  `getgridrowscount`, `getmessagetext`, `isshowingmessage`
- System: `tapsystemalertifshown`

These public signatures are the GeneXus EO contract; do not change them without a deliberate reason.

## The element-finding engine (`GXUITestingAPI.swift`, lower half — `fileprivate`)

- **`ElementSearchIdentifier`** — `.controlName(_, root:)` matches the accessibility **identifier**
  (`identifier == <cased name>`, or `identifier IN [<name>:-gx:Root:-:, <name>]` when `root`);
  `.visibleText(_)` matches `label`/`value`/`title`/`placeholderValue`. `target(_)` returns both, so
  most commands match by identifier **or** visible text.
- **`_applyControlNameCasing(_)`** — GeneXus exposes identifiers as "first char uppercased, rest
  lowercased" (e.g. `OriginCountryId` → `Origincountryid`). All identifier matching goes through this.
- **Element-type sets** — `_anyElementTypes`, `_allElementTypes`, `_tapableElementTypes`,
  `_textInputElementTypes` constrain the search per command.
- **`_findElement(...)` overloads** — predicate-based search with a search root (whole app, an
  element, or an `XCUIElementQuery`), element-type filter, optional disambiguator, and existence
  timeout (`DEFAULT_ELEMENT_EXISTANCE_TIMEOUT = 30s`, non-existence `1s`).
- **`_findContextElement(_)` / `_findItemIndex(_)`** — resolve the `context` argument: `nil` = whole
  app; `"applicationbar"` routes to `_findApplicationBarElement`; a dotted path such as
  `"Grid1.item(1)"` descends into containers/rows (`item(N)` is parsed by `_findItemIndex`).
- **`_findApplicationBarElement(...)`** — searches the nav bar/toolbar and handles low-priority
  actions behind the overflow ("More") button. On iOS 26 the overflow is presented as a
  collection-view popover; the search is scoped to that container (never the whole app), and a
  GeneXus grid — which can also be a collection view — is excluded because grids carry a GeneXus
  identifier while the overflow container does not.
- **`GXAccessibilityTag`** — the `:-gx:<Tag>:-:` convention (`Root`, `LoadingCell`, `MoreAction`,
  `AppBar-Floating`).
- Date/time pickers, system-alert detection (`tapsystemalertifshown`) and value extraction live here too.

## `GXUIXCTestCase` (`GXUIXCTestCase.swift`)

`open class GXUIXCTestCase: XCTestCase`, subclassed by every generated test class. In `setUp()` it
launches `app` with `launchEnvironment["GX_EXEC_ENV_TEST_MODE_ENABLED"] = "true"`, sets
`continueAfterFailure = false`, and installs a UI-interruption monitor that dismisses system alerts.
Exposes the shared `app: XCUIApplication`.

## Helpers

- **`HelperExtensions.swift`** — `XCUIElement`: `repaceText(_)` (the engine behind `fill`: clears
  existing text via the "Clear text" button or Select-All, then types or pastes, then dismisses the
  keyboard), `tapContextMenuItem(_)`, `dismissKeyboard()`, `swipe(_)`. Also pure image/geometry
  helpers (`CGImage.data`, `UIImage.rotatedPngData`, `UIEdgeInsets/CGSize.scaled(by:)`,
  `UIInterfaceOrientation.toUIDeviceOrientation`, `UIImage.Orientation.isLandscape`).
- **`GXUITestingHelpers.swift`** — `GXUITestingHelpers.screenshotImage(from:clipToSafeArea:)` (clips
  screenshots to none/status-bar/safe-area, orientation-aware), `gxData(from:)` (parses the window's
  `gx.data` JSON), `XCUIApplication.gxAppSafeAreaInsets`/`gxAppStatusBarFrame` (read from the main
  window's `value`), and `GXSwipeDirection`.
- **`UIImage+ImageComparison.swift`** — `perceptuallyCompare(...)` using CoreImage `CILabDeltaE`
  (CIE94) plus a Metal (`MetalPerformanceShaders`) threshold kernel; pixel stats via `CIAreaAverage` /
  `CIAreaMaximum`.
- **`VisualTestingProvider.swift`** — `internal class VisualTestingProvider`: get/save reference
  images and upload diffs against a server. The server base URL comes from
  `SdtUITestSD.visualTestingServer` (a `public static var`, injected via the
  `VisualTestingServerProvider` protocol). Used by `verifyscreenshot`.
- **`Errors.swift`** — `GXUITestError`. **`Types/`** — `GXModelForTesting`, `SdtClientInformation`
  (GeneXus client-information SDT; depends on the device/app environment).

## Dependencies and Integrations

Declared in `Package.swift`:
- **GXStandardClasses** (`github.com/GeneXus-SwiftPackages/GXStandardClasses`, `upToNextMajor` from
  `5.0.0-beta`) — GeneXus FlexibleClient standard classes; transitively provides the GeneXus binary
  frameworks (`GXFoundation`, `GXObjectsModel`, …) used across the sources. Main production
  dependency and the reason the package is iOS-only.
- **OHHTTPStubs** (`upToNextMajor` from `9.1.0`) — **test-only**; stubs HTTP for the
  `VisualTestingProvider` unit tests.

Integrations:
- **Generated GeneXus iOS UI-test targets** consume this package and call `SdtUITestSD`. The app under
  test must be a GeneXus FlexibleClient app that exposes GeneXus accessibility identifiers and
  `gx.data`; the runner launches it with `GX_EXEC_ENV_TEST_MODE_ENABLED`.
- **GeneXus visual-testing server** — reached through `SdtUITestSD.visualTestingServer` for
  `verifyscreenshot`.

Releases are tagged with semantic versions (latest observed: `3.2.0`); consumers typically pin via
`upToNextMajor`.
