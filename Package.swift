// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "URLExtensions",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "URLExtensions",
            targets: ["URLExtensions"]
        ),
    ],
    targets: [
        .target(name: "URLExtensions"),
        .testTarget(
            name: "URLExtensionsTests",
            dependencies: ["URLExtensions"]
        ),
    ]
)
