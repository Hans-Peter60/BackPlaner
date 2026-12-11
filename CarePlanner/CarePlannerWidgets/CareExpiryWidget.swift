//
//  CareExpiryWidget.swift
//  CarePlannerWidgets
//
//  "Läuft bald ab": the batches and raw materials due within 14 days or
//  already over, on the Home Screen (small, medium) and the Lock Screen.
//  The app leaves a snapshot in the App Group (CareWidgetShared); the
//  timeline has an entry for each of the next days, so the days count
//  down without the app being opened. A row opens the app on the batches
//  or the raw materials.
//

import BakePlannerCore
import SwiftUI
import WidgetKit

struct CareExpiryEntry: TimelineEntry {
    let date: Date
    let due: [CosmeticExpiryEntry]
}

struct CareExpiryProvider: TimelineProvider {

    func placeholder(in context: Context) -> CareExpiryEntry {
        CareExpiryEntry(date: .now, due: Self.example)
    }

    func getSnapshot(in context: Context, completion: @escaping (CareExpiryEntry) -> Void) {
        let due = CareWidgetShared.readSnapshot()?.due(at: .now) ?? []
        completion(CareExpiryEntry(date: .now, due: context.isPreview && due.isEmpty ? Self.example : due))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CareExpiryEntry>) -> Void) {
        let snapshot = CareWidgetShared.readSnapshot()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        // Now, then every midnight for a week; the app writes a new
        // snapshot (and reloads) whenever something changes.
        var dates = [Date.now]
        for offset in 1...7 {
            if let day = calendar.date(byAdding: .day, value: offset, to: today) { dates.append(day) }
        }
        let entries = dates.map { CareExpiryEntry(date: $0, due: snapshot?.due(at: $0) ?? []) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    static let example: [CosmeticExpiryEntry] = [
        .init(kind: .batch, id: "a", name: String(localized: "Handcreme"), bestBefore: .now.addingTimeInterval(3 * 86_400),
              madeAt: .now.addingTimeInterval(-60 * 86_400), days: 3),
        .init(kind: .material, id: "b", name: String(localized: "Mandelöl"), bestBefore: .now.addingTimeInterval(9 * 86_400), days: 9),
    ]
}

struct CareExpiryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: CareWidgetShared.widgetKind, provider: CareExpiryProvider()) { entry in
            CareExpiryView(entry: entry)
                .containerBackground(Color("WidgetBackground"), for: .widget)
        }
        .configurationDisplayName("Läuft bald ab")
        .description("Chargen und Rohstoffe, die in den nächsten 14 Tagen ablaufen.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}

/// One line of the widget: batches of the same recipe kept until the same
/// day (two jars stirred together) are one line with their number.
struct CareExpiryRow: Identifiable {
    var item: CosmeticExpiryEntry
    var count: Int
    var id: String { item.id }

    static func rows(_ due: [CosmeticExpiryEntry]) -> [CareExpiryRow] {
        var rows: [CareExpiryRow] = []
        for item in due {
            if let index = rows.firstIndex(where: { $0.item.kind == item.kind && $0.item.name == item.name
                                                    && $0.item.bestBefore == item.bestBefore }) {
                rows[index].count += 1
            } else {
                rows.append(CareExpiryRow(item: item, count: 1))
            }
        }
        return rows
    }

    /// "Handcreme" or "2× Handcreme".
    var title: String { count > 1 ? "\(count)× \(item.name)" : item.name }
}

struct CareExpiryView: View {
    let entry: CareExpiryEntry
    @Environment(\.widgetFamily) private var family

    /// CremePlanner's brown, from the extension's asset catalog.
    private let accent = Color("AccentColor")
    private var rows: [CareExpiryRow] { CareExpiryRow.rows(entry.due) }

    var body: some View {
        switch family {
        case .accessoryInline: inline
        case .accessoryRectangular: rectangular
        case .systemMedium: list(rows: 3)
        default: small
        }
    }

    // MARK: Home Screen

    private var small: some View {
        VStack(alignment: .leading, spacing: 4) {
            header
            Spacer(minLength: 0)
            if let first = rows.first {
                Text(verbatim: "\(rows.count)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(entry.due.contains(where: \.isExpired) ? Color.red : accent)
                Text(first.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                when(first.item)
                    .font(.caption)
            } else {
                nothing
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(entry.due.first.map(url) ?? CareWidgetShared.batchesURL)
    }

    private func list(rows: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if entry.due.isEmpty {
                Spacer(minLength: 0)
                nothing
                Spacer(minLength: 0)
            } else {
                ForEach(self.rows.prefix(rows)) { row in
                    Link(destination: url(row.item)) {
                        HStack(spacing: 8) {
                            Image(systemName: symbol(row.item))
                                .foregroundStyle(accent)
                                .frame(width: 18)
                            Text(row.title)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                            Spacer(minLength: 4)
                            when(row.item)
                                .font(.caption)
                        }
                    }
                }
                Spacer(minLength: 0)
                if self.rows.count > rows {
                    Text("und \(self.rows.count - rows) weitere")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .widgetURL(CareWidgetShared.batchesURL)
    }

    private var header: some View {
        Label("Läuft bald ab", systemImage: "hourglass")
            .font(.caption.weight(.semibold))
            .foregroundStyle(accent)
    }

    private var nothing: some View {
        Label("Nichts läuft in den nächsten 14 Tagen ab.", systemImage: "checkmark.seal")
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    // MARK: Lock Screen

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            Label("Läuft bald ab", systemImage: "hourglass")
                .font(.caption.weight(.semibold))
                .widgetAccentable()
            if entry.due.isEmpty {
                Text("Nichts in 14 Tagen")
                    .font(.caption)
            } else {
                ForEach(rows.prefix(2)) { row in
                    HStack(spacing: 4) {
                        Text(row.title).lineLimit(1)
                        Spacer(minLength: 2)
                        when(row.item)
                    }
                    .font(.caption)
                }
            }
        }
        .widgetURL(entry.due.first.map(url) ?? CareWidgetShared.batchesURL)
    }

    @ViewBuilder
    private var inline: some View {
        if let first = rows.first {
            Label {
                Text(verbatim: "\(first.title) · \(whenText(first.item))")
            } icon: {
                Image(systemName: "hourglass")
            }
        } else {
            Label("Nichts läuft bald ab", systemImage: "hourglass")
        }
    }

    // MARK: Parts

    /// "heute", "abgelaufen" or the date it keeps until.
    private func when(_ item: CosmeticExpiryEntry) -> Text {
        let text = Text(verbatim: whenText(item))
        if item.isExpired { return text.foregroundStyle(Color.red) }
        if item.days == 0 { return text.foregroundStyle(Color.orange) }
        return text.foregroundStyle(.secondary)
    }

    /// The words of `when`, for the inline line that is one plain text.
    private func whenText(_ item: CosmeticExpiryEntry) -> String {
        if item.isExpired { return String(localized: "abgelaufen") }
        if item.days == 0 { return String(localized: "heute") }
        return String(localized: "bis \(item.bestBefore.formatted(.dateTime.day().month(.abbreviated)))")
    }

    private func symbol(_ item: CosmeticExpiryEntry) -> String {
        item.kind == .batch ? "flask" : "drop"
    }

    private func url(_ item: CosmeticExpiryEntry) -> URL {
        item.kind == .batch ? CareWidgetShared.batchesURL : CareWidgetShared.materialsURL
    }
}
