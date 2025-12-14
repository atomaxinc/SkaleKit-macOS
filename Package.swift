// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "SkaleKit",
    platforms: [
        .macOS(.v11)
    ],
    products: [
        .library(
            name: "SkaleKit",
            targets: ["SkaleKit"]),
    ],
    targets: [
        // Binary target - pre-compiled XCFramework (no source code)
        .binaryTarget(
            name: "SkaleKit",
            path: "SkaleKit.xcframework"
        ),
    ]
)
