# CremePlanner: Naturkosmetik selbst rühren

Stand 01.12.2026. Eine dritte App neben BakePlanner und CookPlanner für selbst gerührte Kosmetik (Cremes, Lotionen, Duschgel, Shampoo, Deo), vor allem nach Rezepten von Jean Pütz. Sie nutzt das Paket `BakePlannerCore` und die Bausteine von CookPlanner (SQLite-Datenschicht, Android über Skip Fuse). Noch nichts gebaut.

## Warum eine eigene App

- Anders als beim Brot gibt es keine Planung über Tage. Ein Ansatz dauert 15–60 Minuten. Wichtig sind Rezeptur, Mengen, Rohstoffe, Haltbarkeit und Protokoll.
- Rohstoffe, INCI-Namen, pH-Wert und Konservierung wären in einer Brot-App Fremdkörper.
- Für Deutsch gibt es kaum Apps; die DIY-Kosmetik-Gemeinde ist klein, aber treu (Pütz, Olionatura, Foren). Das passt zu einem Pro-Einmalkauf.

## Aufbau: eine eigene, dritte App (Entscheidung 01.12.2026)

Back-, Koch- und Kosmetikrezepte sollen nie in einer gemeinsamen Rezeptliste stehen (Hans-Peters Vorgabe). Möglich wären eine App mit Auswahl vorab oder drei Apps; gewählt sind **drei getrennte Apps**, wie schon bei BakePlanner und CookPlanner:

- BakePlanner hält seine Daten in Core Data mit CloudKit, CookPlanner in SQLite. Eine gemeinsame App müsste eines davon umziehen, mit Risiko für die Daten der bestehenden Nutzer.
- Jede App hat eigene Begriffe in Siri, Widgets, Store-Seite und Pro-Kauf; eine Brot-Nutzerin sieht keine Emulgatoren, ein Rührer keine Gare.
- Geteilt wird Code, nicht Daten: Rechenlogik und Bausteine liegen im Paket `BakePlannerCore` (Typen mit eigenem Präfix, wie `Kitchen…` für CookPlanner), die Datenschicht wie bei CookPlanner in einem eigenen SQLite-Paket.
- Rohstoffe, Rezepte, Chargen, Vorrat und Einkaufsliste der Kosmetik-App sind eigene Daten; nichts davon erscheint in BakePlanner oder CookPlanner und umgekehrt.

Das Datenmodell steht in `Datenmodell.md` im selben Ordner.

## Name, Symbol, Hintergrund

Name **CremePlanner** (02.12.2026; Arbeitstitel war CarePlanner, den Namen trägt im App Store schon eine App für Pflegekräfte). Umbenannt ist nur, was man sieht: Anzeigename, Texte, Dateiendung `.cremeplanner` (`.careplanner` öffnet weiter), Link `cremeplanner://`. Bundle-ID `de.hpm64625.CarePlanner`, iCloud-Container, Firebase-App, Ordner, Projekt und Typnamen behalten „CarePlanner“. Symbol und Hintergrundbild liegen schon im späteren App-Ordner `CarePlanner/CarePlanner/Assets.xcassets` und werden von Skripten erzeugt:

- `scripts/careplanner/careplanner-icon.swift` → `AppIcon.appiconset/icon.png`: im Stil der Familie (orangefarbenes Leuchten bis Schwarz, Licht von oben links): offener Porzellantiegel mit Cremehaube und Lavendel, als Abzeichen unten rechts ein Braunglas-Tropffläschchen (bei BakePlanner der Kalender, bei CookPlanner die Stoppuhr).
- `scripts/careplanner/careplanner-backdrop.swift` → `CareBackdrop.imageset`: Rührwerkstatt mit Fenster, Regal mit Braunglas-Flaschen, Lavendel, Tiegeln, Becherglas im Wasserbad; dunkle Fassung abends unter einer Lampe. Gezeichnet und vorab weichgezeichnet (1536 × 1024, Bildmitte bei etwa 60 % der Breite). Es lässt sich jederzeit durch ein Foto im Stil der Küche von CookPlanner ersetzen.

## Was geteilt wird

