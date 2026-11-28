# Meloki

macOS menu bar app with three modes: song mode plays the next part of a chosen MIDI song on each key press in any app; generative mode plays a made-up melody the same way; free mode turns the keyboard into a piano. Swift 6, SwiftUI, macOS 26+.

## Commands
- Commands and requirements: `docs/development.md` (`make test` for logic changes).

## Layout
- `Sources/MelokiKit/`: all app code (a Swift package; VS Code's Swift extension reads `Package.swift` directly)
- `Tests/MelokiKitTests/`: Swift Testing tests
- `App/`: thin `.app` wrapper only (`@main`, entitlements). Keep logic out of it.
- `GLOSSARY.md`: names for app concepts; use them in code and UI.
- `README.md`: short and user-facing (what the app does). Developer details go in `docs/`.
- `project.yml`: XcodeGen spec. `Meloki.xcodeproj` is generated and gitignored; never edit it, change `project.yml` instead.

## Constraints
- Keep App Store compatibility: App Sandbox stays on; capture keys only with a listen-only event tap (Input Monitoring). No Accessibility APIs, no posting or swallowing system key events.
- Signing: self-signed `Local Code Signing` cert, manual style. A stable identity keeps the Input Monitoring grant across rebuilds. `ENABLE_DEBUG_DYLIB: NO` is required with this cert (the app crashes at launch otherwise).
- Add dependencies only when a feature needs them; prefer Apple frameworks (AVFoundation, AudioToolbox).
- `IDERunDestination: Supported platforms ... is empty` from xcodebuild is harmless noise.
- `make test` can't check focus, activation or menu bar behavior; ask the user to try those changes live before the final commit.
- Tests: build `AppState` with `isLive: false`, its own `UserDefaults` suite and a temp `libraryDirectory`; mark suites that touch defaults `.serialized`.

## Decisions
- One "Enabled" toggle, hotkey and Esc turn the current mode on or off. The mode is remembered, but free mode starts off at launch because it takes keyboard focus.
- Imported songs and sounds are copied into the app's Application Support folder, so no security-scoped bookmarks are needed.
- All three step modes stay until user testing picks a default.
- Not released yet: no migration code for old saved settings; renaming or changing them is fine. Remove this line at the first release.

## Workflow
- Substantial changes: a branch, one commit per step, a PR, squash merge. Typo and small doc fixes can go straight to `main`.
- Update `ROADMAP.md`, `AGENTS.md`, `GLOSSARY.md` and `docs/` in the same change that makes them stale.
- Keep the repo tidy: no stray files, work-in-progress commits on `main`, or leftover branches.

## Roadmap
`ROADMAP.md` is the quick status overview. Update it in the same change when an item's status changes. Keep one line per item, no implementation details. Whenever you touch it, remove or reword items that are done-and-irrelevant, duplicated, stale, ambiguous, or misleading.
