// swift-tools-version: 6.0
import PackageDescription

// Swift Package Manager support for React Native's SwiftPM autolinking
// (react-native >= 0.88). CocoaPods users are unaffected; see
// DocumentScanner.podspec.
//
// The two React Native packages are resolved by the autolinker relative to
// build/generated/autolinking/libs/DocumentScanner in the app, so this manifest
// does not resolve in a bare clone.
let reactHeaders: [Target.Dependency] = [
    .product(name: "ReactHeaders", package: "ReactNative"),
    .product(name: "ReactNativeHeaders", package: "ReactNative"),
    .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
    .product(name: "ReactAppHeaders", package: "React-GeneratedCode"),
]

// SwiftPM cannot compile Swift and Objective-C++ in the same target, so the
// sources in ios/ are split in two. The Swift target must never depend on the
// Objective-C++ one.
let package = Package(
    name: "DocumentScanner",
    platforms: [.iOS("15.1")],
    products: [
        .library(name: "DocumentScanner", targets: ["DocumentScanner", "DocumentScannerObjC"]),
    ],
    dependencies: [
        .package(name: "ReactNative", path: "../../../../xcframeworks"),
        .package(name: "React-GeneratedCode", path: "../../../ios"),
    ],
    targets: [
        .target(
            name: "DocumentScanner",
            dependencies: reactHeaders,
            path: "ios",
            exclude: ["DocumentScanner.h", "DocumentScanner.mm"],
            sources: ["DocumentScanner.swift", "DocScanner"],
            linkerSettings: [
                .linkedFramework("UIKit"),
                .linkedFramework("VisionKit"),
            ]
        ),
        .target(
            name: "DocumentScannerObjC",
            dependencies: [.target(name: "DocumentScanner")] + reactHeaders,
            path: "ios",
            exclude: ["DocumentScanner.swift", "DocScanner"],
            sources: ["DocumentScanner.mm"],
            publicHeadersPath: ".",
            cxxSettings: [
                .define("RCT_NEW_ARCH_ENABLED", to: "1"),
                .define("DEBUG", .when(configuration: .debug)),
                .define("NDEBUG", .when(configuration: .release)),
            ],
            linkerSettings: [
                .linkedFramework("Foundation"),
                .linkedFramework("VisionKit"),
            ]
        ),
    ],
    swiftLanguageModes: [.v5],
    cxxLanguageStandard: .cxx20
)
