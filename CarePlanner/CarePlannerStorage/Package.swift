// swift-tools-version: 6.2
//
// CarePlanner's raw materials, recipes and batches kept in SQLite (see
// docs/careplanner/Datenmodell.md). A package of its own, apart from
// BakePlannerStorage and CookPlannerStorage: the apps share the code in
// BakePlannerCore, not their data. SkipSQLPlus brings its own SQLite build
// and runs on iOS, macOS (swift test) and, in Skip's native mode, Android.

import PackageDescription

let package = Package(
    name: "CarePlannerStorage",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "CarePlannerStorage", targets: ["CarePlannerStorage"]),
    ],
    dependencies: [
        .package(path: "../../BakePlannerCore"),
        .package(url: "https://github.com/skiptools/skip-sql.git", from: "0.16.1"),
    ],
    targets: [
        .target(name: "CarePlannerStorage", dependencies: [
            .product(name: "BakePlannerCore", package: "BakePlannerCore"),
            .product(name: "SkipSQLPlus", package: "skip-sql"),
        ]),
        .testTarget(name: "CarePlannerStorageTests", dependencies: ["CarePlannerStorage"]),
    ],
    swiftLanguageModes: [.v5]
)
