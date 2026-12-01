// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Meloki",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "AppCore", targets: ["AppCore"]),
        .library(name: "SoundCore", targets: ["SoundCore"]),
        .library(name: "KeyboardInstrumentCore", targets: ["KeyboardInstrumentCore"]),
        .library(name: "KeyListenerCore", targets: ["KeyListenerCore"]),
        .library(name: "MIDICore", targets: ["MIDICore"]),
        .library(name: "MelokiKit", targets: ["MelokiKit"]),
        .library(name: "QuickKeyzKit", targets: ["QuickKeyzKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "3.0.0"),
    ],
    targets: [
        .target(name: "AppCore", dependencies: ["KeyboardShortcuts"]),
        .target(name: "SoundCore", dependencies: ["AppCore"]),
        .target(name: "KeyboardInstrumentCore", dependencies: ["AppCore", "SoundCore"]),
        .target(name: "KeyListenerCore", dependencies: ["AppCore"]),
        .target(name: "MIDICore"),
        .target(
            name: "MelokiKit",
            dependencies: [
                "AppCore",
                "SoundCore",
                "KeyboardInstrumentCore",
                "KeyListenerCore",
                "MIDICore",
                "KeyboardShortcuts",
            ]
        ),
        .target(
            name: "QuickKeyzKit",
            dependencies: [
                "AppCore",
                "SoundCore",
                "KeyboardInstrumentCore",
                "KeyboardShortcuts",
            ]
        ),
        .testTarget(name: "AppCoreTests", dependencies: ["AppCore", "KeyboardShortcuts"]),
        .testTarget(name: "SoundCoreTests", dependencies: ["SoundCore"]),
        .testTarget(name: "KeyboardInstrumentCoreTests", dependencies: ["KeyboardInstrumentCore", "SoundCore"]),
        .testTarget(name: "MIDICoreTests", dependencies: ["MIDICore"]),
        .testTarget(
            name: "MelokiKitTests",
            dependencies: ["MelokiKit", "AppCore", "KeyboardInstrumentCore", "MIDICore", "SoundCore"]
        ),
        .testTarget(name: "QuickKeyzKitTests", dependencies: ["QuickKeyzKit", "KeyboardInstrumentCore"]),
    ]
)
