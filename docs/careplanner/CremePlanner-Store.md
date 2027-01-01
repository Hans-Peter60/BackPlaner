# CremePlanner: App Store, TestFlight und Store-Texte

Stand 17.12.2026 (Version 2.0 mit CremePlanner Pro, Neuerungen in [Neuerungen-2.0.md](Neuerungen-2.0.md), Pro in [CremePlanner-Pro.md](CremePlanner-Pro.md)). Der App-Eintrag in App Store Connect existiert (iOS, Name **CremePlanner**, Primärsprache Deutsch, Bundle-ID `de.hpm64625.CarePlanner`). Muster: [CookPlanner-Store.md](../cookplanner/CookPlanner-Store.md).

## Was im Projekt schon drin ist

- App-Symbol 1024 px (`CarePlanner/CarePlanner/Assets.xcassets/AppIcon.appiconset`), Anzeigename CremePlanner, de/en/fr in App, Widget, Share-Extension und Siri-Sätzen.
- `Info.plist`: Dokumenttyp `.cremeplanner` (liest auch `.careplanner`), URL-Schema `cremeplanner`, Hintergrundmodus für CloudKit-Pushes, `ITSAppUsesNonExemptEncryption = NO`; Kamera-Text in `InfoPlist.xcstrings`.
- `PrivacyInfo.xcprivacy`: kein Tracking; erhoben „Sonstige Nutzerinhalte“ (Rezepttext zur Analyse) und „Nutzer-ID“ (anonyme Firebase-Anmeldung, erst bei der ersten Analyse), beide nur für die App-Funktion; Required-Reason-API `UserDefaults` (CA92.1).
- iCloud (Container `iCloud.de.hpm64625.CarePlanner`; **Schema seit 02.12.2026 in Production**: Material, Recipe, Batch, Stock, StirDay), App Attest (Produktion), App Group `group.de.hpm64625.CarePlanner`, Widget-Extension, Share-Extension.
- Version 2.0 (Build-Nummer vergibt Xcode Cloud). Ein In-App-Kauf: `de.hpm64625.CarePlanner.pro` (Nicht verbrauchbar, CremePlanner Pro), StoreKit-Testdatei `CarePlanner/CarePlanner.storekit` im Schema.
- Webseiten (online): Hilfe `cremeplanner.html`, Datenschutz `cremeplanner-privacy.html`, Handbuch `cremeplanner-manual-de/en/fr.html`.

## Xcode Cloud: Workflow „TestFlight“ (einmalig, in Xcode – Hans-Peter)

1. `CarePlanner.xcodeproj` in Xcode öffnen (vorher BackPlaner und CookPlanner schließen, sonst lädt `BakePlannerCore` nicht). **Integrate → Create Workflow…**, Produkt **CarePlanner**, Repository `Hans-Peter60/BackPlaner`.
2. Name **„TestFlight“**, Environment Xcode „Latest Release“.
3. **Start Conditions:** „Branch Changes“ auf **`main`**, „Auto-cancel Builds“; unter „Files and Folders“ nur bei Änderungen in `CarePlanner/`, `CarePlanner.xcodeproj/` und `BakePlannerCore/` – sonst baut jeder BakePlanner-Merge CremePlanner mit.
4. **Actions:** **Archive**, Scheme **CarePlanner** (ist geteilt), Deployment Preparation **„TestFlight (Internal Testing Only)“**.
5. **Post-Actions:** **TestFlight Internal Testing** mit der Gruppe „Hans-Peter“; Notify bei Fehlern.
6. **Save** – der erste Lauf dauert 15–25 Minuten. Die 25 Rechenstunden im Monat teilen sich alle drei Apps.

Release-Builds nutzen App Attest; ein Debug-Token braucht Xcode Cloud nicht. Firebase: die App-ID steht in `appIdsWithoutMonthlyLimit`, die Function `analyzeCosmeticRecipe` ist ausgerollt.

