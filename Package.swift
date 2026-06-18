// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "iManageKit",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "iManageKit", targets: ["iManageKit"])
    ],
    targets: [
        .executableTarget(
            name: "iManageKit",
            dependencies: [],
            path: "Sources"
        ),
        .testTarget(
            name: "iManageKitTests",
            dependencies: ["iManageKit"],
            path: "Tests"
        )
    ]
)
