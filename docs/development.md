# Development

## Requirements

- macOS 26 and Xcode 26
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`
- A self-signed code signing certificate named `Local Code Signing`: in Keychain Access, choose Certificate Assistant > Create a Certificate, and set Certificate Type to Code Signing. A stable signing identity keeps Meloki's Input Monitoring permission across rebuilds.
  Without it, `make build XCODEBUILD_FLAGS=CODE_SIGNING_ALLOWED=NO` builds unsigned apps, as CI does.

## Commands

- `make test`: run all Swift package tests
- `make build`: generate the Xcode project and build both Meloki and QuickKeyz
- `make build-meloki` / `make build-quickkeyz`: build one app
- `make run-meloki` / `make run-quickkeyz`: build, quit any running copy, and launch (`make run` runs Meloki)
- `make clean`: delete build output and the generated project

## Layout

- `Sources/`: Swift package modules
  - Shared core modules: `AppCore`, `SoundCore`, `KeyboardInstrumentCore`, `KeyListenerCore`, `MIDICore`
  - App modules: `MelokiKit`, `QuickKeyzKit`
- `Tests/`: Swift Testing test targets per module
- `Apps/`: thin `.app` wrappers (`Apps/Meloki/`, `Apps/QuickKeyz/`)
- `project.yml`: XcodeGen spec for both apps; `Meloki.xcodeproj` is generated and not checked in
