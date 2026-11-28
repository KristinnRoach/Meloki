# Meloki

macOS menu bar app: plays a note per key press (stepping through a chosen MIDI song), plus a "free mode" for playing notes directly. Swift 6, SwiftUI, macOS 26+.

## Commands
- `make test`: `swift test` on MelokiKit (fast; use it to check logic changes)
- `make build`: regenerate the Xcode project with XcodeGen, then build the app
- `make run`: build, quit any running instance, launch
- `make clean`: delete build output and the generated project

## Layout
- `Sources/MelokiKit/`: all app code (a Swift package; VS Code's Swift extension reads `Package.swift` directly)
- `Tests/MelokiKitTests/`: Swift Testing tests
- `App/`: thin `.app` wrapper only (`@main`, entitlements). Keep logic out of it.
- `project.yml`: XcodeGen spec. `Meloki.xcodeproj` is generated and gitignored; never edit it, change `project.yml` instead.

## Constraints
- Keep App Store compatibility: App Sandbox stays on; capture keys only with a listen-only event tap (Input Monitoring). No Accessibility APIs, no posting or swallowing system key events.
- Signing: self-signed `Local Code Signing` cert, manual style. A stable identity keeps the Input Monitoring grant across rebuilds. `ENABLE_DEBUG_DYLIB: NO` is required with this cert (the app crashes at launch otherwise).
- Add dependencies only when a feature needs them; prefer Apple frameworks (AVFoundation, AudioToolbox).
- `IDERunDestination: Supported platforms ... is empty` from xcodebuild is harmless noise.

## Decisions
- "Enabled" controls typing sounds only; free mode works either way.
- Imported songs and sounds are copied into the app's Application Support folder, so no security-scoped bookmarks are needed.
- All three typing modes stay until user testing picks a default.

## Roadmap
`ROADMAP.md` is the quick status overview. Update it in the same change when an item's status changes. Keep one line per item, no implementation details. Whenever you touch it, remove or reword items that are done-and-irrelevant, duplicated, stale, ambiguous, or misleading.
