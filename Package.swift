// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LifeTime",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "LifeTime", targets: ["LifeTime"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "LifeTime",
            path: "LifeTime/Sources"
        ),
        .testTarget(
            name: "LifeTimeTests",
            dependencies: ["LifeTime"],
            path: "LifeTimeTests"
        )
    ]
)

