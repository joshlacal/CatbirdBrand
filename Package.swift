// swift-tools-version: 6.0
import PackageDescription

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
            resources: [.process("Resources")]
        ),
        .target(
            name: "CatbirdBrandUI",
            dependencies: ["CatbirdBrand"],
            path: "Sources/CatbirdBrandUI"
        ),
        .testTarget(
            name: "CatbirdBrandTests",
            dependencies: ["CatbirdBrand"],
            path: "Tests/CatbirdBrandTests"
        ),
        .testTarget(
            name: "CatbirdBrandUITests",
            dependencies: ["CatbirdBrand", "CatbirdBrandUI"],
            path: "Tests/CatbirdBrandUITests"
        ),
    ]
)