## App Store Connect: einmalige Angaben

| Wo | Was |
|---|---|
| App-Informationen | Kategorie **Lifestyle** (zweite: **Gesundheit und Fitness** nur, wenn gewünscht); Untertitel je Sprache (unten) |
| Datenschutzrichtlinie (URL) | `https://hans-peter60.github.io/bakeplanner/cremeplanner-privacy.html` |
| Support-URL | `https://hans-peter60.github.io/bakeplanner/cremeplanner.html` |
| Marketing-URL (optional) | `https://hans-peter60.github.io/bakeplanner/cremeplanner-manual-de.html` |
| App-Datenschutz | **Daten werden erhoben**, nicht zum Tracking: *Nutzerinhalte → Sonstige Nutzerinhalte* (Rezepttext für die Analyse, mit dem Nutzer verknüpft, App-Funktionalität) und *Kennungen → Nutzer-ID* (anonyme Anmeldung, App-Funktionalität). **Nicht** angeben: Fotos (auf dem Gerät gelesen), Rezepte, Chargen, Vorrat (nur in der iCloud des Nutzers). Käufe: **nicht** angeben – den Einmalkauf wickelt Apple ab, die App erfährt nur, dass er besteht. Nichts zu Werbung oder Analytik |
| Altersfreigabe | alle Fragen „Nein“ → 4+ |
| Preis | Kostenlos, alle Länder; In-App-Kauf CremePlanner Pro (Einmalkauf, Preis legt Hans-Peter fest) |
| Lokalisierungen | Deutsch (primär), Englisch, Französisch |
| App-Prüfung → Hinweise | siehe unten |

### Hinweise für die App-Prüfung (Review Notes)

> CremePlanner helps people make natural cosmetics for their own use: recipes in phases and measuring spoons are converted to grams, INCI lists and shelf lives; batches, labels and a raw-material stock are kept. No account or sign-in is needed. To see content quickly, create a recipe with "+ → Rezept anlegen", or use "+ → Rezept importieren" with pasted recipe text (this sends only the text to our Firebase Cloud Function, which uses Google Gemini in the EU, protected by App Check; it needs an internet connection). Data syncs through the user's private iCloud database. In-App Purchase: one non-consumable, "CremePlanner Pro" (de.hpm64625.CarePlanner.pro), a one-time purchase. It unlocks writing a recipe in percent, the HLB check of emulsions, fragrance blends and comparing batches. Settings → "CremePlanner Pro" offers "Pro freischalten" (Unlock), "Käufe wiederherstellen" (Restore) and "Code einlösen" (Redeem code). Recipes, stir mode, batches with label and shelf life stay free. The app shows hints only and states that it does not replace a safety assessment; it is meant for personal use, not for selling cosmetics.

## Name, Untertitel (≤ 30 Zeichen) und Schlüsselwörter (≤ 100)

| | Name | Untertitel | Schlüsselwörter |
|---|---|---|---|
| Deutsch | `CremePlanner` | `Naturkosmetik selbst rühren` (27) | `Naturkosmetik,DIY,Creme,Lotion,Duschgel,Deo,Lippenbalsam,INCI,Rezepte,Rührtag,Hobbythek,Fettphase` (97) |
| English | `CremePlanner: DIY Beauty` | `Stir natural cosmetics at home` (30) | `natural cosmetics,DIY,cream,lotion,shower gel,deodorant,lip balm,INCI,recipes,skincare,homemade` (95) |
| Français | `CremePlanner: DIY Beauty` | `Cosmétiques maison, planifiés` (29) | `cosmétique maison,DIY,crème,lotion,gel douche,déodorant,baume,INCI,recettes,soin,naturel` (88) |

Auf Englisch und Französisch heißt die Produktseite **„CremePlanner: DIY Beauty“** (24 Zeichen, angenommen am 09.12.2026; „CremePlanner“ allein war vergeben). Untertitel unverändert; unter dem App-Symbol und in der App bleibt es in allen Sprachen „CremePlanner“. Stolperstein: App Store Connect lehnte zwischendurch jeden Namen als vergeben ab, auch erfundene – Ab- und wieder Anmelden half.

