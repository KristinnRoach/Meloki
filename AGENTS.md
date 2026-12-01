# Meloki

Two macOS menu bar apps in one repo sharing core Swift package modules: **Meloki** turns typing in any app into music (song, generative, and free modes), and **QuickKeyz** is a lightweight musician utility that keeps a keyboard piano one shortcut away. Swift 6, SwiftUI, macOS 26+.

## Commands
- Commands and requirements: `docs/development.md` (`make test` for logic changes, `make build` builds both apps).

## Layout
- `Sources/`: Swift package modules (VS Code's Swift extension reads `Package.swift` directly):
  - Shared core modules: `AppCore` (file library, floating key panel, settings, key/shortcut helpers), `SoundCore` (synth, General MIDI, sound controller & menus), `KeyboardInstrumentCore` (keymaps, controller, picker & indicator), `KeyListenerCore` (listen-only global key monitor), `MIDICore` (MIDI file parsing)
  - App modules: `MelokiKit`, `QuickKeyzKit`
- `Tests/`: Swift Testing tests per module
- `Apps/`: thin `.app` wrappers only (`Apps/Meloki/`, `Apps/QuickKeyz/`: `@main`, entitlements). Keep logic out of them.
- `GLOSSARY.md`: names for app concepts; use them in code and UI.
- `README.md`: short and user-facing (what the apps do). Developer details go in `docs/`.
- `project.yml`: XcodeGen spec for both app targets. `Meloki.xcodeproj` is generated and gitignored; never edit it, change `project.yml` instead.

## Constraints
- Keep App Store compatibility: App Sandbox stays on; capture global keys only with a listen-only event tap (Input Monitoring). No Accessibility APIs, no posting or swallowing system key events.
- Keep `QuickKeyzKit` and `QuickKeyz` free of `KeyListenerCore` / Input Monitoring APIs: QuickKeyz only captures keys through its floating panel.
- Signing: self-signed `Local Code Signing` cert, manual style. A stable identity keeps the Input Monitoring grant across rebuilds. `ENABLE_DEBUG_DYLIB: NO` is required with this cert (the app crashes at launch otherwise).
- Add dependencies only when a feature needs them; prefer Apple frameworks (AVFoundation, AudioToolbox).
- `IDERunDestination: Supported platforms ... is empty` from xcodebuild is harmless noise.
- `make test` can't check focus, activation or menu bar behavior; ask the user to try those changes live before merging.
- Tests: build state/controllers (`AppState`, `QuickKeyzState`, `SoundController`, `KeyboardInstrumentController`) with `isLive: false`, their own `UserDefaults` suite and a temp directory; mark suites that touch shared defaults `.serialized`.

## Decisions
- Keep reusable non-app-specific code in generic, explicitly named `*Core` modules so future sibling apps can share it cleanly.
- Keep note-producing and sound modules speaking standard MIDI note numbers (0–127) and velocities so future sibling apps can add CoreMIDI in/out cleanly.
- One "Enabled" toggle, hotkey and Esc turn each app's active state on or off. Meloki remembers its mode, while free mode and QuickKeyz always start off at launch because they take keyboard focus.
- Imported songs and sounds are copied into each app's Application Support folder, so no security-scoped bookmarks are needed.
- All three step modes stay until user testing picks a default.
- Not released yet: no migration code for old saved settings; renaming or changing them is fine. Remove this line at the first release.

## Workflow
- Substantial changes: a branch, one commit per step, a PR, squash merge. Typo and small doc fixes can go straight to `main`.
- Update `ROADMAP.md`, `AGENTS.md`, `GLOSSARY.md` and `docs/` in the same change that makes them stale.
- Keep the repo tidy: no stray files, work-in-progress commits on `main`, or leftover branches.

## Roadmap
`ROADMAP.md` is the quick status overview. Update it in the same change when an item's status changes. Keep one line per item, no implementation details. Whenever you touch it, remove or reword items that are done-and-irrelevant, duplicated, stale, ambiguous, or misleading.
