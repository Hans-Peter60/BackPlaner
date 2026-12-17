# CremePlanner Pro

Stand 17.12.2026. Entscheidung Hans-Peter vom 16.12.2026: Pro ist ein **Einmalkauf**, den Preis legt er noch fest. Wer CremePlanner schon vor Pro hatte, **behält alle Pro-Funktionen** (Großvaterregel). Muster: [CookPlanner-Pro.md](../cookplanner/CookPlanner-Pro.md) und [Pro-Einfuehrung.md](../bakeplanner/Pro-Einfuehrung.md).

## Was frei bleibt, was Pro ist

Frei bleibt alles, was man zum Rühren braucht: Rezepte von Hand und aus dem Import, Auswahl und Ansatzgröße, Rührmodus und Rührtag, Chargen mit Etikett, Haltbarkeit, pH und Nachsehen (Beobachtungen nach 1, 4 und 12 Wochen), Rohstoffe mit Vorrat und HLB-Werten, Einkaufsliste, Erinnerungen, Widget, Siri, Spotlight, iCloud-Abgleich und Sicherung.

| Pro-Funktion | `CosmeticProFeature` | Wo gesperrt (iPhone und Android) |
|---|---|---|
| Rezeptur in Prozent | `.percentFormula` | Rezept-Editor: statt des Schalters eine Zeile mit Pro-Marke; die Zutatenzeilen zeigen Gramm, das Auffüllen ruht. Ein Rezept in Prozent behält `percentBaseGrams` für später |
| HLB-Prüfung | `.hlb` | Rezeptseite, Ergebnis einer Emulsion: statt der Prüfung die Zeile „HLB-Prüfung“ mit Pro-Marke. HLB-Werte beim Rohstoff eintragen bleibt frei |
| Duftmischungen | `.fragranceBlends` | Editor: Schalter „Duftmischung zum Einsetzen …“ einschalten und „Duftmischung einsetzen“. Ausschalten und vorhandene Mischungen ansehen bleiben frei |
| Chargen vergleichen | `.batchComparison` | Rezeptseite: „Chargen vergleichen (n)“ öffnet ohne Pro die Kaufseite |

Kein Kontingent für den Import: `analyzeCosmeticRecipe` bleibt ohne Monatsgrenze (CarePlanner steht in `appIdsWithoutMonthlyLimit`), die Functions wissen nichts von CremePlanner Pro.

## Wie es gebaut ist

- **Paket:** `BakePlannerCore/Sources/BakePlannerCore/CosmeticProAccess.swift` – `CosmeticProFeature`, `CosmeticProAccess.resolve(config:purchased:originalBuild:)` → `CosmeticProResolution` (offen, wenn Pro nicht verlangt wird, gekauft ist oder die Installation vor `grandfatherBeforeBuild` liegt; dann **alle** Pro-Funktionen, auch die von 2.0), `originalBuild(recorded:hadDataBefore:currentBuild:)` für Android. Schalter: `MonetizationConfig` aus `ProAccess.swift`. Tests: `CosmeticProAccessTests`.
- **iPhone:** `CarePlanner/CarePlanner/CarePro.swift` – `CareProStore` (StoreKit 2, Produkt `de.hpm64625.CarePlanner.pro`, `AppTransaction.originalAppVersion` für die Großvaterregel, beides in UserDefaults zwischengespeichert), `CareProConfigStore` (liest `config/careplannerMonetization` über die REST-Schnittstelle von Firestore, anonym angemeldet, mit App-Check-Token; beim Zurückkehren in die App neu gelesen), `CarePro` (die Entscheidung). `CareProPaywallView.swift` – Kaufseite (Pro freischalten, Käufe wiederherstellen, Code einlösen), `CareProBadge`, `CareProLockedRow`, `withCarePro`, `.careProPaywall`. Einstellungen: Abschnitt „CremePlanner Pro“ ganz oben, sobald der Laden sichtbar ist; vererbt steht „Freigeschaltet“ mit Hinweis.
- **Android:** `Android/CarePlannerAndroid/Sources/CarePlanner/CarePro.swift` – Play Billing über das gemeinsame Modul `Android/PlayBilling` (Einmalprodukt **`pro`**), Schalter aus `config/careplannerMonetizationAndroid` (Firestore-SDK), Entscheidung über das Paket. `CareProPaywall.swift` – Kaufseite, „PRO“-Marke, gesperrte Menüeinträge mit „ · PRO“. Gelesen bei jedem `onResume`.
- **Großvaterregel auf Android:** Google Play nennt die erste installierte Version nicht. Darum schreibt der erste Start eines Builds mit Pro (`onInit`, vor dem Anlegen der Grundausstattung) in die Einstellungsdatei, als welcher Build die Installation zählt (`pro.originalBuild`): **0**, wenn die Grundausstattung schon angelegt war (Installation von vor Pro), sonst der laufende versionCode (von `Main.kt` über `onBuild` übergeben). Eine Neuinstallation zählt als neu.
- **Ohne Dokument oder offline:** alles frei (fail open). Die Firestore-Regeln erlauben angemeldeten Apps das Lesen von `config/*` schon – keine Regeländerung nötig.
- **Zum Ausprobieren (nur Debug-Builds, iPhone):** `-CareProRequired 1` (sperrt, Firestore überschreibt es nicht), `-CareProStoreVisible 1`, `-CareProGrandfatherBefore <Build>`, `-CareProPurchased 1|0`, `-CareProOriginalBuild <Build>`, `-CareProDisplayPrice "4,99 €"` (Preis auf der Kaufseite für das Prüf-Bildschirmfoto). Echte Käufe aus Xcode: `CarePlanner/CarePlanner.storekit` ist im Schema eingetragen (Preis dort nur ein Platzhalter). Android: Dokument `config/careplannerMonetizationAndroid` mit `proRequired: true` ohne `grandfatherBeforeBuild` sperrt auch die vorhandene Installation.

