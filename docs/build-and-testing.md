# Build & Testing

> How to build the package and validate changes. For the component map see
> [architecture.md](architecture.md).

## Environment / build

This is an **iOS-only** package — its GeneXus dependencies ship as iOS-only xcframeworks, so it
cannot be built for macOS. `swift build` targets macOS by default and fails with
`no library for this platform`. Always use `xcodebuild` against an **iOS Simulator** destination.

```sh
xcrun xcodebuild build -scheme GXUITest -destination "generic/platform=iOS Simulator" -quiet
```

Requirements: a recent Xcode with an iOS Simulator runtime. CI uses Xcode 26.5 on `macos-26` runners
(`.github/workflows/ci.yml`). The first build resolves the Swift packages and downloads the GeneXus
binary xcframeworks.

## Test layers

There are two independent layers.

### 1) Unit tests — `GXUITestUnitTests` (SwiftPM target)
App-independent tests written with the **swift-testing** framework (`import Testing`, `@Test`,
`#expect`) under `Tests/GXUITestUnitTests/`: perceptual image comparison, the visual-testing server
client (using `OHHTTPStubs`), and image rotation.

```sh
xcrun xcodebuild test -scheme GXUITest -destination "platform=iOS Simulator,name=iPhone 17,OS=latest"
```
Even though these are "unit" tests, they still build/run on an **iOS Simulator** (the library imports
XCTest/UIKit). Some tests load fixtures from `SampleImages.xcassets` via `Bundle.module`.

### 2) Integration tests — `UITestingSampleApp`
A standalone SwiftUI host app plus an XCUITest target under
`Tests/IntegrationTests/UITestingSampleApp/`, driven by `UITestingSampleApp.xctestplan`. They
exercise the package against a real running app (screenshot clipping, device orientation, generated
integration/screenshot samples).

```sh
# Convenience runner (defaults: -d "iPhone 15" -o latest)
scripts/RunIntegrationTests.sh
scripts/RunIntegrationTests.sh -d "iPhone 17" -o latest

# Or directly (matches .github/workflows/integrationTests.yml)
cd Tests/IntegrationTests/UITestingSampleApp
xcrun xcodebuild -scheme UITestingSampleApp clean test -testPlan UITestingSampleApp \
  -destination "platform=iOS Simulator,name=iPhone 17,OS=latest"
```

## CI

- `.github/workflows/ci.yml` — "Build & Unit Tests": builds the package and runs `GXUITestUnitTests`
  on push/PR to `main`/`develop`/`release/*`.
- `.github/workflows/integrationTests.yml` — "Integration Tests": runs the sample-app test plan
  (matrix Xcode 26.5 / 26.0.1) on push to `main`/`develop`.

## Validating a change
- Always run the unit-test command, and the integration tests when touching command behavior, element
  finding, screenshots, or anything app-facing.
- Keep both CI workflows green.
- The sample app is a **synthetic SwiftUI app** and does not reproduce the full GeneXus +
  FlexibleClient accessibility tree. Behavior tied to real GeneXus screens or iOS-26 Liquid Glass may
  pass here yet still need validation against a generated GeneXus UI-test project on a real simulator.
- When adding or changing app-independent logic, add/extend **unit tests** for it (widen helpers to
  `internal` if needed for `@testable import GXUITest`; do not make things `public` just for tests).
