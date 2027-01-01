# Pro einführen – Schritt 1: Kontingent für Cloud-Importe

Stand: 11.11.2026. Erster Schritt auf dem Weg zu BakePlanner Pro als bezahltem Umfang: Der KI-Import aus Fotos und Text (Cloud Functions `analyzeRecipeImages`, `analyzeRecipeText`, Gemini über Vertex AI) kostet je Aufruf Geld. Ohne Pro gibt es künftig eine feste Zahl freier Importe im Monat, mit Pro keine Grenze. Alles andere bleibt frei, wie in `CLAUDE.md` festgelegt.

## Was schon gebaut ist

| Teil | Wo | Verhalten |
|---|---|---|
| Schalter | Firestore `config/monetization`, Feld `freeImportsPerMonth` (Zahl; 0 = kein Limit) | App und Functions lesen dasselbe Dokument (`MonetizationConfig`, `readMonetizationLimits`), Cache in den Functions eine Minute |
| Zählung | Firestore `aiRateLimits/{uid}`: `month` („2026-11“, UTC), `monthCount`, dazu `windowStartedAt`/`count` für das Stundenlimit (20 je Stunde, gilt immer) | `enforceRateLimit` in `functions/src/index.ts`; der Monat startet bei null |
| Pro-Nachweis | Die iPhone-App schickt die signierte StoreKit-Transaktion (`proTransaction`) bzw. die AppTransaction (`proAppTransaction`); `proVerification.ts` prüft Apples Signatur | Ein geprüfter Nachweis wird 7 Tage per Hash im `aiRateLimits`-Dokument gemerkt; nur Production/Sandbox zählen, Xcode-Umgebung nie |
| Großvaterregel | Feld `grandfatherBeforeBuild` (Build-Nummer als Text) | Installationen, deren `originalAppVersion` kleiner ist, sind Bestandsnutzer. **Seit 12.11.2026 je Funktion:** Ein Bestandsnutzer behält jede Pro-Funktion, deren `ProFeature.introducedBuild` nicht größer ist als sein Erst-Build (Einkaufsliste, PDF, Weitergabe, wiederkehrende Pläne, Widgets, Live-Aktivität: seit Build 1; Vorrat, Backtag, Sammlungen/„Fertig bis“, Statistik, Bäckerprozent: Build 21). Cloud-Importe bleiben für Bestandsnutzer ohne Limit (Functions prüfen die AppTransaction wie bisher). Wer eine neuere Funktion will, sieht die Kaufseite mit dem Hinweis „Was es damals gab, bleibt frei“ |
| Android | Seit 18.12.2026 eigenes Kontingent aus `config/monetizationAndroid` (`monetizationFor`); die App schickt `proAndroid: true`, wenn Google Play den Kauf meldet, und die Functions glauben ihr (die echte App bürgt über App Check/Play Integrity, der Play-Kauf selbst wird nicht geprüft) | Monatslimit erst, wenn dort `freeImportsPerMonth` steht; das Stundenlimit gilt |
| Administratoren | uid in der Firestore-Sammlung `admins` (dieselbe Liste wie für das Moderieren) | **Kein Stunden- und kein Monatslimit**, in allen drei Apps (`isAdministrator`, `hourlyLimitFor`) |
| Antwort | Die Functions liefern `freeImports: {used, limit}` mit, nur wenn ein Limit greift | Die App zeigt nach dem Import „Noch 2 kostenlose Cloud-Importe …“, „Noch ein …“ und beim letzten „Das war der letzte …“ (`CloudRecipeAnalysis.FreeImports.notice`) |
| Limit erreicht | Function antwortet `resource-exhausted` mit `reason: monthly-limit` | Die App analysiert auf dem Gerät weiter und erklärt es („Die kostenlosen Cloud-Importe dieses Monats sind aufgebraucht … Mit BakePlanner Pro gibt es kein Monatslimit.“) |
| Kauf | StoreKit 2, `de.hpm64625.BackPlaner.pro`, Pro-Abschnitt in den Einstellungen und Paywall | Sichtbar nur bei `storeVisible == true` (oder nach Kauf); `proRequired` sperrt darüber hinaus die Pro-Merkmale aus `ProFeature` – das bleibt für Schritt 1 **aus** |

