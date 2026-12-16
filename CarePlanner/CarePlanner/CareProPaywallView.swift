//
//  CareProPaywallView.swift
//  CarePlanner
//
//  The sheet that offers CremePlanner Pro, the small "Pro" mark, and the
//  helpers the call sites use to open it. While `CarePro` says a feature
//  is open, nothing in the app looks different.
//

import BakePlannerCore
import StoreKit
import SwiftUI

extension CosmeticProFeature {
    var title: LocalizedStringResource {
        switch self {
        case .percentFormula:  "Rezeptur in Prozent"
        case .hlb:             "HLB-Prüfung"
        case .fragranceBlends: "Duftmischungen"
        case .batchComparison: "Chargen vergleichen"
        }
    }

    var detail: LocalizedStringResource {
        switch self {
        case .percentFormula:
            "Jede Menge als Anteil einer Ansatzgröße, ein Rohstoff füllt bis 100 % auf. Eine neue Ansatzgröße rechnet alle Gramm um."
        case .hlb:
            "Ob die Emulgatoren einer Creme zu ihren Ölen passen, und wie sich zwei Emulgatoren aufteilen, damit sie es tun."
        case .fragranceBlends:
            "Eigene Duftmischungen aus ätherischen Ölen, mit einem Tipp passend zur Größe in ein Rezept eingesetzt."
        case .batchComparison:
            "Die Chargen eines Rezepts nebeneinander: Faktor, Auswahl, pH, Haltbarkeit und was das Nachsehen ergab."
        }
    }

    var symbolName: String {
        switch self {
        case .percentFormula:  "percent"
        case .hlb:             "scalemass"
        case .fragranceBlends: "drop"
        case .batchComparison: "tablecells"
        }
    }
}

struct CareProPaywallView: View {

    /// The feature that led here; listed first.
    var highlighted: CosmeticProFeature?

    @Environment(\.dismiss) private var dismiss
    @State private var errorMessage: String?
    @State private var isRestoring = false
    @State private var redeeming = false

    private var features: [CosmeticProFeature] {
        guard let highlighted else { return CosmeticProFeature.allCases }
        return [highlighted] + CosmeticProFeature.allCases.filter { $0 != highlighted }
    }

    var body: some View {
        let pro = CarePro.shared
        let store = CareProStore.shared

        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 10) {
                        Image(systemName: "seal.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.accentText)
                        Text(verbatim: "CremePlanner Pro")
                            .font(Theme.brandFont(26))
                        Text("Einmal kaufen, dauerhaft nutzen. Kein Abo.")
                            .font(Theme.bodyFont(15))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .listRowBackground(Color.clear)
                }

                Section("Enthalten") {
                    ForEach(features) { feature in
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(feature.title)
                                    .font(Theme.brandFont(15))
                                Text(feature.detail)
                                    .font(Theme.bodyFont(13))
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: feature.symbolName)
                                .foregroundStyle(Theme.accentText)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }

                Section {
                    if pro.hasPurchased {
                        Label("Pro ist freigeschaltet", systemImage: "checkmark.seal.fill")
                            .font(Theme.brandFont(15))
                            .foregroundStyle(Theme.accentText)
                    } else {
                        Button {
                            Task { await purchase() }
                        } label: {
                            HStack {
                                Text("Pro freischalten")
                                    .font(Theme.brandFont(16))
                                Spacer()
                                if let price = store.debugDisplayPrice ?? store.product?.displayPrice {
                                    Text(verbatim: price)
                                        .font(Theme.brandFont(16))
                                } else if store.productUnavailable {
                                    Text("Preis nicht verfügbar")
                                        .font(Theme.bodyFont(13))
                                        .foregroundStyle(.secondary)
                                } else {
                                    ProgressView()
                                }
                            }
                        }
                        .disabled((store.product == nil && store.debugDisplayPrice == nil) || store.isPurchasing)
                        .accessibilityIdentifier("paywall.purchase")

                        Button("Käufe wiederherstellen") {
                            Task { await restore() }
                        }
                        .disabled(isRestoring || store.isPurchasing)

                        Button("Code einlösen") {
                            redeeming = true
                        }
                        .disabled(isRestoring || store.isPurchasing)
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Der Kauf gilt auf allen Geräten mit deinem Apple-Konto. Alles, was du zum Rühren brauchst, bleibt kostenlos: Rezepte, Rührtag und Rührmodus, Chargen mit Etikett, Haltbarkeit und Nachsehen, Rohstoffe, Einkaufsliste, Import und iCloud-Abgleich.")
                        Link("Datenschutzerklärung", destination: HelpLinks.cremePlannerPrivacy)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .warmBackground()
            .navigationTitle(Text(verbatim: "CremePlanner Pro"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(pro.hasPurchased ? "Fertig" : "Schließen") { dismiss() }
                }
            }
            .overlay {
                if store.isPurchasing || isRestoring {
                    ProgressView()
                        .padding(24)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .offerCodeRedemption(isPresented: $redeeming) { result in
                Task {
                    do {
                        try await CareProStore.shared.redeemed(result)
                        if CareProStore.shared.hasPurchased { dismiss() }
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
            .alert("Kauf nicht möglich", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(verbatim: errorMessage ?? "")
            }
            .task {
                // The product may not have loaded at launch (no network
                // then); a second try when the sheet opens is cheap.
                if store.product == nil {
                    await store.loadProduct()
                }
            }
        }
    }

    private func purchase() async {
        do {
            if try await CareProStore.shared.purchase() {
                dismiss()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        do {
            try await CareProStore.shared.restore()
            if CareProStore.shared.hasPurchased {
                dismiss()
            } else {
                errorMessage = String(localized: "Für dieses Apple-Konto wurde kein Kauf gefunden.")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

/// The small "Pro" mark next to a locked control.
struct CareProBadge: View {
    var body: some View {
        Text(verbatim: "Pro")
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Theme.accentText, in: Capsule())
            .foregroundStyle(.white)
            .accessibilityLabel("Gehört zu CremePlanner Pro")
    }
}

/// Which feature's paywall is showing; the identity for `.sheet(item:)`.
struct CareProOffer: Identifiable, Equatable {
    var feature: CosmeticProFeature
    var id: String { feature.rawValue }
}

extension View {
    /// Presents the paywall for the feature in `offer` while it is set.
    func careProPaywall(_ offer: Binding<CareProOffer?>) -> some View {
        sheet(item: offer) { offer in
            CareProPaywallView(highlighted: offer.feature)
        }
    }
}

/// Runs `action` when `feature` is open, otherwise sets `offer` so the
/// paywall opens. For buttons, toggles and menu entries.
@MainActor
func withCarePro(_ feature: CosmeticProFeature, offer: Binding<CareProOffer?>, _ action: () -> Void) {
    if CarePro.shared.isUnlocked(feature) {
        action()
    } else {
        offer.wrappedValue = CareProOffer(feature: feature)
    }
}

/// A row that names a locked feature and opens its paywall, in place of
/// the feature's own controls.
struct CareProLockedRow: View {
    let feature: CosmeticProFeature
    @Binding var offer: CareProOffer?

    var body: some View {
        Button {
            offer = CareProOffer(feature: feature)
        } label: {
            HStack {
                Label {
                    Text(feature.title)
                } icon: {
                    Image(systemName: feature.symbolName)
                }
                Spacer()
                CareProBadge()
            }
        }
    }
}
