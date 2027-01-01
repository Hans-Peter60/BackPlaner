//
//  CosmeticProAccess.swift
//  BakePlannerCore
//
//  CremePlanner Pro: which features belong to it and whether one may be
//  used. The switches are BakePlanner's (`MonetizationConfig`), read from
//  CremePlanner's own Firestore documents – `config/careplannerMonetization`
//  on the iPhone, `config/careplannerMonetizationAndroid` on Android – so
//  each store's purchase can be switched on without the other.
//
//  Whoever had the app before Pro keeps everything: an installation first
//  downloaded before `grandfatherBeforeBuild` is grandfathered for all Pro
//  features, the ones of 2.0 included. Fail open, as in the other apps:
//  without a configuration everything is free.
//

import Foundation

/// The features of CremePlanner Pro. Everything needed to make a product
/// safely stays free: recipes, the stirring day and stir mode, batches with
/// their label, best-before and pH, the looks after 1, 4 and 12 weeks, the
/// raw materials with their stock, the shopping list, the import, iCloud
/// sync and the backup.
public enum CosmeticProFeature: String, CaseIterable, Identifiable, Sendable {
    /// Writing a recipe in percent of a batch size, one position filling
    /// the rest to 100 %.
    case percentFormula
    /// The HLB check of an emulsion: what the oils need, what the
    /// emulsifiers bring, how to split two of them.
    case hlb
    /// Fragrance blends of one's own, put into a recipe at its size.
    case fragranceBlends
    /// The batches of a recipe side by side.
    case batchComparison

    public var id: String { rawValue }
}

/// The decision for one installation.
public struct CosmeticProResolution: Equatable, Sendable {
    public var proRequired: Bool
    /// Whether the Pro section and the paywall are shown.
    public var storeVisible: Bool
    public var purchased: Bool
    public var isGrandfathered: Bool

    public init(proRequired: Bool, storeVisible: Bool, purchased: Bool, isGrandfathered: Bool) {
        self.proRequired = proRequired
        self.storeVisible = storeVisible
        self.purchased = purchased
        self.isGrandfathered = isGrandfathered
    }

    /// Whether `feature` may be used: open unless Pro is required, and
    /// then for a buyer and for an installation from before Pro.
    public func unlocked(_ feature: CosmeticProFeature) -> Bool {
        !proRequired || purchased || isGrandfathered
    }
}

public enum CosmeticProAccess {

    /// The Firestore document with the iPhone's switches.
    public static let configDocument = "config/careplannerMonetization"
    /// The document with Android's switches, read with the Firestore SDK
    /// (collection `config`).
    public static let androidConfigDocumentID = "careplannerMonetizationAndroid"

    /// The decision from the switches, the purchase and the build the
    /// installation was first downloaded as (`AppTransaction
    /// .originalAppVersion` on the iPhone, `originalBuild` on Android).
    /// The store shows when switched visible, when Pro is required (a lock
    /// must offer its key) or after a purchase, so it is never invisible.
    public static func resolve(config: MonetizationConfig, purchased: Bool, originalBuild: String?) -> CosmeticProResolution {
        CosmeticProResolution(proRequired: config.proRequired,
                              storeVisible: config.storeVisible || config.proRequired || purchased,
                              purchased: purchased,
                              isGrandfathered: config.grandfathers(originalAppVersion: originalBuild))
    }

    /// The build an Android installation counts as first downloaded:
    /// Google Play does not say, so the app writes it down on the first
    /// launch that asks. An installation that already had its starter
    /// materials then was there before Pro and counts as build 0, which
    /// every threshold grandfathers; a new one counts as the build running.
    /// Returns the value and whether it still has to be written down.
    public static func originalBuild(recorded: String?, hadDataBefore: Bool, currentBuild: Int) -> (build: String, isNew: Bool) {
        if let recorded, !recorded.isEmpty { return (recorded, false) }
        return (hadDataBefore ? "0" : String(currentBuild), true)
    }
}
