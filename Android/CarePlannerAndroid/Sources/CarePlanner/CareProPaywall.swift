import BakePlannerCore
import SwiftUI

extension CosmeticProFeature {
    var title: String {
        switch self {
        case .percentFormula: return String(localized: "Rezeptur in Prozent", bundle: .module)
        case .hlb: return String(localized: "HLB-Prüfung", bundle: .module)
        case .fragranceBlends: return String(localized: "Duftmischungen", bundle: .module)
        case .batchComparison: return String(localized: "Chargen vergleichen", bundle: .module)
        }
    }

    /// One line on what the feature does, for the paywall – the iPhone's.
    var detail: String {
        switch self {
        case .percentFormula:
            return String(localized: "Jede Menge als Anteil einer Ansatzgröße, ein Rohstoff füllt bis 100 % auf. Eine neue Ansatzgröße rechnet alle Gramm um.", bundle: .module)
        case .hlb:
            return String(localized: "Ob die Emulgatoren einer Creme zu ihren Ölen passen, und wie sich zwei Emulgatoren aufteilen, damit sie es tun.", bundle: .module)
        case .fragranceBlends:
            return String(localized: "Eigene Duftmischungen aus ätherischen Ölen, mit einem Tipp passend zur Größe in ein Rezept eingesetzt.", bundle: .module)
        case .batchComparison:
            return String(localized: "Die Chargen eines Rezepts nebeneinander: Faktor, Auswahl, pH, Haltbarkeit und was das Nachsehen ergab.", bundle: .module)
        }
    }
}

/// The sheet that offers CremePlanner Pro, as on the iPhone: what it
/// contains (the feature that led here first), the price from Google Play,
/// buying and restoring. A promotional code is redeemed in the Play Store
/// and arrives as a purchase.
struct CareProPaywallView: View {
    var highlighted: CosmeticProFeature?
    @State var pro = CarePro.shared
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    private var features: [CosmeticProFeature] {
        guard let highlighted else { return CosmeticProFeature.allCases }
        return [highlighted] + CosmeticProFeature.allCases.filter { $0 != highlighted }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Text(verbatim: "CremePlanner Pro")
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
                }
                Section {
                    if pro.purchased {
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
                    Text(String(localized: "Der Kauf gilt auf allen Android-Geräten mit deinem Google-Konto; einen Code löst du im Play Store unter „Zahlungen und Abos“ ein. Ein Kauf auf dem iPhone gilt hier nicht. Alles, was du zum Rühren brauchst, bleibt kostenlos: Rezepte, Rührtag und Rührmodus, Chargen mit Etikett, Haltbarkeit und Nachsehen, Rohstoffe, Einkaufsliste und Import.", bundle: .module))
                }
            }
            .navigationTitle(Text(verbatim: "CremePlanner Pro"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(pro.purchased ? String(localized: "Fertig", bundle: .module) : String(localized: "Schließen", bundle: .module)) {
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
struct CareProBadge: View {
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

/// A row that names a locked feature and opens its paywall, in place of
/// the feature's own controls.
struct CareProLockedRow: View {
    let feature: CosmeticProFeature
    let open: () -> Void

    var body: some View {
        Button {
            open()
        } label: {
            HStack {
                Text(feature.title)
                Spacer()
                CareProBadge()
            }
        }
    }
}

extension CarePro {
    /// A button or menu title with " · PRO" while the feature is locked
    /// (Skip's menus take plain text only).
    func title(_ title: String, for feature: CosmeticProFeature) -> String {
        isUnlocked(feature) ? title : title + " · PRO"
    }
}