| Brot / Kochen | Kosmetik |
|---|---|
| Komponenten | Phasen bzw. Bausteine (Tensidphase, Duftmischung, Fettphase, Wirkstoffe) |
| Portionen, Bäckerprozente | Ansatzgröße skalieren, Umrechnung in Prozent |
| Varianten | „bei trockener Haut zusätzlich …“, Duftmischung A oder B |
| Vorrat mit Ablaufdatum | Rohstofflager (Öle werden ranzig, Konservierer und Wirkstoffe mit MHD) |
| Backhistorie | Chargenprotokoll: Datum, Menge, gemessener pH, haltbar bis, Notizen, Foto |
| Einkaufsliste, Sicherung, Web-/Text-/Foto-Import, Kochmodus | unverändert |

## Beispiel 1: mildes Duschgel (Jean Pütz)

Der Rezepttext gehört Pütz und bleibt außerhalb des Repositorys; hier steht nur die Struktur, die die App abbilden muss.

| Baustein | Zutat | Menge im Rezept | Hinweis |
|---|---|---|---|
| Basis | abgekochtes Wasser | 70 ml | leicht erwärmt |
| Basis | Betain | 35 ml | Tensid |
| Basis | Collagentensid | 25 ml | Tensid |
| Basis | D-Panthenol | 15 Tropfen | Wirkstoff |
| Basis | Tensoderm | 1–2 Messlöffel | Verdicker, im Wasserbad erwärmt, dickt verzögert nach |
| optional (trockene Haut) | Haarsoft | 1 TL | Rückfettung |
| optional (> 8 Wochen haltbar) | Euxyl | 14 Tropfen | Konservierer |
| Duft „Guten Morgen“ | Litsea cubeba 15, Lemongras 15, Orange 20, Pfefferminze 6 | Tropfen | Alternative zu „Guten Abend“ |
| Duft „Guten Abend“ | Mandarine 30, Lavendel 10 | Tropfen | |
| Einstellung | Zitronensäure | einige Tropfen | bis zum Ziel-pH |

Daraus folgt für die App:

1. **Mengen in Haushaltseinheiten.** Pütz rechnet in ml, Tropfen, Messlöffeln und Teelöffeln, nicht in Gramm oder Prozent. Die App muss diese Einheiten so erfassen, wie sie im Rezept stehen. Für Prozent, INCI-Reihenfolge und Grenzwerte braucht sie je Rohstoff eine Umrechnung (Dichte g/ml, Tropfen je ml; Öle etwa 20–25 Tropfen/ml, wässrige Stoffe weniger). Die Werte sind Schätzungen und müssen pro Rohstoff änderbar sein.
2. **Spannen und „nach Gefühl“.** „1–2 Messlöffel, lieber mit einem anfangen“ und „einige Tropfen bis pH passt“ sind Spannen mit Zielgröße (Konsistenz, pH), keine festen Mengen. Im Chargenprotokoll steht, was tatsächlich genommen wurde.
3. **Optionale Zutaten mit Bedingung.** Rückfettung bei trockener Haut, Konservierer nur bei längerer Haltbarkeit. Das ist mehr als eine Variante: Die Haltbarkeit der Charge hängt davon ab (ohne Konservierer etwa 8 Wochen laut Rezept).
4. **Wahlbausteine.** Zwei Duftmischungen, von denen eine genommen wird. Duftmischungen sind eigene, wiederverwendbare Bausteine, die in mehrere Rezepte passen.
5. **Handelsnamen statt INCI.** Betain, Collagentensid, Tensoderm, Haarsoft und Euxyl sind Handels- oder Shopnamen; welcher INCI-Name dahintersteht, hängt vom Produkt ab (Euxyl gibt es in mehreren Sorten). Die Rohstoffdatenbank ordnet einem Handelsnamen INCI-Namen zu, vom Nutzer bestätigt.
6. **Schritte ohne Uhrzeit, aber mit Temperatur und Reihenfolge.** „Wasser leicht erwärmen“, „der Reihe nach einrühren“, „kurz warten, noch einmal rühren“, „zum Schluss parfümieren“. Der Rührmodus zeigt Schritt für Schritt und hat bei Bedarf eine Stoppuhr; ein Zeitplan über Tage entfällt.
7. **Prüfungen, die die App rechnen kann.** Beispiel: rund 56 Tropfen ätherisches Öl auf gut 130 ml ergeben etwa 2 % Duftanteil; die App zeigt den Anteil und vergleicht mit einer Spanne aus der Rohstoffdatenbank. Ebenso Konservierer innerhalb der Einsatzkonzentration. Hinweise, keine Freigabe.

