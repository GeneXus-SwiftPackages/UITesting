# AGENTS.md

Lightweight entry point for AI agents (and humans) working on the **GXUITest / UITesting** Swift
Package. This file holds the essentials and points to the detailed docs under [`docs/`](docs/) — read
them on demand.

## What this repo is
`GXUITest` is the iOS runtime for **GeneXus UI Tests (SD)**: generated XCUITest classes subclass
`GXUIXCTestCase` and call the commands of `SdtUITestSD`, which drive the app under test via XCUITest
using GeneXus accessibility conventions. iOS-only Swift Package. Full detail:
[docs/architecture.md](docs/architecture.md).

## Quick commands (iOS Simulator only — never build for macOS)
```bash
# Build
xcrun xcodebuild build -scheme GXUITest -destination "generic/platform=iOS Simulator"
# Unit tests
xcrun xcodebuild test  -scheme GXUITest -destination "platform=iOS Simulator,name=iPhone 17,OS=latest"
# Integration tests (sample app)
scripts/RunIntegrationTests.sh
```
Details: [docs/build-and-testing.md](docs/build-and-testing.md).

## Before you change code
- Read [docs/architecture.md](docs/architecture.md) (the `SdtUITestSD` command surface + the
  element-finding engine) and [docs/coding-conventions.md](docs/coding-conventions.md).
- The element-finding engine (`_findElement`, `ElementSearchIdentifier`, element-type sets) and
  `HelperExtensions.swift` (`repaceText` / `dismissKeyboard` / overflow handling) are central and
  iOS-version sensitive — treat them with care.

## Rules of thumb
- Keep the iOS 15 baseline; gate new-OS behavior with `#available`.
- Prefer the accessibility hierarchy over geometry; scope searches to the right container, never the
  whole app.
- Report failures with `XCTFail`; wrap commands in `runActivity(...)`.
- Validate with the unit tests (and integration tests for app-facing changes) before pushing; keep CI
  green. Add/extend unit tests for pure logic you touch.

## Documentation map
| Document | Read it for |
|---|---|
| [docs/index.md](docs/index.md) | Documentation entry point, quick start, repository layout |
| [docs/architecture.md](docs/architecture.md) | Components, command surface, element-finding engine, helpers, visual testing, dependencies |
| [docs/build-and-testing.md](docs/build-and-testing.md) | Environment, build, unit + integration tests, CI, how to validate |
| [docs/coding-conventions.md](docs/coding-conventions.md) | Conventions, GeneXus accessibility rules, do/don't, files needing special attention |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Known issues and gotchas |
