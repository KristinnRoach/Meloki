# Development

## Requirements

- macOS 26 and Xcode 26
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`
- A self-signed code signing certificate named `Local Code Signing`: in Keychain Access, choose Certificate Assistant > Create a Certificate, and set Certificate Type to Code Signing. A stable signing identity keeps the Input Monitoring permission across rebuilds.
  Without it, `make build XCODEBUILD_FLAGS=CODE_SIGNING_ALLOWED=NO` builds an unsigned app, as CI does.

## Commands

- `make test`: run the tests
- `make build`: generate the Xcode project and build the app
- `make run`: build, quit any running copy, and launch
- `make clean`: delete build output and the generated project

## Layout

- `Sources/MelokiKit/`: all app code, as a Swift package
- `Tests/MelokiKitTests/`: tests
- `App/`: the thin `.app` wrapper
- `project.yml`: XcodeGen spec; `Meloki.xcodeproj` is generated and not checked in
