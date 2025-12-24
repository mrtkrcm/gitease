// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GitEase",
    platforms: [.macOS(.v15)],
    products: [
        .executable(name: "gitease", targets: ["GitEaseCLI"]),
        .library(name: "Domain", targets: ["Domain"]),
        .library(name: "Data", targets: ["Data"]),
    ],
    dependencies: [
        .package(url: "https://github.com/raspu/Highlightr.git", from: "2.1.0"),
    ],
    targets: [
        // CLI executable
        .executableTarget(
            name: "GitEaseCLI",
            dependencies: ["Data", "Domain"],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),

        // Presentation layer (app)
        .target(
            name: "GitEaseApp",
            dependencies: ["Domain", "Data", "Highlightr"],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),

        // Domain layer (pure Swift, no deps)
        .target(
            name: "Domain",
            dependencies: [],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),

        // Data layer (infrastructure)
        .target(
            name: "Data",
            dependencies: ["Domain", "Highlightr"],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),

        // Test Support Module
        .target(
            name: "TestSupport",
            dependencies: ["Domain", "Data"],
            path: "Tests/TestSupport",
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),

        // Tests
        .testTarget(
            name: "DomainTests",
            dependencies: ["Domain", "TestSupport"],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),
        .testTarget(
            name: "DataTests",
            dependencies: ["Data", "Domain", "TestSupport"],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),
        .testTarget(
            name: "PresentationTests",
            dependencies: ["GitEaseApp", "Domain", "TestSupport"],
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),
    ]
)
