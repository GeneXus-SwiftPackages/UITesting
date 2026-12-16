# GXUITest / UITesting — Documentation Index

`GXUITest` is the Swift Package that implements the **iOS runtime for GeneXus UI Tests (UITest for
SD / Smart Devices)**. GeneXus generates XCUITest classes from a Knowledge Base; that generated code
subclasses `GXUIXCTestCase` and calls the commands of the `SdtUITestSD` object (`tap`, `fill`,
`verifycontrolvalue`, `verifyscreenshot`, …), which drive the app under test through Apple's
**XCUITest** APIs using the accessibility conventions exposed by the GeneXus FlexibleClient runtime.

It is an **iOS-only** Swift Package consumed by the generated GeneXus iOS UI-test targets; there is no
executable product, only the `GXUITest` library. It also provides perceptual **screenshot (visual)
testing** against a GeneXus visual-testing server.

This index is the entry point: read the topic documents below on demand.

---

## Quick Start

This package is **iOS-only** and cannot be built for macOS (its GeneXus dependencies ship as
iOS-only xcframeworks). Always target an iOS Simulator destination.

```bash
# Build the package (matches CI)
xcrun xcodebuild build -scheme GXUITest -destination "generic/platform=iOS Simulator" -quiet

# Run the unit tests
xcrun xcodebuild test -scheme GXUITest -destination "platform=iOS Simulator,name=iPhone 17,OS=latest"

# Run the integration tests (sample app)
scripts/RunIntegrationTests.sh            # defaults: -d "iPhone 15" -o latest
```
See [Build & Testing](build-and-testing.md) for details.

---

## Documentation Map

| Document | Read it for |
|---|---|
| **[Index](index.md)** ← you are here | Entry point, quick start, repository layout |
| [Architecture](architecture.md) | Components, the `SdtUITestSD` command surface, the element-finding engine, `GXUIXCTestCase`, helpers, visual testing, dependencies & integrations |
| [Build & Testing](build-and-testing.md) | Environment, building, unit + integration tests, CI, how to validate a change |
| [Coding Conventions](coding-conventions.md) | Conventions, patterns, GeneXus accessibility rules, do/don't for contributors and agents |
| [Troubleshooting](troubleshooting.md) | Known issues, errors and how to investigate them |

The root [`AGENTS.md`](../AGENTS.md) is a lightweight entry point for AI agents that points here.

---

## Repository Layout

```
Package.swift                         SwiftPM manifest (swift-tools 5.9, iOS 15+, product: GXUITest)
Sources/GXUITest/
  GXUITestingAPI.swift                SdtUITestSD command object + the element-finding engine
  GXUIXCTestCase.swift                Base XCTestCase that generated test classes subclass
  HelperExtensions.swift              XCUIElement helpers + image/geometry/orientation extensions
  GXUITestingHelpers.swift            Screenshot clipping, gx.data parsing, app metadata, GXSwipeDirection
  UIImage+ImageComparison.swift       Perceptual image comparison (CIE94/DeltaE + Metal threshold kernel)
  VisualTestingProvider.swift         Client for the GeneXus visual-testing server
  Errors.swift                        GXUITestError
  Types/                              GXModelForTesting, SdtClientInformation
Tests/
  GXUITestUnitTests/                  SwiftPM unit tests (swift-testing) + SampleImages.xcassets
  IntegrationTests/UITestingSampleApp/  Sample SwiftUI host app + XCUITest target + xctestplan
scripts/RunIntegrationTests.sh        Convenience runner for the integration tests
.github/workflows/                    ci.yml (build + unit tests), integrationTests.yml (sample-app plan)
```
