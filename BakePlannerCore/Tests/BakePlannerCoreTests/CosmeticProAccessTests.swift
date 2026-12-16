import Foundation
import Testing
@testable import BakePlannerCore

struct CosmeticProAccessTests {

    @Test func withoutAConfigurationEverythingIsOpenAndNoStoreShows() {
        let resolution = CosmeticProAccess.resolve(config: .free, purchased: false, originalBuild: nil)
        #expect(CosmeticProFeature.allCases.allSatisfy(resolution.unlocked))
        #expect(resolution.storeVisible == false)
    }

    @Test func requiredLocksUntilBought() {
        let config = MonetizationConfig(proRequired: true)
        let locked = CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: "12")
        #expect(CosmeticProFeature.allCases.allSatisfy { !locked.unlocked($0) })
        #expect(locked.storeVisible)
        let bought = CosmeticProAccess.resolve(config: config, purchased: true, originalBuild: "12")
        #expect(CosmeticProFeature.allCases.allSatisfy(bought.unlocked))
    }

    @Test func installationsFromBeforeProKeepEverything() {
        let config = MonetizationConfig(proRequired: true, grandfatherBeforeBuild: "10")
        let early = CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: "9")
        #expect(early.isGrandfathered)
        #expect(CosmeticProFeature.allCases.allSatisfy(early.unlocked))
        let late = CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: "10")
        #expect(!late.isGrandfathered)
        #expect(!late.unlocked(.hlb))
        // The sandbox reports "1.0", which counts as build 1.
        #expect(CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: "1.0").isGrandfathered)
        #expect(!CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: nil).isGrandfathered)
    }

    @Test func visibleShowsTheStoreWithoutLocking() {
        let resolution = CosmeticProAccess.resolve(config: MonetizationConfig(storeVisible: true), purchased: false, originalBuild: nil)
        #expect(resolution.storeVisible)
        #expect(resolution.unlocked(.percentFormula))
        #expect(CosmeticProAccess.resolve(config: .free, purchased: true, originalBuild: nil).storeVisible)
    }

    @Test func androidWritesDownTheFirstBuildOnce() {
        let old = CosmeticProAccess.originalBuild(recorded: nil, hadDataBefore: true, currentBuild: 8)
        #expect(old.build == "0" && old.isNew)
        let fresh = CosmeticProAccess.originalBuild(recorded: nil, hadDataBefore: false, currentBuild: 8)
        #expect(fresh.build == "8" && fresh.isNew)
        let kept = CosmeticProAccess.originalBuild(recorded: "0", hadDataBefore: false, currentBuild: 9)
        #expect(kept.build == "0" && !kept.isNew)
        let config = MonetizationConfig(proRequired: true, grandfatherBeforeBuild: "8")
        #expect(CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: old.build).isGrandfathered)
        #expect(!CosmeticProAccess.resolve(config: config, purchased: false, originalBuild: fresh.build).isGrandfathered)
    }
}