## Werbetext (≤ 170 Zeichen)

| Sprache | Werbetext | Zeichen |
|---|---|---|
| Deutsch | `Rezepte in Phasen, Messlöffeln und Tropfen – CremePlanner rechnet Gramm, INCI-Liste und Haltbarkeit aus und führt dich Schritt für Schritt durchs Rühren.` | 153 |
| English | `Recipes in phases, measuring spoons and drops – CremePlanner works out grams, INCI list and shelf life and guides you step by step through stirring.` | 148 |
| Français | `Des recettes en phases, cuillères et gouttes – CremePlanner calcule grammes, liste INCI et durée de conservation et te guide pas à pas.` | 135 |

## Beschreibung (≤ 4000 Zeichen)

Die ersten Zeilen sind ohne „mehr“ sichtbar, deshalb steht die Kernbotschaft im ersten Satz. Längen (mit 2.0 und Pro): de 2532, en 2438, fr 2829 Zeichen.

### Deutsch

```
CremePlanner ist für Naturkosmetik, die du selbst und für dich rührst: Duschgel, Creme, Lotion, Waschgel, Deo und Lippenbalsam. Deine Rezepte stehen so in der App, wie du sie aus Büchern kennst – in Phasen, mit Messlöffeln und Tropfen –, und CremePlanner rechnet den Rest aus.

REZEPTE, WIE SIE IN BÜCHERN STEHEN
• Bausteine und Phasen, Mengen in g, ml, Messlöffeln, Tee- und Esslöffeln oder Tropfen
• Auswahl beim Rühren: Duft, wahlweise Zutaten, Alternativen und Konservierung
• Halbfertigprodukte wie eine Fettphase auf Vorrat, mit eigener Haltbarkeit

AUSGERECHNET
• Gramm für jede Zutat, auch für Löffel und Tropfen, und das Gesamtgewicht in jeder Ansatzgröße
• Die INCI-Liste fürs Etikett, nach Gewicht geordnet
• Haltbarkeit mit Datum, je nach gewählter Konservierung
• Hinweise, wenn ein Anteil außerhalb des Üblichen liegt

RÜHREN, CHARGEN, ETIKETT
• Rührmodus Schritt für Schritt: Temperaturen, Timer und Erinnerungen an Ruhezeiten
• Rührtag: mehrere Rezepte zusammen – alles Heiße in einem Wasserbad, fehlende Fettphasen werden mit eingeplant
• Chargen mit Haltbarkeitsdatum, pH-Wert, Bewertung und Foto; ein Etikett fürs Glas zum Drucken
• Rohstoffvorrat mit Einkaufsliste, Erinnerung vor dem Ablauf
• Nachsehen nach 1, 4 und 12 Wochen mit Erinnerung: Geruch, Farbe, Konsistenz

REZEPTE EINLESEN
• Aus eingefügtem Text, von einer Webseite oder von fotografierten Buchseiten – auch direkt aus Safari über „Teilen“
• Die Analyse schlägt Phasen, Zutaten und Schritte vor; du prüfst alles, bevor es gespeichert wird

AUF ALLEN DEINEN GERÄTEN
• Abgleich über deine eigene iCloud zwischen iPhone und iPad
• Widget „Läuft bald ab“, Siri und Spotlight
• Sicherung als Datei, Rezepte als Datei teilen

CREMEPLANNER PRO – EINMALKAUF, KEIN ABO
• Rezeptur in Prozent: jede Menge als Anteil, ein Rohstoff füllt bis 100 % auf
• HLB-Prüfung: ob die Emulgatoren einer Creme zu ihren Ölen passen
• Eigene Duftmischungen, passend zur Ansatzgröße eingesetzt
• Chargen eines Rezepts nebeneinander vergleichen
Alles andere bleibt kostenlos. Wer CremePlanner schon vor Version 2.0 hatte, behält Pro ohne Kauf.

DATENSCHUTZ
Kein Konto, keine Werbung, kein Tracking. Rezepte, Chargen und Vorrat liegen auf deinen Geräten und in deiner iCloud. Fotos werden auf dem Gerät gelesen; nur wenn du ein Rezept analysieren lässt, geht sein Text an die Analyse in der EU.

CremePlanner ist für den Eigengebrauch gedacht. Die Hinweise ersetzen keine Sicherheitsbewertung; wer Kosmetik weitergibt oder verkauft, braucht eine nach der EU-Kosmetikverordnung.
```

