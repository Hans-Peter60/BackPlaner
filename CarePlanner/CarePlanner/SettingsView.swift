//
//  SettingsView.swift
//  CarePlanner
//
//  Einstellungen: which reminders come, the backup (also in the recipe
//  list's "Mehr" menu, as in BakePlanner and CookPlanner), the starter
//  raw materials brought back, and what the app is and is not: hints for
//  one's own use, no safety assessment; only recipe text goes to the
//  cloud analysis, pictures stay on the phone.
//

import BakePlannerCore
import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @AppStorage(CareSettings.batchRemindersKey) private var batchReminders = true
    @AppStorage(CareSettings.stockRemindersKey) private var stockReminders = true
    @AppStorage(CareSettings.observationRemindersKey) private var observationReminders = true
    @State private var exporting = false
    @State private var backup: Data?
    @State private var importing = false
    @State private var fileReport: String?
    @State private var starterAdded: Int?
    @State private var sync = CareSync.shared
    @State private var syncing = false
    @State private var showsPro = false

    private var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? ""
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "\(short) (\(build))"
    }

    /// CremePlanner Pro, at the top once the store is shown.
    private var proSection: some View {
        let pro = CarePro.shared
        return Section {
            Button {
                showsPro = true
            } label: {
                HStack {
                    Label {
                        Text(verbatim: "CremePlanner Pro")
                    } icon: {
                        Image(systemName: pro.hasPurchased || pro.isGrandfathered ? "checkmark.seal.fill" : "seal")
                    }
                    Spacer()
                    Text(pro.hasPurchased || pro.isGrandfathered ? "Freigeschaltet" : "Mehr erfahren")
                        .foregroundStyle(.secondary)
                }
            }
        } footer: {
            if pro.isGrandfathered {
                Text("Du hattest CremePlanner schon vor Pro, darum bleiben alle Pro-Funktionen für dich frei.")
            } else {
                Text("Rezeptur in Prozent, HLB-Prüfung, Duftmischungen und Chargen vergleichen – einmal kaufen, kein Abo.")
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                if CarePro.shared.storeVisible {
                    proSection
                }
                OtherAppsSection(current: .cremePlanner)
                Section {
                    Toggle("Chargen eine Woche vor Ablauf", isOn: $batchReminders)
                    Toggle("Rohstoffe zwei Wochen vor Ablauf", isOn: $stockReminders)
                    Toggle("Chargen nach 1, 4 und 12 Wochen ansehen", isOn: $observationReminders)
                } header: {
                    Text("Erinnerungen")
                } footer: {
                    Text("Um 9 Uhr, als Mitteilung.")
                }
                Section {
                    LabeledContent("iCloud", value: syncStatus)
                    if let last = sync.lastSync {
                        LabeledContent("Zuletzt abgeglichen", value: last.formatted(date: .abbreviated, time: .shortened))
                    }
                    Button(syncing ? String(localized: "Wird abgeglichen …") : String(localized: "Jetzt abgleichen"),
                           systemImage: "arrow.triangle.2.circlepath") {
                        syncing = true
                        Task {
                            await sync.fetchNow()
                            syncing = false
                        }
                    }
                    .disabled(syncing || sync.status != .available)
                } header: {
                    Text("Abgleich")
                } footer: {
                    Text("Rezepte, Rohstoffe, Chargen und Vorrat sind auf allen Geräten mit derselben Apple-ID gleich (private iCloud-Datenbank). Einkaufsliste und Einstellungen bleiben je Gerät.")
                }
                Section {
                    Button("Sichern", systemImage: "square.and.arrow.up") {
                        backup = library.backupData()
                        exporting = backup != nil
                    }
                    Button("Wiederherstellen", systemImage: "square.and.arrow.down") { importing = true }
                } header: {
                    Text("Sicherung")
                } footer: {
                    Text("Rezepte, Rohstoffe, Chargen, Vorrat und Einkaufsliste in einer Datei. Beim Wiederherstellen bleibt alles Vorhandene, nur Neues kommt dazu.")
                }
                Section {
                    Button("Mitgelieferte Rohstoffe wiederherstellen", systemImage: "arrow.counterclockwise") {
                        starterAdded = library.restoreStarterMaterials()
                    }
                } footer: {
                    Text("Bringt gelöschte Rohstoffe der Grundausstattung zurück; deine Änderungen an vorhandenen bleiben.")
                }
                Section("Über CremePlanner") {
                    Text("CremePlanner ist für selbst gerührte Kosmetik zum Eigengebrauch. Die Hinweise ersetzen keine Sicherheitsbewertung; wer Kosmetik weitergibt oder verkauft, braucht eine.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                    Text("Beim Rezept-Import geht nur der Text des Rezepts an die Analyse (Google Gemini in der EU), Fotos werden auf dem iPhone gelesen. Rezepte, Chargen und Vorrat bleiben auf deinen Geräten und in deiner eigenen iCloud.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                // The manual, the help page, the privacy policy and the legal
                // notice live on the website, so they can be corrected without
                // an update; they open in Safari, as in BakePlanner and
                // CookPlanner. Privacy policy and legal notice have to be
                // reachable from inside the app.
                Section {
                    Link(destination: HelpLinks.cremePlannerManual) {
                        Label("Benutzerhandbuch", systemImage: "book")
                    }
                    Link(destination: HelpLinks.cremePlannerSupport) {
                        Label("Hilfe und Kontakt", systemImage: "questionmark.circle")
                    }
                    Link(destination: HelpLinks.cremePlannerPrivacy) {
                        Label("Datenschutzerklärung", systemImage: "lock")
                    }
                    Link(destination: HelpLinks.imprint) {
                        Label("Impressum", systemImage: "building.columns")
                    }
                    SupportIDRow()
                    LabeledContent {
                        Text(verbatim: version)
                    } label: {
                        Label("Version", systemImage: "info.circle")
                    }
                } header: {
                    Text("Hilfe")
                } footer: {
                    Text("Öffnet die Seiten im Browser.")
                }
            }
            .navigationTitle("Einstellungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
            .sheet(isPresented: $showsPro) { CareProPaywallView() }
            .onChange(of: batchReminders) { reschedule() }
            .onChange(of: stockReminders) { reschedule() }
            .onChange(of: observationReminders) { reschedule() }
            .fileExporter(isPresented: $exporting, item: backup, contentTypes: [.carePlannerFile],
                          defaultFilename: CosmeticBackup.fileName(for: .now)) { _ in backup = nil }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.carePlannerFile, .json, .data]) { result in
                guard case .success(let url) = result else { return }
                fileReport = library.openFile(at: url)
            }
            .alert("Wiederhergestellt", isPresented: Binding(get: { fileReport != nil }, set: { if !$0 { fileReport = nil } })) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(fileReport ?? "")
            }
            .alert("Rohstoffe", isPresented: Binding(get: { starterAdded != nil }, set: { if !$0 { starterAdded = nil } })) {
                Button("OK", role: .cancel) { }
            } message: {
                if let starterAdded {
                    Text(starterAdded == 0 ? String(localized: "Alle mitgelieferten Rohstoffe sind da.")
                         : String(localized: "\(starterAdded) Rohstoffe wieder hinzugefügt."))
                }
            }
        }
    }

    private var syncStatus: String {
        switch sync.status {
        case .available: return String(localized: "verbunden")
        case .noAccount: return String(localized: "keine Apple-ID angemeldet")
        case .restricted: return String(localized: "nicht verfügbar")
        case .unknown: return String(localized: "wird geprüft …")
        case .failed(let message): return message
        }
    }

    private func reschedule() {
        CareReminders.shared.rescheduleAll(batches: library.batches, stock: library.stockItems, materials: library.materialsByID)
    }
}

/// The developer's other apps, right under the Pro section: each one opens
/// its page on the website, which leads on to the store. An app that is
/// already on this device is left out; with both there the section is gone.
struct OtherAppsSection: View {

    let current: SiblingApp

    /// Asking whether the app's URL scheme opens tells whether it is
    /// installed (the schemes are listed in the Info.plist).
    private var apps: [SiblingApp] {
        current.suggestions { app in
            URL(string: "\(app.urlScheme)://").map(UIApplication.shared.canOpenURL) ?? false
        }
    }

    var body: some View {
        let apps = apps
        if !apps.isEmpty {
            Section {
                ForEach(apps, id: \.self) { app in
                    Link(destination: app.page) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: app.name)
                                tagline(app)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: app.symbol)
                        }
                    }
                }
            } header: {
                Text("Weitere Apps")
            } footer: {
                Text("Öffnet die Seite der App im Browser.")
            }
        }
    }

    private func tagline(_ app: SiblingApp) -> Text {
        switch app {
        case .bakePlanner: return Text("Brot und Gebäck planen")
        case .cookPlanner: return Text("Kochen gegen die Uhr")
        case .cremePlanner: return Text("Kosmetik selbst rühren")
        }
    }
}
