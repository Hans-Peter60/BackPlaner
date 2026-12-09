# CremePlanner: App Store, TestFlight und Store-Texte

Stand 02.12.2026. Der App-Eintrag in App Store Connect existiert (iOS, Name **CremePlanner**, Primärsprache Deutsch, Bundle-ID `de.hpm64625.CarePlanner`). Muster: [CookPlanner-Store.md](../cookplanner/CookPlanner-Store.md).

## Was im Projekt schon drin ist

- App-Symbol 1024 px (`CarePlanner/CarePlanner/Assets.xcassets/AppIcon.appiconset`), Anzeigename CremePlanner, de/en/fr in App, Widget, Share-Extension und Siri-Sätzen.
- `Info.plist`: Dokumenttyp `.cremeplanner` (liest auch `.careplanner`), URL-Schema `cremeplanner`, Hintergrundmodus für CloudKit-Pushes, `ITSAppUsesNonExemptEncryption = NO`; Kamera-Text in `InfoPlist.xcstrings`.
- `PrivacyInfo.xcprivacy`: kein Tracking; erhoben „Sonstige Nutzerinhalte“ (Rezepttext zur Analyse) und „Nutzer-ID“ (anonyme Firebase-Anmeldung, erst bei der ersten Analyse), beide nur für die App-Funktion; Required-Reason-API `UserDefaults` (CA92.1).
- iCloud (Container `iCloud.de.hpm64625.CarePlanner`; **Schema seit 02.12.2026 in Production**: Material, Recipe, Batch, Stock, StirDay), App Attest (Produktion), App Group `group.de.hpm64625.CarePlanner`, Widget-Extension, Share-Extension.
- Version 1.0, Build 1. Kein In-App-Kauf.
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
| App-Datenschutz | **Daten werden erhoben**, nicht zum Tracking: *Nutzerinhalte → Sonstige Nutzerinhalte* (Rezepttext für die Analyse, mit dem Nutzer verknüpft, App-Funktionalität) und *Kennungen → Nutzer-ID* (anonyme Anmeldung, App-Funktionalität). **Nicht** angeben: Fotos (auf dem Gerät gelesen), Rezepte, Chargen, Vorrat (nur in der iCloud des Nutzers), Käufe (es gibt keinen). Nichts zu Werbung oder Analytik |
| Altersfreigabe | alle Fragen „Nein“ → 4+ |
| Preis | Kostenlos, alle Länder |
| Lokalisierungen | Deutsch (primär), Englisch, Französisch |
| App-Prüfung → Hinweise | siehe unten |

### Hinweise für die App-Prüfung (Review Notes)

> CremePlanner helps people make natural cosmetics for their own use: recipes in phases and measuring spoons are converted to grams, INCI lists and shelf lives; batches, labels and a raw-material stock are kept. No account or sign-in is needed. To see content quickly, create a recipe with "+ → Rezept anlegen", or use "+ → Rezept importieren" with pasted recipe text (this sends only the text to our Firebase Cloud Function, which uses Google Gemini in the EU, protected by App Check; it needs an internet connection). Data syncs through the user's private iCloud database. The app shows hints only and states that it does not replace a safety assessment; it is meant for personal use, not for selling cosmetics.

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

Die ersten Zeilen sind ohne „mehr“ sichtbar, deshalb steht die Kernbotschaft im ersten Satz. Längen: de 2058, en 1970, fr 2312 Zeichen.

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

REZEPTE EINLESEN
• Aus eingefügtem Text, von einer Webseite oder von fotografierten Buchseiten – auch direkt aus Safari über „Teilen“
• Die Analyse schlägt Phasen, Zutaten und Schritte vor; du prüfst alles, bevor es gespeichert wird

AUF ALLEN DEINEN GERÄTEN
• Abgleich über deine eigene iCloud zwischen iPhone und iPad
• Widget „Läuft bald ab“, Siri und Spotlight
• Sicherung als Datei, Rezepte als Datei teilen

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

READING RECIPES IN
• From pasted text, a web page or photographed book pages – also straight from Safari via "Share"
• The analysis suggests phases, ingredients and steps; you check everything before it is saved

ON ALL YOUR DEVICES
• Sync through your own iCloud between iPhone and iPad
• "Expires soon" widget, Siri and Spotlight
• Backup as a file, share recipes as files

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

IMPORTER DES RECETTES
• À partir d’un texte collé, d’une page web ou de pages de livre photographiées – aussi directement depuis Safari via « Partager »
• L’analyse propose phases, ingrédients et étapes ; tu vérifies tout avant l’enregistrement

SUR TOUS TES APPAREILS
• Synchronisation via ton propre iCloud entre iPhone et iPad
• Widget « Expire bientôt », Siri et Spotlight
• Sauvegarde dans un fichier, recettes à partager en fichier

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

Hochladen (die zusammengesetzten, nicht `roh/`; für Englisch und Französisch dieselben Ordner mit `en/` bzw. `fr/`): `iphone-6.9/de/` (1206 × 2622, iPhone 17 Pro – App Store Connect nimmt sie für 6,9 Zoll), `ipad-13/de/` (2064 × 2752) und `iphone-duo-inner/de/` (2007 × 2853, iPhone Duo aufgeklappt; App Store Connect zeigt damit „für iPhone Duo optimiert“, ab April 2027 Pflicht für Apps mit dem iOS-27.1-SDK).

iPhone Duo aufgeklappt: Simulator „iPhone Duo“ mit **iOS 27.3** (auf 27.1 erreichen Berührungen das Innendisplay nicht), `hinge -d <udid> open` und `hinge -d <udid> orient landscape-left`, Aufnahme mit `xcrun simctl io <udid> screenshot --display 3`. Die App zeigt dort die einspaltige Aufteilung mit schwebender Tab-Leiste. Der erste Start nach der Installation blieb weiß – App beenden und neu starten.

**Englisch und Französisch (seit 09.12.2026):** je sieben Motive (01–07, ohne das Widget) in `…/<gerät>/en/` und `…/fr/`, aufgenommen von `scripts/careplanner/appstore-screenshots.sh <udid> <gerätordner> <de|en|fr> [duo]` (Debug-Build in `/tmp/care-dd`). Die Demo-Daten kommen in der Sprache des Laufs (`CareDemoData`: Rezepte, Schritte, Schlagworte übersetzt; die Start-Rohstoffe übersetzt das Paket), die Rezeptfotos aus `docs/careplanner/appstore/demo/pictures/` (`-CareDemoPhotos`), jedes Motiv öffnet ein Startargument (`-CareScreen recipe|result|stirday|stirmode|batches|label`); `-CareResetData` leert den Speicher vor dem Lauf. Stolpersteine: Eine frische Installation fragt nach Mitteilungen und legt die Frage über jedes Bild – das Skript installiert deshalb über die vorhandene App; auf einem neuen Simulator einmal „Erlauben“ tippen. Die ersten Starts bleiben weiß (das Skript wärmt dreimal vor). Auf dem iPad zeigt die Statusleiste das Datum in der Systemsprache: vorher `xcrun simctl spawn <udid> defaults write -g AppleLanguages -array en` (bzw. `fr`, dazu `AppleLocale`), Simulator neu starten, danach zurück auf `de`. Zusammensetzen wie oben mit `en` bzw. `fr` statt `de`.

## Offen

- Workflow „TestFlight“ in Xcode anlegen (oben), erster Build, auf iPhone und iPad aus TestFlight installieren und einmal Import, Abgleich und Rührtag prüfen (Production-Umgebung).
- Texte, Antworten und Bilder in App Store Connect eintragen, Build wählen, zur Prüfung einreichen.