### English

```
CremePlanner is for natural cosmetics you stir yourself, for yourself: shower gel, cream, lotion, wash gel, deodorant and lip balm. Your recipes go into the app the way books give them – in phases, with measuring spoons and drops – and CremePlanner works out the rest.

RECIPES THE WAY BOOKS WRITE THEM
• Parts and phases, amounts in g, ml, measuring spoons, teaspoons, tablespoons or drops
• Choices when stirring: scent, optional ingredients, alternatives and preservation
• Intermediates such as a fat phase kept in stock, with their own shelf life

WORKED OUT FOR YOU
• Grams for every ingredient, spoons and drops included, and the total weight at any batch size
• The INCI list for the label, ordered by weight
• Shelf life with a date, depending on the preservation chosen
• Hints when a share is outside the usual range

STIRRING, BATCHES, LABEL
• Stir mode step by step: temperatures, timers and reminders for resting times
• Stirring day: several recipes together – everything hot in one water bath, missing fat phases planned in
• Batches with best-before date, pH, rating and photo; a label for the jar to print
• Raw material stock with shopping list and a reminder before things expire
• Look again after 1, 4 and 12 weeks, with a reminder: smell, colour, texture

READING RECIPES IN
• From pasted text, a web page or photographed book pages – also straight from Safari via "Share"
• The analysis suggests phases, ingredients and steps; you check everything before it is saved

ON ALL YOUR DEVICES
• Sync through your own iCloud between iPhone and iPad
• "Expires soon" widget, Siri and Spotlight
• Backup as a file, share recipes as files

CREMEPLANNER PRO – ONE-TIME PURCHASE, NO SUBSCRIPTION
• Recipe in percent: every amount as a share, one raw material fills up to 100 %
• HLB check: whether a cream's emulsifiers suit its oils
• Your own fragrance blends, scaled to the batch size
• Compare a recipe's batches side by side
Everything else stays free. If you had CremePlanner before version 2.0, you keep Pro without buying.

PRIVACY
No account, no ads, no tracking. Recipes, batches and stock stay on your devices and in your iCloud. Photos are read on the device; only when you have a recipe analysed does its text go to the analysis in the EU.

CremePlanner is meant for your own use. Its hints do not replace a safety assessment; anyone who gives away or sells cosmetics needs one under the EU Cosmetics Regulation.
```

### Français