## Schalter

Je ein eigenes Dokument, damit iPhone und Android getrennt schalten:

| Feld | Wirkung |
|---|---|
| `storeVisible` (bool) | Pro-Abschnitt in den Einstellungen; sperrt nichts |
| `proRequired` (bool) | sperrt die Pro-Funktionen ohne Kauf; zeigt den Laden auch ohne `storeVisible` |
| `grandfatherBeforeBuild` (Text oder Zahl) | Installationen, deren erster Build **kleiner** ist, behalten alle Pro-Funktionen. iPhone: die Build-Nummer (CFBundleVersion) des ersten Builds mit Pro im App Store. Android: dessen versionCode (jede Zahl ≥ 1 vererbt alle Installationen von vor Pro, weil sie als 0 zählen) |

## Einführen (Reihenfolge)

### iPhone

1. Preis festlegen (Vorschlag wie CookPlanner 4,99 €, weniger Umfang als BakePlanner mit 9,99 €).
2. App Store Connect → CremePlanner → **In-App-Käufe**: „Nicht verbrauchbar“, Referenzname `CremePlanner Pro`, Produkt-ID `de.hpm64625.CarePlanner.pro`, Preis, Familienfreigabe an, Texte unten, Prüf-Bildschirmfoto der Kaufseite (Debug-Build mit `-CareProRequired 1 -CareProDisplayPrice "<Preis>"`, Einstellungen → CremePlanner Pro).
3. Den Kauf **mit derselben Einreichung** wie die Version 2.0 zur Prüfung geben (erster Kauf einer App, siehe CookPlanner).
4. In TestFlight mit einem Sandbox-Konto kaufen und wiederherstellen.
5. Firestore → `config/careplannerMonetization` anlegen: `grandfatherBeforeBuild: "<Build von 2.0>"`, dann `storeVisible: true`, nach der Freigabe `proRequired: true`.

### Android

1. Play Console → CremePlanner → Monetarisieren → Produkte → In-App-Produkte: Produkt-ID **`pro`**, Name und Beschreibung de/en/fr (unten), Preis, aktivieren.
2. Zum Testen: Lizenztests mit dem eigenen Google-Konto; die App muss aus Google Play installiert sein (ein von Hand installiertes APK sieht das Produkt nicht, die Kaufseite zeigt dann „Preis nicht verfügbar“).
3. Firestore → `config/careplannerMonetizationAndroid`: `grandfatherBeforeBuild: <versionCode des ersten Builds mit Pro>`, `storeVisible: true`, dann `proRequired: true`.
4. Codes zum Verschenken: Play Console → Monetarisieren → Promo-Codes, für das Produkt `pro`.

## Texte für den Kauf

Anzeigename ≤ 30, Beschreibung ≤ 45 Zeichen (App Store); Play erlaubt mehr.

| Sprache | Anzeigename | Beschreibung | Zeichen |
|---|---|---|---|
| Deutsch | `CremePlanner Pro` | `Prozent, HLB, Duftmischungen, Vergleich` | 39 |
| English | `CremePlanner Pro` | `Percent, HLB, fragrance blends, compare` | 39 |
| Français | `CremePlanner Pro` | `Pourcentage, HLB, mélanges, comparaison` | 39 |

Prüfhinweis (App Store Connect, „Hinweise“): *In-App Purchase: one non-consumable, "CremePlanner Pro" (de.hpm64625.CarePlanner.pro), a one-time purchase. It unlocks writing a recipe in percent, the HLB check of emulsions, fragrance blends and comparing batches. Settings → "CremePlanner Pro" offers "Pro freischalten" (Unlock), "Käufe wiederherstellen" (Restore) and "Code einlösen" (Redeem code). Recipes, stir mode, batches with label and shelf life stay free.*

## Zurücknehmen

`proRequired` auf `false` – beim nächsten Öffnen der App ist alles wieder frei.

## Offen

- Preis (iPhone und Android).
- In-App-Kauf in App Store Connect und Produkt `pro` in der Play Console anlegen, Firestore-Dokumente nach der Freigabe (Abschnitt „Einführen“).

Erledigt: Store-Bilder 09 (Prozent) und 10 (Vergleich) mit „PRO“-Marke, Prüf-Bildschirmfoto der Kaufseite `docs/careplanner/appstore/1.0/ipad-13/de/roh/90-pro-kaufseite.png` (mit 4,99 €), Texte für 2.0 in [Neuerungen-2.0.md](Neuerungen-2.0.md) (17.12.2026).