Im UI-Test lässt sich das Limit vortäuschen: Startargument `-UITestingMonetization freeImports:3` (siehe `Utilities/UITestSupport.swift`).

## Start am 05.12.2026

BakePlanner Pro ist mit **2.4 (28)** im App Store (Tag `v2.4-28`). Ablauf, wie er geklappt hat:

1. 04.12.: Vertrag für gebührenpflichtige Apps aktiv (Steuerformular als „Individual/Sole proprietor“, Bankkonto), Small Business Program beantragt.
2. Kauf `de.hpm64625.BackPlaner.pro` angelegt (9,99 €, Familienfreigabe an, Prüfbild `90-pro-kaufseite.png`, seit dem 08.12.2026 mit allen Pro-Funktionen `docs/bakeplanner/appstore/2.4/pro-pruefbild-ipad-13-de.png`, Werbebild `docs/bakeplanner/appstore/2.4/pro-werbebild-1024.png`).
3. Archiv mit dem freigegebenen Xcode (nicht der Beta), Verteilung „App Store Connect“ (nicht „TestFlight Internal Only“). Xcode hat dabei die Build-Nummer von 26 auf 28 erhöht („Manage Version and Build Number“); `main` danach angeglichen (#351).
4. Sandbox-Kauf in TestFlight: Dafür muss `config/monetization` kurz `storeVisible` **und** `proRequired` tragen – mit `storeVisible` allein ist nichts gesperrt, die App zeigt „Pro ist freigeschaltet“ und keinen Kaufknopf. TestFlight meldet als Erstversion „1.0“, also greift dort nur der Altbestand aus Build 1. Nach Neuinstallation kommt der Kauf über `Transaction.currentEntitlements` von selbst zurück.
5. Eingereicht wird über den **Übermittlungsentwurf**: Kauf und Version 2.4 landen im selben Entwurf (auf der Versionsseite gibt es keinen Haken für den Kauf mehr). Neuerungen: Kurzfassung aus `Neuerungen-2.4.md`.
6. Nach der Freigabe zuerst `config/monetization` = `storeVisible: true`, `proRequired: true`, `grandfatherBeforeBuild: 28` (Zahl oder Text, beides wird gelesen, auch von 2.3), dann „Version veröffentlichen“.

Weiterhin aus: `freeImportsPerMonth` (Kontingent für Cloud-Importe, Abschnitte unten), Android (`config/monetizationAndroid`, Play-Produkt fehlt), CookPlanner (`config/cookplannerMonetization`).

## Stand und Vorbedingung (11.11.2026)

**Der Schalter bleibt aus.** Einen Kauf „BakePlanner Pro“ gibt es in App Store Connect noch nicht: Dafür braucht Hans-Peter zuerst eine Gewerbeanmeldung und dann den Vertrag für bezahlte Apps bei Apple (App Store Connect → Vereinbarungen, Steuer und Bankverbindung: Steuerformulare, Bankkonto). Beides macht er erst, wenn die App ein paar Nutzer hat; bis dahin sind die Vertex-AI-Kosten bei wenigen Nutzern überschaubar. Ein Monatslimit ohne kaufbares Pro wäre eine Grenze ohne Ausweg, und der Hinweis „Mit BakePlanner Pro gibt es kein Monatslimit“ wäre falsch.

Reihenfolge, wenn es so weit ist:

1. Gewerbe anmelden (Kleinunternehmer reicht für den Anfang).
2. App Store Connect → Vereinbarungen: Vertrag für bezahlte Apps annehmen, Steuer- und Bankdaten eintragen; Google Play braucht für Play Billing entsprechend ein Zahlungsprofil.
3. In-App-Kauf `de.hpm64625.BackPlaner.pro` (Einmalkauf, nicht verbrauchbar) anlegen, Preis und Texte in de/en/fr, Prüf-Screenshot (liegt bereit: `docs/bakeplanner/appstore/2.4/iphone-6.9/<sprache>/roh/90-pro-kaufseite.png`, die Kaufseite aus dem Screenshot-Lauf, siehe `AppStore-Screenshots.md`; dort sind nur die ersten Funktionen zu sehen. Mit **allen** 17 Pro-Funktionen und dem Kaufknopf auf einem Bild: `docs/bakeplanner/appstore/2.4/pro-pruefbild-ipad-13-de.png` (2064 × 2752, iPad Pro 13 Zoll iOS 27.3, Statusleiste 9:41). Neu aufnehmen: Debug-Build im iPad-Simulator mit `-UITestingProReview -UITestingMonetization "storeVisible,proRequired,price=9,99 €" -AppleLanguages (de) -AppleLocale de_DE` – die App zeigt dann nur die Kaufseite, mit den Titeln der Funktionen ohne ihre Beschreibungen, und den Vorschaupreis statt des Simulator-Ladenpreises), Werbebild 1024×1024 für „App Store-Werbung“ (liegt bereit: `docs/bakeplanner/appstore/2.4/pro-werbebild-1024.png`, erzeugt von `scripts/bakeplanner/make-pro-promo-image.swift`); mit der nächsten App-Version einreichen. Die Produktseite hat seit dem 16.11.2026 die Pro-Motive mit „PRO“-Marke (`docs/bakeplanner/appstore/2.4/`), sie müssen in App Store Connect nur noch hochgeladen werden; der Abschnitt „BAKEPLANNER PRO“ der Beschreibung und der Prüfhinweis zum Kauf stehen seit dem 17.11.2026 in `AppStore-Beschreibung.md` und kommen zusammen mit dem Kauf auf die Seite.
4. Erst dann die Schritte unten.

## Einschalten (von Hand, Firebase Console)

Vorher prüfen:

1. **App Store Connect → BakePlanner → In-App-Käufe:** „BakePlanner Pro“ muss den Status *Bereit zum Verkauf* haben. Ohne verkaufbaren Kauf darf das Limit nicht eingeschaltet werden – sonst gibt es eine Grenze ohne Ausweg.
2. Die Functions mit der Android-Ausnahme und der `freeImports`-Antwort sind deployt: `cd functions && npm test && npm run deploy` (Rückfrage laut `CLAUDE.md`).
3. Eine App-Version mit der Vorwarnung („Noch 2 …“) ist im Store – sonst sehen Nutzer erst beim Erreichen des Limits einen Hinweis. Die Grenze selbst funktioniert auch mit älteren Versionen (ab 2.2).

Dann in **Firebase Console → Firestore → `config/monetization`**:

| Feld | Wert | Wirkung |
|---|---|---|
| `storeVisible` | `true` | Pro-Abschnitt in den Einstellungen und Kaufknopf erscheinen; nichts wird gesperrt |
| `freeImportsPerMonth` | `5` | fünf Cloud-Importe je Kalendermonat ohne Pro (iPhone, iPad, Mac) |
| `proRequired` | `false` lassen | Einkaufsliste, PDF, Widgets usw. bleiben für alle offen |
| `grandfatherBeforeBuild` | die Build-Nummer des **ersten Builds mit eingeschaltetem Pro** (z. B. `"22"`) | Alle Installationen davor sind Bestandsnutzer: Sie behalten die Funktionen ihres Erst-Builds (siehe Großvaterregel oben) und haben kein Import-Limit; nur Neuinstallationen zahlen für alles. Entscheidung Hans-Peter vom 12.11.2026: „Was bis zur eigenen Installation frei war, bleibt frei; alles Neuere nur mit Pro.“ Will man Vorrat und Co. nur für 2.3-Installationen sperren, muss Pro mit dem ersten 2.4-Store-Build zusammen starten (ein 2.4 mit offener Schranke schenkt diesen Installationen die 2.4-Funktionen) |

Die Functions übernehmen den Wert innerhalb einer Minute, die App beim nächsten Start.

## Beobachten

- **Functions-Logs** (`cd functions && npm run logs` oder Console): „Pro claim decided“ mit `isPro`/`reason`; `resource-exhausted` mit `monthly-limit`.
- **Firestore `aiRateLimits`:** `monthCount` je Nutzer; wer oft am Limit ist, ist ein Pro-Kandidat.
- **Vertex-AI-Kosten** in der Google-Cloud-Abrechnung des Projekts `back-planer`: vor und nach dem Einschalten vergleichen.

## Pro verschenken (Angebotscodes)

Seit 26.11.2026 hat die Kaufseite **Code einlösen** (Apples Einlöse-Blatt, `ProStore.redeemed`). Angebotscodes gibt es seit iOS 16.3 auch für Einmalkäufe: App Store Connect → BakePlanner → In-App-Käufe → BakePlanner Pro → **Angebotscodes**, Preis **kostenlos**, als Einmal-Codes (je Person einer) oder als eigener Code mit Höchstzahl an Einlösungen. Ein eingelöster Code ist ein vom App Store signierter Kauf: Freischaltung, Wiederherstellen, Familienfreigabe und die Prüfung in den Functions gelten unverändert. Weitergeben als Code oder als Link `https://apps.apple.com/redeem?ctx=offercodes&id=6810684679&code=<Code>`. Einzelheiten wie bei CookPlanner: [CookPlanner-Pro.md](../cookplanner/CookPlanner-Pro.md), Abschnitt „Pro verschenken“. Android hat noch keinen Kauf, dort gibt es auch keine Codes.

## Zurücknehmen

`freeImportsPerMonth` auf `0` setzen – binnen einer Minute gilt kein Monatslimit mehr; `monthCount` läuft weiter, stört aber nicht.

## Offen

- Android: Limit einschalten (Abschnitt „Android“ unten, Schritt 5), sobald ein Build mit `proAndroid` bei den Nutzern ist.
- Preisempfehlung vom 12.11.2026: Einmalkauf 9,99 € (untere Grenze 7,99 €), Familienfreigabe an, Small Business Program beantragen; auch mit Pro eine Fair-Use-Grenze für Cloud-Importe (z. B. 100 im Monat) erwägen.
- Neue Pro-Funktion einführen: Fall in `ProFeature` (Paket, `BakePlannerCore/Sources/BakePlannerCore/ProAccess.swift`) anlegen **mit `introducedBuild` = erster Store-Build, der sie enthält**, Titel/Beschreibung/Symbol in der App-Erweiterung (`BakePlanner/BackPlaner/Utilities/ProFeature.swift`), Texte de/en/fr, Gate (`ProGate`/`ProLockedScreen`), Kaufseiten-Reihenfolge prüfen, Handbuch Kapitel 14 ergänzen.
- **Seit 12.11.2026 liegt die Entscheidung im Paket:** `ProFeature`, `MonetizationConfig` (inkl. Lesen des Firestore-Dokuments) und `ProAccess.resolve(config:purchased:originalAppVersion:) -> ProResolution` in `ProAccess.swift`, Tests in `ProAccessTests`. Die iOS-App (`Entitlements`) reicht nur noch StoreKit-Kauf und `originalAppVersion` hinein; Android kann dieselbe Funktion mit Play Billing und dem Datum der Erstinstallation aufrufen (Plan in `docs/bakeplanner/Android-Uebergabe.md`).

## Android (seit 27.11.2026)

BakePlanner für Android hat Pro mit **Google Play Billing**: Einmalprodukt `pro`, Kauf, Wiederherstellen, ausstehende Zahlungen, Promo-Codes aus der Play Console (kommen als Kauf an). Gebaut im übersetzten Modul `Android/PlayBilling` (`PlayStorePurchase`, Billing 7.1.1) und in der App in `BakePro.swift` (Schalter, Kauf, Entscheidung über `ProAccess.resolve` aus dem Paket) und `ProPaywall.swift` (Kaufseite, „PRO“-Marke, gesperrte Bildschirme). Gesperrt werden die elf Pro-Funktionen, die es auf Android gibt (`ProFeature.android`); niemand bekommt etwas „vererbt“ (`originalAppVersion` ist auf Android nil).

**Eigener Schalter:** Android liest `config/monetizationAndroid` (gleiche Felder wie `config/monetization`). So schaltet Android Pro ein, ohne das iPhone zu sperren, solange dessen Kauf in App Store Connect noch fehlt. Fehlt das Dokument, ist alles frei.

Einschalten, in dieser Reihenfolge:
1. Play Console → Einrichtung → Zahlungsprofil (setzt Gewerbe und Steuernummer voraus).
2. Play Console → BakePlanner → Monetarisieren → Produkte → In-App-Produkte: Produkt-ID **`pro`**, Name und Beschreibung de/en/fr, Preis **9,99 €** (Empfehlung vom 12.11.2026), aktivieren.
3. Zum Testen vorher: Play Console → Einstellungen → Lizenztests, das eigene Google-Konto eintragen; die App muss aus Google Play installiert sein (ein von Hand installiertes APK sieht das Produkt nicht, die Kaufseite zeigt dann „Preis nicht verfügbar“).
4. Firestore → `config/monetizationAndroid` anlegen: erst `storeVisible: true` (Kaufseite sichtbar, nichts gesperrt), dann `proRequired: true` (Pro-Funktionen gesperrt).
5. Codes zum Verschenken: Play Console → Monetarisieren → Promo-Codes, für das Produkt `pro`; eingelöst wird im Play Store unter „Zahlungen und Abos“.

5. **Kontingent für Cloud-Importe (seit 18.12.2026 gebaut):** Wenn ein Android-Build, der `proAndroid` schickt (ab versionCode 18), ausgerollt ist und die Functions deployt sind, in `config/monetizationAndroid` `freeImportsPerMonth: 5` eintragen. Ältere Builds schicken den Kauf nicht mit: Wer Pro hat und nicht aktualisiert, fiele unter das Limit – deshalb erst nach dem Rollout einschalten. Die Functions prüfen den Play-Kauf nicht selbst (Entscheidung Hans-Peter, 18.12.2026: der echten App glauben). CookPlanner für Android bleibt vorerst ganz frei.

## Administratoren ohne Limit (18.12.2026)

Eine uid mit einem Dokument in der Firestore-Sammlung `admins` hat in allen Apps weder Stunden- noch Monatslimit für die KI-Analysen (`analyzeRecipeImages`, `analyzeRecipeText`, `analyzeDishSteps`, `analyzeCosmeticRecipe`). Die Größenbeschränkungen (Bilder, Text) bleiben. BakePlanner: mit Apple anmelden – die uid ist auf allen Geräten dieselbe und steht schon in `admins`, wenn „Administrator“ in den Einstellungen erscheint. CookPlanner und CremePlanner melden sich je App und Installation anonym an: Einstellungen → Hilfe → **Benutzerkennung teilen** (iPhone und Android) schickt die uid weiter; sie als leeres Dokument `admins/<uid>` anlegen (Firebase Console). Nach einer Neuinstallation gibt es eine neue uid. Achtung: `admins` erlaubt in BakePlanner auch das Moderieren – nur eigene Kennungen eintragen.

**Seit 19.12.2026 auch Pro:** Eine Installation, deren uid in `admins` steht, hat in allen drei Apps (iPhone und Android) Pro ohne Kauf – wie gekauft: alles frei, die Pro-Zeile zeigt „Freigeschaltet“. Die App liest beim Start und bei jeder Rückkehr in den Vordergrund ihr eigenes Dokument `admins/<uid>` (die Regeln erlauben jedem nur das eigene) und merkt sich die Antwort; ohne Netz gilt die letzte, nur „nicht gefunden“ nimmt Pro wieder weg (`AdminAccess` im Paket). Den Kauf ersetzt das nur in der App – den Functions genügt ohnehin der Eintrag in `admins`.
