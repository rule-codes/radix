// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "radix",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Radix", targets: ["Radix"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main")
    ],
    targets: [
        .target(
            name: "Radix",
            dependencies: [
                .product(name: "Ordinal", package: "ordinal")
            ],
            path: "Sources/Radix"
        ),
        .testTarget(
            name: "Radix Tests",
            dependencies: [
                .target(name: "Radix")
            ],
            path: "Tests/Radix Tests"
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
