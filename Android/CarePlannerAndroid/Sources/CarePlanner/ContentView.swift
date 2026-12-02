import BakePlannerCore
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
/// recipe list's menu. Reminders come in a later step
/// (docs/careplanner/Android-CremePlanner.md).
struct CareSettingsView: View {
    let library: CareLibrary
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State var starterReport = ""
    @State var showsStarterReport = false
    @State var exportsBackup = false
    @State var importsFile = false

    var body: some View {
        NavigationStack {
            Form {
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
                    helpLink(String(localized: "Benutzerhandbuch", bundle: .module), url: HelpLinks.cremePlannerManual)
                    helpLink(String(localized: "Hilfe und Kontakt", bundle: .module), url: HelpLinks.cremePlannerSupport)
                    helpLink(String(localized: "Datenschutzerklärung", bundle: .module), url: HelpLinks.cremePlannerPrivacy)
                    helpLink(String(localized: "Impressum", bundle: .module), url: HelpLinks.imprint)
                } header: {
                    Text(String(localized: "Hilfe", bundle: .module))
                } footer: {
                    Text(String(localized: "Öffnet die Seiten im Browser.", bundle: .module))
                }
            }
            .navigationTitle(String(localized: "Einstellungen", bundle: .module))
            .careFileActions(library: library, exports: $exportsBackup, imports: $importsFile)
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
