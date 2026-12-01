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
        .library(name: "Radix", targets: ["Radix"]),

        .library(name: "Radix Foundation Integration", targets: ["Radix Foundation Integration"]),
        .library(name: "Radix Test Support", targets: ["Radix Test Support"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Radix",
            dependencies: [],
            path: "Sources/Radix"
        ),

        .target(
            name: "Radix Foundation Integration",
            dependencies: [
                .target(name: "Radix")
            ],
            path: "Sources/Radix Foundation Integration"
        ),
        .target(
            name: "Radix Test Support",
            dependencies: [
                .target(name: "Radix")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Radix Tests",
            dependencies: [
                .target(name: "Radix"),
                .target(name: "Radix Test Support"),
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
