// swift-tools-version: 6.0
import Foundation
import PackageDescription

let warningsAsErrors: [SwiftSetting] =
    ProcessInfo.processInfo.environment["SWIFT_WARNINGS_AS_ERRORS"] == "1"
    ? [.unsafeFlags(["-warnings-as-errors"])]
    : []

let sharedSwiftSettings: [SwiftSetting] =
    [.enableExperimentalFeature("StrictConcurrency")] + warningsAsErrors

let package = Package(
    name: "CatbirdBrand",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .watchOS(.v10),
        .tvOS(.v17),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "CatbirdBrand", targets: ["CatbirdBrand"]),
        .library(name: "CatbirdBrandUI", targets: ["CatbirdBrandUI"]),
    ],
    targets: [
        .target(
            name: "CatbirdBrand",
            path: "Sources/CatbirdBrand",
            resources: [.process("Resources")],
            swiftSettings: sharedSwiftSettings
        ),
        .target(
            name: "CatbirdBrandUI",
            dependencies: ["CatbirdBrand"],
            path: "Sources/CatbirdBrandUI",
            swiftSettings: sharedSwiftSettings
        ),
        .testTarget(
            name: "CatbirdBrandTests",
            dependencies: ["CatbirdBrand"],
            path: "Tests/CatbirdBrandTests",
            swiftSettings: sharedSwiftSettings
        ),
        .testTarget(
            name: "CatbirdBrandUITests",
            dependencies: ["CatbirdBrand", "CatbirdBrandUI"],
            path: "Tests/CatbirdBrandUITests",
            swiftSettings: sharedSwiftSettings
        ),
    ]
)