## Beispiele 2 und 3: Creme und Bodylotion mit Emulsan (Jean Pütz)

Beide Rezepte folgen demselben Muster: Eine **Fettphase auf Vorrat** wird einmal angesetzt, ein Teil davon mit Wasser im festen **Verhältnis** emulgiert, danach kommen Wirkstoffe und Konservierung dazu.

| | Creme (reife, trockene Haut) | Bodylotion mit Q10 |
|---|---|---|
| Fettphase | Emulsan 22 g, Sheabutter 10 g, Squalan 3 ml, Jojoba 9 ml, Weizenkeimöl 45 ml (≈ 84 g) | Emulsan 22 g, Fluidlecithin Super 5 ml, Mandelöl 50 ml, Argan 10 ml, Hagebuttenkern 10 ml (≈ 91 g) |
| Ansatz | 10 g Fettphase + 20 g Wasser (1:2) | 30 g Fettphase + 90 ml Wasser (1:3) |
| Wirkstoffe | je ½ ML Liposomen-Gel 20 %, D-Panthenol, Vitamin-E-Acetat, Glycerin, Sanddornkernöl | ½ ML Vitamin-E-Acetat, 2 ML Q10-Fluid, 2 ML Vitamin-A-C-E-Fluid, 4 ml Glycerin |
| Konservierung | 4 Tr. Biogard | 13 Tr. Biogard oder 11 ml Kosmetisches Basiswasser |
| Haltbarkeit | Euxyl 3 Monate, Alkohol 6–8 Wochen | Euxyl ca. 3 Monate, ohne 1 Woche im Kühlschrank, sonst einfrieren |
| Ergebnis laut Rezept | ca. 35 ml | 120 ml |

ML = Messlöffel = 2,5 ml (im Rezept angegeben).

Daraus folgt für die App, zusätzlich zu Beispiel 1:

