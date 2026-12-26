// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyMacApp",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    products: [
        .executable(
            name: "Cutoff",
            targets: ["Cutoff"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "Cutoff",
            dependencies: [],
            path: "Sources/Cutoff"
        ),
        .testTarget(
            name: "CutoffTests",
            dependencies: ["Cutoff"],
            path: "Tests/CutoffTests"
        )
    ]
)