```
CremePlanner est fait pour les cosmétiques naturels que tu prépares toi-même, pour toi : gel douche, crème, lotion, gel lavant, déodorant et baume à lèvres. Tes recettes entrent dans l’app comme les livres les donnent – en phases, avec cuillères doseuses et gouttes – et CremePlanner calcule le reste.

DES RECETTES COMME DANS LES LIVRES
• Parties et phases, quantités en g, ml, cuillères doseuses, cuillères à café ou à soupe, gouttes
• Des choix au moment de préparer : parfum, ingrédients facultatifs, alternatives et conservation
• Des produits intermédiaires comme une phase grasse en réserve, avec leur propre durée de conservation

CALCULÉ POUR TOI
• Les grammes de chaque ingrédient, cuillères et gouttes comprises, et le poids total pour toute taille de préparation
• La liste INCI pour l’étiquette, classée par poids
• La durée de conservation avec une date, selon la conservation choisie
• Des remarques quand une proportion sort de l’habituel

PRÉPARER, LOTS, ÉTIQUETTE
• Mode préparation pas à pas : températures, minuteries et rappels pour les temps de repos
• Journée de préparation : plusieurs recettes ensemble – tout ce qui est chaud dans un même bain-marie, les phases grasses manquantes prévues d’office
• Des lots avec date de péremption, pH, note et photo ; une étiquette à imprimer pour le pot
• Une réserve de matières premières avec liste de courses et un rappel avant l’expiration
• Contrôle après 1, 4 et 12 semaines, avec rappel : odeur, couleur, texture

IMPORTER DES RECETTES
• À partir d’un texte collé, d’une page web ou de pages de livre photographiées – aussi directement depuis Safari via « Partager »
• L’analyse propose phases, ingrédients et étapes ; tu vérifies tout avant l’enregistrement

SUR TOUS TES APPAREILS
• Synchronisation via ton propre iCloud entre iPhone et iPad
• Widget « Expire bientôt », Siri et Spotlight
• Sauvegarde dans un fichier, recettes à partager en fichier

CREMEPLANNER PRO – ACHAT UNIQUE, SANS ABONNEMENT
• Recette en pourcentage : chaque quantité comme part, une matière première complète jusqu’à 100 %
• Vérification HLB : les émulsifiants d’une crème conviennent-ils à ses huiles
• Tes propres mélanges de parfums, à la taille de la préparation
• Comparer côte à côte les lots d’une recette
Tout le reste reste gratuit. Si tu avais CremePlanner avant la version 2.0, tu gardes Pro sans achat.

CONFIDENTIALITÉ
Pas de compte, pas de publicité, pas de pistage. Recettes, lots et réserve restent sur tes appareils et dans ton iCloud. Les photos sont lues sur l’appareil ; seul le texte d’une recette que tu fais analyser est envoyé à l’analyse, dans l’UE.

CremePlanner est destiné à un usage personnel. Ses remarques ne remplacent pas une évaluation de la sécurité ; qui donne ou vend des cosmétiques en a besoin selon le règlement européen sur les cosmétiques.
```

## Bildschirmfotos

Acht Motive, aufgenommen am 02.12.2026 im Simulator (iOS 27.3, hell, 9:41) mit den Demo-Daten (`-CareDemoData`: Handcreme, Bodylotion, Duschgel, Lippenbalsam, Deo, Fettphase, Chargen) und den Beispielfotos des Simulators. Rohbilder je Gerät in `docs/careplanner/appstore/1.0/<gerät>/de/roh/`, die Überschriften kommen aus `docs/careplanner/appstore/captions.json`:

```
for d in iphone-6.9 ipad-13; do swift scripts/bakeplanner/appstore-captions.swift docs/careplanner/appstore/captions.json de docs/careplanner/appstore/1.0/$d/de/roh docs/careplanner/appstore/1.0/$d/de; done
swift scripts/bakeplanner/appstore-captions.swift docs/careplanner/appstore/captions.json de docs/careplanner/appstore/1.0/iphone-duo-inner/de/roh docs/careplanner/appstore/1.0/iphone-duo-inner/de --size 2007x2853
```

| Nr. | Motiv | Überschrift |
|---|---|---|
| 01 | Rezeptliste | Deine Naturkosmetik-Rezepte |
| 02 | Rezeptseite mit Auswahl | Messlöffel und Tropfen in Gramm |
| 03 | Ergebnis mit INCI | INCI-Liste und Haltbarkeit |
| 04 | Rührtag | Den Vorrat an einem Tag auffüllen |
| 05 | Rührmodus „Erwärmen“ | Alles Heiße zusammen erwärmen |
| 06 | Chargen | Jede Charge mit Haltbarkeit |
| 07 | Etikett | Etikett fürs Glas |
| 08 | Widget | Was bald abläuft |
| 09 | Editor „Rezeptur in Prozent“ (Pro) | Rezeptur in Prozent |
| 10 | Chargen vergleichen (Pro) | Chargen vergleichen |