8. **Halbfertigprodukte mit eigenem Vorrat.** Die Fettphase ist ein eigenes Rezept, wird einmal angesetzt (≈ 84–91 g) und hält im Kühlschrank ca. 1 Jahr; jede Creme nimmt 10 oder 30 g davon. Das ist dasselbe Muster wie das Anstellgut in BakePlanner: eine Charge im Vorrat mit Menge und Ablaufdatum, die beim Rühren abgebucht wird. Die App zeigt „Fettphase vom 3. Nov., noch 74 g, reicht für 7 Cremes“ und schlägt einen neuen Ansatz vor, wenn sie zur Neige geht. Die Haltbarkeit der Fettphase sollte nicht später liegen als die des empfindlichsten Öls (Weizenkeim- und Hagebuttenkernöl werden schnell ranzig).
9. **Rezept im Rezept für INCI und Prozent.** Damit die INCI-Liste der Creme stimmt, rechnet die App die Fettphase anteilig ein (10 g von 84 g). Beispiel Creme: Emulsan ≈ 26 % der Fettphase, in der fertigen Creme ≈ 2,6 g von ≈ 36 g, also gut 7 %.
10. **Verhältnis statt fester Menge.** „1:2“ oder „1:3“ beschreibt die Rezeptur, die Menge ergibt sich aus der gewünschten Ansatzgröße. Skalieren heißt: Zielmenge wählen, Fettphase und Wasser aus dem Verhältnis, Wirkstoffe und Konservierer anteilig. Die Konservierung ist in beiden Rezepten gleich dosiert (4 Tr. auf ≈ 36 g, 13 Tr. auf ≈ 135 g, jeweils etwa 1 Tropfen auf 9–10 g); die App kann die Tropfen beim Skalieren mitrechnen und runden.
11. **Gemischte Einheiten in einer Phase.** Emulsan und Sheabutter in g, Öle in ml. Für Summe, Verhältnis und INCI braucht jeder Rohstoff eine Dichte (Öle ≈ 0,91–0,93 g/ml).
12. **Austauschbare Konservierung mit eigener Haltbarkeit.** Biogard, Euxyl, Alkohol, Kosmetisches Basiswasser, keine (1 Woche Kühlschrank) oder Einfrieren. Die Wahl bestimmt das Haltbarkeitsdatum der Charge und das Etikett. Ein Platzhalter „Konservierung“ im Rezept mit Optionen trifft das besser als eine feste Zutat.
13. **Schritte mit Temperatur als Ziel.** „Bis 70 °C aufschmelzen“, „Wasser aufkochen und auf 70 °C abkühlen lassen“, „wenn **beide** 70 °C haben, Wasser in die Fettphase rühren“, „kalt rühren bis handwarm (30 °C)“, „dann Wirkstoffe“. Die Schritte enden mit einer Temperatur, nicht mit einer Zeit; zwei laufen parallel und werden zusammengeführt (wie im `KitchenScheduler`). Der Rührmodus fragt „70 °C erreicht?“ statt eine Uhr ablaufen zu lassen.
14. **Zutat in einem anderen Schritt als ihre Gruppe.** Q10 steht bei den Zusatzstoffen, gehört aber in die heiße Fettphase. Zutaten müssen einem Schritt zugeordnet werden können (in CookPlanner gibt es das schon als Schritt-Zutaten).
15. **Rezepte sind nicht immer stimmig.** Rezept 2 listet Biogard, die Zubereitung nennt Euxyl oder Alkohol; Rezept 3 schreibt erst 90 ml, dann 90 g Wasser, und spricht abwechselnd von Creme und Lotion; die errechneten Mengen (≈ 36 g und ≈ 135 g) weichen von den Angaben (35 ml, 120 ml) ab. Der Import soll solche Widersprüche markieren und nachfragen, statt einen Wert still zu wählen.

## Beispiele 4–6: Waschgel, Deoroller, Lippenpflegestift (Jean Pütz)

| | Waschgel / Handseife | Deoroller mit Natron | Lippenpflegestift |
|---|---|---|---|
| Typ | Tensidprodukt, lauwarm | Stärkegel, gekocht | wasserfrei, geschmolzen und gegossen |
| Zutaten | Wasser 100 ml, Sanfttensid 3 TL, Facetensid 40 ml, Collagentensid 26 ml, Fluidlecithin Super **oder** Haarsoft **oder** Pflanzenöl 4 ml, D-Panthenol 2 TL, Glycerin 4 ml, Tensoderm ca. 16 ml, Kalkex oder Zitronensaft ca. 40 Tr., evtl. Euxyl 19 Tr., Duft 20–40 Tr. | Wasser 37 ml, Basiswasser **oder** Weingeist 3 ml, Speisestärke 0,5–1 TL, Natron 1 TL, Duft ca. 10 Tr. | Jojoba- **oder** Avocadoöl 15 ml (6,5 ML), Bienenwachs 6 g (4 ML) **oder** Kakaobutter 3 g (3 ML) + Bienenwachs 3 g (2 ML), Sheabutter 2 g (1 ML), Alpha-Bisabolol 4 Tr., Vitamin-E-Acetat 4 Tr., evtl. 2–3 Tr. ätherisches Öl |
| Ergebnis | ≈ 215 ml (errechnet) | ≈ 40 ml | ca. 5 Stifte |
| Zielwerte | pH 5,5–6 | – (Natron ist basisch, ein pH-Ziel von 5,5 passt hier nicht) | Härte über den Wachsanteil (≈ 29 % Wachs) |
| Haltbarkeit | ohne Lecithin unkonserviert ca. 2 Monate, mit Lecithin empfindlicher → Euxyl 1 Tr. je 10 ml | nicht angegeben | durch Vitamin E vor Ranzigwerden geschützt, nicht angegeben |

