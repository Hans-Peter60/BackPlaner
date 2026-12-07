//
//  CareWidgetPublisher.swift
//  CarePlanner
//
//  Leaves the snapshot of what runs out soon in the App Group whenever the
//  library reloaded, and asks the widget to draw again — only when the
//  snapshot changed, since a reload happens on every save.
//

import BakePlannerCore
import Foundation
import WidgetKit

@MainActor
enum CareWidgetPublisher {

    private static var lastEntries: [CosmeticExpiryEntry]?

    static func publish(_ library: CareLibrary, now: Date = .now) {
        let snapshot = CosmeticExpirySnapshot.make(batches: library.batches, stock: library.stockItems,
                                                   materials: library.materialsByID, now: now)
        // Days move with the clock; what matters is which entries there are.
        let comparable = snapshot.entries.map { entry -> CosmeticExpiryEntry in var entry = entry; entry.days = 0; return entry }
        guard comparable != lastEntries, let url = CareWidgetShared.snapshotURL,
              let data = try? snapshot.encoded() else { return }
        do {
            try data.write(to: url, options: .atomic)
            lastEntries = comparable
            WidgetCenter.shared.reloadTimelines(ofKind: CareWidgetShared.widgetKind)
        } catch {
            // Without the App Group the widget shows its empty state.
        }
    }
}
