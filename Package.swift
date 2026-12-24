// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "cemolcay-musictheory",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "MusicTheory", targets: ["MusicTheory"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/pitch", branch: "main"),
        .package(url: "https://github.com/rule-codes/tempo", branch: "main"),
    ],
    targets: [
        .target(
            name: "MusicTheory",
            dependencies: [
                .product(name: "Pitch", package: "pitch"),
                .product(name: "Tempo", package: "tempo"),
            ]
        ),
        .testTarget(
            name: "MusicTheoryTests",
            dependencies: [
                .target(name: "MusicTheory")
            ],
            exclude: ["Info.plist"]
        ),
        .testTarget(
            name: "MusicTheory Adapter Tests",
            dependencies: [
                .target(name: "MusicTheory")
            ],
            path: "Tests/Adapter"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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