Daraus folgt für die App, zusätzlich zu den Beispielen 1–3:

16. **Keine Laugenseife nötig.** Die „Seife“ ist ein Tensid-Waschgel; ein Laugenrechner (Verseifungszahlen, Überfettung) gehört nicht in die erste Version.
17. **Produkttypen als Vorlagen.** Vier Typen decken alle sechs Rezepte ab: Tensidprodukt (lauwarm rühren, verdicken, pH 5,5–6), Emulsion (beide Phasen auf 70 °C, kalt rühren, Wirkstoffe bei 30 °C), Gel (Verdicker aufkochen, abkühlen), wasserfrei (schmelzen, gießen, härten, keine Konservierung). Der Typ bringt Standardschritte, Ziel-pH (oder keinen), ob konserviert werden muss und eine vorsichtige Standard-Haltbarkeit mit, wenn das Rezept keine nennt.
18. **Dosierregeln für Konservierer.** „1 Tr. Euxyl je 10 ml“ ist eine Regel, keine feste Menge. Bei ≈ 215 ml ergäbe sie ≈ 22 Tropfen, das Rezept nennt 19; die App rechnet nach der Regel und zeigt die Abweichung.
19. **Haltbarkeit hängt von der gewählten Zutat ab.** Mit Fluidlecithin ist das Waschgel empfindlicher als mit Haarsoft oder Pflanzenöl. Rohstoffe tragen ein Merkmal „macht anfälliger“; wählt man so einen ohne Konservierung, weist die App darauf hin.
20. **Alternativen auf zwei Ebenen.** Eine Zutat gegen eine andere (Jojoba oder Avocado) und eine Zutat gegen eine **Gruppe** (6 g Bienenwachs oder 3 g Kakaobutter + 3 g Bienenwachs).
21. **Abmessen statt Wiegen.** Der Lippenstift nennt beides, g und ML, mit dem Hinweis „abmessen ohne abwiegen“. Für feste Rohstoffe (Wachspastillen, Butter) braucht die Rohstoffdatenbank daher eine **Schüttdichte** neben der Dichte der Flüssigkeit: 4 ML Bienenwachs = 10 ml = 6 g, also ≈ 0,6 g/ml. Die App zeigt Mengen in der Einheit, in der Hans-Peter abmisst (ML, TL, Tropfen), und rechnet intern in Gramm.
22. **Stückzahl als Ansatzgröße.** „Für ca. 5 Stifte“ entspricht den Portionen in BakePlanner: 5 → 10 Stifte verdoppelt alles. Eine Hülse fasst ≈ 4,5–5 g.
23. **Rührmodus mit Abhilfe.** „Zu dick → etwas Wasser; bleibt zu flüssig → pH prüfen, etwas Zitrone, dann noch etwas Tensoderm.“ Das passt als „Was tun, wenn …“ an den Schritt oder an den Rohstoff.
24. **Verarbeitungshinweise gehören zum Rohstoff.** „Tensoderm vorher im Wasserbad erwärmen, nach dem Einrühren ca. 2 Minuten quellen lassen, dann noch einmal rühren“ gilt für jedes Rezept mit Tensoderm. Der Hinweis steht einmal beim Rohstoff und erscheint in jedem Rezept, das ihn verwendet. Dazu Umbenennungen als Synonym (Rewoderm → Tensoderm), wie beim Vorrat in BakePlanner.
25. **Kurze Wartezeiten und lange Härtezeiten.** „2–3 Minuten quellen lassen“ ist ein Timer im Rührmodus; „einige Stunden im Kühlschrank durchhärten“ ist eine Erinnerung („Lippenstifte fertig um 18 Uhr“). Nur hier ist die Zeitplanung aus BakePlanner wirklich nützlich.
26. **Bemerkungen zum Ergebnis.** „Kamillenöl färbt den Balsam blau“, „Kakaobutter macht den Stift härter“: Hinweise beim Rohstoff, die bei der Wahl einer Alternative angezeigt werden.

## Funktionen für eine erste Version

