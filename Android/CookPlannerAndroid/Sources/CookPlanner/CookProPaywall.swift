import BakePlannerCore
import SwiftUI

extension KitchenProFeature {
    /// The feature's name, the iPhone's.
    var title: String {
        switch self {
        case .menu: return String(localized: "Menü aus mehreren Gängen", bundle: .module)
        case .handsFree: return String(localized: "Vorlesen und Sprachbefehle", bundle: .module)
        case .yearbook: return String(localized: "Kochjahr-Buch", bundle: .module)
        case .statistics: return String(localized: "Kochstatistik", bundle: .module)
        case .collections: return String(localized: "Eigene Sammlungen", bundle: .module)
        case .planPDF: return String(localized: "Plan als PDF", bundle: .module)
        case .learnedTimes: return String(localized: "Gemessene Zeiten übernehmen", bundle: .module)
        case .nutrition: return String(localized: "Nährwerte", bundle: .module)
        case .hostEats: return String(localized: "Ich esse mit", bundle: .module)
        }
    }

    /// One line on what the feature does, for the paywall – the iPhone's.
    var detail: String {
        switch self {
        case .menu:
            return String(localized: "Vorspeise, Hauptgang und Dessert aus Deinen Gerichten als ein Plan: Der Hauptgang wird gekocht, während die Gäste die Vorspeise essen.", bundle: .module)
        case .handsFree:
            return String(localized: "Der Kochmodus liest jeden Schritt samt Zutaten vor und hört auf „Erledigt“, „Steht“, „Was kommt“ oder „Wie lange“ – ohne das Display mit nassen Händen anzufassen.", bundle: .module)
        case .yearbook:
            return String(localized: "Dein Kochjahr als PDF-Buch: die Zahlen des Jahres, jeder Monat mit seinen Fotos, die Lieblingsgerichte und was die Uhr Dich gelehrt hat.", bundle: .module)
        case .statistics:
            return String(localized: "Die Kochhistorie als Zahlen und Diagramm: wie oft, was am meisten, wie bewertet.", bundle: .module)
        case .collections:
            return String(localized: "Eigene Filter-Kombinationen als Chip sichern und mit einem Tipp wieder aufrufen.", bundle: .module)
        case .planPDF:
            return String(localized: "Den Plan mit Uhrzeiten zum Drucken oder Verschicken, für die Küche an der Wand.", bundle: .module)
        case .learnedTimes:
            return String(localized: "Die mit der Stoppuhr gemessenen Zeiten früherer Durchgänge ins Gericht übernehmen, damit der nächste Plan noch genauer wird.", bundle: .module)
        case .nutrition:
            return String(localized: "Kalorien, Eiweiß, Fett und Kohlenhydrate je Gericht und Portion, geschätzt aus den Zutaten – jede Zutat zum Nachsehen und Zuordnen.", bundle: .module)
        case .hostEats:
            return String(localized: "Für Gastgeber, die mitessen: Der Menüplan erledigt vorher alles, was sich hält, und zeigt je Gang, was zwischen den Gängen noch zu tun bleibt.", bundle: .module)
        }
    }
}

