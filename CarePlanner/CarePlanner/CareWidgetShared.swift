//
//  CareWidgetShared.swift
//  CarePlanner
//
//  What the app and the widget extension share: the App Group the
//  snapshot of what runs out soon lives in (CosmeticExpirySnapshot, written
//  by CareWidgetPublisher), and the links the widget opens the app with.
//  Compiled into both targets.
//

import BakePlannerCore
import Foundation

enum CareWidgetShared {
    static let appGroup = "group.de.hpm64625.CarePlanner"
    static let widgetKind = "CareExpiryWidget"

    /// `cremeplanner://batches` and `cremeplanner://materials`: the tab a
    /// widget row belongs to.
    static let batchesURL = URL(string: "cremeplanner://batches")!
    static let materialsURL = URL(string: "cremeplanner://materials")!

    static var snapshotURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup)?
            .appendingPathComponent("expiry.json")
    }

    static func readSnapshot() -> CosmeticExpirySnapshot? {
        guard let url = snapshotURL, let data = try? Data(contentsOf: url) else { return nil }
        return try? CosmeticExpirySnapshot.decode(data)
    }
}