**Seit 2.0 (17.12.2026):** Motive 09 und 10 in allen drei Sprachen und auf allen drei Geräten, mit „PRO“-Marke (Liste `pro` in `captions.json`), aufgenommen vom Skript (`-CareScreen percent|compare`). Die Simulatoren **nacheinander** laufen lassen – gleichzeitig blieben die Vergleichsbilder weiß. Prüf-Bildschirmfoto für den In-App-Kauf (Kaufseite mit Preis): `PAYWALL=1 PRICE="<Preis>" scripts/careplanner/appstore-screenshots.sh <ipad-udid> ipad-13 de` → `ipad-13/de/roh/90-pro-kaufseite.png` (liegt mit 4,99 € vor; bei anderem Preis neu aufnehmen). Für ein vollständiges Bild genügen in App Store Connect zehn Motive je Gerät; das Widget (08) gibt es nur auf Deutsch.

Hochladen (die zusammengesetzten, nicht `roh/`; für Englisch und Französisch dieselben Ordner mit `en/` bzw. `fr/`): `iphone-6.9/de/` (1206 × 2622, iPhone 17 Pro – App Store Connect nimmt sie für 6,9 Zoll), `ipad-13/de/` (2064 × 2752) und `iphone-duo-inner/de/` (2007 × 2853, iPhone Duo aufgeklappt; App Store Connect zeigt damit „für iPhone Duo optimiert“, ab April 2027 Pflicht für Apps mit dem iOS-27.1-SDK).

iPhone Duo aufgeklappt: Simulator „iPhone Duo“ mit **iOS 27.3** (auf 27.1 erreichen Berührungen das Innendisplay nicht), `hinge -d <udid> open` und `hinge -d <udid> orient landscape-left`, Aufnahme mit `xcrun simctl io <udid> screenshot --display 3`. Die App zeigt dort die einspaltige Aufteilung mit schwebender Tab-Leiste. Der erste Start nach der Installation blieb weiß – App beenden und neu starten.

**Englisch und Französisch (seit 09.12.2026):** je sieben Motive (01–07, ohne das Widget) in `…/<gerät>/en/` und `…/fr/`, aufgenommen von `scripts/careplanner/appstore-screenshots.sh <udid> <gerätordner> <de|en|fr> [duo]` (Debug-Build in `/tmp/care-dd`). Die Demo-Daten kommen in der Sprache des Laufs (`CareDemoData`: Rezepte, Schritte, Schlagworte übersetzt; die Start-Rohstoffe übersetzt das Paket), die Rezeptfotos aus `docs/careplanner/appstore/demo/pictures/` (`-CareDemoPhotos`), jedes Motiv öffnet ein Startargument (`-CareScreen recipe|result|stirday|stirmode|batches|label`); `-CareResetData` leert den Speicher vor dem Lauf. Stolpersteine: Eine frische Installation fragt nach Mitteilungen und legt die Frage über jedes Bild – das Skript installiert deshalb über die vorhandene App; auf einem neuen Simulator einmal „Erlauben“ tippen. Die ersten Starts bleiben weiß (das Skript wärmt dreimal vor). Auf dem iPad zeigt die Statusleiste das Datum in der Systemsprache: vorher `xcrun simctl spawn <udid> defaults write -g AppleLanguages -array en` (bzw. `fr`, dazu `AppleLocale`), Simulator neu starten, danach zurück auf `de`. Zusammensetzen wie oben mit `en` bzw. `fr` statt `de`.

## Rückfrage der Prüfung vom 10.12.2026 (Guideline 2.1, Information Needed)