/// The sheet that offers CookPlanner Pro, as on the iPhone: what it
/// contains (the feature that led here first), the price from Google Play,
/// buying and restoring. A promotional code is redeemed in the Play Store
/// and arrives as a purchase.
struct CookProPaywallView: View {
    var highlighted: KitchenProFeature?
    @State var pro = CookPro.shared
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    private var features: [KitchenProFeature] {
        guard let highlighted else { return KitchenProFeature.allCases }
        return [highlighted] + KitchenProFeature.allCases.filter { $0 != highlighted }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Text(verbatim: "CookPlanner Pro")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundStyle(Palette.title(colorScheme))
                        Text(String(localized: "Einmal kaufen, dauerhaft nutzen. Kein Abo.", bundle: .module))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                Section(String(localized: "Enthalten", bundle: .module)) {
                    ForEach(features, id: \.self) { feature in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(feature.title)
                                .fontWeight(.semibold)
                            Text(feature.detail)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(localized: "Mehr Rezeptanalysen", bundle: .module))
                            .fontWeight(.semibold)
                        Text(String(localized: "Ohne Pro gibt es eine feste Zahl Analysen über die Cloud im Monat, mit Pro keine Monatsgrenze.", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                Section {
                    if pro.isOpen {
                        Text(String(localized: "Pro ist freigeschaltet", bundle: .module))
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.accentText(colorScheme))
                    } else {
                        Button {
                            pro.purchase()
                        } label: {
                            HStack {
                                Text(String(localized: "Pro freischalten", bundle: .module))
                                    .fontWeight(.semibold)
                                Spacer()
                                if !pro.price.isEmpty {
                                    Text(pro.price)
                                } else if pro.productUnavailable {
                                    Text(String(localized: "Preis nicht verfügbar", bundle: .module))
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                } else {
                                    ProgressView()
                                }
                            }
                        }
                        .disabled(pro.price.isEmpty)
                        Button(String(localized: "Käufe wiederherstellen", bundle: .module)) {
                            pro.restore()
                        }
                        if pro.pending {
                            Text(String(localized: "Die Zahlung ist noch nicht abgeschlossen. Pro wird freigeschaltet, sobald Google Play sie bestätigt.", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        if let failure = pro.lastFailure {
                            Text(failure)
                                .font(.footnote)
                                .foregroundStyle(Palette.danger(colorScheme))
                        }
                    }
                } footer: {
                    Text(String(localized: "Der Kauf gilt auf allen Android-Geräten mit Deinem Google-Konto; einen Code löst Du im Play Store unter „Zahlungen und Abos“ ein. Ein Kauf auf dem iPhone gilt hier nicht. Alles, was Du zum Planen und Kochen gegen die Uhr brauchst, bleibt kostenlos: Gerichte, Plan, Kochmodus mit Wecker, Einkaufsliste, Verlauf und Sicherung.", bundle: .module))
                }
            }
            .navigationTitle(Text(verbatim: "CookPlanner Pro"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(pro.isOpen ? String(localized: "Fertig", bundle: .module) : String(localized: "Schließen", bundle: .module)) {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            pro.paywallOpened()
        }
        .onChange(of: pro.purchased) { _, purchased in
            if purchased { dismiss() }
        }
    }
}

/// The small "PRO" mark beside a locked control.
struct CookProBadge: View {
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Text(verbatim: "PRO")
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Capsule().fill(Palette.accentText(colorScheme)))
    }
}

/// CookPlanner Pro in the settings, at the top once the store is shown.
struct CookProSection: View {
    @State var pro = CookPro.shared
    @State var showsPro = false

    var body: some View {
        Section {
            Button {
                showsPro = true
            } label: {
                HStack {
                    Text(verbatim: "CookPlanner Pro")
                    Spacer()
                    Text(pro.isOpen ? String(localized: "Freigeschaltet", bundle: .module) : String(localized: "Mehr erfahren", bundle: .module))
                        .foregroundStyle(.secondary)
                }
            }
        } footer: {
            Text(String(localized: "Menü, Vorlesen und Sprachbefehle, Kochjahr-Buch, Statistik und mehr – einmal kaufen, kein Abo.", bundle: .module))
        }
        .appSheet(isPresented: $showsPro) {
            CookProPaywallView()
        }
    }
}

/// In place of a whole view while its feature is locked, as the iPhone's
/// CookProLockedScreen: what the feature does and the way to Pro.
struct CookProLockedScreen: View {
    let feature: KitchenProFeature
    @State var showsPro = false
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "lock")
                .font(.largeTitle)
                .foregroundStyle(Palette.subtitle(colorScheme))
            Text(feature.title)
                .font(.headline)
            Text(feature.detail)
                .font(.subheadline)
                .foregroundStyle(Palette.subtitle(colorScheme))
                .multilineTextAlignment(.center)
            Text(String(localized: "Gehört zu CookPlanner Pro.", bundle: .module))
                .font(.subheadline)
                .foregroundStyle(Palette.subtitle(colorScheme))
            Button(String(localized: "Pro freischalten", bundle: .module)) {
                showsPro = true
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 6)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .appSheet(isPresented: $showsPro) {
            CookProPaywallView(highlighted: feature)
        }
    }
}
