# CookPlanner Pro

Stand 26.11.2026. CookPlanner erscheint erst, wenn der In-App-Kauf möglich ist (Entscheidung Hans-Peter, 26.11.2026), und startet dann gleich mit Pro. Es gibt deshalb **keine Großvaterregel**: Wer die App aus dem Store lädt, bekommt die freien Funktionen, Pro ist ein Einmalkauf.

## Was frei bleibt, was Pro ist

Frei bleibt alles, was man zum Planen und Kochen gegen die Uhr braucht: Gerichte von Hand, aus Fotos und Webseiten, der Plan mit Zeitachse und Urteil, Portionen, der Kochmodus in allen drei Uhr-Modi mit Abhaken und Neuplanung, Mitteilungen, Wecker und Live-Aktivität (sie verhindern angebrannte Töpfe), Einkaufsliste, Verlauf mit Messung der Zeiten, iCloud-Abgleich, Sicherung, Beispielgerichte, Siri („Wie lange noch“, „Schritt erledigt“), Spotlight und die iPad-Tastatur.

| Pro-Funktion | `KitchenProFeature` | Wo gesperrt |
|---|---|---|
| Menü aus mehreren Gängen | `.menu` | „+“ → „Menü zusammenstellen“ und ⇧⌘N (`DishListView`) |
| Vorlesen und Sprachbefehle | `.handsFree` | die beiden Knöpfe im Kochmodus (`CookModeView`); ein gespeichertes „Vorlesen an“ spricht ohne Pro nicht |
| Kochjahr-Buch | `.yearbook` | „Gekocht“ → „+“ (`CookHistoryView`) |
| Kochstatistik | `.statistics` | Darstellung „Statistik“ im Verlauf zeigt die Sperrseite |
| Eigene Sammlungen | `.collections` | „Sammlung sichern“ im Filtermenü; Suche, Filter und die fünf festen Chips bleiben frei |
| Plan als PDF | `.planPDF` | Drucker-Knopf auf dem Plan (`DishPlanView`) |
| Gemessene Zeiten übernehmen | `.learnedTimes` | Knopf auf dem Plan; das Messen bleibt frei |
| Nährwerte | `.nutrition` | Knopf „Nährwerte“ in der Zutatenkarte des Plans; gesperrt zeigt er keine Werte |
| Ich esse mit | `.hostEats` | Schalter auf dem Plan eines Menüs und im Menü-Dialog; ein Menü, bei dem er schon an ist, wird auch ohne Pro so geplant |
| Mehr Rezeptanalysen | – | Monatskontingent in der Function `analyzeDishSteps`, siehe unten |

## Wie es gebaut ist

- **Paket:** `BakePlannerCore/Sources/BakePlannerCore/KitchenProAccess.swift` – `KitchenProFeature`, `KitchenProAccess.unlocked(_:config:purchased:)` und `storeVisible`, dazu `MonetizationConfig(firestoreRESTFields:)` für die REST-Antwort; Tests in `KitchenProAccessTests`.
- **App:** `CookPro.swift` – `CookProStore` (StoreKit 2, Produkt `de.hpm64625.CookPlanner.pro`), `CookProConfigStore` (liest `config/cookplannerMonetization` über die REST-Schnittstelle von Firestore, anonym angemeldet, mit App-Check-Token; Ergebnis in UserDefaults zwischengespeichert, beim Zurückkehren in die App neu gelesen), `CookPro` (die Entscheidung, `proClaim` für die Functions). `CookProPaywallView.swift` – Kaufseite, `CookProBadge`, `withCookPro(_:offer:_:)`, `.cookProPaywall(_:)`, `CookProLockedScreen`.
- **Einstellungen:** Abschnitt „CookPlanner Pro“ ganz oben, sobald der Laden sichtbar ist.
- **Ohne Dokument oder offline:** alles frei (fail open, wie BakePlanner). Die Firestore-Regeln erlauben angemeldeten Apps das Lesen von `config/*` schon – keine Regeländerung nötig.
- **Zum Ausprobieren (nur Debug-Builds):** `-CookProRequired 1` (sperrt, Firestore überschreibt es nicht), `-CookProStoreVisible 1`, `-CookProPurchased 1|0`, `-CookProPaywall 1` (Kaufseite allein, für das Prüf-Bildschirmfoto). Echte Käufe aus Xcode: `CookPlanner/CookPlanner.storekit` unter **Product → Scheme → Edit Scheme… → Run → Options → StoreKit Configuration** wählen.

