import BakePlannerCore
import BakePlannerMedia
import SwiftUI

/// The root: the app's places as tabs, as on the iPhone – the recipes,
/// what was stirred from them (batches, with the stock of
/// intermediates), and the raw materials – in the app's language.
struct ContentView: View {
    @State var library = CareLibrary()
    @Environment(\.locale) var locale
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        TabView {
            NavigationStack {
                RecipeListView(library: library)
            }
            .tabItem { Label(String(localized: "Rezepte", bundle: .module), systemImage: "flask") }
            NavigationStack {
                BatchListView(library: library)
            }
            .tabItem { Label(String(localized: "Chargen", bundle: .module), systemImage: "calendar") }
            NavigationStack {
                MaterialListView(library: library)
            }
            .tabItem { Label(String(localized: "Rohstoffe", bundle: .module), systemImage: "drop") }
        }
        .tint(Palette.accent(colorScheme))
        // Skip looks every text up in the environment's locale; the
        // package takes the same language (AppSettings.locale).
        .environment(\.locale, AppSettings.appLocale(forDevice: locale))
        .compactTextFields()
        .onChange(of: locale) { _, newLocale in
            let appLocale = AppSettings.appLocale(forDevice: newLocale)
            AppSettings.systemLocale = { appLocale }
        }
        .task {
            let appLocale = AppSettings.appLocale(forDevice: locale)
            AppSettings.systemLocale = { appLocale }
            library.load()
            if CareDemoData.isRequested { CareDemoData.seed(library) }
            // Asked once, so the reminders the batches set can show.
            _ = await CareReminders.requestAuthorization()
            // A force stop takes the alarms away; they are set again from
            // what was kept, away from the main thread. Photos kept before
            // the 200 KB limit are made small once.
            let receiver = CareReminders.receiverClass
            await Task.detached { ExactReminders.rearmAll(receiverClass: receiver) }.value
            if SettingsFile.flag("photos.fittedToLimit", default: false) == false {
                _ = await CarePhotoStore.fitAll()
                SettingsFile.set(true, forKey: "photos.fittedToLimit")
            }
        }
        // The database's refusal, whenever the library hit one, so a change
        // that was not kept never passes unnoticed.
        .alert(String(localized: "Speichern nicht möglich", bundle: .module),
               isPresented: Binding(get: { library.lastError != nil }, set: { if !$0 { library.lastError = nil } })) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text(library.lastError ?? "")
        }
    }
}

/// Einstellungen: the starter raw materials brought back, what the app is
/// and is not, and the help pages, as on the iPhone; the backup as in the
/// recipe list's menu, and which reminders come.
struct CareSettingsView: View {
    let library: CareLibrary
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State var starterReport = ""
    @State var showsStarterReport = false
    @State var exportsBackup = false
    @State var importsFile = false
    @State var batchReminders = CareSettings.batchReminders
    @State var stockReminders = CareSettings.stockReminders
    @State var observationReminders = CareSettings.observationReminders
    /// Whether Android allows exact alarms; read again on coming back from
    /// its settings page.
    @State var exactReminders = ExactReminders.areExact
    @State var pro = CarePro.shared
    @State var showsPro = false
    @Environment(\.scenePhase) var scenePhase

