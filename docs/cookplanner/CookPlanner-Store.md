# CookPlanner: TestFlight und App-Store-Texte

Stand 26.11.2026. Der App-Eintrag in App Store Connect existiert (iOS, Name **CookPlanner**, Primärsprache Deutsch, Bundle-ID `de.hpm64625.CookPlanner`, SKU `cookplanner-ios`). Dieses Dokument sammelt, was für TestFlight und die Produktseite noch zu tun ist, und die Texte je Sprache. Muster: [AppStore-Beschreibung.md](../bakeplanner/AppStore-Beschreibung.md) und [CI.md](../CI.md) von BakePlanner.

## Was im Projekt schon drin ist

- `CookPlanner/CookPlanner/Info.plist`: URL-Schema `cookplanner`, Dokumenttyp `.cookplanner`, Hintergrundmodus für CloudKit-Pushes, Zugriffstexte für Kamera, Wecker, Mikrofon und Spracherkennung (de/en/fr in `InfoPlist.xcstrings`), `ITSAppUsesNonExemptEncryption = NO`.
- `CookPlanner/CookPlanner/PrivacyInfo.xcprivacy`: kein Tracking; erhobene Daten „Sonstige Nutzerinhalte“ (der Rezepttext geht zur Analyse in die Cloud) und „Nutzer-ID“ (anonyme Firebase-Anmeldung), beide nur für die App-Funktion; Required-Reason-API `UserDefaults` (CA92.1).
- Einstellungen, Portionen und Sammlungen über den iCloud-Schlüsselwertspeicher (Berechtigung `kvstore`); Siri, Kurzbefehle und Spotlight über App Intents (`AppShortcuts.xcstrings`).
- iCloud-Abgleich (CloudKit, Container `iCloud.de.hpm64625.CookPlanner`; **Schema seit 23.11. in Production**), App Attest (Produktion), App Group, Live-Aktivität, Wecker (AlarmKit), Share-Extension, App-Symbol mit Tiefe (#219).
- Version 1.0, Build 1 in den Build-Einstellungen; Xcode Cloud zählt den Build hoch, wenn im Workflow eingestellt.
- Webseiten (Upload ins Repository `Hans-Peter60/bakeplanner` wie bei BakePlanner): `docs/website/cookplanner.html` (Hilfe) und `docs/website/cookplanner-privacy.html` (Datenschutz), je de/en/fr.

## Xcode Cloud: Workflow „TestFlight“ (einmalig, in Xcode)

1. Projekt `CookPlanner.xcodeproj` in Xcode öffnen. Menü **Integrate → Create Workflow…** (gibt es schon eines: **Manage Workflows…**). Beim ersten Mal fragt Xcode nach dem Produkt: **CookPlanner** wählen; das Repository ist `Hans-Peter60/BackPlaner` (dasselbe wie BakePlanner, Xcode Cloud hat den Zugriff schon).
2. Name **„TestFlight“**. **Environment:** Xcode „Latest Release“, macOS „Latest“.
3. **Start Conditions:** „Branch Changes“ mit **`main`**; Haken bei **„Auto-cancel Builds“**. Optional unter „Files and Folders“ auf **Start** bei Änderungen in `CookPlanner/`, `CookPlanner/CookPlannerWidgets/`, `CookPlanner/CookPlannerShare/`, `CookPlanner/CookPlannerStorage/`, `BakePlannerCore/` beschränken, sonst baut jeder BakePlanner-Merge auch CookPlanner.
4. **Actions:** **Archive**, Scheme **CookPlanner**, Platform iOS, Deployment Preparation **„TestFlight (Internal Testing Only)“**. Fehlt das Scheme in der Liste, in Xcode **Product → Scheme → Manage Schemes…** und bei CookPlanner **Shared** anhaken, committen.
5. **Post-Actions:** **TestFlight Internal Testing** mit einer Gruppe (z. B. „Hans-Peter“); **Notify** per E-Mail bei Fehlern.
6. **Save**. Der erste Lauf startet sofort; er dauert 15–25 Minuten. Danach erscheint der Build unter App Store Connect → CookPlanner → TestFlight, die interne Gruppe bekommt ihn ohne Prüfung.

Bekanntes aus BakePlanner: Xcode Cloud hat kein App-Check-Debug-Token; die App braucht im Build keins, weil Release-Builds App Attest nutzen. Pakete kommen über Swift Package Manager, `Package.resolved` ist eingecheckt. Die 25 Rechenstunden im Monat teilen sich beide Apps.

## App Store Connect: einmalige Angaben

| Wo | Was |
|---|---|
| App-Informationen | Kategorie **Essen & Trinken**; Untertitel je Sprache (unten) |
| Datenschutzrichtlinie (URL) | `https://hans-peter60.github.io/bakeplanner/cookplanner-privacy.html` |
| Support-URL | `https://hans-peter60.github.io/bakeplanner/cookplanner.html` |
| App-Datenschutz | **Daten werden erhoben**, nicht zum Tracking: *Nutzerinhalte → Sonstige Nutzerinhalte* (Rezepttext für die Analyse, mit dem Nutzer verknüpft, App-Funktionalität) und *Kennungen → Nutzer-ID* (anonyme Anmeldung, App-Funktionalität) und *Käufe → Kaufverlauf* (der signierte Pro-Beleg geht mit der Analyse an die Function, mit dem Nutzer verknüpft, App-Funktionalität; steht so auch im `PrivacyInfo.xcprivacy`). **Nicht** angeben: Fotos (werden auf dem Gerät gelesen), Audio (die Sprachbefehle werden mit der Spracherkennung auf dem Gerät erkannt, nichts wird gespeichert oder übertragen), Gerichte und Protokolle (liegen nur in der iCloud des Nutzers, der Entwickler hat keinen Zugriff). Nichts zu Werbung oder Analytik |
| Altersfreigabe | alle Fragen „Nein“ → 4+ |
| Preis | Kostenlos, alle Länder |
| TestFlight → Testinformationen | Beta-Beschreibung: „Plane ein Gericht aus mehreren Teilen so, dass alles zugleich fertig ist, und koche es gegen die Uhr.“ E-Mail und Feedback-Adresse wie bei BakePlanner |
| Lokalisierungen | Deutsch (primär), Englisch, Französisch – die App hat alle drei |

## Name und Untertitel (je ≤ 30 Zeichen)

| | Name | Untertitel | Zeichen |
|---|---|---|---|
| Deutsch | `CookPlanner` | `Kochen gegen die Uhr, geplant` | 29 |
| English | `CookPlanner: Beat the Clock` | `Every dish ready on time` | 27 / 24 |
| Français | `CookPlanner` | `Cuisiner contre la montre` | 25 |

Im Englischen ist der Name „CookPlanner“ im App Store schon vergeben, „CookPlanning“ ebenfalls (09.12.2026); deshalb heißt die englische Produktseite „CookPlanner: Beat the Clock“. Unter dem App-Symbol und in der App bleibt es in allen Sprachen „CookPlanner“.

## Werbetext (≤ 170 Zeichen)

| Sprache | Werbetext | Zeichen |
|---|---|---|
| Deutsch | `Mehrere Teile, eine Person, 35 Minuten: CookPlanner legt die Schritte so, dass alles zugleich fertig wird, und führt Dich Schritt für Schritt durch die Küche.` | 158 |
| English | `Several parts, one cook, 35 minutes: CookPlanner lays out the steps so everything is ready at once, then walks you through the cooking step by step.` | 148 |
| Français | `Plusieurs éléments, une personne, 35 minutes : CookPlanner ordonne les étapes pour que tout soit prêt en même temps et vous guide pas à pas.` | 140 |

## Beschreibung (≤ 4000 Zeichen)

Die ersten drei Zeilen sind ohne „mehr“ sichtbar, deshalb steht die Kernbotschaft im ersten Satz. Der Abschnitt „COOKPLANNER PRO“ sagt, was frei bleibt und was der Einmalkauf freischaltet; CookPlanner erscheint erst mit dem Kauf (siehe [CookPlanner-Pro.md](CookPlanner-Pro.md)), deshalb steht er von Anfang an da. Längen seit 1.1 (27.12.2026: Zeitbudget aus, Menüs aus Komponenten bis acht Gänge, neue Filter und Beispiele, Nährwerte; 28.12.2026: „Ich esse mit“, dafür die Schlusszeile und der Satz zur Arbeitsfläche gekürzt): de 3963, en 3836, fr 3972 Zeichen.

### Deutsch

---

Ein Gericht aus Fleisch, Beilage, Sauce und Garnitur, eine Person am Herd und eine feste Zeit: CookPlanner legt die Arbeitsschritte so, dass alles zugleich fertig wird, und sagt Dir vorher, ob die Zeit reicht.

REZEPTE HEREINHOLEN
Tippe ein Gericht von Hand ein, füge einen Rezepttext ein, scanne eine Kochbuchseite oder hol es von einer Internetseite – auch direkt über „Teilen“ aus Safari. Die Analyse zerlegt das Rezept in Schritte, schätzt die Handarbeit, erkennt, was von allein köchelt oder backt, und übernimmt die Zutaten samt Mengen. Du prüfst alles im Editor, bevor es gespeichert wird.

DER PLAN
CookPlanner rechnet mit Deiner Küche: wie viele Platten, wie viele Öfen, wie viel Zeit. Die Zeitachse zeigt jede Komponente als eigene Spalte, Handarbeit und Wartezeit auf einen Blick, und das Urteil sagt klar, ob das Gericht ins Budget passt – und wenn nicht, warum. Für mehr oder weniger Personen rechnet es die Mengen um.

GEGEN DIE UHR
Im Kochmodus wählst Du: Challenge zählt das Zeitbudget rückwärts, Training lässt die Stoppuhr ab 0:00 laufen, Entspannt führt Dich ganz ohne Uhr durch die Schritte. Lieber ganz ohne Zeitdruck? Schalte das Zeitbudget aus – dann kommen die Schritte einfach der Reihe nach. Du siehst, was jetzt in Deinen Händen liegt, was gleich kommt und was von allein läuft; jeden Schritt hakst Du ab, der Rest wird sofort neu gelegt. Mitteilungen, ein Wecker für Topf und Ofen und die Restzeit auf dem Sperrbildschirm.

HÄNDE FREI
CookPlanner liest jeden Schritt samt Zutaten vor. Mit den Sprachbefehlen sagst Du „Erledigt“, „Steht“, „Was kommt“ oder „Wie lange“, ohne das Display mit nassen Händen anzufassen; die Sprache wird auf dem Gerät erkannt. Siri beantwortet „Wie lange noch in CookPlanner“ auch bei gesperrtem iPhone.

EIN MENÜ AUS MEHREREN GÄNGEN
Stell bis zu acht Gänge aus Deinen Gerichten zusammen – oder aus ihren Komponenten, etwa den Lachs aus einem und die Rosmarinkartoffeln aus einem anderen Gericht – und leg fest, wie viele Minuten zwischen den Gängen liegen. CookPlanner plant das Menü als Ganzes: Der Hauptgang wird gekocht, während die Gäste die Vorspeise essen. Oder Du schaltest „Ich esse mit“ ein: Dann ist vorher erledigt, was sich hält, und Du sitzt mit am Tisch. Ein gesichertes Menü lässt sich jederzeit umbauen.

EINKAUFEN
Die Einkaufsliste fasst die Zutaten aller Komponenten zusammen und sortiert sie nach Abteilungen. Hake ab, was Du im Haus hast, und teile den Rest, etwa an Erinnerungen.

AUS JEDEM KOCHEN LERNEN
Jeder Durchgang wird mit der Stoppuhr festgehalten. Vergib Sterne, schreib eine Notiz, mach ein Foto – und übernimm auf Wunsch die gemessenen Zeiten, damit der nächste Plan noch genauer wird. Verlauf mit Galerie, Hit-Liste und Statistik. Am Jahresende druckt das Kochjahr-Buch Dein Jahr als PDF: Zahlen, Fotos je Monat, Lieblingsgerichte und was die Uhr Dich gelehrt hat.

DEINE GERICHTE
Suche, Sammlungen und Filter wie „Passt ins Budget“, „Ohne Ofen“, „Vegetarisch“, „Vegan“ oder „Saisonal“; fünf Beispielgerichte und ein festliches Menü in fünf Gängen zum Ausprobieren sind dabei. Deine Gerichte und Einstellungen gleichen sich über iCloud zwischen iPhone und iPad ab; die Sicherung als Datei nimmt auch Protokolle und Fotos mit. Kurzbefehle, Spotlight und auf dem iPad Tastaturkürzel. Ohne Konto, ohne Werbung. Für die Analyse geht nur der Rezepttext an einen Dienst von Google; Fotos werden auf dem Gerät gelesen.

COOKPLANNER PRO
Alles zum Planen und Kochen gegen die Uhr bleibt kostenlos: Gerichte, Plan, Kochmodus mit Wecker, Einkaufsliste, Verlauf und iCloud-Abgleich. CookPlanner Pro ist ein Einmalkauf, kein Abo, und schaltet dazu frei: Menüs aus mehreren Gängen, Vorlesen und Sprachbefehle, das Kochjahr-Buch, die Kochstatistik, eigene Sammlungen, den Plan als PDF, das Übernehmen gemessener Zeiten, Nährwerte, „Ich esse mit“ und mehr Rezeptanalysen im Monat.

CookPlanner stammt vom Entwickler von BakePlanner und nutzt denselben Planer – hier vorwärts gegen die Uhr.

---

### English

---

A dish of meat, side, sauce and garnish, one cook at the stove and a fixed time: CookPlanner lays out the steps so everything is ready at the same moment, and tells you beforehand whether the time is enough.

BRING IN RECIPES
Type a dish in by hand, paste a recipe text, scan a cookbook page or fetch it from a web page – also straight from Safari's share sheet. The analysis breaks the recipe into steps, estimates the hands-on time, spots what simmers or bakes on its own and takes over the ingredients with their amounts. You check everything in the editor before it is saved.

THE PLAN
CookPlanner works with your kitchen: how many burners, how many ovens, how much time. The timeline shows every component as a column of its own, hands-on and waiting time at a glance, and the verdict says clearly whether the dish fits the budget – and if not, why. For more or fewer people it scales the amounts.

AGAINST THE CLOCK
In cook mode you choose: Challenge counts the time budget down, Practice runs the stopwatch from 0:00, Relaxed guides you through the steps with no clock at all. Rather no time pressure at all? Switch the time budget off – then the steps simply come in order. You see what is in your hands now, what comes next and what runs on its own; tick off each step and the rest is replanned at once. Notifications, an alarm for pots and oven and the time left on the lock screen – the iPhone can stay on the counter.

HANDS FREE
CookPlanner reads every step aloud with its ingredients. With voice commands you say "Done", "It's on", "What's next" or "How long" without touching the screen with wet hands; speech is recognised on the device. Siri answers "How long in CookPlanner" even with the iPhone locked.

A MENU OF SEVERAL COURSES
Put together up to eight courses from your dishes – or from their components, such as the salmon from one dish and the rosemary potatoes from another – and set how many minutes lie between the courses. CookPlanner plans the menu as a whole: the main is cooked while the guests eat the starter. Or switch on "I eat along": what keeps is done beforehand, and you sit at the table too. A saved menu can be rearranged at any time.

SHOPPING
The shopping list merges the ingredients of all components and sorts them by aisle. Tick what you already have and share the rest, for example to Reminders.

LEARN FROM EVERY COOK
Every run is recorded with the stopwatch. Give stars, write a note, take a photo – and take over the measured times if you like, so the next plan is even closer. History with gallery, hit list and statistics. At the end of the year the cooking yearbook prints your year as a PDF: figures, photos by month, favourite dishes and what the clock taught you.

YOUR DISHES
Search, collections and filters such as "Fits the budget", "No oven", "Vegetarian", "Vegan" or "In season"; five example dishes and a festive five-course menu are included to try it out. Your dishes and settings sync through iCloud between iPhone and iPad; the backup file also keeps records and photos. Shortcuts, Spotlight and keyboard shortcuts on the iPad. No account, no ads. For the analysis only the recipe text goes to a Google service; photos are read on the device.

COOKPLANNER PRO
Everything for planning and cooking against the clock stays free: dishes, plan, cook mode with alarms, shopping list, history and iCloud sync. CookPlanner Pro is a one-time purchase, not a subscription, and adds: menus of several courses, read aloud and voice commands, the cooking yearbook, cooking statistics, your own collections, the plan as a PDF, taking over measured times, nutrition values, "I eat along" and more recipe analyses a month.

CookPlanner comes from the developer of BakePlanner and uses the same planner – only here it does not work backwards to the bread, but forwards against the clock.

---

### Français

---

Un plat avec viande, accompagnement, sauce et garniture, une seule personne aux fourneaux et un temps imparti : CookPlanner ordonne les étapes pour que tout soit prêt au même moment, et vous dit à l’avance si le temps suffit.

AJOUTER DES RECETTES
Saisissez un plat à la main, collez un texte de recette, numérisez une page de livre ou récupérez-la sur une page web – aussi directement via « Partager » dans Safari. L’analyse découpe la recette en étapes, estime le travail manuel, repère ce qui mijote ou cuit tout seul et reprend les ingrédients avec leurs quantités. Vous vérifiez tout dans l’éditeur avant l’enregistrement.

LE PLAN
CookPlanner tient compte de votre cuisine : combien de feux, combien de fours, combien de temps. La chronologie montre chaque composant dans sa propre colonne, travail manuel et attente d’un coup d’œil, et le verdict dit clairement si le plat tient dans le temps imparti – sinon, pourquoi. Pour plus ou moins de personnes, il recalcule les quantités.

CONTRE LA MONTRE
En mode cuisine, vous choisissez : Défi décompte le temps imparti, Entraînement lance le chronomètre à 0:00, Détendu vous guide dans les étapes sans aucune horloge. Ou sans temps imparti : les étapes dans l’ordre, sans pression. Vous voyez ce que vous avez en main, ce qui suit et ce qui se fait tout seul ; cochez chaque étape et le reste est replanifié aussitôt. Notifications, alarme pour casseroles et four et temps restant sur l’écran verrouillé.

LES MAINS LIBRES
CookPlanner lit chaque étape à voix haute avec ses ingrédients. Avec les commandes vocales, vous dites « C’est fait », « C’est parti », « Et après » ou « Combien de temps » sans toucher l’écran les mains mouillées ; la parole est reconnue sur l’appareil. Siri répond à « Combien de temps dans CookPlanner » même iPhone verrouillé.

UN MENU EN PLUSIEURS PLATS
Composez jusqu’à huit services à partir de vos recettes – ou de leurs composants – et fixez le nombre de minutes entre les services. CookPlanner planifie le menu d’un seul tenant : le plat principal cuit pendant que les invités mangent l’entrée. Ou activez « Je mange avec vous » : ce qui se conserve est fait avant, et vous êtes à table. Un menu enregistré se remanie.

LES COURSES
La liste de courses regroupe les ingrédients de tous les composants et les trie par rayon. Cochez ce que vous avez déjà et partagez le reste, par exemple vers Rappels.

APPRENDRE DE CHAQUE CUISSON
Chaque passage est relevé au chronomètre. Donnez des étoiles, écrivez une note, prenez une photo – et reprenez si vous voulez les durées mesurées pour que le prochain plan soit encore plus juste. Historique avec galerie, palmarès et statistiques. En fin d’année, le livre de l’année en cuisine imprime votre année en PDF : chiffres, photos par mois, plats préférés et ce que l’horloge vous a appris.

VOS PLATS
Recherche, collections et filtres comme « Sans four », « Végan » ou « De saison » ; cinq plats et un menu de fête en cinq services servent d’exemples. Vos plats et vos réglages se synchronisent via iCloud entre iPhone et iPad ; le fichier de sauvegarde garde aussi les comptes rendus et les photos. Raccourcis, Spotlight et raccourcis clavier sur l’iPad. Sans compte, sans publicité. Pour l’analyse, seul le texte de la recette part vers un service de Google ; les photos sont lues sur l’appareil.

COOKPLANNER PRO
Tout ce qu’il faut pour planifier et cuisiner contre la montre reste gratuit : plats, plan, mode cuisine avec alarmes, liste de courses, historique et synchronisation iCloud. CookPlanner Pro est un achat unique, sans abonnement, et ajoute : les menus en plusieurs plats, la lecture à voix haute et les commandes vocales, le livre de l’année, les statistiques, vos propres collections, le plan en PDF, la reprise des durées mesurées, les valeurs nutritionnelles, « Je mange avec vous » et plus d’analyses de recettes par mois.

CookPlanner vient du développeur de BakePlanner et utilise le même planificateur – ici contre la montre.

---

## Schlüsselwörter (≤ 100 Zeichen, Kommas ohne Leerzeichen)

| Sprache | Schlüsselwörter | Zeichen |
|---|---|---|
| Deutsch | `Kochen,Rezept,Timer,Zeitplan,Menü,Küche,Gericht,Herd,Ofen,Stoppuhr,Einkaufsliste,Wettkochen,vegan` | 97 |
| English | `cooking,recipe,timer,schedule,menu,kitchen,planner,dish,oven,stopwatch,shopping list,meal prep,vegan` | 100 |
| Français | `cuisine,recette,minuteur,planning,menu,plat,four,chronomètre,liste de courses,compte à rebours,repas` | 100 |

## Neuerungen

Ab Version 1.1 stehen die Texte je Version in eigenen Dateien: [Neuerungen-1.1.md](Neuerungen-1.1.md) (vorher [Neuerungen-1.0.1.md](Neuerungen-1.0.1.md)). Version 1.0:


- DE: `Erste Version: Gerichte von Hand, aus Text, Fotos oder Webseiten; Plan mit Zeitachse und Urteil; Menüs aus mehreren Gängen; Kochmodus als Challenge, Training oder Entspannt mit Wecker, Vorlesen und Sprachbefehlen; Einkaufsliste; Verlauf mit Fotos und Kochjahr-Buch; Siri; iCloud-Abgleich.`
- EN: `First version: dishes by hand, from text, photos or web pages; a plan with timeline and verdict; menus of several courses; cook mode as Challenge, Practice or Relaxed with alarms, read-aloud and voice commands; shopping list; history with photos and a cooking yearbook; Siri; iCloud sync.`
- FR: `Première version : plats à la main, depuis un texte, des photos ou une page web ; plan avec chronologie et verdict ; menus en plusieurs plats ; mode cuisine en Défi, Entraînement ou Détendu avec alarmes, lecture à voix haute et commandes vocales ; liste de courses ; historique avec photos et livre de l’année ; Siri ; synchronisation iCloud.`

## In-App-Kauf „CookPlanner Pro“

Nicht verbrauchbar, Produkt-ID `de.hpm64625.CookPlanner.pro`, Referenzname `CookPlanner Pro`, Familienfreigabe an. Anzeigename ≤ 30, Beschreibung ≤ 45 Zeichen.

| Sprache | Anzeigename | Beschreibung | Zeichen |
|---|---|---|---|
| Deutsch | `CookPlanner Pro` | `Menüs, Vorlesen, Kochjahr-Buch und mehr` | 39 |
| English | `CookPlanner Pro` | `Menus, read aloud, yearbook and more` | 36 |
| Français | `CookPlanner Pro` | `Menus, lecture à voix haute, livre et plus` | 42 |

Prüf-Bildschirmfoto: die Kaufseite mit **allen** Pro-Funktionen, liegt bereit als `docs/cookplanner/appstore/1.0/ipad-13/de/roh/90-pro-kaufseite.png` (2064 × 2752, iPad Pro 13 Zoll iOS 27.3, Statusleiste 9:41) – auf dem iPhone passen die acht Funktionen und der Kaufknopf nicht auf einen Bildschirm. Neu aufnehmen: Debug-Build im iPad-Simulator mit `-CookProPaywall 1 -CookProDisplayPrice "4,99 €" -AppleLanguages (de) -AppleLocale de_DE`; das Debug-Argument geht dem Preis des App Store vor (der Simulator lädt das Produkt sonst gar nicht oder in US-Dollar) und lässt den Knopf aktiv. Preis in App Store Connect: 4,99 € für Deutschland (Basisland; die USA bekommen 3,99 $), auch in `CookPlanner/CookPlanner.storekit`.

## Hinweise für die Prüfung

---

No account is needed; everything can be tested without signing in. The app signs in anonymously with Firebase only for the cloud analysis, to rate-limit it.

To see the core feature: on the "Gerichte" (Dishes) tab open one of the example dishes under "Beispiele" → the plan shows whether the dish fits 35 minutes, the timeline per component and the ingredients → "Kochen starten" → choose "Challenge" (countdown) or "Training" (stopwatch) → "Start". The cook mode lists what is in your hands now, what comes next and what runs on its own; tick off a step with the checkmark and the rest is replanned. Allow notifications, alarms and Live Activities when asked: a notification announces each step, an alarm rings when a pot or the oven is done, the lock screen shows the remaining time. "Beenden" → "Beenden und Protokoll sichern" keeps the run in the "Gekocht" (Cooked) tab. A third mode, "Entspannt" (Relaxed), cooks without any clock.

Hands free: in cook mode, "Vorlesen" (Read aloud) speaks each step; "Sprachbefehle" (Voice commands) asks for the microphone and speech recognition and then listens for "Erledigt"/"Done", "Was kommt"/"What's next" or "Wie lange"/"How long". Recognition runs on the device with Apple's SpeechTranscriber; no audio is stored or sent anywhere. Siri: "How long in CookPlanner" or "Step done in CookPlanner" during a cook, also from the lock screen.

Menu: the last example, "Festliches Menü in fünf Gängen" (festive five-course menu), shows a finished menu. "+" → "Menü zusammenstellen" (Compose a menu) builds one: pick example dishes or single components ("Komponente hinzufügen") per course; the result is one plan with all courses. On a saved menu of your own (e.g. the example taken with "Als Vorlage übernehmen"), "Bearbeiten" → "Gänge bearbeiten" reopens it in the composer. On a menu's plan, the switch "Ich esse mit" (I eat along) plans it for a cook who sits at the table: everything that keeps is done before the first course, and the card "Am Tisch" (At the table) lists what is left between the courses; in the editor, each step's "Zeitpunkt" (Timing) can be set to "Kurz vor dem Servieren" (Right before serving). Cooking yearbook: "Gekocht" tab → "+" → "Kochjahr-Buch" makes a PDF of the year (needs at least one cooked entry; "Gekocht eintragen" adds one by hand).

Import: "+" → "Aus Text importieren" (paste any recipe text), "Aus Fotos importieren" (scan a cookbook page; the text is recognised on the device) or "Aus Webseite importieren" (any recipe page). Only the recipe text is sent to our Cloud Function (Google Gemini) for structuring; the result opens in an editor and is saved only with "Sichern". The share extension does the same from Safari's share sheet.

CookPlanner Pro (one-time, non-consumable "de.hpm64625.CookPlanner.pro"): Settings (gear icon) → "CookPlanner Pro" shows the purchase with "Pro freischalten" (Unlock Pro), "Käufe wiederherstellen" (Restore purchases) and "Code einlösen" (Redeem code, Apple's offer code sheet). Without Pro, these show the purchase sheet instead: "Menü zusammenstellen", the "Vorlesen"/"Sprachbefehle" buttons in cook mode, "Kochjahr-Buch", the statistics view of the "Gekocht" tab, saving a collection, the printer button, "Gemessene Zeiten … übernehmen", the nutrition button ("Nährwerte") and the switch "Ich esse mit" on a plan. Everything else, including the complete cook mode with alarms, is free.

Shopping list: on a dish's plan, the cart button. Settings (gear icon): "Zeitbudget verwalten" (Manage a time budget; off = no minutes or verdicts, cooking always relaxed), time budget, burners and ovens, alarms, iCloud sync status, backup.

---

## Rückfrage der Prüfung vom 10.12.2026 (Guideline 2.1, Information Needed)

Dieselbe Rückfrage wie bei CremePlanner. Antwort mit Video im Nachrichtenverlauf (App Store Connect → CookPlanner → App-Prüfung → iOS-Übermittlung), derselbe Text in **App-Prüfung → Hinweise** (ersetzt den Abschnitt oben), Video auch unter **Anhang**. **Erst nach dem neuen Build mit den eigenen Beispielgerichten (10.12.2026) absenden**: Der eingereichte Build 1.0 (1) zeigt noch die drei Gerichte aus der Kochsendung; die Antwort beschreibt den neuen Stand. Vorher prüfen, dass der In-App-Kauf **CookPlanner Pro** der Version 1.0 zugeordnet ist (Versionsseite → „In-App-Käufe und Abonnements“), sonst lehnt Apple nach 3.1.1 ab.

Build für die Prüfung: in Xcode mit **Distribute App → App Store Connect** hochladen, nicht mit „TestFlight Internal Only“ – solche Builds tragen in TestFlight die Zeile „Interne“ und sind in der Build-Auswahl der Version ausgegraut (Build 3 am 10.12.2026, eingereicht wurde Build 4). Die Antwort unten ist auf unter 4000 Zeichen gekürzt (Grenze von App Store Connect).

### Bildschirmaufnahme (physisches iPhone, aktuelles iOS, 2–3 Minuten)

App vorher beenden, Aufnahme aus dem Kontrollzentrum starten, dann:

1. CookPlanner vom Home-Bildschirm öffnen.
2. Tab **Gerichte** → unter „Beispiele“ ein Gericht → Plan mit Urteil, Zeitachse, Zutaten.
3. **Kochen starten** → **Challenge** → **Start**; zwei Schritte abhaken (Neuplanung sichtbar), kurz den Sperrbildschirm mit der Live-Aktivität zeigen, zurück, **Beenden** → **Beenden und Protokoll sichern**.
4. Tab **Gekocht**: der neue Eintrag.
5. **+** → **Aus Text importieren**, den Beispieltext unten einsetzen, Analyse abwarten, **Sichern**.
6. Einstellungen (Regler-Symbol) → **CookPlanner Pro**: die Kaufseite mit Preis, **Käufe wiederherstellen**; den Kauf in der Sandbox oder mit einem Angebotscode abschließen und danach eine Pro-Funktion öffnen (z. B. **+** → **Menü zusammenstellen**). Ohne Sandbox-Konto reicht die Kaufseite und das Sperrblatt einer Pro-Funktion.
7. Aufnahme stoppen; zu groß → auf dem Mac `avconvert --preset Preset1280x720` (siehe CremePlanner).

### Antwort an App Review

---

Thank you for reviewing CookPlanner. Here are the answers you asked for.

1. Screen recording: attached, made on an iPhone with the current iOS, starting with the app launch. It shows an example dish's plan, cooking it against the clock with step notifications and the Live Activity, the saved cooking record, the text import, and the CookPlanner Pro purchase sheet with a Pro feature. The app has no account registration or login and no content shared with other people, so these flows do not exist.

2. Purpose and audience: CookPlanner is for home cooks who prepare a dish of several components (meat, sauce, side) alone and want everything ready at the same time, for example within 35 minutes or by a set serving time. It breaks the dish into work steps, plans them around the cook's hands, the burners and the oven, says whether the dish fits the time and why not, and guides through the cooking step by step with notifications, alarms and the remaining time on the lock screen.

3. Setup and main features: no sign-in, credentials or sample files are needed. Three example dishes are included: "Gerichte" (Dishes) tab → "Beispiele" → open a dish → "Kochen starten" → "Challenge" (countdown), "Training" (stopwatch) or "Entspannt" (no clock) → "Start". Tick off a step and the rest is replanned. Allow notifications, alarms and Live Activities when asked. "Beenden" → "Beenden und Protokoll sichern" keeps the run in the "Gekocht" (Cooked) tab. Import: "+" → "Aus Text importieren", paste a recipe, for example:

Spaghetti mit Tomatensauce und Salat (2 Personen)
200 g Spaghetti, 1 Dose Tomaten, 1 Zwiebel, 1 Knoblauchzehe, 2 EL Olivenöl, 1 Kopfsalat, 1 EL Essig.
Wasser aufkochen, Spaghetti 10 Minuten kochen. Zwiebel und Knoblauch hacken, in Öl 3 Minuten anschwitzen, Tomaten zugeben und 15 Minuten köcheln lassen. Salat waschen, schneiden und mit Essig und Öl anmachen.

Photo and web import work the same way; the share extension does it from Safari.

4. External services: Firebase (Google): anonymous Authentication (to rate-limit requests), App Check with App Attest, a Cloud Function in europe-west1 that calls Google Gemini via Vertex AI in the EU to structure the recipe text (only text is sent; photos are read on the device), and one Firestore document with the settings for CookPlanner Pro. Apple: StoreKit, iCloud/CloudKit (the user's private database), ActivityKit, AlarmKit, local notifications, on-device Speech and Vision, Spotlight, Siri/App Intents, widgets. No analytics, no advertising, no third-party payments.

5. Regional differences: none. The app works the same everywhere, in German, English and French; only the price of CookPlanner Pro follows Apple's price tiers.

6. Regulated industry or protected material: not applicable. The three example dishes (spaghetti with tomato sauce and salad, chicken breast with roast vegetables, salmon with rosemary potatoes) are everyday dishes written by us; all texts and pictures are our own. Further recipes are what the user types or imports.

7. In-App Purchase: one non-consumable, "CookPlanner Pro" (de.hpm64625.CookPlanner.pro), a one-time purchase. It unlocks menus of several dishes, reading aloud and voice commands in cook mode, the yearbook PDF, statistics, saved collections, printing a plan and taking over measured times. Settings (slider icon) → "CookPlanner Pro" offers "Pro freischalten" (Unlock), "Käufe wiederherstellen" (Restore) and "Code einlösen" (Redeem code). Planning and the complete cook mode with notifications and alarms stay free.

---

## Bildschirmfotos

Seit 26.11.2026 mit Überschrift wie bei BakePlanner, seit 29.11.2026 mit dem Küchenfoto hinter den Bildschirmen: Die Rohbilder liegen je Gerät in `…/de/roh/`, darüber setzt `scripts/bakeplanner/appstore-captions.swift` Überschrift und Unterzeile aus `docs/cookplanner/appstore/captions.json` (gleiche Farben und Schrift wie CookPlanner). Pro-Motive tragen eine **„PRO“-Marke** über der Überschrift (Liste `pro`: **06 Statistik**, **07 Menü**); der Kochmodus (04) bleibt ohne, weil er frei ist. Neu zusammensetzen:

```
for d in iphone-6.9 ipad-13 iphone-duo-inner; do for l in de en fr; do swift scripts/bakeplanner/appstore-captions.swift docs/cookplanner/appstore/captions.json $l docs/cookplanner/appstore/1.0/$d/$l/roh docs/cookplanner/appstore/1.0/$d/$l; done; done
```

Seit 09.12.2026 auch auf Englisch und Französisch (`…/<gerät>/en/` und `…/fr/`), mit den Beispielgerichten in der Sprache der App (`KitchenSampleDishTranslations.swift` im Paket; die App zeigt die Beispiele seitdem auch Nutzern auf Englisch und Französisch). Die Rohbilder eines Geräts in einer Sprache nimmt `scripts/cookplanner/appstore-screenshots.sh <udid> <gerätordner> <de|en|fr> [duo]` auf (Debug-Build in `/tmp/cp-dd`, App wird neu installiert, damit die Statistik-Demo leer beginnt; Englisch mit `en_US`, Französisch mit `fr_FR`). Auf dem iPad zeigt die Statusleiste das Datum in der **Systemsprache** des Simulators: vor dem Lauf `xcrun simctl spawn <udid> defaults write -g AppleLanguages -array en` (und `AppleLocale en_US`), Simulator neu starten, danach wieder auf `de`/`de_DE` stellen.

Rohbilder: Aufgenommen im Simulator (iPhone 17 Pro – laut BakePlanners Erfahrung nimmt App Store Connect die Maße der *Max*-Modelle nicht an –, iPad Pro 13 Zoll und iPhone Duo aufgeklappt, alle iOS 27.3) mit Statusleiste 9:41, Zeitbudget 35 Minuten (seit 10.12.2026; vorher 45) und den Debug-Startargumenten: ohne Argument die Gerichteliste, `-PlanSample 1` der Plan, `-TimelineSample 1 -TimelineNow 13.5` die Zeitachse, `-CookSample 1 -CookElapsed 200 -settings.clockMode challenge` der laufende Kochmodus, `-ShoppingSample 1` die Einkaufsliste, `-HistoryDemo statistics` die Statistik, `-PlanSample 5 -settings.budgetMinutes 120` der Plan des Beispielmenüs in fünf Gängen (seit 27.12.2026; vorher `-MenuSample 1`, ein Menü aus zwei Beispielen; das Budget-Argument muss **vor** dem allgemeinen stehen oder es ersetzen, sonst gewinnt das spätere); dazu `-CookProPurchased 1` (Pro gekauft, sonst sind Statistik und Menü gesperrt) und `-settings.budgetMinutes 35 -AppleLanguages (de) -AppleLocale de_DE`. Die aufgeklappte Duo: `hinge -d <udid> open`, dann `hinge -d <udid> orient landscape-left` (Innendisplay hochkant), App mit dem Argument starten und `xcrun simctl io <udid> screenshot --display 3` – Berührungen erreichen das Innendisplay im Simulator nicht, die Startargumente brauchen keine. **Stolperstein:** Der erste Start nach `simctl install` ist langsam und übernimmt die Startargumente nicht zuverlässig (leerer Kochmodus, Liste mit 35 statt 45 Minuten) – vorher einmal ohne Bild starten und 10 Sekunden warten.

## Version 1.2 veröffentlichen (01.01.2027)

Build **1.2 (10)**, hochgeladen am 01.01.2027 mit `xcodebuild -exportArchive` (Methode „app-store-connect“, Ziel „upload“). 1.1 war schon freigegeben und nimmt keine Builds mehr an. In App Store Connect → CookPlanner → iOS-App eine neue Version **1.2** anlegen:

1. **Build:** 1.2 (10) wählen.
2. **Neuerungen in dieser Version:** je Sprache den Text aus [Neuerungen-1.2.md](Neuerungen-1.2.md) einfügen.
3. **Beschreibung, Schlüsselwörter, Werbetext, Prüfhinweise:** unverändert aus 1.1 übernehmen.
4. **Bildschirmfotos:** dürfen bleiben; das Kochmodus-Bild zeigt die Komponente noch unter dem Schritt.
5. **Zur Prüfung hinzufügen** → **Zur Prüfung übermitteln** (nur die Version, 1 Element).

## Version 1.1 veröffentlichen (27.12.2026)

Build **1.1 (9)** mit „Ich esse mit“ (#429), hochgeladen mit `xcodebuild -exportArchive` (Methode „app-store-connect“, Ziel „upload“) – wie „Distribute App → App Store Connect“, also auswählbar für die Prüfung. 1.1 (7) und 1.1 (8) wurden nie eingereicht; 1.1 (8) vom 27.12. hat „Ich esse mit“ noch nicht. CookPlanner Pro ist seit 1.0 freigegeben, die Einsendung braucht diesmal **nur die Version** (1 Element).

Vorher (empfohlen, nicht zwingend): Functions deployen (`cd functions && npm run deploy`), damit die Analyse neuer Rezepte „Kurz vor dem Servieren“ vorschlägt. Ohne Deploy funktioniert alles, die App leitet es dann aus dem Ablauf ab.

In App Store Connect → CookPlanner → iOS-App → Version **1.1**:

1. **Build:** 1.1 (9) wählen (statt 1.1 (8), sobald er verarbeitet ist).
2. **Neuerungen in dieser Version:** je Sprache den Text aus [Neuerungen-1.1.md](Neuerungen-1.1.md) (Deutsch, Englisch, Französisch) einfügen.
3. **Beschreibung:** je Sprache neu aus dem Abschnitt „Beschreibung“ oben (geändert: Zeitbudget aus, Menüs aus Komponenten bis acht Gänge, umbaubar, Filter Vegetarisch/Vegan/Saisonal, fünf Beispiele und das Menü, Nährwerte und „Ich esse mit“ unter Pro).
4. **Schlüsselwörter:** Deutsch und Englisch um `vegan` ergänzt (Tabelle oben); Französisch unverändert.
5. **Werbetext, Name, Untertitel, URLs:** unverändert (der Werbetext lässt sich ohne Prüfung jederzeit ändern).
6. **Bildschirmfotos:** nur Bild **7 (Menü)** ersetzen – je Sprache und Gerät `07-menue.png` aus `docs/cookplanner/appstore/1.0/iphone-6.9/<de|en|fr>/`, `…/ipad-13/<sprache>/` und `…/iphone-duo-inner/<sprache>/` (neu: das festliche Menü in fünf Gängen, Überschrift „Ein Menü in bis zu acht Gängen“). Bilder 1–6 bleiben.
7. **App-Review-Informationen → Anmerkungen:** den Text aus „Hinweise für die Prüfung“ oben neu einfügen (Zahnrad statt Schieberegler, das Beispielmenü, „Gänge bearbeiten“, der Schalter „Zeitbudget verwalten“, Nährwerte unter Pro, seit 28.12. „Ich esse mit“).
8. **Freigabe der Version:** nach Wunsch „Manuell“ oder „Automatisch nach der Prüfung“.
9. **Zur Prüfung hinzufügen** → **Zur Prüfung übermitteln**.

Nach der Freigabe: Website (`cookplanner.html`) braucht nichts Neues; die Handbücher für 1.1 sind seit 27.12.2026 online.

## Offen

- CookPlanner Pro: In-App-Kauf anlegen und mit 1.0 einreichen, erst danach die Schalter setzen – Reihenfolge in [CookPlanner-Pro.md](CookPlanner-Pro.md).

- Webseiten `cookplanner.html` und `cookplanner-privacy.html` ins Website-Repository hochladen (Hans-Peter), dann die beiden URLs oben in App Store Connect eintragen.
- Screenshots hochladen (die zusammengesetzten, nicht `roh/`): `docs/cookplanner/appstore/1.0/iphone-6.9/de/` (1206 × 2622), `…/ipad-13/de/` (2064 × 2752) und `…/iphone-duo-inner/de/` (2007 × 2853, iPhone Duo aufgeklappt), je sieben Bilder (Gerichte, Plan, Zeitachse, Kochen mit Vorlesen und Sprachbefehlen, Einkauf, Statistik, Menü; neu aufgenommen am 29.11. mit dem Küchenfoto im Hintergrund); dasselbe für Englisch und Französisch aus `…/en/` und `…/fr/` (seit 09.12.2026). iPad bleibt unterstützt (Layout im Simulator geprüft, Hans-Peter nutzt die App auf dem iPad).
- Erster TestFlight-Build und echter Kochtest auf beiden Geräten (iCloud-Abgleich in Production, Wecker, Mitteilungen).

## Werbung (18.12.2026)

Kostenlose Werbung aus den eigenen Apps und der Website:

- **BakePlanner und CremePlanner, Einstellungen → „Weitere Apps“:** CookPlanner öffnet den App Store (`HelpLinks.cookPlannerAppStore`, Apple-ID 6837355964). Auf Android ist der Abschnitt da, aber ausgeblendet, bis CookPlanner öffentlich in Google Play steht: dann `HelpLinks.cookPlannerOnGooglePlay` auf `true` (Paket) und die Android-Apps neu bauen.
- **Bewertung:** CookPlanner bittet nach dem Kochen um eine Bewertung im App Store, wenn das Protokoll geschlossen wird – frühestens beim zweiten gekochten Gericht, nur bis zu Ende gekocht, nicht unter 4 Sternen, einmal je Version, höchstens alle 90 Tage (`KitchenReviewPrompt` im Paket). Ob das Blatt erscheint, entscheidet iOS (höchstens dreimal im Jahr). Android noch ohne (braucht Googles In-App-Review-Bibliothek und die App in Play).
- **Geteiltes:** Einkaufsliste (iPhone und Android), Gericht-Datei, Plan-PDF und Kochjahr-Buch enden mit „Geplant mit CookPlanner: <Website>“. Die Website-Seite führt zu beiden Läden, der Link passt also für jedes Telefon.
- **Website:** `cookplanner.html` mit Smart App Banner (`apple-itunes-app`), Knopf zum App Store, Google Play als „bald“ und Vorschau-Tags für geteilte Links; `index.html` mit „Weitere Apps“. **Erst hochladen, wenn CookPlanner im App Store freigegeben ist**, sonst führt der Knopf ins Leere. Mit der Veröffentlichung in Play den Hinweis „bald“ durch den Link ersetzen.

## Ablehnung vom 14.12.2026 (Guideline 2.1(b), In-App-Kauf nicht eingereicht)

Build 1.0 (4) wurde abgelehnt, weil CookPlanner Pro nicht mit der Version eingereicht war (die Einsendung vom 12.12. enthielt nur 1 Element, die App-Version; der Kauf stand zwar auf der Versionsseite, ging aber nicht mit). Lösung am 14.12.2026: Build-Nummer auf **5**, hochgeladen mit „Distribute App → App Store Connect“; die abgelehnte Einsendung **abgebrochen** („Übermittlung abbrechen“ ganz unten – einer abgelehnten Einsendung lassen sich keine Elemente hinzufügen), dann auf der Versionsseite „Zur Prüfung hinzufügen“ und auf der Seite des Kaufs ebenfalls „Zur Prüfung hinzufügen“ – beide landen im selben Übermittlungsentwurf, der **2 Elemente** zeigen muss –, dann „Zur Prüfung übermitteln“. Merkregel für den ersten Kauf einer App: vor dem Absenden prüfen, dass die Einsendung Version **und** Kauf enthält.