- Rezepte mit Bausteinen, Mengen in Haushaltseinheiten und Gramm, Spannen, optionalen Zutaten und Wahlbausteinen
- Halbfertigprodukte (Fettphase) als eigene Rezepte mit Charge im Vorrat, Abbuchen und Nachansetzen
- Verhältnis-Rezepturen (Fettphase : Wasser) mit Zielmenge
- Konservierung als austauschbarer Platzhalter mit Haltbarkeit je Option
- Schritte mit Zieltemperatur, parallele Schritte mit Zusammenführung, Zutaten je Schritt
- Vier Produkttypen als Vorlagen (Tensidprodukt, Emulsion, Gel, wasserfrei) mit Standardschritten, Ziel-pH und Standard-Haltbarkeit
- Dosierregeln (z. B. Konservierer je 10 ml), Alternativen für einzelne Zutaten und für Zutatengruppen
- Anzeige in Abmess-Einheiten (ML = 2,5 ml, TL, Tropfen) mit Dichte und Schüttdichte je Rohstoff; Ansatzgröße auch als Stückzahl
- Rohstoff-Hinweise (Verarbeitung, Wirkung, „Was tun, wenn …“), Timer und Erinnerungen im Rührmodus
- Rohstoffdatenbank: Handelsname, INCI-Name(n), Dichte, Tropfen je ml, Einsatzspanne, Kategorie (Tensid, Öl, Emulgator, Verdicker, Konservierer, Duft, Wirkstoff)
- Ansatzrechner: Menge skalieren, Prozentrezeptur anzeigen
- INCI-Liste je Charge (absteigend nach Anteil, unter 1 % beliebig) und druckbares Etikett mit Name, Datum, haltbar bis
- Rohstofflager mit Ablaufdatum und Abbuchen beim Rühren, Einkaufsliste
- Chargenprotokoll mit tatsächlichen Mengen, pH, Haltbarkeit und Erinnerung vor Ablauf
- Import aus Text, Foto und Web (KI), für eigene Rezepte und Rezepte aus eigenen Büchern

Später: Allergene ätherischer Öle (Limonen, Linalool, Citral …) aus der Rohstoffdatenbank ins Etikett, HLB-Rechner für Emulsionen, Duftmischungen als eigene Bibliothek.

## Recht und Grenzen

- Für den Eigengebrauch unproblematisch. Wer Kosmetik verschenkt oder verkauft, braucht nach EU-Kosmetikverordnung 1223/2009 eine Sicherheitsbewertung und eine CPNP-Meldung. Die App bewertet keine Sicherheit; Grenzwerte sind Hinweise. Hinweis in der App und im Store-Text.
- Rezepte von Jean Pütz werden nicht als Beispieldaten mitgeliefert (Urheberrecht am Text). Beispielrezepte schreiben wir selbst; eine Kooperation wäre zu klären.
- Keine Heilversprechen in Store-Texten.

## Offene Fragen

- Name der App, eigene Bundle-ID und Firebase-App wie bei CookPlanner?
- Ist Thermometer-Anbindung (Bluetooth) interessant, oder reicht „70 °C erreicht?“ zum Antippen?

Geklärt (01.12.2026):

- Messlöffel = 2,5 ml (Pütz).
- Kosmetisches Basiswasser **ersetzt** einen Teil des Wassers (Bodylotion: 11 ml Basiswasser + 79 ml Wasser statt 90 ml Wasser). Eine Konservierungsoption kann also eine andere Zutat um ihre Menge verringern; Gesamtmenge und Verhältnis bleiben gleich.
- Ein geschätzter Wert für die Tropfengröße je Rohstoff genügt; kein Auswiegen.
- Hans-Peter rührt nur für den Eigengebrauch. Die App richtet sich ebenfalls an Hobby-Rührer: Etikett und INCI-Liste dienen der eigenen Übersicht, nicht dem Inverkehrbringen; Sicherheitsbewertung und CPNP bleiben außerhalb der App, ein Hinweis darauf reicht.
- Seife, Deo und Lippenbalsam als Beispiele 4–6 aufgenommen; die Seife ist ein Tensid-Waschgel, Laugenseife ist kein Thema.
