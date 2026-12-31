# AGENTS.md: Nuke Math

Instructions for AI coding agents working in this repo. Update this file when commands, targets or structure change.

## Overview

Nuke Math is a small iOS app that converts microwave cooking times between wattages
(the box says 4:00 at 1100 W, my microwave is 950 W → 4:38). It's a personal side project that may ship to the App Store.

- Free, with no ads, in-app purchases, accounts, analytics or network access. It collects no user data.
- **Non-goals (don't build these):** a cooking timer, camera/OCR scanning of food boxes, any backend.
- **Possible future ideas (build only when asked):** multi-step instructions (cook, stir, cook), widgets,
  a Control Center control or Action button shortcut.

## Stack

- SwiftUI, Xcode 27.3 or later, deployment target **iOS 18.0** for every target.
- App target settings: Swift 5 language mode, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, approachable concurrency.
- Tests use **Swift Testing** (`import Testing`, `@Test`, `#expect`). Never add XCTest test cases.
- No third-party dependencies (no SPM packages, CocoaPods or Carthage). Don't add one without the owner's explicit OK.
- Persistence: only the user's microwave wattage, the last-selected box wattage and the last box time (4:00 on
  first launch), stored with `@AppStorage`. No SwiftData, Core Data or files.

## Commands

Use `scripts/dev.sh` from the repo root. It picks iPhone simulators from whatever this Mac has installed,
writes full logs to `build/logs/`, and prints only warnings, errors and results.

```bash
scripts/dev.sh unit    # Unit tests on the newest iOS simulator (fast loop while working)
scripts/dev.sh build   # Build only
scripts/dev.sh test    # All tests, unit + UI, on the newest iOS and the minimum supported iOS
scripts/dev.sh sims    # Show which simulators it picks
```

- It exits non-zero on a build error, a failing test or any compiler warning. Open `build/logs/<step>.log` only
  when the printed lines aren't enough.
- The minimum-OS run needs a simulator runtime matching the deployment target (iOS 18.x). If none is installed,
  the script prints `SKIPPED`. Report that; don't install runtimes yourself.
- Put any API newer than iOS 18 behind `if #available`. The minimum-OS run is what catches a missing check.
- For an `xcodebuild` variant the script doesn't cover, reuse its arguments:
  `-project NukeMath.xcodeproj -scheme NukeMath -destination id=<simulator udid>`.
- Simulator names and IDs differ on every Mac, so never hard-code them in code, docs or scripts.
- UI tests launch the app with `--reset-settings` to start like a fresh install (no saved wattage).
  `NukeMathApp` clears its UserDefaults for that argument in Debug builds only.
- Keep Automatic Screen Capture off in the shared scheme's Test options (`systemAttachmentLifetime = "keepNever"`).
  With it on, XCUIAutomation waits on the main thread, for up to 30 s, for each test's screen recording to start
  and stop. Swift Testing runs the UI test code inside those waits, and on a slow machine such as the CI runner,
  every query fails once a test runs past 30 s (FB25692723). Each UI test also terminates its app with `defer`.

## Project structure

```
NukeMath.xcodeproj/project.xcproj  Xcode 27 text project file (there is no project.pbxproj)
NukeMath.xcodeproj/xcshareddata/   Shared NukeMath scheme (tests run with Automatic Screen Capture off)
NukeMath/                          App target: NukeMathApp.swift (@main), ContentView.swift (main screen), other views,
                                   logic types, StorageKeys.swift, PrivacyInfo.xcprivacy, Assets.xcassets
NukeMathTests/                     Unit tests (Swift Testing), hosted in the app
NukeMathUITests/                   UI tests (Swift Testing + XCUIAutomation)
scripts/dev.sh                     Build and test wrapper (see Commands)
app-store/screenshots/<device>/    App Store screenshots, one folder per device, named by screen (01-main.png, ...)
.github/workflows/xcode.yml        CI: runs scripts/dev.sh test on each push and pull request
.github/dependabot.yml             Dependabot: daily updates to the actions the workflows use
.github/workflows/dependabot-*.yml Approve Dependabot pull requests and merge them once CI passes
docs/                              Support and privacy policy pages, published with GitHub Pages (plain HTML and CSS).
                                   SettingsView links to them, so moving a page breaks released versions of the app
```

The folders are synchronized groups: a `.swift` file created in a folder joins that folder's target automatically.
Don't edit `project.xcproj` to add files.

Where new code goes:

- Conversion logic: `NukeMath/WattageConverter.swift`. Its tests: `NukeMathTests/WattageConverterTests.swift`.
- Time-string formatting and parsing (`"4:00"` ↔ 240 s, and the VoiceOver wording): `NukeMath/CookTimeFormatter.swift`,
  kept separate from WattageConverter. Its tests: `NukeMathTests/CookTimeFormatterTests.swift`.
- Views: `NukeMath/<Name>View.swift`, one view per file.
- Keep `NukeMath/` flat while the app is small. Ask before adding subfolders or targets. A widget or control
  extension is a new target, so add one only when asked.

## Code conventions

- **Keep logic out of views.** Views display state and forward input. Parsing, math and validation live in plain
  types that tests can call without SwiftUI.
- **WattageConverter stays pure:** no SwiftUI, no `@AppStorage` or UserDefaults, no side effects, same output for the same input.
  Declare it `nonisolated` (the app target defaults to MainActor) so tests and future extensions can call it from any context.
- **Formula:** `newSeconds = boxSeconds × (boxWatts ÷ myWatts)`, rounded to the nearest second.
  Compute in `Double` (integer `1100 / 950` is `1`) and round with `.rounded()`. Check: 240 s at 1100 W → 950 W = 278 s (4:38).
- Edge cases (zero or negative watts or times, empty or malformed input) are handled in the logic types, not in views,
  and each one has a test.
- **Every change to conversion logic gets a Swift Testing test in the same change.** Prefer parameterized
  `@Test(arguments:)` tables of known conversions.
- SwiftUI style: small views, a `#Preview` for each view, `@State` for local UI state, `@Observable` (not
  `ObservableObject`) when a screen needs a model, and `NavigationStack` (not `NavigationView`).
- Define each `@AppStorage` key once, in `NukeMath/StorageKeys.swift`, and use the constant everywhere.
- Never add networking, analytics, crash reporting, tracking or any other data collection. The App Store privacy label is "Data Not Collected".
- `NukeMath/PrivacyInfo.xcprivacy` declares the one required-reason API the app uses, UserDefaults (`CA92.1`).
  Before using another API on [Apple's list](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api),
  or sharing UserDefaults through an App Group, update that file and `PrivacyManifestTests.swift`.
- Match the existing style: 4-space indentation and Xcode's default formatting. No linter or formatter is configured.

## Definition of done

1. `scripts/dev.sh test` prints `OK` for every step: no compiler warnings or errors, and all unit and UI tests
   pass on the newest iOS and on the minimum supported iOS. If a step printed `SKIPPED`, say so in your report.
2. Any change to conversion logic includes new or updated Swift Testing tests.
3. No new dependencies, network access or data collection, and the non-goals are respected.
4. This file is updated if commands, targets or structure changed.
