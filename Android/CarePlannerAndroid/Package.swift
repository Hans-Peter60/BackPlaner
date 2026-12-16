// swift-tools-version: 6.2
// This is a Skip (https://skip.dev) package: CremePlanner for Android
// (module CarePlanner, the working title, as on the iPhone). The recipes,
// batches and raw materials come from BakePlannerCore's Cosmetic… types,
// kept in CarePlannerStorage (SQLite through SkipSQLPlus), both shared
// with the iPhone app (CarePlanner/). See
// docs/careplanner/Android-CremePlanner.md.
import PackageDescription

let package = Package(
    name: "CarePlannerAndroid",
    defaultLocalization: "de",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "CarePlanner", type: .dynamic, targets: ["CarePlanner"]),
    ],
    dependencies: [
        .package(url: "https://github.com/skiptools/skip.git", from: "1.9.20"),
        .package(url: "https://github.com/skiptools/skip-fuse-ui.git", from: "1.0.0"),
        // The system's file picker and "save as" (SwiftUI's fileImporter is
        // a placeholder on Android).
        .package(url: "https://github.com/skiptools/skip-kit.git", from: "1.1.6"),
        // Symlinks next to this folder, as for BakePlanner and CookPlanner:
        // Skip's export resolves "../../" in the generated package wrongly.
        .package(path: "../BakePlannerCore"),
        .package(path: "../CarePlannerStorage"),
        // Handing a file to the share sheet (ContentFile, BakePlanner's
        // transpiled module, shared).
        .package(path: "../BakePlannerMedia"),
        // The label as PDF (Android's PdfDocument), CookPlanner's module.
        .package(path: "../CookPlannerMedia"),
        // The recipe analysis: Firebase's Android SDK behind the iOS SDK's API.
        .package(url: "https://github.com/skiptools/skip-firebase.git", from: "0.21.0"),
        // CremePlanner Pro: Google Play Billing, shared with BakePlanner.
        .package(path: "../PlayBilling"),
    ],
    targets: [
        .target(name: "CarePlanner", dependencies: [
            .product(name: "SkipFuseUI", package: "skip-fuse-ui"),
            .product(name: "SkipKit", package: "skip-kit"),
            .product(name: "BakePlannerCore", package: "BakePlannerCore"),
            .product(name: "CarePlannerStorage", package: "CarePlannerStorage"),
            .product(name: "BakePlannerMedia", package: "BakePlannerMedia"),
            .product(name: "CookPlannerMedia", package: "CookPlannerMedia"),
            .product(name: "SkipFirebaseCore", package: "skip-firebase"),
            .product(name: "SkipFirebaseAuth", package: "skip-firebase"),
            .product(name: "SkipFirebaseAppCheck", package: "skip-firebase"),
            .product(name: "SkipFirebaseFunctions", package: "skip-firebase"),
            // Pro's switches (config/careplannerMonetizationAndroid).
            .product(name: "SkipFirebaseFirestore", package: "skip-firebase"),
            .product(name: "PlayBilling", package: "PlayBilling"),
        ], resources: [.process("Resources")], plugins: [.plugin(name: "skipstone", package: "skip")]),
    ]
)