    /// CremePlanner Pro, at the top once the store is shown.
    var proSection: some View {
        let open = pro.purchased || pro.isGrandfathered
        return Section {
            Button {
                showsPro = true
            } label: {
                HStack {
                    Text(verbatim: "CremePlanner Pro")
                    Spacer()
                    Text(open ? String(localized: "Freigeschaltet", bundle: .module) : String(localized: "Mehr erfahren", bundle: .module))
                        .foregroundStyle(.secondary)
                }
            }
        } footer: {
            if pro.isGrandfathered {
                Text(String(localized: "Du hattest CremePlanner schon vor Pro, darum bleiben alle Pro-Funktionen für dich frei.", bundle: .module))
            } else {
                Text(String(localized: "Rezeptur in Prozent, HLB-Prüfung, Duftmischungen und Chargen vergleichen – einmal kaufen, kein Abo.", bundle: .module))
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                if pro.storeVisible {
                    proSection
                }
                Section {
                    Toggle(String(localized: "Chargen eine Woche vor Ablauf", bundle: .module), isOn: $batchReminders)
                    Toggle(String(localized: "Rohstoffe zwei Wochen vor Ablauf", bundle: .module), isOn: $stockReminders)
                    Toggle(String(localized: "Chargen nach 1, 4 und 12 Wochen ansehen", bundle: .module), isOn: $observationReminders)
                    // To the minute only where Android allows exact alarms
                    // (from Android 14 on it starts off).
                    if ExactReminders.canAskForExact {
                        Button {
                            _ = ExactReminders.openExactSettings()
                        } label: {
                            HStack {
                                Text(String(localized: "Auf die Minute", bundle: .module))
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                Text(exactReminders ? String(localized: "Erlaubt", bundle: .module)
                                                    : String(localized: "Nicht erlaubt", bundle: .module))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "Erinnerungen", bundle: .module))
                } footer: {
                    Text(String(localized: "Um 9 Uhr, als Mitteilung.", bundle: .module))
                }
                Section {
                    Button(String(localized: "Sichern", bundle: .module)) { exportsBackup = true }
                    Button(String(localized: "Wiederherstellen", bundle: .module)) { importsFile = true }
                } header: {
                    Text(String(localized: "Sicherung", bundle: .module))
                } footer: {
                    Text(String(localized: "Rezepte, Rohstoffe, Chargen, Vorrat und Einkaufsliste in einer Datei. Beim Wiederherstellen bleibt alles Vorhandene, nur Neues kommt dazu.", bundle: .module))
                }
                Section {
                    Button(String(localized: "Mitgelieferte Rohstoffe wiederherstellen", bundle: .module)) {
                        let added = library.restoreStarterMaterials()
                        starterReport = added == 0 ? String(localized: "Alle mitgelieferten Rohstoffe sind da.", bundle: .module)
                            : String(localized: "\(added) Rohstoffe wieder hinzugefügt.", bundle: .module)
                        showsStarterReport = true
                    }
                } footer: {
                    Text(String(localized: "Bringt gelöschte Rohstoffe der Grundausstattung zurück; deine Änderungen an vorhandenen bleiben.", bundle: .module))
                }
                Section(String(localized: "Über CremePlanner", bundle: .module)) {
                    Text(String(localized: "CremePlanner ist für selbst gerührte Kosmetik zum Eigengebrauch. Die Hinweise ersetzen keine Sicherheitsbewertung; wer Kosmetik weitergibt oder verkauft, braucht eine.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                    Text(String(localized: "Rezepte, Chargen und Vorrat bleiben auf diesem Telefon; mit einer Sicherung kommen sie auf ein anderes Gerät.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
                // The website's pages, in the app's language, in the browser —
                // as BakePlanner and CookPlanner have them. Privacy policy and
                // legal notice have to be reachable from inside the app.
                Section {
                    helpLink(String(localized: "Benutzerhandbuch", bundle: .module), url: HelpLinks.cremePlannerAndroidManual)
                    helpLink(String(localized: "Hilfe und Kontakt", bundle: .module), url: HelpLinks.cremePlannerSupport)
                    helpLink(String(localized: "Datenschutzerklärung", bundle: .module), url: HelpLinks.cremePlannerPrivacy)
                    helpLink(String(localized: "Impressum", bundle: .module), url: HelpLinks.imprint)
                    SupportIDRow()
                    LabeledContent(String(localized: "Version", bundle: .module)) {
                        Text(verbatim: AndroidDevice.appVersion)
                    }
                } header: {
                    Text(String(localized: "Hilfe", bundle: .module))
                } footer: {
                    Text(String(localized: "Öffnet die Seiten im Browser.", bundle: .module))
                }
                // The developer's other app, once it is in Google Play.
                if HelpLinks.cookPlannerOnGooglePlay {
                    Section {
                        helpLink(String(localized: "CookPlanner – Kochen gegen die Uhr", bundle: .module), url: HelpLinks.cookPlannerGooglePlay)
                    } header: {
                        Text(String(localized: "Weitere Apps", bundle: .module))
                    } footer: {
                        Text(String(localized: "Plant ein Gericht aus mehreren Teilen so, dass alles zugleich fertig ist. Kostenlos bei Google Play.", bundle: .module))
                    }
                }
            }
            .navigationTitle(String(localized: "Einstellungen", bundle: .module))
            .appSheet(isPresented: $showsPro) {
                CareProPaywallView()
            }
            .careFileActions(library: library, exports: $exportsBackup, imports: $importsFile)
            .onChange(of: batchReminders) { _, on in
                SettingsFile.set(on, forKey: CareSettings.batchRemindersKey)
                library.rescheduleReminders()
            }
            .onChange(of: stockReminders) { _, on in
                SettingsFile.set(on, forKey: CareSettings.stockRemindersKey)
                library.rescheduleReminders()
            }
            .onChange(of: observationReminders) { _, on in
                SettingsFile.set(on, forKey: CareSettings.observationRemindersKey)
                library.rescheduleReminders()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { exactReminders = ExactReminders.areExact }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
            }
            .alert(String(localized: "Rohstoffe", bundle: .module), isPresented: $showsStarterReport) {
                Button {
                } label: {
                    Text(verbatim: "OK")
                }
            } message: {
                Text(starterReport)
            }
        }
    }

    /// A row that opens `url` in the browser.
    func helpLink(_ title: String, url: URL) -> some View {
        Button {
            Task { _ = await UIApplication.shared.open(url) }
        } label: {
            HStack {
                Text(title)
                    .foregroundStyle(Color.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
