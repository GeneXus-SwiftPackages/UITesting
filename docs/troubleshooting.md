# Troubleshooting

Evidence-based notes (from git history and build behavior). See also
[build-and-testing.md](build-and-testing.md).

- **`While building for macOS, no library for this platform was found ...xcframework`** — you built
  for macOS. Use an iOS Simulator destination (see [build-and-testing.md](build-and-testing.md)).

- **iOS 26 / Liquid Glass regressions.** Several fixes in the history address iOS-26 UI changes:
  `Liquid Glass fixes (#24)`, `Fix app bar element query for floating toolbar since iOS 26 (#22)`,
  `Xcode 26 support (#19)`. App-bar overflow, combos, keyboard dismissal and screenshot geometry are
  the most version-sensitive areas; test on iOS 26 when touching them. Note that on iOS 26 the app-bar
  overflow is presented by the system (GeneXus cannot tag that container), so the UITesting side must
  distinguish it from other containers (e.g. a GeneXus grid rendered as a collection view) without a
  dedicated tag.

- **Unit-test image fixtures not found (`UIImage(named:in: Bundle.module)` returns nil).** The image
  tests depend on the `SampleImages.xcassets` resource bundle being built into the test target; make
  sure the test resource bundle is produced for the chosen destination.

- **`cannot lock ref ... is at <sha> but expected <sha>` during package resolution** (dev workflow) —
  a stale SwiftPM cache of a branch dependency after it was rewritten/force-pushed. Clear the cached
  repositories (`~/Library/Caches/org.swift.swiftpm/repositories/UITesting-*` and the consuming
  project's `DerivedData/.../SourcePackages/repositories/UITesting-*`) and re-resolve.