## Kontingent für die Rezeptanalysen

- **Functions:** `monetizationFor(appId)` in `functions/src/index.ts` ordnet CookPlanners Firebase-App-ID (`cookPlannerAppId`) dem Dokument `config/cookplannerMonetization` und dem Produkt `cookPlannerPro` zu (`functions/src/proVerification.ts`, ohne Großvaterregel); CookPlanner steht nicht mehr in `appIdsWithoutMonthlyLimit`. Gezählt wird wie bei BakePlanner in `aiRateLimits/{uid}` (CookPlanner hat eine eigene anonyme Kennung), das Stundenlimit (20) gilt immer. Tests: `cd functions && npm test`.
- **Apple-ID:** `cookPlannerPro.appAppleId` ist seit dem 08.12.2026 `6837355964` (App-Informationen → Apple-ID); damit erkennt die Function echte Käufe neben Sandbox und TestFlight. Wirksam erst, wenn die Functions deployt sind.
- **App:** `DishImportClient` schickt `CookPro.proClaim` (die signierte Transaktion) mit; die Antwort `freeImports` wird nach der Analyse als Hinweis gezeigt („Noch 2 …“, „Noch eine …“, „Das war die letzte …“, `cookNotice`), die erreichte Grenze als Meldung mit **Pro freischalten**.
- **Deploy:** `cd functions && npm run deploy` – nur nach Rückfrage (CLAUDE.md). Unbedenklich, solange `freeImportsPerMonth` fehlt: dann gilt für CookPlanner keine Monatsgrenze, wie bisher.

## Schalter: Firestore `config/cookplannerMonetization`

Eigenes Dokument, damit BakePlanner und CookPlanner getrennt schalten. Felder wie bei BakePlanner (`MonetizationConfig`):

| Feld | Wirkung |
|---|---|
| `storeVisible` (bool) | Pro-Abschnitt in den Einstellungen; sperrt nichts |
| `proRequired` (bool) | sperrt die Pro-Funktionen ohne Kauf; zeigt den Laden auch ohne `storeVisible` |
| `freeImportsPerMonth` (Zahl) | Analysen über die Cloud je Kalendermonat ohne Pro; 0 oder fehlend = keine Monatsgrenze (gelesen von den Functions) |

Solange das Dokument fehlt, ist alles frei – so bleibt es auf Hans-Peters Geräten, bis der Kauf existiert.

## Einführen (Reihenfolge)

1. Gewerbe und Steuernummer, dann App Store Connect → **Vereinbarungen, Steuern und Bankverbindung**: Vertrag für bezahlte Apps (gilt für beide Apps).
2. App Store Connect → CookPlanner → **In-App-Käufe**: „Nicht verbrauchbar“, Referenzname `CookPlanner Pro`, Produkt-ID `de.hpm64625.CookPlanner.pro`, Preis, Familienfreigabe an, Texte aus `CookPlanner-Store.md` (Abschnitt „In-App-Kauf“), Prüf-Bildschirmfoto der Kaufseite (liegt bereit: `docs/cookplanner/appstore/1.0/ipad-13/de/roh/90-pro-kaufseite.png`, alle Pro-Funktionen auf einem Bild, aufgenommen im iPad-Simulator mit `-CookProPaywall 1 -CookProDisplayPrice "4,99 €"`), Werbebild 1024×1024 für „App Store-Werbung“ (liegt bereit: `docs/cookplanner/appstore/1.0/pro-werbebild-1024.png`, erzeugt von `scripts/cookplanner/make-pro-promo-image.swift`).
3. In TestFlight mit einem Sandbox-Konto kaufen und wiederherstellen.
4. Apple-ID von CookPlanner in `functions/src/proVerification.ts` (`cookPlannerPro.appAppleId`) eintragen (erledigt 08.12.2026: `6837355964`), Functions deployen.
5. Firestore: Dokument `config/cookplannerMonetization` anlegen mit `storeVisible: true`, `proRequired: true`, `freeImportsPerMonth: 5`.
6. Version 1.0 mit dem Kauf zusammen zur Prüfung einreichen; Pro-Abschnitt der Beschreibung und der Prüfhinweis zum Kauf stehen in `CookPlanner-Store.md`.

## Pro verschenken (Angebotscodes)

Einzelne Nutzer bekommen Pro kostenlos über Apples **Angebotscodes**, die es seit iOS 16.3 auch für Einmalkäufe gibt. Ein eingelöster Code ist ein Kauf wie jeder andere, vom App Store signiert: Die App schaltet frei, „Käufe wiederherstellen“ und die Familienfreigabe gelten, und die Functions erkennen ihn für das Analyse-Kontingent – keine eigene Liste, kein eigener Server.