Apple will vor der ersten Freigabe eine Bildschirmaufnahme und sieben Angaben. Beides kommt als **Antwort im Nachrichtenfaden** der Einreichung (App Store Connect → App → Version → „App-Prüfung“ → Antworten) **und** zusätzlich in das Feld **App-Prüfung → Hinweise**, damit es bei künftigen Einreichungen schon dasteht. Danach die Einreichung erneut zur Prüfung geben; der Build bleibt derselbe.

### 1. Bildschirmaufnahme (physisches iPhone, aktuelles iOS)

Auf dem iPhone unter Einstellungen → Kontrollzentrum die **Bildschirmaufnahme** hinzufügen, die App vorher **beenden** (die Aufnahme muss mit dem Start beginnen), Mitteilungen und iCloud sind eingeschaltet. Dann in einem Stück, etwa zwei bis drei Minuten, Hochformat, ohne Ton nötig:

1. Aufnahme starten, dann CremePlanner vom Home-Bildschirm öffnen.
2. Tab **Rezepte**: ein Rezept öffnen, unter **Auswahl** eine Konservierung wählen, die **Ansatzgröße** ändern, nach unten zu **Ergebnis** (Gramm, Haltbarkeit, INCI-Liste, Hinweise) scrollen.
3. **Rühren**: „Bereitstellen“, „Los geht’s“, ein, zwei Schritte mit „70 °C erreicht“/„Erledigt“, **Beenden**.
4. **Charge herstellen** auf der Rezeptseite, die Meldung mit dem Haltbarkeitsdatum bestätigen.
5. Tab **Chargen**: die neue Charge öffnen, **Etikett** zeigen.
6. Tab **Rohstoffe**: einen Rohstoff öffnen, kurz den Vorrat zeigen; zurück, **Einkaufsliste** öffnen.
7. Zurück zu **Rezepte** → **+** → **Rezept importieren** → Quelle **Text**, den Beispieltext unten einsetzen, **Analysieren** abwarten, **Übernehmen und bearbeiten**, im Editor **Sichern**.
8. Aufnahme stoppen. Die Datei (Fotos → Album „Bildschirmaufnahmen“) auf den Mac übertragen und in der Antwort anhängen; über 500 MB vorher mit QuickTime kürzen oder exportieren.

Es gibt kein Konto, keine Anmeldung, keine Inhalte anderer Nutzer und keinen Kauf – die drei Sonderpunkte aus Apples Liste entfallen; das steht so auch in der Antwort.

### 2. Antwort an App Review (Englisch, einsetzen in den Nachrichtenfaden und in die Hinweise)

---

Thank you for reviewing CremePlanner. A screen recording from an iPhone running the current iOS is attached; it starts with launching the app and shows the typical flow (recipe page, batch size, stir mode, making a batch, label, raw materials, shopping list, text import). The app has no account registration or login, no user-generated content that is shared with other people, and no paid content or in-app purchase, so none of these flows exist.

1. Screen recording: attached.

2. Purpose and audience: CremePlanner is a planner for people who mix natural cosmetics (creams, lotions, shower gels, lip balms, deodorants) at home for their own use – a hobby popular in German-speaking countries. Recipes in household units (measuring spoons, drops, millilitres) are converted to grams and percentages, the INCI list and the shelf life are worked out, batches are logged with a jar label, and a stock of raw materials with best-before dates feeds a shopping list. It solves the arithmetic and the bookkeeping of this hobby; it does not sell anything and is not meant for selling cosmetics.

3. Setting up and main features: no sign-in, no credentials, no sample files needed. The app starts with 42 common raw materials (water, oils, butters, emulsifiers, surfactants, preservatives, actives, essential oils). To see content: "Rezepte" tab → "+" → "Rezept anlegen" and add a few raw materials and steps, or "+" → "Rezept importieren" → "Text" and paste any cosmetics recipe text, for example:

