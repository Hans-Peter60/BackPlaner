// swift-tools-version: 6.2
//
// CarePlannerStorage for the Android app: the same sources as
// CarePlanner/CarePlannerStorage (linked, not copied), under a manifest
// that finds BakePlannerCore as "../BakePlannerCore". Skip's export links
// every local package into one Packages folder, where the iPhone
// manifest's "../../BakePlannerCore" points nowhere. Tests stay with the
// iPhone package (`swift test` in CarePlanner/CarePlannerStorage).

import PackageDescription

let package = Package(
    name: "CarePlannerStorage",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "CarePlannerStorage", targets: ["CarePlannerStorage"]),
    ],
    dependencies: [
        .package(path: "../BakePlannerCore"),
        .package(url: "https://github.com/skiptools/skip-sql.git", from: "0.16.1"),
    ],
    targets: [
        .target(name: "CarePlannerStorage", dependencies: [
            .product(name: "BakePlannerCore", package: "BakePlannerCore"),
            .product(name: "SkipSQLPlus", package: "skip-sql"),
        ]),
    ],
    swiftLanguageModes: [.v5]
)