1. App Store Connect → CookPlanner → **In-App-Käufe** → CookPlanner Pro → **Angebotscodes** → „Angebotscode erstellen“.
2. Preis **kostenlos**, Länder wählen, dann eine von zwei Arten:
   - **Einmal-Codes:** eine Anzahl erzeugen, App Store Connect liefert sie als Datei; jeder Code gilt einmal und hat ein Ablaufdatum. Für einzelne Personen.
   - **Eigener Code** (z. B. `KOCHFREUND`): ein selbst gewählter Code mit einer Höchstzahl an Einlösungen. Für eine Gruppe, etwa Testkochende.
3. Weitergeben: den Code selbst oder den Einlöse-Link `https://apps.apple.com/redeem?ctx=offercodes&id=6837355964&code=<Code>`.
4. Einlösen: in CookPlanner auf der Kaufseite **Code einlösen** (Einstellungen → CookPlanner Pro), im App Store unter Konto → „Geschenkkarte oder Code einlösen“ oder über den Link.

Codes lassen sich in App Store Connect deaktivieren; ein schon eingelöster Code bleibt ein Kauf. Testen: Sandbox-Codes in App Store Connect anlegen (eigene Liste) und mit einem Sandbox-Konto in TestFlight einlösen.

## Android (Google Play)

Gleicher Umfang wie auf dem iPhone, gebaut am 28.12.2026. Entscheidung Hans-Peter: **4,99 €**, Produkt-ID **`pro`** wie bei BakePlanner und CremePlanner, **keine Großvaterregel** (bisher nur 2 Tester, Pro gilt für alle).

- **App:** `Android/CookPlannerAndroid/Sources/CookPlanner/CookPro.swift` (Play Billing über das geteilte Modul `Android/PlayBilling`, Schalter aus Firestore über `SkipFirebaseFirestore`, Administratoren aus `admins/{uid}`, alles in `SettingsFile` zwischengespeichert, gelesen bei jedem `onResume`), `CookProPaywall.swift` (Kaufseite mit Preis aus Play, „Käufe wiederherstellen“, `CookProBadge`, `CookProSection` in den Einstellungen, `CookProLockedScreen` für die Statistik). Gesperrte Menüeinträge tragen „ · PRO“ (Skips Menüs zeigen nur Text).
- **Schalter:** eigenes Dokument **`config/cookplannerMonetizationAndroid`** (`KitchenProAccess.androidConfigDocumentID`), Felder wie oben. Fehlt es, ist alles frei.
- **Functions:** `monetizationFor` ordnet die Android-App dem Dokument `config/cookplannerMonetizationAndroid` zu und glaubt ihrer Angabe `proAndroid` (`trustsAppClaim`, wie BakePlanner Android; App Check bürgt für die App). Die Android-App steht nicht mehr in `appIdsWithoutMonthlyLimit`. Wirksam erst nach dem Deploy.

**Einführen auf Android:**
1. Play Console → CookPlanner → **Produkte → Einmalprodukte**: Produkt-ID `pro`, Name „CookPlanner Pro“, Preis 4,99 € (Basisland Deutschland), aktivieren.
2. Play Console → Einstellungen → **Lizenztests**: Testkonten eintragen (kaufen ohne Belastung).
3. Firebase App Check: CookPlanner (Android) mit Play Integrity anmelden (sonst scheitert der Import in der Play-Fassung).
4. Functions deployen (`cd functions && npm run deploy`).
5. Build mit Pro in den geschlossenen Test, kaufen und wiederherstellen prüfen.
6. Firestore: `config/cookplannerMonetizationAndroid` mit `storeVisible: true`, `proRequired: true`, `freeImportsPerMonth: 5`.

## Zurücknehmen

`proRequired` auf `false` (iPhone: `config/cookplannerMonetization`, Android: `config/cookplannerMonetizationAndroid`) – beim nächsten Öffnen der App ist alles wieder frei.

## Offen

- Preis: 4,99 € einmalig (in App Store Connect angelegt, Basisland Deutschland; USA 3,99 $; weniger Pro-Umfang als BakePlanner mit 9,99 €); die StoreKit-Datei nutzt diesen Wert nur zum Testen.
- Store-Bilder mit „PRO“-Marke für die Pro-Motive (Menü, Kochmodus mit Vorlesen) wie bei BakePlanner.
