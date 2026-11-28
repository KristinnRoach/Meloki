// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MelokiKit",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "MelokiKit", targets: ["MelokiKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "3.0.0"),
    ],
    targets: [
        .target(name: "MelokiKit", dependencies: ["KeyboardShortcuts"]),
        .testTarget(name: "MelokiKitTests", dependencies: ["MelokiKit"]),
    ]
)
