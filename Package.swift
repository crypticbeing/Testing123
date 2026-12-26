// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MyMacApp",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    products: [
        .executable(
            name: "MyMacApp",
            targets: ["MyMacApp"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "MyMacApp",
            dependencies: [],
            path: "Sources/MyMacApp"
        ),
        .testTarget(
            name: "MyMacAppTests",
            dependencies: ["MyMacApp"],
            path: "Tests/MyMacAppTests"
        )
    ]
)
