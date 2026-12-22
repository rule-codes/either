// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "either",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Either", targets: ["Either"]),
        .library(name: "Either Test Support", targets: ["Either Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/conformance", branch: "main")
    ],
    targets: [
        .target(
            name: "Either",
            dependencies: [],
            path: "Sources/Either"
        ),
        .target(
            name: "Either Test Support",
            dependencies: [
                .target(name: "Either")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Either Tests",
            dependencies: [
                .target(name: "Either"),
                .target(name: "Either Test Support"),
                .product(name: "Conformance", package: "conformance"),
            ],
            path: "Tests/Either Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
