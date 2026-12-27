// swift-tools-version:5.9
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
    dependencies: [
        .package(url: "https://github.com/apple/pkl-swift", from: "0.8.2"),
    ],
    targets: [
        .target(
            name: "CatbirdBrand",
            dependencies: [
                .product(name: "PklSwift", package: "pkl-swift"),
            ],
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
