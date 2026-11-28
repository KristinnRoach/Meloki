// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MelokiKit",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "MelokiKit", targets: ["MelokiKit"]),
    ],
    targets: [
        .target(name: "MelokiKit"),
        .testTarget(name: "MelokiKitTests", dependencies: ["MelokiKit"]),
    ]
)