Einfache Bodylotion (100 ml)
Fettphase: 15 g Emulsan, 5 ml Mandelöl, 10 ml Jojobaöl
Wasserphase: 70 ml abgekochtes Wasser, 1 TL Glycerin
Fettphase und Wasser getrennt auf 70 °C erwärmen, Wasser in die Fettphase rühren und kalt rühren.
Bei 30 °C 6 Tropfen Lavendelöl einrühren. Konservierung: 10 Tropfen Euxyl, dann 3 Monate haltbar; ohne Konservierung 1 Woche im Kühlschrank.

"Analysieren" sends this text to our Cloud Function (internet needed, about 10–20 seconds); "Übernehmen und bearbeiten" creates the recipe and opens it in the editor; "Sichern" keeps it. On the recipe page: "Auswahl" (scent, preservation), "Ansatzgröße" (batch size), the ingredient grams, "Ergebnis" with shelf life, INCI list and hints, "Rühren" (stir mode step by step with timers), "Charge herstellen" (makes a batch and books the stock). "Chargen" tab: batches with best-before date, pH, notes, photo and the printable label. "Rohstoffe" tab: raw materials with INCI names, density, drops per ml, stock and the shopping list. Settings (gear icon): iCloud sync status, reminders, backup, help. The recipe import also works from Safari's share sheet (share extension) and from photos of a recipe page (text recognised on the device).

4. External services: Firebase (Google) for the recipe import only – anonymous Firebase Authentication (to rate-limit requests), Firebase App Check with App Attest, and a Cloud Function in region europe-west1 that calls Google Gemini through Vertex AI in the EU to structure the pasted recipe text; only the text is sent, nothing else. Apple services: iCloud/CloudKit (the user's private database, container iCloud.de.hpm64625.CarePlanner) for syncing recipes, batches and stock between the user's own devices; Vision for on-device text recognition of photos; local notifications for best-before reminders and stir timers; Spotlight, App Intents/Siri and WidgetKit. No analytics, no advertising SDK, no payment processor, no other third-party service.

5. Regional differences: none. The app works the same in every country; the interface is available in German, English and French and follows the device language.

6. Regulated industry / protected material: not applicable. The app gives hints for personal hobby use (it says on every result that it is not a safety assessment) and does not sell or certify cosmetics. All texts, pictures and the raw-material list are our own; recipes are what the user types or imports.

7. In-App Purchase (since version 2.0): one non-consumable, "CremePlanner Pro" (de.hpm64625.CarePlanner.pro), bought once, no subscription. It unlocks writing a recipe in percent, the HLB check of emulsions, fragrance blends and comparing batches; everything else stays free, and people who had the app before 2.0 keep these features. To see it: Settings (gear icon) → "CremePlanner Pro" → "Pro freischalten"; "Käufe wiederherstellen" restores, "Code einlösen" redeems an offer code. Inside a recipe, the locked features show a "Pro" mark and open the same purchase sheet.

---

## Offen

- **Version 2.0 einreichen:** Preis festlegen, In-App-Kauf anlegen und **mit derselben Einreichung** zur Prüfung geben (Ablauf in [CremePlanner-Pro.md](CremePlanner-Pro.md)), Neuerungen aus [Neuerungen-2.0.md](Neuerungen-2.0.md), Beschreibung oben neu einsetzen, Bilder 09/10 ergänzen, Hinweise für die Prüfung um den Kauf ergänzt (oben). Nach der Freigabe `config/careplannerMonetization` mit `grandfatherBeforeBuild` = Build von 2.0 anlegen.
- Workflow „TestFlight“ in Xcode anlegen (oben), erster Build, auf iPhone und iPad aus TestFlight installieren und einmal Import, Abgleich und Rührtag prüfen (Production-Umgebung).
- ~~Texte, Antworten und Bilder in App Store Connect eintragen, Build wählen, zur Prüfung einreichen.~~ Eingereicht; Rückfrage der Prüfung vom 10.12.2026 beantworten (Abschnitt oben: Bildschirmaufnahme und sieben Angaben in den Nachrichtenfaden und in die Hinweise), dann erneut einreichen.
