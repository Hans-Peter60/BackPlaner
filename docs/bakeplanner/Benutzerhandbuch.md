# BakePlanner – Benutzerhandbuch

Stand: 15.11.2026 · App-Version 2.4

---

## Inhalt

1. [Was BakePlanner macht](#1-was-bakeplanner-macht)
2. [Systemvoraussetzungen](#2-systemvoraussetzungen)
3. [Grundbegriffe](#3-grundbegriffe)
4. [Die Tab-Leiste](#4-die-tab-leiste)
5. [Rezept-Datenbank](#5-rezept-datenbank)
6. [Eigene Rezepte](#6-eigene-rezepte)
7. [Backanleitung und Erinnerungen](#7-backanleitung-und-erinnerungen)
8. [Neues Rezept anlegen](#8-neues-rezept-anlegen)
9. [Rezept bearbeiten](#9-rezept-bearbeiten)
10. [Geplante Schritte (Liste und Timeline)](#10-geplante-schritte-liste-und-timeline)
11. [Erinnerungen auf dem Sperrbildschirm](#11-erinnerungen-auf-dem-sperrbildschirm)
12. [Backhistorie](#12-backhistorie)
13. [Einkaufsliste](#13-einkaufsliste)
14. [Einstellungen](#14-einstellungen)
15. [Einheiten, Mengen und Portionsgrößen](#15-einheiten-mengen-und-portionsgrößen)
16. [Datenschutz, Moderation und Nutzungsbedingungen](#16-datenschutz-moderation-und-nutzungsbedingungen)
17. [Häufige Fragen und Fehlerbehebung](#17-häufige-fragen-und-fehlerbehebung)
18. [Bekannte Einschränkungen](#18-bekannte-einschränkungen)
19. [BakePlanner auf Android](#19-bakeplanner-auf-android)

---

## 1. Was BakePlanner macht

BakePlanner ist eine Backplanungs-App für Brot, Brötchen und Gebäck. Sie unterscheidet sich von einer reinen Rezept-Sammlung dadurch, dass sie **die Zeitplanung übernimmt**:

- Ein Rezept besteht nicht nur aus Zutaten, sondern aus **Verarbeitungsschritten mit Dauern**.
- Aus diesen Dauern berechnet die App die **Startzeit jedes einzelnen Schritts**.
- Du kannst rückwärts planen: „Das Brot soll um 18:00 Uhr fertig sein“ – die App sagt Dir, wann Du den Sauerteig ansetzen musst.
- Für jeden Schritt wird eine **lokale Erinnerung** gesetzt, inklusive automatisch eingefügtem Schritt „Backofen anstellen“ und „Backvorgang ist beendet“.

Dazu kommen: eine gemeinsame öffentliche Rezept-Datenbank, eigene Rezepte auf dem Gerät, Zutaten-Import aus Fotos und von Internetseiten, Einkaufslisten nach Regalen sortiert, eine Backhistorie mit Fotos und Messwerten, ein Anstellgut-Tagebuch für Deine Sauerteige mit Reifezeit-Schätzung, Rezept-Varianten mit Vergleich und Backergebnis, fünf Bäckerrechner (Teigtemperatur, Mehl ersetzen, Anstellgut-TA, Teigeinlage, Kühlgare), der Backmodus auf der Apple Watch, Widgets mit „Erledigt“ und „Verschieben“, eine On-Device-Übersetzung öffentlicher Rezepte mit einem Glossar der Bäckerbegriffe sowie Siri-Befehle für den nächsten Schritt und die Sauerteigfütterung (siehe [Kapitel 11](#11-erinnerungen-auf-dem-sperrbildschirm)).

### Schnellstart: In fünf Schritten zum ersten Backplan

1. Wähle im Tab **Rezepte** ein Rezept – oder lege mit **+** oben rechts ein eigenes an.
2. Tippe im Rezept auf **Planen**.
3. Wähle **Starten ab** oder **Fertig bis** und stelle Datum und Uhrzeit ein.
4. Prüfe die berechneten Beginnzeiten und tippe auf **Erinnerungen setzen**.
5. Öffne den Tab **Zeitleiste**, um alle Termine als Timeline oder Liste zu kontrollieren.

Für Erinnerungen muss BakePlanner Mitteilungen senden dürfen. Die ausführlichen Erklärungen findest Du in [Kapitel 7](#7-backanleitung-und-erinnerungen), [Kapitel 10](#10-geplante-schritte-liste-und-timeline) und [Kapitel 17](#17-häufige-fragen-und-fehlerbehebung).

---

## 2. Systemvoraussetzungen

| Punkt | Wert |
|-------|------|
| Geräte | iPhone (auch iPhone Duo, zugeklappt und aufgeklappt), iPad und Apple Watch (Backmodus, siehe Kapitel 10). Auf einem Mac mit Apple-Chip läuft die iPad-Fassung aus dem Mac App Store („Für iPad entwickelt“). Android-Telefone und -Tablets: siehe [Kapitel 19](#19-bakeplanner-auf-android) |
| Betriebssystem | iOS/iPadOS 26.0 oder neuer; watchOS 26 für die Uhr-App; macOS 26 für die Mac-Fassung; Android 9.0 oder neuer |
| Ausrichtung | iPhone: Hoch- und Querformat · iPad: alle Ausrichtungen |
| Sprachen | Deutsch, Englisch, Französisch (umschaltbar in den Einstellungen) |
| Darstellung | Hell- und Dunkelmodus, Dynamische Schriftgrößen |
| Internet | Für die öffentliche Rezept-Datenbank und die iCloud-Synchronisierung. Eigene Rezepte, Planung und Erinnerungen funktionieren auch vollständig offline; Änderungen werden später abgeglichen. |
| iCloud | Eigene Rezepte, geplante Schritte, Einkaufslisten, Backhistorien, Anstellgut-Tagebuch und Vorrat werden über iCloud zwischen allen Geräten mit demselben Apple-Account synchronisiert, sofern iCloud aktiviert ist; ebenso die Einstellungen, die gesicherten Sammlungen und die eigenen Einheiten (über den iCloud-Schlüsselspeicher, es gewinnt die letzte Änderung). Pro Gerät bleiben die Sprache, die Einwilligung zur Cloud-Analyse, die zuletzt gewählten Listenfilter sowie die Erinnerungen selbst. |
| Berechtigungen | Mitteilungen (für Erinnerungen), Fotomediathek und Kamera (für Rezeptbilder) |
| Anmeldung | Für das Backen, die eigenen Rezepte und die öffentliche Datenbank **nicht** nötig. Freiwillig ist die Anmeldung mit Apple: Mit ihr gilt die Autorschaft Deiner veröffentlichten Rezepte auf allen Deinen Geräten (siehe [Kapitel 14](#14-einstellungen)). |

Die App fragt die Erlaubnis für Mitteilungen beim ersten Start ab. Ohne diese Erlaubnis werden Backschritte weiterhin berechnet und in der Liste „Geplante Schritte“ angezeigt, es erscheinen aber **keine Erinnerungen**.

---

## 3. Grundbegriffe

Diese sechs Begriffe tauchen überall in der App auf:

**Rezept**
Die oberste Einheit: Name, Beschreibung, Bild, Bewertung, Tags, optionaler Link zur Quelle, Gesamtgewicht und Bearbeitungsdauer.

**Komponente**
Ein Teilansatz innerhalb eines Rezepts – zum Beispiel „Sauerteig“, „Vorteig“, „Hauptteig“, „Brühstück“. Jede Komponente hat eine Nummer (Sortierreihenfolge) und ihre eigene Zutatenliste. Das ist der Kern des Datenmodells: BakePlanner ist für mehrstufige Teigführungen gebaut.

**Zutat**
Gehört immer zu einer Komponente. Besteht aus Nummer, Menge, Einheit, Name und optional einem Bruch (Zähler/Nenner, in der App als **Z / N** bezeichnet).

**Verarbeitungsschritt**
Eine Arbeitsanweisung mit Schrittnummer und Dauer. Gespeichert wird die Dauer in Minuten; eingeben kannst Du sie auch in Stunden und Minuten („1:30“, „1h 30“, „1,5 h“), siehe [Kapitel 8](#8-neues-rezept-anlegen). Die Schrittnummer ist eine Dezimalzahl und hat eine besondere Bedeutung:

- **Ganze Zahlen (1, 2, 3 …) sind Hauptschritte.** Sie laufen zeitlich nacheinander.
- **Nachkommastellen (2.1, 2.2, 2.3) sind Parallelschritte innerhalb eines Hauptschritts.** Sie laufen gleichzeitig; für die Gesamtdauer zählt nur die *längste* Dauer der Gruppe. Schritte, die eine Komponente herstellen (Sauerteig, Vorteig, Quellstück …), starten dabei im Abstand von 5 Minuten nacheinander, in der Reihenfolge ihrer Schrittnummern: Niemand wiegt vier Vorstufen zur selben Minute ab, und die Erinnerungen kommen entsprechend versetzt. Alle anderen Parallelschritte enden gemeinsam mit ihrer Gruppe.

Beispiel: Wenn Du Sauerteig (12 h) und Brühstück (2 h) gleichzeitig ansetzt, gib beiden Schritt 1.1 und 1.2. Der nächste Hauptschritt 2 beginnt nach gut 12 Stunden, nicht nach 14.

**Portionsgröße**
Ein Skalierungsfaktor für alle Mengen: 0,5 / 1,0 / 1,5 / 2,0. **1,0 entspricht dem Rezept, wie es gespeichert ist.** 2,0 verdoppelt alle Mengen und das angezeigte Gesamtgewicht. Statt eines Faktors kannst Du ein **Teiggewicht** in Gramm eingeben oder es mit dem Waagen-Symbol daneben aus Deiner Form berechnen lassen (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)). Die Wahl gilt für das ganze geöffnete Rezept: Rezeptseite, Backanleitung und Einkaufsliste rechnen mit demselben Faktor (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)).

**Ablage**
Wo ein Rezept liegt. Es gibt zwei Möglichkeiten, und der Schalter **Veröffentlichen** beim Speichern entscheidet, wer das Rezept sehen kann:

| Ablage | Wer sieht es? | Wo liegt es? | Änderbar? |
|--------|---------------|--------------|-----------|
| **Nur auf dem Gerät** (Schalter aus) | nur Du | auf dem Gerät, gesichert über Deine iCloud | ja, jederzeit |
| **Öffentlich für alle** (Schalter an) | alle Nutzer der App | in der Rezept-Datenbank | ja, durch Dich als Autor |

Ein Rezept, das Du **nicht veröffentlichen darfst** – etwa aus einem Buch –, bleibt auf dem Gerät. Über iCloud ist es trotzdem auf allen Deinen Geräten vorhanden, und über **Mehr (⋯) → Rezepte exportieren** (siehe [Kapitel 14](#14-einstellungen)) lässt es sich als Datei exportieren.

---

## 4. Die Tab-Leiste

Nach dem Start öffnet sich die App im Tab **Rezepte**. Am unteren Rand liegt die Tab-Leiste mit den fünf Bereichen, die Du täglich brauchst; jeder Tab merkt sich, wo Du warst, wenn Du zu einem anderen wechselst:

![Rezeptliste von BakePlanner mit der Tab-Leiste am unteren Rand](images/hauptmenue.png)

*Der Tab „Rezepte“ ist der Ausgangspunkt: alle Rezepte, das Menü „Mehr“ mit Rechnern und Einstellungen, das „+“ für ein neues Rezept.*

| Tab | Zweck |
|-----|-------|
| **Rezepte** | Alle Rezepte in einer Liste: Deine eigenen auf dem Gerät, die von Dir veröffentlichten und die öffentlichen aller Nutzer – mit Filter-Chips **Lokal / Von mir veröffentlicht / Öffentlich** (siehe [Kapitel 5](#5-rezept-datenbank)) |
| **Einkaufslisten** | Alle angelegten Einkaufslisten |
| **Backhistorie** | Vergangene Backvorgänge mit Kommentaren und Fotos – als Liste, Galerie, Hit-Liste, Fotowolke oder Statistik |
| **Zeitleiste** | Alle geplanten Backschritte als Timeline oder Liste |
| **Vorrat** | Was Du zu Hause hast: Mehle, Saaten, Hefe mit Menge und Haltbarkeit (siehe [Kapitel 13](#13-einkaufsliste); Pro) |

Oben rechts im Tab **Rezepte** stehen drei Schaltflächen:

| Schaltfläche | Zweck |
|--------------|-------|
| **Filter** | Mindestbewertung, Varianten und die Facetten (Dauer, Tagesablauf, Triebmittel, Mehl, Teigausbeute, Ausstattung, Backhistorie) für die Liste |
| **Mehr (⋯)** | **Backtag planen**, **Rechner** – eine Seite mit den fünf Bäckerrechnern **Teigtemperatur** (Schüttwassertemperatur für eine gewünschte Teigtemperatur), **Mehl ersetzen** (Mehlsorte tauschen, Wasser anpassen), **Anstellgut-TA** (Anstellgut mit anderer Teigausbeute einsetzen, Wasser anpassen) **Teigeinlage** (Teiggewicht aus Kastenform oder Gärkörbchen) und **Kühlgare** (Kühlschrankgare auf eine andere Temperatur umrechnen), die Sicherung – **Rezepte importieren** (eine Sicherungsdatei oder ein einzeln exportiertes Rezept einlesen) und **Rezepte exportieren** (eigene Rezepte als Datei, alle oder eine Auswahl), siehe [Kapitel 14](#14-einstellungen) – sowie die **Einstellungen** (Sprache, Standardwerte, Backplanung, Konto) |
| **+** | **Neues Rezept anlegen** – von Grund auf oder aus Fotos, von einer Internetseite oder aus kopiertem Text importiert |

**Die Leiste „Als Nächstes“.** Sobald ein Backplan läuft, schwebt im Tab Rezepte über der Tab-Leiste eine Leiste mit dem Schritt, der als Nächstes ansteht: Schritttext, Rezeptname, Uhrzeit und ein Countdown in Minuten („in 42 Min.“). Die Rezeptzeilen scrollen darunter hindurch, die Leiste bleibt immer im Blick. Ist die Zeit eines Schritts gekommen, wechselt sie für eine Stunde auf **„Jetzt fällig“** mit der verstrichenen Zeit („seit 5 Min.“) – so lange, bis Du den Schritt in der Mitteilung als erledigt markierst oder der nächste Schritt fällig wird. Ein Tippen auf die Leiste wechselt zum Tab „Zeitleiste“. Ohne anstehenden Schritt bleibt sie verborgen.

Mit dem Zurück-Pfeil oben links kommst Du aus jedem geöffneten Bildschirm in seine Liste zurück. Was sich als Blatt über ein Rezept legt – die Backanleitung, die Einkaufsliste, das Bearbeiten –, schließt **Schließen** oben links oder ein Wischen nach unten.

### Auf dem iPad

Auf dem iPad liegt die Tab-Leiste oben in der Titelleiste und das Suchfeld darunter in voller Breite; Bewertungsfilter, **Mehr** und **+** stehen rechts wie auf dem iPhone (nur auf einem iPad bis 11 Zoll im Hochformat wandert der Bewertungsfilter ins Menü **Mehr**, weil die drei Knöpfe dort nicht neben die Tab-Leiste passen). Die App lässt sich in **mehreren Fenstern** nebeneinander öffnen (über die App-Übersicht oder ⌥⌘N), etwa das Rezept links und die Zeitleiste rechts.

Mit einer Tastatur gelten diese Kurzbefehle (⌘ gedrückt halten zeigt sie an):

| Kurzbefehl | Wirkung |
|---|---|
| ⌘1, ⌘2, ⌘3, ⌘4 | Tab Rezepte, Einkaufslisten, Backhistorie, Zeitleiste |
| ⌘N | Neues Rezept anlegen |
| ⇧⌘F | Rezept suchen |
| ⌘, | Einstellungen |
| ⌥⌘N | Neues Fenster |

---

## 5. Rezept-Datenbank

Die Rezept-Datenbank ist seit Version 2.0 **eine Liste für alle Rezepte**: die öffentlichen, die Du oder andere Nutzer geteilt haben, und Deine eigenen Rezepte auf dem Gerät (siehe [Kapitel 6](#6-eigene-rezepte)). Alphabetisch sortiert, mit drei Filter-Chips unter dem Suchfeld – **Lokal**, **Von mir veröffentlicht**, **Öffentlich** –, die sich einzeln ein- und ausschalten lassen und ihre Stellung behalten.

Vor jedem Namen steht ein Symbol für die Quelle: ein iPhone für Rezepte auf dem Gerät, ein Personen-Symbol für die von Dir veröffentlichten und ein Globus für die öffentlichen Rezepte der anderen Nutzer. Schaltest Du **Öffentlich** aus, bleibt neben Deinen lokalen Rezepten die Liste dessen, was Du selbst veröffentlicht hast.

![Liste der öffentlichen Rezepte mit Suche und Filter](images/oeffentliche-rezepte.png)

*In der Rezept-Datenbank kannst Du öffentliche Rezepte suchen und öffnen.*

### Suchen und filtern

- **Suchfeld** oben: durchsucht Rezeptnamen.
- **Suchbereich umschalten**: Unter dem Suchfeld kannst Du zwischen **Name** und **Tags** wählen. Bei „Tags“ wird in den Schlagworten gesucht (z. B. „Roggen“, „Vollkorn“, „Sauerteig“).
- **Filter-Chips** unter dem Suchfeld: **Lokal** (Rezepte auf dem Gerät), **Von mir veröffentlicht** (Deine eigenen Rezepte in der Datenbank) und **Öffentlich** (die Rezepte der anderen Nutzer). Jeder Chip schaltet seine Quelle einzeln ein oder aus; ein öffentliches Rezept gehört immer genau zu einem der beiden Cloud-Chips.
- **Sammlungen** in der zweiten Chip-Reihe: **Für morgen früh**, **Schnelles Brot**, **Reiner Sauerteig**, **Lange nicht gebacken** und **Lieblinge** – jede setzt eine fertige Kombination der Facetten (siehe unten). Ein zweiter Tipp hebt sie wieder auf.
- **Filter-Symbol** oben rechts: Mindestbewertung (Alle Bewertungen, 1–5 Sterne und mehr), Varianten und die Facetten. Ist ein Filter aktiv, wird das Symbol gefüllt dargestellt. In einem schmalen iPad-Fenster (Split View, aufgeklapptes iPhone Duo) steckt der Filter im Menü **Mehr (⋯)** als Untermenü **Rezepte filtern**.
- **Nach unten ziehen** aktualisiert die Liste aus der Cloud.

Steht „Keine Rezepte geladen“, bestand beim Start keine Internetverbindung – zieh die Liste einmal nach unten. Steht dort „Keine passenden Rezepte“, ist ein Filter aktiv.

### Ein öffentliches Rezept öffnen

Ein Rezept öffnet sich als **eine durchgehende Seite**: oben Bild, Name und Beschreibung, dann Portionsgröße und Teiggewicht, das Gewicht, **Rezept teilen** und die TA-Zeile, darunter drei Schaltflächen, dann Gesamtzutaten, Komponenten und die Verarbeitungsschritte mit ihrer Dauer – derselbe Aufbau wie bei einem eigenen Rezept (siehe [Kapitel 6](#6-eigene-rezepte)), nur ohne Bewertung, Backhistorie und Export.

- **Planen** – öffnet die Backanleitung mit Zeitplanung als Blatt über dem Rezept (siehe [Kapitel 7](#7-backanleitung-und-erinnerungen)). Die Zeitplanung wird erst berechnet, wenn Du das Blatt öffnest.
- **Einkaufsliste** – die Zutaten auf eine Einkaufsliste setzen (siehe [Kapitel 13](#13-einkaufsliste))
- **Als eigenes Rezept speichern** – eine Kopie auf Deinem Gerät anlegen (siehe unten)

### Rezept übersetzen

Standardmäßig übersetzt BakePlanner öffentliche Rezepte automatisch in Deine App-Sprache – **vollständig auf dem Gerät** (Apple Übersetzung) – und das betrifft Rezeptname, Beschreibung, Tags, Komponenten-, Zutatennamen und Schritttexte. Unter *Einstellungen → Übersetzung → Öffentliche Rezepte automatisch übersetzen* lässt sich das abschalten (siehe [Kapitel 14](#14-einstellungen)).

- **Eingeschaltet (Standard):** Die Rezept-Datenbank übersetzt Namen, Beschreibungen und Tags fremdsprachiger Rezepte bereits im Hintergrund, und beim Öffnen eines Rezepts übersetzt die App automatisch den Rest – Komponenten, Zutaten und Schritte –, falls dafür noch keine Übersetzung vorliegt. Liegt eine vor, erscheint sie sofort. Steht die App auf Deutsch, bleibt ein deutsches Rezept natürlich unverändert. Weil die Sprache damit schon feststeht, entfällt in diesem Modus das Globus-Symbol.
- **Ausgeschaltet:** Ein Rezept zeigt zunächst immer die Sprache, in der es geschrieben wurde. Oben rechts erscheint stattdessen das **Globus-Symbol**, über das Du selbst zwischen Deutsch, English und Français wählst. Ein Haken im Menü zeigt, welche Sprache gerade angezeigt wird; wähle sie erneut, um ohne Umweg zum Original zurückzukommen.

Hinweise:

- **Einheiten** übersetzt die Rezeptübersetzung nicht. Die App zeigt sie ohnehin in der eingestellten Sprache an (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)).
- Die erste Übersetzung einer Sprache dauert einen Moment (bei automatischer Übersetzung eine kurze Verzögerung, bei manueller eine Fortschrittsanzeige statt Globus). Danach ist sie zwischengespeichert und sofort verfügbar.
- Beim ersten Mal fragt iOS gegebenenfalls, ob die Sprachpakete für die Übersetzung geladen werden dürfen. Lehnst Du ab, bleiben Rezepte in ihrer Originalsprache; bei ausgeschalteter automatischer Übersetzung lässt sich das später über das Globus-Symbol nachholen.
- **Bäckerbegriffe übersetzt ein Glossar.** Wörter wie Brühstück, Quellstück, Kochstück, Anstellgut, Stockgare, Stückgare, Backstein oder Backstahl – auch in Zusammensetzungen wie Weizenanstellgut oder Roggensauerteig – gehen nicht durch die maschinelle Übersetzung, sondern werden mit dem Fachwort der Zielsprache eingesetzt (scald, soaker, sourdough starter, bulk fermentation, baking stone …). Eine ältere Übersetzung, in der ein solches Wort noch falsch stand, übersetzt die App beim Öffnen neu.
- **Das Original wird nie überschrieben.** Als Original gilt die Sprache, in der das Rezept geschrieben ist – nicht die Sprache, auf die Deine App eingestellt war. Die App liest das am Rezepttext ab, sodass ein französisches Rezept auch dann als französisches Original geführt wird, wenn es jemand in einer deutschsprachigen App eingegeben hat.

### Ein Rezept übernehmen

Auf der Rezeptseite gibt es die Schaltfläche **„Als eigenes Rezept speichern“**. Damit landet eine vollständige Kopie – samt Bild, Komponenten, Zutaten und Schritten – in „Eigene Rezepte“. Erst diese Kopie kannst Du bearbeiten. Gibt es schon eine Kopie, bleibt sie, wie sie ist – auch mit Deinen Änderungen und ihrer Backhistorie. Das öffentliche Rezept überschreibt sie nicht, auch nicht, wenn Du es erneut speicherst oder planst.

Die App bestätigt das mit **„Rezept wurde gespeichert“** und dem Hinweis, dass Du die Kopie bearbeiten kannst, ohne das öffentliche Rezept zu verändern. Schlägt das Speichern fehl, erscheint stattdessen eine Fehlermeldung – ein stilles Verschwinden gibt es nicht.

### Ein eigenes Rezept bearbeiten

Rezepte, die von *Deinem* Konto stammen, kannst Du direkt in der Rezept-Datenbank ändern: Menü **„…“** oben rechts → **„Rezept bearbeiten“**. Das Formular entspricht dem Erfassen eines Rezepts: Bild, Name, Beschreibung, Link, Tags, Komponenten mit Zutaten und Verarbeitungsschritte. Komponenten, Zutaten, Tags und Schritte lassen sich hinzufügen und löschen. **Speichern** schreibt die Änderungen in die Datenbank, **Abbrechen** verwirft sie; bis dahin bleibt das angezeigte Rezept unverändert.

Dabei gilt:

- Bearbeitet wird immer das **Original** in der Sprache, in der das Rezept geschrieben ist – auch wenn Du es gerade übersetzt ansiehst. Vorhandene Übersetzungen werden verworfen und beim nächsten Sprachwechsel neu erstellt.
- Startzeiten, Gesamtdauer und Gesamtgewicht berechnet die App beim Speichern neu.
- Ein neues Bild ersetzt das alte in der Datenbank.
- Die Fassung in „Eigene Rezepte“ auf dem Gerät ist davon nicht betroffen; sie bleibt ein eigenes Rezept.

Bei Rezepten anderer Autoren erscheint der Eintrag nicht – außer für Administratoren (siehe unten).

### Melden, blockieren, löschen

Über das **Menü „…“** oben rechts:

- **Rezept melden** – Du wählst einen Grund (anstößig/beleidigend, Spam, Urheberrechtsverletzung, Sonstiges). Die Meldung geht zur Prüfung an den Betreiber, und das Rezept wird **sofort für alle Nutzer** ausgeblendet, nicht erst nach der Prüfung. Sichtbar wird es nur wieder, wenn ein Administrator es freigibt.
- **Autor blockieren** – alle Rezepte dieses Autors verschwinden aus Deiner Liste. Das wirkt **nur auf Deinem Gerät**; andere Nutzer sehen sie weiter.
- **Rezept bearbeiten** – erscheint nur bei Rezepten, die von *Deinem* Konto stammen (siehe oben).
- **Mein Rezept löschen** – erscheint ebenfalls nur bei Deinen eigenen Rezepten. Das Rezept wird endgültig aus der Datenbank entfernt.


Die beiden unterscheiden sich also in der Reichweite: **Blockieren wirkt lokal, Melden wirkt für alle.** Beides lässt sich zurücknehmen – unter *Einstellungen → Moderation* (siehe [Kapitel 14](#14-einstellungen)).

### Administrator-Funktion

Bist Du als Administrator angemeldet (siehe [Kapitel 14](#14-einstellungen)), kannst Du jedes öffentliche Rezept entfernen – gedacht für die Moderation gemeldeter Inhalte. Dafür gibt es drei Wege: den Eintrag **„Rezept löschen (Admin)“** im ⋯-Menü des Rezepts, die gleichnamige Schaltfläche unten auf der Rezeptseite, und in der Rezept-Datenbank ein Wischen nach links über die Zeile. Jeder Weg fragt vor dem Löschen nach; in der Liste nennt die Rückfrage den Rezeptnamen. Mit dem Rezept verschwindet auch sein Bild aus dem Speicher. Über **„Rezept bearbeiten“** im selben Menü kannst Du ein öffentliches Rezept auch korrigieren – etwa einen Tippfehler oder eine falsche Mengenangabe –, ohne es zu löschen. Auf die Rezepte, die andere Nutzer auf ihren Geräten haben, hat ein Administrator keinen Zugriff; sie sind nicht geteilt und damit auch kein Fall für die Moderation.

**Gemeldete Rezepte** bleiben für Administratoren in der Liste sichtbar, während sie für alle anderen ausgeblendet sind. Unten auf der Rezeptseite steht dann „Dieses Rezept wurde gemeldet und ist für alle anderen Nutzer ausgeblendet.“ Ist die Meldung berechtigt, löschst Du das Rezept. Ist sie es nicht, macht **„Rezept wieder freigeben“** es sofort wieder für alle sichtbar.

---

## 6. Eigene Rezepte

Eigene Rezepte sind die Rezepte auf Deinem Gerät: selbst angelegte, importierte und aus der Datenbank übernommene. Du findest sie im Tab **Rezepte** mit dem Filter-Chip **Lokal** (siehe [Kapitel 5](#5-rezept-datenbank)); schaltest Du die Chips **Von mir veröffentlicht** und **Öffentlich** aus, bleibt die reine Liste Deiner eigenen Rezepte.

![Liste der eigenen Rezepte mit Bild, Name und Tags](images/eigene-rezepte.png)

Wo nur eigene Rezepte infrage kommen – in den leeren Ansichten von Einkaufsliste und Backhistorie –, öffnet **Eigene Rezepte öffnen** eine Liste nur dieser Rezepte. Solange sie leer ist, bietet sie die zwei Wege zum ersten Rezept direkt an: **Rezept-Datenbank öffnen** und **Neues Rezept anlegen**.

### Suchen und filtern

- **Suchfeld** mit Umschaltung **Name / Tags**.
- **Filter-Symbol** oben rechts: Mindestbewertung wählen (Alle Bewertungen, 1–5 Sterne und mehr), Varianten ein- oder ausblenden und die **Facetten** setzen. Ist ein Filter aktiv, wird das Symbol gefüllt dargestellt; **Filter zurücksetzen** hebt alle Facetten auf einmal auf. In einem schmalen iPad-Fenster (Split View, aufgeklapptes iPhone Duo) steckt der Filter im Menü **Mehr (⋯)** als Untermenü **Rezepte filtern**.

Die Suche ignoriert Groß- und Kleinschreibung und findet auch Wortteile: „roggen“ findet „Roggenbrot“, und bei Tags genügt ein Teil des Schlagworts. Suche, Bewertung und Facetten lassen sich kombinieren; es bleibt, was zu allem passt.

#### Facetten

Die App liest jedes Rezept aus seinen Zutaten und Schritten – Du musst nichts eintragen. Jede Facette hat ein Untermenü:

| Facette | Auswahl | Woher die App es weiß |
|---------|---------|-----------------------|
| **Dauer** | Unter 4 Stunden, 4 bis 12 Stunden, Über Nacht, Mehrtägig | Gesamtzeit der Schritte vom ersten bis zum letzten |
| **Tagesablauf** | Abends ansetzen, morgens backen; Morgens ansetzen, abends backen; Fertig in 2 Stunden | Liegt die letzte lange Ruhe (ab 6 Stunden, etwa die Gare im Kühlschrank) so, dass danach höchstens 3 Stunden bleiben, passt „Abends ansetzen, morgens backen“ – das Brot muss morgens nur noch geformt und gebacken werden. „Morgens ansetzen, abends backen“ sind Rezepte bis 10 Stunden ohne so lange Ruhe; „Fertig in 2 Stunden“ bis 2 Stunden. |
| **Triebmittel** | Reiner Sauerteig, Hefe, Sauerteig und Hefe | Zutaten und Komponentennamen: Sauerteig, Anstellgut, Levain, Lievito Madre, Hefe, Poolish, Biga … |
| **Mehl** | Überwiegend Weizen, Roggen, Dinkel oder Vollkorn | Die Mehlsorte mit dem größten Anteil; Vollkorn ab der Hälfte des Mehls |
| **Teigausbeute** | Fest (unter TA 165), Mittel (TA 165 bis 180), Weich (ab TA 180) | Die TA des ganzen Rezepts, siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen) |
| **Ausstattung** | Backstein, Kastenform, Gärkörbchen, Topf | Wortlaut der Schritte („im Topf backen“, „in die Kastenform“, „ins Gärkörbchen“, Vorheizen mit Stein) |
| **Backhistorie** | Nie gebacken, Lange nicht gebacken (über 90 Tage), Lieblinge (mindestens zweimal gebacken und 4 Sterne) | Deine Backhistorie – nur bei eigenen Rezepten |
| **Wenig Arbeit** | Schalter | Höchstens 30 Minuten Handarbeit, alles andere ist Ruhe und Ofen |

Die fünf **Sammlungen** sind nichts anderes als gesetzte Facetten: „Für morgen früh“ ist der Tagesablauf „Abends ansetzen, morgens backen“, „Schnelles Brot“ ist „Fertig in 2 Stunden“, „Reiner Sauerteig“ das Triebmittel, „Lange nicht gebacken“ und „Lieblinge“ die Backhistorie. Öffnest Du nach einem Chip das Filtermenü, siehst Du die Facette dort gesetzt und kannst weitere dazunehmen – dann ist der Chip nicht mehr markiert, weil die Auswahl jetzt mehr ist als die Sammlung.

**Eigene Sammlungen.** Eine Kombination, die Du öfter brauchst – etwa „Reiner Sauerteig“ mit „Topf“ und „Wenig Arbeit“ –, sicherst Du im Filtermenü mit **Sammlung sichern** unter einem Namen. Sie erscheint als Chip mit Lesezeichen hinter den fünf vorgegebenen und funktioniert wie diese. Langes Drücken auf den Chip bietet **Umbenennen** und **Löschen**. Die Sammlungen bleiben auf dem Gerät; sie enthalten nur die Facetten, nicht Suchtext oder Mindestbewertung. Eigene Sammlungen und **Fertig bis …** gehören zu BakePlanner Pro; die Facetten und die fünf vorgegebenen Chips sind frei.

**Fertig bis.** Im Filtermenü wählst Du mit **Fertig bis …** Datum und Uhrzeit, zu der das Brot fertig sein soll. Die Liste zeigt dann nur Rezepte, die von jetzt an noch zu schaffen sind, sortiert nach dem nötigen Start, und schreibt ihn unter jedes Rezept: „Start heute 17:45“, „Start morgen 06:10“. Gerechnet wird wie im Planungsblatt im Modus „Fertig bis“: mit der Vorheizzeit und, bei einem Backstein, der Vorheizzeit mit Stein aus den Einstellungen. Ein Mond hinter dem Start bedeutet, dass ein Schritt außerhalb von Tagesbeginn und Tagesende liegt. Das gewählte Ziel steht als erster Chip über der Liste; ein Tipp darauf ändert es, **Aufheben** im Dialog oder **Filter zurücksetzen** nimmt es weg. Langes Drücken auf ein eigenes Rezept bietet **Start heute 17:45** an – das öffnet das Planungsblatt mit genau diesem Start. Die Sammlung **Für morgen früh** setzt das Ziel gleich mit: morgen um 7:30 Uhr, oder eine halbe Stunde nach dem Tagesbeginn, wenn der später liegt.

**Spotlight.** Deine eigenen Rezepte stehen auch in der iPhone-Suche: Wische auf dem Home-Bildschirm nach unten und tippe „Landbrot“, und BakePlanner öffnet das Rezept direkt. Gefunden wird nach Name, Tags und Beschreibung; der Index wird beim Start und bei jeder Änderung an Rezepten aufgefrischt.

### Rezept löschen

Zeile nach links wischen → **Löschen**. Es folgt eine Sicherheitsabfrage mit dem Rezeptnamen, damit ein versehentliches Wischen kein Rezept vernichtet. Mit dem Rezept werden auch seine Komponenten, Zutaten, Verarbeitungsschritte und Backhistorien-Einträge gelöscht.

Bereits geplante Schritte dieses Rezepts bleiben allerdings in „Geplante Schritte“ stehen – lösche sie dort separat, wenn Du sie nicht mehr brauchst.

### Die Seite eines eigenen Rezepts

Ein Rezept öffnet sich als **eine durchgehende Seite**, von oben nach unten:

1. **Bild und Name** – Bild antippen zeigt es groß; dort vergrößerst Du es mit zwei Fingern bis aufs Dreifache, verschiebst es mit einem Finger, und ein Doppeltipp wechselt zwischen ganzem Bild und doppelter Größe. Fotos der Backhistorie lassen sich genauso vergrößern. Darunter die **Bewertung** (siehe [Kapitel 9](#9-rezept-bearbeiten)) und die Beschreibung.
2. **Portionsgröße** (0,5 / 1,0 / 1,5 / 2,0) oder **Teiggewicht**, das daraus berechnete **Gesamtgewicht in Gramm**, – falls hinterlegt – der **Link zum Rezept**, **Rezept teilen** und **Rezept exportieren**: Teilen erzeugt ein PDF mit Bild, Komponenten samt Zutaten, Gesamtzutaten und Verarbeitungsschritten in der gerade gewählten Portionsgröße und bietet es im Teilen-Blatt an, zum Beispiel für Nachrichten, Mail, Drucken oder „In Dateien sichern“; Exportieren schreibt das Rezept als Datei (siehe [Kapitel 14](#14-einstellungen)). Darunter steht **„TA 172 · Hydration 72 %“**, die Teigausbeute und Hydration über alle Komponenten; ein Tipp öffnet die Aufschlüsselung (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)). Bei regelmäßig geplanten Rezepten folgt „Nächster Backtermin“ beziehungsweise „Nächste Fütterung“.
3. **Die Schaltflächen** – siehe Tabelle unten.
4. **Gesamtzutaten** – alle Zutaten über alle Komponenten hinweg zusammengefasst und wie die Einkaufsliste nach Regalen gruppiert (Mehl & Getreide, Milchprodukte & Eier, Backzutaten …). Diese Liste ist zum Einkaufen und Abwiegen gedacht. Wasser wird bewusst weggelassen, ebenso Zutaten, die selbst ein Zwischenprodukt einer Komponente sind (z. B. „Sauerteig“ als Zutat des Hauptteigs) – sonst würden Mengen doppelt zählen. Mit *Einstellungen → Rezepte → Gesamtzutaten vollständig* stehen Wasser und Salz mit in der Liste, und jede gewogene Zutat trägt ihren Anteil am gesamten Mehl des Rezepts; Zwischenprodukte bleiben auch dann draußen.
5. **Komponenten** – nach Nummer sortiert, jede mit ihren Zutaten in der gewählten Portionsgröße. Mehl- und Anstellgut-Zeilen sind antippbar (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)).
6. **Letztes Mal** (erst nach dem ersten Backen) – wie der letzte Backvorgang dieses Rezepts lief: Raum- und Teigtemperatur, tatsächliche Stock- und Stückgare, Mehl, Krume/Ofentrieb und Kommentar aus der Backhistorie, mit Datum. **Ergänzen** öffnet den Eintrag zum Nachtragen; ist noch nichts notiert, fragt die Karte danach und bietet **Jetzt eintragen** an. Gezählt wird nur ein Backvorgang, der schon stattgefunden hat – der beim Setzen der Erinnerungen angelegte Eintrag liegt bis zum Backende in der Zukunft.
7. **Verarbeitungsschritte** – Tabelle mit Nummer (Nr.), Beschreibung und Dauer; die Beginnzeiten rechnet erst die Backanleitung.
8. **Bisherige Backvorgänge** – alle Backhistorien-Einträge, neueste zuerst, je mit Datum, den Messwerten in einer Zeile und dem Kommentar; ein Eintrag in der Zukunft ist als „geplant“ markiert.

| Schaltfläche | Zweck |
|--------------|-------|
| **Planen** | Backanleitung mit Zeitplanung und „Erinnerungen setzen“, als Blatt über dem Rezept (siehe [Kapitel 7](#7-backanleitung-und-erinnerungen)); bei Anstellgut-Rezepten plant sie die Fütterung |
| **Einkaufsliste** | Zutaten dieses Rezepts – in der gewählten Portionsgröße – auf eine Einkaufsliste setzen (siehe [Kapitel 13](#13-einkaufsliste)) |
| **Backvorgang eintragen** | Einen Backvorgang mit Datum, Kommentar, Fotos und Messwerten (Raum- und Teigtemperatur, Gare, Mehl, Krume) nachtragen; nicht bei Anstellgut-Rezepten |
| **Anstellgut-Tagebuch** | Nur bei Anstellgut-Rezepten, an Stelle von „Backvorgang eintragen“ (siehe [Kapitel 9](#9-rezept-bearbeiten)) |
| **Bearbeiten** (oben rechts) | Rezept bearbeiten, als Blatt über dem Rezept (siehe [Kapitel 9](#9-rezept-bearbeiten)) |

Portionsgröße und Teiggewicht gelten für das ganze Rezept: Was Du auf der Seite einstellst, gilt auch in der Backanleitung und für die Einkaufsliste.

Die Zeitplanung wird erst berechnet, wenn Du **Planen** tippst; **Neu planen** in „Geplante Schritte“ öffnet sie direkt.

---

## 7. Backanleitung und Erinnerungen

Das ist der Kern der App. **Planen** auf der Rezeptseite öffnet die Backanleitung als Blatt über dem Rezept; der Aufbau ist bei eigenen und öffentlichen Rezepten gleich. Das Blatt rechnet mit der Portionsgröße beziehungsweise dem Teiggewicht, das auf der Rezeptseite eingestellt ist. **Schließen** oben links legt es weg; nach „Erinnerungen setzen“ schließt es sich mit dem OK der Bestätigung von selbst.

![Backanleitung eines Rezepts mit Verarbeitungsschritten, Dauer und berechnetem Beginn](images/rezept-backansicht-zeitplanung.png)

*Die Backanleitung stellt Dauer und berechneten Beginn jedes Verarbeitungsschritts gegenüber.*

### Von oben nach unten

1. **Gewicht** – das Gesamtgewicht in der gewählten Portionsgröße. Bild, Zutaten, Komponenten und die Karte „Letztes Mal“ stehen auf der Rezeptseite dahinter (siehe [Kapitel 6](#6-eigene-rezepte)).
2. **Steuerleiste** – siehe unten.
3. **Hinweise** zum Plan – siehe „Was die App am Plan bemängelt“.
4. **Verarbeitungsschritte** – Tabelle mit Nummer (Nr.), Beschreibung, Dauer und berechnetem **Beginn**. Als letzte Zeile erscheint „Fertig“ mit dem Endzeitpunkt.
5. **Erinnerungen setzen**.

### Die Steuerleiste

| Element | Funktion |
|---------|----------|
| **Dauer ändern** | Schalter. Aktiv erscheint pro Schritt ein Eingabefeld „Dauer“. |
| **Starten ab / Fertig bis** | Legt fest, wie das Datum unten interpretiert wird. Auf dem iPhone im Hochformat abgekürzt als **Ab / Bis**. |
| **Datum und Uhrzeit** | Der Bezugszeitpunkt der Planung, wählbar von heute bis ein Jahr im Voraus. |
| **Ofen** | Nur mit zwei oder mehr Ofenprofilen (siehe [Kapitel 14](#14-einstellungen)): der Ofen, in dem dieses Brot gebacken wird. Vorbelegt mit dem Ofen, den das Rezept zuletzt hatte, sonst mit dem aus den Einstellungen. Der Plan nimmt dessen Vorheizzeiten, die Ofenschritte nennen seine Reglereinstellung, und der Backmodus zeigt sie für diesen Plan. Daneben der Schalter **Umluft**: an, geht der Regler zusätzlich um den Umluft-Abschlag des Ofens herunter. Auch die Umluft merkt sich das Rezept. |

**Starten ab** bedeutet: Ich fange zu diesem Zeitpunkt an – wann bin ich fertig?
**Fertig bis** bedeutet: Ich will zu diesem Zeitpunkt fertig sein – wann muss ich anfangen? Die Spalte „Beginn“ rechnet dann rückwärts.

Ändere den Zeitpunkt und beobachte, wie sich die Spalte „Beginn“ sofort anpasst. Es wird noch nichts gespeichert.

### Dauern anpassen

1. **Dauer ändern** einschalten.
2. In den Feldern der rechten Spalte neue Dauern eintragen – in Minuten („90“) oder in Stunden und Minuten („1:30“, „1h 30“, „1,5 h“, „14 Std“). Leere Felder und Werte ≤ 0 werden ignoriert, der bisherige Wert bleibt.
3. **Dauer übernehmen** tippen.

Die App berechnet daraufhin alle Startzeiten und die Gesamt-Bearbeitungsdauer neu. Bei eigenen Rezepten werden die neuen Dauern dauerhaft gespeichert; bei öffentlichen Rezepten gelten sie nur für die aktuelle Planung.

**Reifezeit heute bei Anstellgut-Rezepten.** Planst Du ein Anstellgut, dessen Tagebuch Fütterungen mit Reifezeit und Raumtemperatur enthält (siehe Anstellgut-Tagebuch in [Kapitel 9](#9-rezept-bearbeiten)), zeigt das Planungsblatt die Karte **Reifezeit heute**: die geschätzte Zeit bis zur Reife bei der eingestellten Raumtemperatur neben der geplanten Dauer des Reifeschritts, also des längsten Schritts. **Reifezeit als Dauer übernehmen** setzt dessen Dauer darauf; Startzeiten und Ende folgen, und bei „Fertig bis“ rückt der Beginn der Fütterung entsprechend. Wie jede Dauer-Änderung bleibt sie im Rezept gespeichert, bis Du sie das nächste Mal anpasst.

**Gare heute bei Broten.** Bei einem Brot erkennt das Planungsblatt die Gärschritte am Wortlaut – die Reife eines Vorteigs („Sauerteig … reifen lassen“), die Stockgare vor dem Formen und die Stückgare danach – und zeigt die Karte **Gare heute**: zu jeder Phase die geplante Dauer und die Dauer bei der eingestellten **Raumtemperatur heute**, vorbelegt mit der beim letzten Backen notierten. Gerechnet wird wie bei der Reifezeit-Schätzung des Anstellguts: Gärung läuft je 10 °C etwa zweieinhalbmal so schnell. Die Dauern des Rezepts gelten als für 22 °C geschrieben. Nennt ein Schritt, wo der Teig steht – eine Temperatur („2 Stunden bei 28 °C“) oder einen warmen Ort („an einem warmen Ort“, „im Backofen mit Licht“, „im Gärschrank“) –, folgt diese Gare nicht der Raumtemperatur, sondern bleibt, wie das Rezept sie plant: „bei 28 °C wie im Rezept“. Für einen warmen Ort ohne Zahl nimmt die App 26 °C an („angenommen 26 °C – bitte anpassen“). Jede Gare hat dafür ihre eigene **Temperatur** mit − und +: Wer keinen warmen Ort hat, stellt die Stückgare auf die Raumtemperatur, und die Karte rechnet die längere Dauer aus. Eine Teig- oder Wassertemperatur im Schritt („gewünschte Teigtemperatur: ca. 28 °C“) zählt dabei nicht als Ort. Haben Deine Backvorgänge Stock- oder Stückgare samt Raumtemperatur festgehalten (siehe [Kapitel 12](#12-backhistorie)), rechnet die App stattdessen mit diesen Messungen („aus 3 Backvorgängen“). Schritte im Kühlschrank, Brüh- und Quellstücke und die Autolyse bleiben, wie sie sind. **Diese Garzeiten übernehmen** gibt diesem Plan die angepassten Dauern; das Rezept bleibt unverändert, und **Dauern des Rezepts verwenden** nimmt die Anpassung zurück. Weichen die gemessenen Gärzeiten von denen im Rezept ab, bietet die Karte außerdem **Dauern aus den Backvorgängen ins Rezept übernehmen** an: Das schreibt die auf 22 °C umgerechneten Messwerte dauerhaft ins Rezept, wie „Dauer übernehmen“. Bei öffentlichen Rezepten gibt es die Karte ohne Messwerte; die Anpassung gilt dort ohnehin nur für die aktuelle Planung.

**Kühlgare heute.** Nennt ein Kühlschrankschritt seine Temperatur („48 Stunden bei 2 °C im Kühlschrank“, auch „4–6 °C“ oder „38 °F“), zeigt das Planungsblatt die Karte **Kühlgare heute**: oben **Dein Kühlschrank** mit − und + (Standard 5 °C, dieselbe Einstellung wie im Rechner **Kühlgare**), darunter je Schritt das Rezept („Rezept: 48 h bei 2 °C“) und was das bei Dir heißt: „Bei 6 °C: etwa 21 h 15 min · oder 48 h mit 44 % der Hefe“. Nahe 0 °C bremst die Kälte die Hefe stärker, als die Regel für die Raumtemperatur annimmt; die App rechnet deshalb hier mit einem eigenen Kältemodell. **Kühlgare übernehmen** gibt diesem Plan die Zeit mit der Hefe des Rezepts; das Rezept bleibt unverändert. Willst Du lieber die Zeit behalten, nimm den genannten Anteil der Hefe – die Grammzahl rechnet der Rechner aus. Kühlschrankschritte ohne Temperaturangabe bleiben, wie sie sind.

### Was die App am Plan bemängelt

Über der Schritttabelle erscheinen Hinweise, sobald der eingestellte Zeitpunkt zu einem unpraktischen Plan führt. Sie aktualisieren sich mit jeder Änderung an Datum, Uhrzeit oder Dauern – noch bevor Du „Erinnerungen setzen“ tippst.

| Zeichen | Bedeutung |
|---------|-----------|
| ⚠️ orange | **Hinweis.** Der Plan funktioniert, aber Du solltest ihn kennen. |
| ⛔️ rot | **Fehler.** Es würden mehr Backvorgänge gleichzeitig laufen, als Du Backöfen hast. Beim Setzen der Erinnerungen fragt die App dann nach; **Trotzdem planen** setzt den Plan dennoch – etwa wenn mehrere Teige bei derselben Temperatur zusammen in den Ofen passen. |

Geprüft wird dreierlei:

- **Schritte außerhalb Deines Tages.** Liegt ein Schritt vor dem **Tagesbeginn** oder nach dem **Tagesende** aus den Einstellungen, wird er benannt: „‚Dehnen und Falten‘ beginnt am 11.09.26, 03:07 und damit vor dem Tagesbeginn (06:00 Uhr).“ Bei langen Teigführungen ist das normal und kein Grund zur Sorge – es zeigt Dir nur, wofür Du nachts aufstehen müsstest.
- **Überschneidende Backzeiten.** Jeder Ofen nimmt einen Backvorgang auf einmal. Mit einem Backofen (Standard) ist jede Überschneidung mit einem anderen geplanten Rezept ein Fehler: Zwei Brote passen nicht gleichzeitig bei zwei verschiedenen Temperaturen hinein. Hast Du in den Einstellungen mehrere **Backöfen** eingetragen, dürfen entsprechend viele Backvorgänge parallel laufen. Eine Überschneidung, die noch in einen freien Ofen passt, wird dann nur als Hinweis gemeldet („… und braucht deshalb einen weiteren Backofen“); erst der Backvorgang, für den kein Ofen mehr frei ist, ist ein Fehler.
- **Zu kurze Backpause.** Liegt zwischen zwei Backvorgängen im selben Ofen weniger Zeit als die eingestellte **Backpause**, kommt ein Hinweis. Der Ofen braucht die Zeit zum Umheizen. Mit mehreren Backöfen entfällt der Hinweis, solange ein anderer Ofen in dieser Zeit frei ist – das Brot kommt dann einfach in den kalten.

Die Hinweise verhindern nichts – Du kannst den Plan trotzdem setzen. Sie ersparen Dir nur die Überraschung um drei Uhr morgens.

**Vorschläge gegen die Nacht.** Beginnt ein Schritt vor dem Tagesbeginn oder nach dem Tagesende, sucht die App den nächstfrüheren und den nächstspäteren Zeitpunkt, zu dem alle Schritte in Deinen Tag fallen, und zeigt sie unter den Hinweisen an, zum Beispiel:

> **Fertig bis Sa., 10.10., 13:45**
> 1 Std., 45 Min. später · Beginn Fr., 9.10., 18:05 · fertig Sa., 10.10., 13:45

**Übernehmen** stellt Datum und Uhrzeit oben entsprechend ein; das Rezept bleibt, wie es ist. Gesucht wird in Viertelstunden-Schritten bis zu einem Tag früher oder später, nie vor jetzt und nie so, dass der Backvorgang mehr Backöfen bräuchte, als Du hast. Gibt es keinen solchen Zeitpunkt – etwa weil die Teigführung länger dauert als Dein Tag –, sagt die App das.

**Vorschläge für den Backtag.** Überschneidet sich die Backzeit mit einem anderen geplanten Rezept oder ist die Backpause zu kurz, sucht die App ebenso den nächstfrüheren und den nächstspäteren Zeitpunkt, zu dem ein Backofen frei ist: so viele Backvorgänge gleichzeitig, wie Du Backöfen hast, und die eingestellte Backpause dazwischen. Zeitpunkte, zu denen zugleich kein Schritt in die Nacht fällt, haben Vorrang; erst wenn es keinen gibt, schlägt die App auch einen mit Nachtschritten vor. So planst Du am Backtag ein zweites und drittes Brot, ohne selbst zu rechnen.

**Schritte mit Zeitfenster.** Manche Schritte vertragen Spielraum: eine Kühlschrankgare von 12 bis 18 Stunden, eine Stockgare von 3 bis 4 Stunden. Trägst Du für einen Schritt ein **Zeitfenster** ein (Mindestens und Höchstens, siehe [Kapitel 9](#9-rezept-bearbeiten)) oder steht es im Wortlaut („12–18 Stunden im Kühlschrank“, „30 bis 60 Minuten gehen lassen“), darf die Backanleitung diesen Schritt innerhalb des Fensters dehnen oder kürzen. Fällt ein Schritt in die Nacht oder ist der Ofen belegt, sucht sie zuerst die kleinste Änderung an solchen Schritten – nach Minuten insgesamt, dann nach Anzahl der Schritte –, mit der alles in Deinen Tag und in die Öfen passt, und zeigt sie vor den Datumsvorschlägen: „So passt es mit den Zeitfenstern der Schritte: Kühlschrankgare: 16h 00m statt 12h 00m“, mit Beginn und Ende. **Übernehmen** gibt diesem Plan die neuen Dauern; Datum und Uhrzeit bleiben, und das Rezept bleibt unverändert – wie bei „Gare heute“ nimmt **Dauern des Rezepts verwenden** die Anpassung zurück. Aus dem Wortlaut gelesene Fenster gelten nur, wenn die Dauer des Schritts darin liegt; Backen und Vorheizen bekommen nie eines, ihre Zeit gehört dem Ofen. Das wirksame Fenster steht auf der Rezeptseite klein unter der Dauer.

### Erinnerungen setzen

Ein Tippen auf **Erinnerungen setzen** löst mehrere Dinge gleichzeitig aus:

1. Für **jeden Verarbeitungsschritt** wird eine lokale Erinnerung zur berechneten Startzeit gesetzt.
2. Zusätzlich wird automatisch der Schritt **„Backofen anstellen“** eingefügt – um die eingestellte **Vorheizzeit** vor dem **Backschritt** (Standard 15 Minuten, änderbar in den Einstellungen). Backschritt ist der Schritt, der das Backen beschreibt, nicht unbedingt der letzte: Folgt noch „Auskühlen lassen“, wird trotzdem vor dem Backen vorgeheizt.
   - Nennt das Rezept eine **Ofentemperatur**, steht sie dabei, etwa „Backofen anstellen (250 °C)“. Bei „Bei 250 °C fallend auf 220 °C backen“ ist es die erste. Die Temperatur darf auch im Schritt davor stehen („Brot einschießen, Ofen 250 °C“). Hat der Schritt unter **Ofen** eine Temperatur als Feld (siehe [Kapitel 9](#9-rezept-bearbeiten)), gilt sie vor dem Wortlaut; ebenso erzeugt ein Feld **Fallend auf** den Schritt zum Zurückdrehen, und **Schwaden** entscheidet, ob er „Dampf ablassen“ sagt. Zwei Brote, die zur selben Zeit bei derselben Temperatur backen, dürfen sich in der Planprüfung einen Ofen teilen – ein Hinweis statt eines Fehlers.
   - Hat das Rezept schon einen **eigenen Schritt zum Vorheizen**, fügt die App keinen zweiten ein. Der eigene Schritt erinnert dann an das Vorheizen und bekommt die Temperatur angehängt, wenn sie dort noch fehlt.
   - Beginnt das Backen im **kalten Ofen** („in den kalten Backofen schieben“), entfällt die Vorheizzeit.
   - Nennt ein Schritt einen **Backstein** oder Backstahl („auf den heißen Backstein einschießen“, „Pizzastein mit aufheizen“), gilt statt der Vorheizzeit die **Vorheizzeit mit Backstein** (Standard 45 Minuten) – der Stein braucht deutlich länger als die Ofenluft.
   - Hast Du in den Einstellungen **Ofenprofile** angelegt (siehe [Kapitel 14](#14-einstellungen)), gelten die Vorheizzeiten des gewählten Ofens. Läuft er heißer oder kälter, als der Regler zeigt, oder backt er mit Umluft, steht die Reglereinstellung mit im Schritt: „Backofen anstellen (250 °C, am Regler 240 °C)“.
   - Nennt der Backschritt eine **fallende Temperatur** („bei 250 °C einschießen, nach 10 Minuten auf 220 °C reduzieren“), fügt die App zusätzlich **„Backofen auf 220 °C zurückdrehen“** ein – zu der Minute, die der Satz mit der niedrigeren Temperatur nennt; „sofort“ heißt zum Backbeginn, ohne Angabe sind es zehn Minuten nach Backbeginn. Erwähnt der Schritt Dampf oder Schwaden, heißt es „…, Dampf ablassen“; bei „ohne Dampf“ nicht. Hat das Rezept einen **eigenen Schritt zum Dampfablassen** („Dampf ablassen“ 20 Minuten nach dem Einschießen), wird der Ofen zum Backbeginn zurückgedreht und der eingefügte Schritt nennt keinen Dampf – wann der Dampf abgelassen wird, sagt das Rezept selbst. Nennt der Backschritt keine Minute fürs Zurückdrehen, wohl aber fürs Dampfablassen („Schwaden nach 15 Minuten ablassen“, „die ersten 15 Minuten mit Dampf“), wird zu dieser Minute zurückgedreht und Dampf abgelassen. Eine daneben genannte Umluft-Temperatur („230 °C Ober-/Unterhitze, Umluft 210 °C“) zählt nicht als Absenkung.
   - Sagt der Backschritt, wann der Dampf abgelassen wird, die Temperatur aber gleich bleibt („Bei 250 °C mit Schwaden 22 Minuten backen, Schwaden nach 10 Minuten ablassen“), fügt die App **„Dampf ablassen“** zu dieser Minute ein. Folgt dem Backschritt ein eigener Schritt wie „Nach 10 Minuten Dampf ablassen“, plant die App ihn zehn Minuten nach Backbeginn ein statt nach dem Backen; das Rezept bleibt, wie es ist.
3. Ebenso wird **„Backvorgang ist beendet“** zum Endzeitpunkt eingeplant.
4. Alle Schritte landen in **„Geplante Schritte“**.
5. Bei eigenen Rezepten wird ein **Backhistorien-Eintrag** mit dem Enddatum und dem Platzhalter-Kommentar „kein Kommentar erfasst“ angelegt, den Du später ergänzen kannst.

Anschließend erscheint eine Bestätigung, zum Beispiel:

> **Erinnerungen wurden gesetzt**
> 12 Erinnerungen gesetzt.
> Backofen anstellen um 16:45 Uhr (250 °C).
> Fertig um 18:10 Uhr.

Die Texte „Backofen anstellen“, „Backofen zurückdrehen“, „Dampf ablassen“ und „Backvorgang ist beendet“ erscheinen in der gerade aktiven Sprache (bei öffentlichen Rezepten in der Sprache, in der Du das Rezept ansiehst).

> **Ein Rezept, ein Plan – oder mehrere.** Tippst Du auf „Erinnerungen setzen“, während für dieses Rezept schon ein Plan läuft, fragt die App: **Bestehenden Plan ersetzen** verwirft die alten Schritte samt Erinnerungen und setzt den neuen Plan an ihre Stelle – das ist der Weg, wenn Du das Brot auf einen anderen Tag verschieben willst. **Zusätzlich planen** behält den bestehenden Plan und legt den neuen daneben, etwa für Samstag und Sonntag. In „Geplante Schritte“ bekommt dann jeder Plan einen eigenen Filter-Chip mit seinem Startzeitpunkt, und „Verschieben“ sowie „Löschen“ wirken immer nur auf den gewählten Plan.

> **Für die Apple Watch: setze die Erinnerungen auf dem iPhone.** Die Erinnerungen werden auf dem Gerät erzeugt, auf dem Du „Erinnerungen setzen“ tippst, und bleiben auch dort. Nur ein iPhone gibt seine Mitteilungen an eine gekoppelte Apple Watch weiter – ein iPad ist mit der Uhr nicht gekoppelt und kann das nicht. Planst Du also auf dem iPad, erscheinen die Backhinweise ausschließlich auf dem iPad, selbst wenn Du eine Apple Watch trägst.
>
> Ein bereits gesetzter Plan lässt sich nicht nachträglich auf ein anderes Gerät umziehen – setz die Erinnerungen in diesem Fall einfach noch einmal auf dem iPhone. Das Rezept selbst liegt über iCloud ohnehin auf beiden Geräten.

---

## 8. Neues Rezept anlegen

Über **+** oben rechts im Tab **Rezepte**. Das Formular ist von oben nach unten aufgebaut.

![Formular zum Anlegen eines neuen Rezepts: Import aus Bildern, von einer Internetseite oder aus Text, Schalter Veröffentlichen, Rezeptbild](images/neues-rezept.png)

*Im Rezeptformular kannst Du ein Rezept aus Bildern oder von einer Internetseite importieren oder alle Angaben manuell erfassen.*

### Rezept aus Bildern importieren

Ganz oben: **„Rezept aus Bildern importieren“**. Damit lässt sich ein gedrucktes oder abfotografiertes Rezept einlesen.

1. **Bilder auswählen** (bis zu 10 Seiten, die Reihenfolge der Auswahl wird übernommen) oder **Aufnehmen** für ein neues Foto.
2. Die gewählten Seiten erscheinen als Liste „Ausgewählte Seiten“; einzelne lassen sich über das Papierkorb-Symbol entfernen.
3. **„… Bild(er) analysieren“** startet die Texterkennung. Sie läuft auf dem Gerät, zeigt „Bild x von y wird gelesen …“ und kann jederzeit abgebrochen werden.
4. Danach zeigt die App eine **Zusammenfassung**: erkannter Name, Anzahl Komponenten, Zutaten und Arbeitsschritte, dazu die erkannten Komponenten mit Zutaten sowie die erkannte Zeitplanung.
5. **„Daten im Rezeptformular prüfen“** übernimmt alles ins normale Rezeptformular. **„Andere Bilder auswählen“** startet neu.

Die App liest die Bilder mit jeder bekannten Vorlage und behält das Ergebnis, das zu den Angaben der Seite passt. Gerade, gut lesbare Fotos liefern die besten Ergebnisse.

#### Den Namen selbst auswählen

Welche Zeile die Überschrift ist, lässt sich einer Seite nicht immer ansehen: Ein Logo, eine Druck-Kopfzeile und eine Spaltenüberschrift sehen alle aus wie ein Titel. Stimmt der erkannte Name nicht, **tippe in der Zusammenfassung auf die Zeile „Name“**. Die Seite erscheint dann so, wie Du sie fotografiert hast, mit einem Rahmen um jede erkannte Zeile:

- **Antippen** wählt eine Zeile als Rezeptnamen.
- **Aufziehen mit zwei Fingern** vergrößert die Seite bis auf das Sechsfache, falls die Zeilen eng stehen.
- Bei mehrseitigen Rezepten schaltet eine Leiste oben zwischen den **Seiten** um.
- Steht der Name gar nicht auf der Seite, tippe ihn unten ins Feld **Rezeptname** ein.

**Achte auf den Bildausschnitt.** Schneide alles weg, was nicht zum Rezept gehört: Logos, Kopf- und Fußzeilen, Seitenzahlen, Web-Adressen und Textreste benachbarter Artikel. Das erspart Dir die Korrektur von vornherein. **Handschriftliche Rezepte** kann die Texterkennung nicht zuverlässig lesen.

Prüfe anschließend unbedingt **Mengen, Einheiten, Temperaturen und Zeiten** – gespeichert wird erst, wenn Du im Formular „Rezept speichern“ wählst.

#### Analyseart: geschützte Cloud-KI oder nur auf diesem Gerät

Über der Bildauswahl wählst Du, wie die Seiten ausgewertet werden:

- **Geschützte Cloud-KI** – die Bilder werden verschlüsselt über den BackPlaner-Server an Google Vertex AI (Gemini) geschickt und dort strukturiert. Das liefert in der Regel die vollständigsten Ergebnisse, auch bei Komponenten wie Vorteig und Sauerteig. Vor der ersten Nutzung erklärt die App die Datenübertragung und bittet um Deine Einwilligung; sie lässt sich unter Einstellungen › Datenschutz & KI widerrufen.
- **Nur auf diesem Gerät** – nichts verlässt das Gerät. Je nach Verfügbarkeit nutzt die App Apple Intelligence oder die lokale Texterkennung; die Erkennung kann ungenauer sein.

Die Auswahl merkt sich die App für beide Importwege.

### Rezept von einer Internetseite importieren

Darunter: **„Rezept von einer Internetseite importieren“**. Damit liest BakePlanner ein Rezept direkt von einer Rezeptseite im Internet ein, zum Beispiel aus einem Backblog.

1. **Adresse einfügen**: Kopiere die Adresse der Rezeptseite in Safari und füge sie über die Einfügen-Schaltfläche neben dem Feld ein oder tippe sie ein. „https://“ darf fehlen; die App ergänzt es.

   **Kürzer geht es direkt aus Safari:** Tippe auf der Rezeptseite auf **Teilen** und wähle **BakePlanner**. Ein kleines Blatt zeigt die Seite an; **„Importieren“** wechselt zu BakePlanner, wo die Adresse schon eingetragen ist und die Analyse von selbst startet. Das funktioniert aus jedem Browser und aus jeder App, die eine Internetadresse teilt. Erscheint BakePlanner nicht in der Reihe der Apps, tippe auf **„Mehr“** und schalte BakePlanner dort ein.
2. **Analyseart** wählen wie beim Bild-Import. Bei „Nur auf diesem Gerät“ wird der Seitentext nicht übertragen; ohne Apple Intelligence übernimmt die App dann nur die strukturierten Rezeptdaten, die die Seite selbst mitliefert.
3. **„Seite laden und analysieren“** lädt die Seite auf dem Gerät, liest die Rezeptdaten und den sichtbaren Text aus und übergibt sie der gewählten Analyse. Das Rezeptfoto der Seite wird mit übernommen.
4. Danach erscheint dieselbe **Zusammenfassung** wie beim Bild-Import; statt der erkannten Vorlage steht dort die Quelle (die Internetadresse). **„Andere Seite laden“** startet neu.
5. **„Daten im Rezeptformular prüfen“** übernimmt alles ins Rezeptformular. Die Adresse der Seite landet automatisch im Feld „Link“ des Rezepts.

**Was gut funktioniert:** Die meisten Rezeptseiten und Backblogs liefern strukturierte Rezeptdaten mit; dann stimmen Zutaten und Schritte fast immer. Die Cloud-KI trennt daraus auch Vorteig, Sauerteig und Hauptteig in eigene Komponenten.

**Schrittnummern:** Komponenten, die in den Hauptteig eingehen (Sauerteig, Vorteige, Quell- und Brühstücke), fasst der Import je zu einem Parallelschritt 1.1, 1.2, 1.3 … zusammen, der Herstellung und Reifung umfasst. Die Schritte des Hauptteigs folgen als 2, 3, 4 …. So dauert ein Rezept mit vier Vorstufen über Nacht zwölf Stunden und nicht zwei Tage. Die Vorstufen werden im Plan im Abstand von fünf Minuten nacheinander angesetzt; die früher angesetzten bekommen entsprechend mehr Dauer, sodass alle zusammen für den Hauptteig fertig sind. Schritte ohne erkannte Dauer erhalten eine Minute.

**Was nicht geht:** Seiten mit Anmeldung, Bezahlschranke oder reinem Cookie-Hinweis liefern keinen lesbaren Text, und manche Seiten sperren den Abruf durch Apps. Dann meldet BakePlanner „Import nicht möglich“ mit dem Grund. In solchen Fällen hilft der Text-Import (Rezept auf der Seite markieren, kopieren, einfügen – siehe unten) oder der Bild-Import über einen Screenshot der Seite.

> **Urheberrecht:** Für den eigenen Gebrauch darfst Du jedes Rezept importieren. Der Schalter „Veröffentlichen“ ist deshalb zunächst aus. Veröffentliche fremde Rezepte nur mit Erlaubnis der Urheber.

### Rezept aus Text importieren

Als Drittes: **„Rezept aus Text importieren“**. Für Rezepte, die als Text vorliegen – aus einer Nachricht, einer Notiz oder von einer Internetseite, die der Web-Import nicht lesen kann, weil sie ihr Rezept erst nachlädt (er meldet dann „kein Rezept gefunden“, obwohl Du es im Browser siehst).

1. **Text kopieren:** Markiere auf der Seite das Rezept von der Überschrift bis zum letzten Arbeitsschritt und kopiere es. Je weniger Drumherum (Navigation, Kommentare, Werbung) mitkommt, desto besser.
2. **Einfügen:** Tippe auf **Einfügen** neben „Rezepttext“ oder füge den Text in das Feld ein. Unter **Internetadresse (optional)** kannst Du die Adresse der Seite angeben; sie landet im Feld „Link“ des Rezepts.
3. **Analyseart** wählen wie beim Bild-Import. Bei „Nur auf diesem Gerät“ verlässt der Text das Gerät nicht; ohne Apple Intelligence liest die App Zutaten und Schritte nach festen Regeln.
4. **„Text analysieren“** – danach erscheint dieselbe **Zusammenfassung** wie bei den anderen Importwegen. **„Anderen Text einfügen“** startet neu.
5. **„Daten im Rezeptformular prüfen“** übernimmt alles ins Rezeptformular. Ein Rezeptbild bringt der Text nicht mit; füge es dort hinzu.

**Was die festen Regeln brauchen:** Überschriften wie „Zutaten“ und „Zubereitung“ (auch „Ingredients“/„Method“, „Ingrédients“/„Préparation“), darunter je Zeile eine Zutat mit Menge („140 g Roggenmehl 1150“) und je Absatz ein Arbeitsschritt. Komponenten erkennt die App an eigenen Überschriften wie „Sauerteig“ oder „Für den Vorteig:“. Fehlen die Überschriften, unterscheidet sie Zutatenzeilen und Sätze nach ihrer Form. Mit Cloud-KI oder Apple Intelligence spielt das eine kleinere Rolle. Ist der Text nur eine Internetadresse, verweist die App auf den Import von einer Internetseite.

### Rezept nach Bäckerprozent anlegen

Als Viertes: **„Rezept nach Bäckerprozent anlegen“** – für alle, die Rezepte als Formel denken. Du gibst jede Zutat als Anteil vom Mehl ein, die App rechnet die Gramm. Gehört zu BakePlanner Pro.

1. **Rezeptname** eintragen.
2. **Menge:** Wähle, was Du vorgibst – **Mehl gesamt** (etwa 500 g) oder **Teiggewicht** (etwa 850 g für ein Brot). Die jeweils andere Zahl zeigt die App darunter.
3. **Komponenten und Zutaten:** Vorbelegt ist ein Hauptteig mit Weizenmehl 550 (100 %), Wasser (68 %), Salz (2 %) und Frischhefe (1 %). Ändere Namen und Anteile, ergänze Zutaten über **Zutat hinzufügen** oder streiche sie durch Wischen. Weitere Komponenten – Vorteig, Sauerteig, Brühstück – legst Du unten mit **Hinzufügen** an und verteilst die Zutaten darauf. Alle Prozente beziehen sich auf das **gesamte Mehl des Rezepts**; die Zutaten, die als Mehl zählen, tragen das Etikett **Mehl** und müssen zusammen 100 Prozent ergeben. Neben jeder Zeile stehen die errechneten Gramm, unter 10 g auf Zehntel genau.
4. **Weiter** öffnet das Rezeptformular mit den Komponenten in Gramm und je Komponente einem Schritt „… herstellen“. Dort ergänzt Du Ruhezeiten, Formen und Backen wie bei jedem anderen Rezept und speicherst.

Solange die Mehle nicht 100 Prozent ergeben, keine Zutat als Mehl erkannt wird oder eine Zutat keinen Anteil hat, bleibt **Weiter** gesperrt und ein Hinweis nennt den Grund. Ein Anstellgut trägst Du wie jede andere Zutat als Anteil ein; sein Mehl und Wasser rechnet die App später über die Anstellgut-TA aus den Einstellungen in die Teigausbeute ein (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)).

### Ablage: auf dem Gerät oder veröffentlicht

Im Abschnitt **Speichern** steht der Schalter **Veröffentlichen** (siehe auch die Übersicht in [Kapitel 3](#3-grundbegriffe)). Darunter steht jeweils ein Satz, was die Stellung bedeutet. Die Vorbelegung kommt aus den Einstellungen (*Neue Rezepte veröffentlichen*).

- **Schalter aus** – das Rezept bleibt auf dem Gerät, wird über Deine iCloud gesichert und ist jederzeit änderbar.
- **Schalter an** – das Rezept wird für alle Nutzer sichtbar. Vorher erscheint die Rückfrage **„Rezept veröffentlichen?“** mit dem Hinweis, dass Du es als Autor später in der Rezept-Datenbank bearbeiten oder löschen kannst. Beim ersten Mal musst Du außerdem die Nutzungsbedingungen akzeptieren (siehe [Kapitel 16](#16-datenschutz-moderation-und-nutzungsbedingungen)).

Beim Import aus Bildern oder von einer Internetseite ist der Schalter zunächst immer aus. Das Symbol auf der Schaltfläche „Rezept speichern“ wechselt mit der Stellung mit.

### Rezeptbild

**Fotomediathek** oder **Kamera** (Kamera-Schaltfläche nur auf Geräten mit Kamera).

> **Ein Bild ist Pflicht.** Ohne Rezeptbild erscheint beim Speichern die Meldung „Bild erforderlich“.

### Stammdaten und Tags

- **Name** – Pflichtfeld. Solange er leer ist, bleibt „Rezept speichern“ deaktiviert.
- **Beschreibung** – mehrzeiliges Textfeld.
- **Url Link** – optionaler Link zur Quelle, erscheint später als „Link zum Rezept“.
- **Tags** – Schlagwort eintippen, **+** tippen. Tags sind später durchsuchbar.

### Komponenten und Zutaten

Erst die Komponente, dann ihre Zutaten:

1. Nummer und Namen der Komponente eingeben (z. B. `1` / `Sauerteig`), **+** tippen. Die Nummer zählt automatisch hoch.
2. Unter jeder Komponente erscheint die Zutaten-Eingabezeile mit den Spalten:

| Spalte | Bedeutung |
|--------|-----------|
| **Nr.** | Sortierreihenfolge innerhalb der Komponente |
| **Menge / Gewicht** | Zahlenwert der Menge; ein leeres Feld bedeutet 0 |
| **Einheit** | Auswahlmenü, siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen) |
| **Zutat** | Name der Zutat |
| **Z / N** | Bruchangabe – Zähler und Nenner, z. B. 1 / 2 für „½“ |

3. **+** fügt die Zutat hinzu, das Papierkorb-Symbol entfernt sie wieder. Bereits eingetragene Zeilen sind direkt editierbar.

Auf dem iPhone im Hochformat steht jede Zutat auf zwei Zeilen: oben Nummer und Name über die ganze Breite, damit auch lange Namen lesbar bleiben, darunter Menge, Einheit und Bruch. Eine Kopfzeile gibt es dann nicht – was in ein Feld gehört, steht grau darin.

Nur der **Name** ist zwingend – eine Zutat ohne Menge und Einheit ist erlaubt (etwa „Salz nach Geschmack“). Nutze entweder Menge/Gewicht **oder** die Bruchfelder, nicht beides für dieselbe Angabe.

### Verarbeitungsschritte

Spalten **Schritt**, **Beschreibung**, **Dauer**. Die Dauer gibst Du in Minuten ein („90“) oder in Stunden und Minuten: „1:30“, „1h 30“, „1 h 30 min“, „1,5 h“, „14 Std“ – eine Zahl ohne Einheit sind Minuten, eine Dezimalzahl ohne Einheit Stunden. Gespeichert werden immer Minuten; nach dem Verlassen des Felds steht dort „1 h 30 min“. Nach dem Hinzufügen zählt die Schrittnummer automatisch weiter: von einer ganzen Zahl auf die nächste ganze Zahl, von einer Nachkommazahl in 0,1-Schritten. So legst Du parallele Teilschritte bequem als 2.1, 2.2, 2.3 an.

Denk an die Regel aus [Kapitel 3](#3-grundbegriffe): Nachkommaschritte laufen parallel, ganze Zahlen nacheinander.

**Dehnen und Falten während einer Ruhe.** Beschreibt ein Schritt mehrere Falt-Durchgänge während einer Teigruhe – „3 Stunden ruhen lassen, dabei nach 30 und 60 Minuten dehnen und falten“, „8–12 Stunden bei 9 °C lagern und in den ersten 30 und 60 Minuten dehnen und falten“ oder „alle 30 Minuten falten, 4x“ –, legt die App beim Speichern für jeden Durchgang einen eigenen Schritt an: 3.1 „Teig dehnen und falten (nach 30 Minuten)“, 3.2 „… (nach 60 Minuten)“ und so fort, jeder mit eigener Erinnerung. Der Ruheschritt selbst bleibt mit seiner vollen Dauer stehen; die Falt-Schritte tragen die Restdauer der Ruhe ab ihrem Zeitpunkt. Dasselbe geschieht beim Import aus Bildern und Internetseiten und beim Bearbeiten eines Schritts (siehe [Kapitel 9](#9-rezept-bearbeiten)). Steht die Falt-Anweisung in einem eigenen Schritt nach der Ruhe, wird sie der zuletzt genannten Ruhe zugeordnet und dort aufgelöst.

### Speichern

- **Rezept speichern** – speichert lokal bzw. lädt in die Datenbank hoch. Beim Upload erscheint „Rezept wird hochgeladen …“; danach entweder „Rezept wurde gespeichert“ oder eine konkrete Fehlermeldung.
- **Inhalte löschen** – leert das Formular komplett (ohne Rückfrage).

---

## 9. Rezept bearbeiten

Erreichbar über **Bearbeiten** oben rechts auf der Seite eines eigenen Rezepts. Das Formular öffnet sich als Blatt über dem Rezept; das **X** oben links legt es wieder weg.

### Automatisches Speichern

Änderungen an **Name, Beschreibung, Url Link, Tags und Bewertung** werden automatisch gespeichert – kurz nach dem Tippen und spätestens beim Verlassen des Bildschirms. Es gibt dafür keine Bestätigungsmeldung.

Ein neues **Rezeptbild** wird sofort beim Auswählen gespeichert.

Der Papierkorb oben (**Rezeptinhalte löschen**) leert Name, Beschreibung, Link, Schlagworte und Bild. Weil das sofort gespeichert wird und sich nicht rückgängig machen lässt, fragt die App vorher: **Rezeptinhalte löschen?** – erst **Inhalte löschen** leert das Rezept.

### Bewertung

Rechts oben die Sterne antippen: 1 bis 5 Sterne. Nochmaliges Tippen auf den ersten Stern setzt die Bewertung auf 0 zurück. Die Bewertung ist die Grundlage für den Bewertungsfilter in den Listen.

### Regelmäßig auffrischen

Für Rezepte, die Du in festen Abständen backst oder ansetzt – allen voran das Anstellgut –, gibt es den Schalter **Regelmäßig auffrischen** (bei Broten **Regelmäßig planen**) mit einem Intervall in Tagen (1 bis 60). Ist er an, plant die App **nach dem letzten Backen automatisch den nächsten Termin**: Sobald der letzte Backvorgang abgeschlossen ist, erscheint die nächste Auffrischung mit Erinnerungen in „Geplante Schritte“. Der Rhythmus hängt am **Beginn des ersten Schritts**: Wer sein Anstellgut heute um 8:00 Uhr füttert, füttert es bei „alle 1 Tage“ morgen wieder um 8:00 Uhr – unabhängig davon, wie lange das Rezept dauert, und auch über die Zeitumstellung hinweg. Der Abstand zählt immer vom tatsächlichen letzten Backen; eine frühere oder spätere Fütterung verschiebt den nächsten Termin entsprechend.

Damit ein Termin in zwei Wochen die Listen nicht zumüllt, halten „Geplante Schritte“, Timeline, die Karte „Als Nächstes“, Widget, Live-Aktivität und Backmodus automatisch geplante Schritte **bis zwei Tage vor dem Termin zurück**. Die Erinnerungen selbst kommen trotzdem pünktlich. Von Hand geplante Schritte sind davon nicht betroffen.

Wann die nächste Auffrischung ansteht, zeigen die Rezeptseite und das Bearbeiten-Formular oben als Zeile **„Nächste Fütterung: Morgen 08:00“** (bei Broten „Nächster Backtermin: …“) – gemeint ist der Beginn des ersten Schritts. Läuft gerade noch ein Plan, steht dort bereits der Termin danach; vor der ersten Fütterung steht dort „nach der ersten Fütterung“ (bei Broten vor dem ersten Backen „nach dem ersten Backen“). Gezählt wird bei einem Anstellgut ab dem Beginn der letzten Fütterung.

**Was ein Anstellgut-Rezept ist**, entscheidet die App an den Zutaten, nicht am Schalter: Sie ergeben ein Fütterungsverhältnis aus Anstellgut (oder Sauerteig, Levain, Starter – die Namen sind gleichwertig), Mehl und Wasser, und nichts wird gebacken. Ein Rezept nur aus diesen dreien ist immer ein Anstellgut, auch wenn ein Schritt den Ofen erwähnt („im ausgeschalteten Backofen mit Licht reifen lassen“, „bis zum nächsten Backen kühl lagern“). Erst eine Ofentemperatur oder ein Vorheiz-Schritt – oder weitere Zutaten wie Salz – machen daraus ein Brot. Mit einem Tag wie „Anstellgut“, „ASG“ oder „Auffrischen“ legst Du es im Zweifel von Hand fest; „Sauerteig“ als Tag reicht nicht, der steht auch auf Broten.

Anstellgut-Rezepte haben statt „Backvorgang eintragen“ die Schaltfläche **Anstellgut-Tagebuch** – ein Anstellgut wird gefüttert, nicht gebacken. Oben steht das Fütterungsverhältnis „Anstellgut : Mehl : Wasser“, aus den Zutaten des Rezepts berechnet und deshalb nicht von Hand änderbar. Darunter erfasst Du zu jeder Fütterung die **Reifezeit bis zum Höhepunkt** in Minuten, die **Raumtemperatur** in °C, auf Wunsch den **Schwimmtest** und eine Notiz zu Geruch und Konsistenz. Die bisherigen Fütterungen stehen darunter, neueste zuerst – so siehst Du, ob Dein Anstellgut schneller oder langsamer wird.

**Reifezeit-Schätzung.** Hast Du bei Fütterungen Reifezeit und Raumtemperatur notiert, sagt der Abschnitt darüber, wann das Anstellgut bei der heutigen Raumtemperatur reif ist: „Bei 22 °C reif nach etwa 6h 30m, aus 4 Fütterungen“. Die Temperatur stellst Du mit dem Stepper ein; vorbelegt ist die zuletzt notierte. Gerechnet wird mit der Bäckerregel, dass Gärung je 10 °C Wärme etwa zweieinhalbmal so schnell läuft: Jede frühere Fütterung wird auf eine Vergleichstemperatur umgerechnet, der mittlere Wert genommen und auf die heutige Temperatur zurückgerechnet. Ab drei Fütterungen mit mindestens 4 °C Unterschied lernt die App den Faktor Deines Anstellguts aus dem Tagebuch; es zählen die letzten acht Fütterungen, ein einzelner Ausreißer verfälscht nichts.

**Anstellgut-Diagramm.** Der Abschnitt **Diagramm → Reifekurve und Verlauf** zeichnet, was das Tagebuch weiß: die **Reifekurve** über die Raumtemperatur (Linie nach dem Modell, Punkte die gemessenen Fütterungen, eine gestrichelte Linie bei der heutigen Temperatur mit der geschätzten Reifezeit; der Stepper verschiebt sie), die **laufende Fütterung** – die jüngste ohne Ergebnis, nicht älter als zwei Tage – mit Fortschrittsbalken, „reif gegen 15:40“ und **Erinnern, wenn reif**, das eine Mitteilung zum vorhergesagten Höhepunkt setzt, den **Verlauf** der Fütterungen über die Zeit (Linie: Reifezeit umgerechnet auf 22 °C, steigt sie, wird das Anstellgut träger; Punkte: wie gemessen, ein Kreuz steht für einen misslungenen Schwimmtest) und den **Rhythmus** (Fütterungen in 30 Tagen, mittlerer Abstand, letzte und nächste Fütterung). Das Teilen-Symbol gibt das Tagebuch als **CSV** weiter, für eine Tabellenkalkulation. Gehört zu BakePlanner Pro.

Planst Du ein Anstellgut über **Planen** (oder läuft sein Rhythmus), legt BakePlanner zum Beginn der Fütterung einen Eintrag im Anstellgut-Tagebuch an – „geplant“, solange er in der Zukunft liegt – und keinen Eintrag in der Backhistorie. Der letzte Schritt erinnert Dich: „Fütterung abgeschlossen – Ergebnis im Anstellgut-Tagebuch eintragen“. Tippe dazu den Eintrag an und trage unter **Ergebnis eintragen** Reifezeit, Schwimmtest und Notiz ein. Der Rhythmus zählt ab dem Beginn der letzten Fütterung.

### Komponenten ändern

- **Hinzufügen**: Nummer und Name eingeben, **+**.
- **Bearbeiten**: Komponentenzeile antippen. Es öffnet sich „Komponente ändern“ mit Nummer, Name und der vollständigen Zutatenliste. Dort kannst Du Zutaten hinzufügen (**+**), löschen (Papierkorb) und durch Antippen einer Zutat im Dialog „Zutat ändern“ bearbeiten. Mit **Fertig** übernehmen, mit **Abbrechen** verwerfen.
- **Löschen**: Papierkorb neben der Komponente. Das Gesamtgewicht des Rezepts wird danach neu berechnet.

### Verarbeitungsschritte ändern

- **Hinzufügen**: Schritt, Beschreibung, Dauer eingeben, **+**. Die Dauer wie beim Anlegen in Minuten oder Stunden („1:30“, „1,5 h“). Startzeiten werden automatisch neu berechnet.
- **Bearbeiten**: Schrittzeile antippen → „Verarbeitungsschritt ändern“. Unter **Zeitfenster** gibst Du mit **Mindestens** und **Höchstens** an, wie kurz und wie lang der Schritt dauern darf („12 h“ und „18 h“); leer gelassen ist die Dauer fest, und ein Fenster braucht beide Werte in der richtigen Reihenfolge. Die Abschnitte richten sich nach dem Schritt: **Zeitfenster** gibt es für Schritte, die der Planer dehnen darf, **Ofen** für Schritte, die backen, vorheizen oder eine Ofentemperatur nennen – während Du tippst, wechselt die Anzeige mit. Unter **Ofen** trägst Du **Temperatur** und **Fallend auf** in °C ein und wählst bei **Schwaden** „Mit Schwaden“ oder „Ohne Schwaden“; leer gelassen liest die App den Ofen wie bisher aus dem Wortlaut. Bei einem Ofenschritt ohne gespeicherte Angaben sind die Felder beim Öffnen schon aus dem Wortlaut vorbelegt („bei 250 °C fallend auf 220 °C mit Schwaden backen“ ergibt 250, 220 und „Mit Schwaden“); **Fertig** übernimmt sie, so lassen sich alte Rezepte Schritt für Schritt nachziehen. Die Angaben stehen auf der Rezeptseite klein unter dem Schritt. Was die Backanleitung damit macht, steht in [Kapitel 7](#7-backanleitung-und-erinnerungen). Nach **Fertig** rechnet die App alle Startzeiten und die Bearbeitungsdauer neu. Beschreibt der Schritt Falt-Durchgänge während einer Ruhe („nach 30 und 60 Minuten dehnen und falten“), entstehen dabei die Falt-Schritte aus [Kapitel 8](#8-neues-rezept-anlegen) – auch bei einem alten Rezept, wenn Du den Schritt einmal öffnest und mit **Fertig** bestätigst.
- **Löschen**: Papierkorb neben der Zeile.

### Manuell speichern

Im Abschnitt **Speichern** stehen zwei Schaltflächen. Oben rechts in der Navigationsleiste findest Du sie außerdem im Menü hinter dem Speichern-Symbol.

- **Lokal** – speichert alles inklusive Bild, berechnet das Gesamtgewicht neu und bestätigt mit „Rezept wurde gespeichert“.
- **Öffentlich** – lädt eine Kopie des Rezepts für alle Nutzer sichtbar hoch. Die Rückfrage „Rezept veröffentlichen?“ erscheint auch hier.
- **Löschen** (oben links) – leert die Rezeptinhalte.

Nach einem erfolgreichen Upload ist **„Öffentlich“ deaktiviert**, weil das Rezept jetzt eine Kopie in der Datenbank besitzt – ein Rezept wird nur einmal veröffentlicht; Änderungen machst Du danach in der Rezept-Datenbank (siehe [Kapitel 5](#5-rezept-datenbank)).

Wurde diese Kopie später gelöscht (durch Dich oder die Moderation), erkennt die App das beim nächsten Öffnen und gibt die Schaltfläche wieder frei.

---

### Rezept-Varianten

Wer ein Rezept abwandelt, will später wissen, was anders war und wie es geworden ist. Dafür gibt es Varianten: eigene Rezepte, die mit ihrem Ursprungsrezept verbunden bleiben.

- **Woher Varianten kommen:** **Mehl ersetzen** und **Anstellgut-TA anpassen** (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)) legen ihre Kopie als Variante an und schreiben dazu, was sie geändert haben („Dinkelmehl 630 statt Weizenmehl 1050“, „TA 170 statt TA 172“). Für alles andere steht auf der Rezeptseite oben rechts unter **⋯ → Variante anlegen** ein Blatt: Du schreibst in einem Satz, was Du ändern willst (optional), **Anlegen** kopiert das Rezept als „Landbrot V1“, „Landbrot V2“ … (die nächste freie Nummer der Rezeptfamilie, gelöschte Nummern werden nicht neu vergeben) und öffnet es; die Änderung selbst machst Du dann mit **Bearbeiten**. Kopien aus früheren Versionen verbindet die App beim ersten Start von selbst mit dem Rezept, dessen Namen sie tragen.
- **Triebmittel tauschen** (oben rechts unter **⋯**) tauscht Sauerteig gegen Hefe oder umgekehrt – direkt im Rezept (**Im Rezept übernehmen**, nach einer Rückfrage; der Name bleibt) oder als neue Variante (**Variante anlegen**). Das Blatt zeigt, was das Rezept hat („Sauerteig: 420 g (82 % vom Mehl)“, „Stock- und Stückgare: 2 h“), und schlägt Menge und Zeit für das neue Triebmittel vor, zunächst mit der Zeit des Rezepts. Menge und Zeit hängen zusammen: Stellst Du mit − und + die Menge ein, rechnet die App die Zeit aus, und umgekehrt – doppelte Menge, gut 40 % kürzere Gare; Faustwerte für etwa 22 °C. Hefe gibt es als Frisch- oder Trockenhefe (ein Drittel der Menge). Beim Wechsel zu Hefe wandern Mehl und Wasser des Sauerteigs in den Hauptteig; eine Sauerteig-Komponente fällt weg und mit ihr der Schritt, in dem sie reift. Beim Wechsel zu Sauerteig kommt Anstellgut mit der TA aus den Einstellungen dazu, und sein Mehl und Wasser gehen vom Teig ab. So bleiben Mehl und Wasser des Teigs gleich, und die Schritte für Stock- und Stückgare bekommen die neue Zeit. **Worauf achten** nennt, was die App nicht für Dich erledigt: Roggen über 20 % braucht ohne Sauerteig Säure, das Anstellgut muss rechtzeitig gefüttert sein, und die Texte der Schritte nennen noch das alte Triebmittel. Die Variante trägt die Notiz „Hefe statt Sauerteig“ oder „Sauerteig statt Hefe“.
- **Auf der Variante** steht unter der Beschreibung **„Variante von …“** mit Deiner Notiz; Antippen öffnet das Ursprungsrezept. **Vergleichen** zeigt, was die App an Unterschieden findet: ersetzte, neue, weggefallene und anders gewogene Zutaten je Komponente, TA, Hydration und Teiggewicht vorher → nachher, Schritte mit anderer Dauer oder anderem Text. **Alle Varianten** öffnet die Tabelle der ganzen Familie (siehe unten).
- **Zur Hauptfassung machen** (auf der Variante): Die Variante tritt an die Stelle ihres Ursprungsrezepts, das Ursprungsrezept wird zu ihrer Variante mit der Notiz „Bisherige Hauptfassung“, und die übrigen Varianten hängen danach an der neuen Hauptfassung. Tragen beide Namen derselben Familie („Landbrot“ und „Landbrot V2“), tauschen sie die Namen, damit die Hauptfassung wieder „Landbrot“ heißt; Backvorgänge und Pläne bleiben bei ihrem Rezept.
- **Varianten im Vergleich:** **Im Vergleich** auf der Karte **Varianten** (oder **Alle Varianten** auf einer Variante) legt die ganze Familie nebeneinander – eine Spalte je Rezept, Zeilen für Teiggewicht, TA, Hydration, Vorteig-, Salz- und Hefeanteil, Gesamtdauer, Arbeitszeit und Gärzeiten, wie oft gebacken, die Bewertung der Backvorgänge, der letzte Backvorgang und jede Zutat je Komponente (Mengen des Rezepts, ohne Portionsfaktor). Zunächst stehen nur die Zeilen da, in denen sich die Rezepte unterscheiden; **Nur Unterschiede** in der Titelleiste schaltet auf alle Zeilen. Werte, die von der ersten Spalte abweichen, sind hervorgehoben; beim seitlichen Blättern bleiben die Zeilennamen stehen.
- **Auf dem Ursprungsrezept** erscheint unten die Karte **Varianten**: je Variante der Name, die Notiz (oder der gefundene Unterschied) und das Ergebnis aus ihrer Backhistorie – wie oft gebacken, zuletzt wann und mit welcher Bewertung und welchen Stichworten. So siehst Du auf einen Blick, welche Abwandlung besser war.
- **In der Rezeptliste** stehen die Varianten eingerückt mit einem Pfeil direkt unter ihrem Ursprungsrezept, Varianten einer Variante eine Stufe weiter eingerückt. Fehlt das Ursprungsrezept in der Liste (gefiltert oder gelöscht), steht die Variante für sich mit „Variante von …“ unter dem Namen. Bei „Fertig bis“ und „Vorrat aufbrauchen“ gilt deren Reihenfolge, ohne Einrückung. Im Filtermenü (Sterne-Symbol) lässt sich **Varianten anzeigen** ausschalten; dann zeigt die Liste nur die Rezepte selbst, ihre Varianten erreichst Du über die Rezeptseite.
- Löschst Du das Ursprungsrezept, bleiben die Varianten als eigenständige Rezepte erhalten. Eine Variante lässt sich wie jedes Rezept löschen.
- Die Sicherungsdatei (Formatversion 3) nimmt die Verbindung und die Notiz mit; ein einzeln geteiltes Rezept steht für sich.

## 10. Geplante Schritte (Liste und Timeline)

**Tab Zeitleiste.** Hier stehen alle Backschritte aus allen Rezepten, für die Du Erinnerungen gesetzt hast – chronologisch, rezeptübergreifend. Oben wechselst Du mit **Timeline / Liste** zwischen zwei Ansichten; die Timeline öffnet sich zuerst. Automatisch geplante Auffrischungen (siehe [Kapitel 9](#9-rezept-bearbeiten)) erscheinen erst zwei Tage vor ihrem Termin.

![Geplante Schritte als Liste: je Karte Rezeptbild, Startzeit, Dauer und Schritttext; die Karte „Weizensauerteig“ trägt neben dem Uhr-Symbol ein i-Symbol für die Zutaten](images/geplante-schritte-liste.png)

*Die Listenansicht zeigt im Leerzustand zugleich, wo neue Planungen angelegt werden.*

### Ansicht „Geplante Schritte“ (Liste)

Jeder Schritt ist eine Karte mit Rezeptbild, Rezeptname, Startzeit, Datum, Dauer und Anweisung. Antippen öffnet die Detailansicht mit Rezept, Beginn, Schrittnummer, Dauer und vollständiger Beschreibung.

**Zutaten einer Komponente nachschlagen** – über das **i-Symbol** auf der Karte. Es erscheint nur bei Schritten, die eine Komponente des Rezepts anmischen, etwa „Vorteig A herstellen“ oder „Hauptteig herstellen“. Ein Tippen öffnet die Zutaten genau dieser Komponente mit ihren Mengen, sodass Du direkt aus dem Plan heraus abwiegen kannst, ohne das Rezept zu öffnen. Die Mengen stehen in der Portionsgröße beziehungsweise dem Teiggewicht, mit dem Du den Plan gesetzt hast – bei ×2 also die doppelten Mengen, genau wie in den Erinnerungen.

Die App erkennt einen solchen Mischschritt daran, dass der Name einer Rezeptkomponente im Schritttext vorkommt. Bei Rezepten aus dem Bildimport weiß der Schritt ohnehin, zu welcher Komponente er gehört. Ein Schritt wie „Teig falten“ ohne Komponentennamen bekommt kein i-Symbol.

**Einen Schritt zeitlich verschieben** – über das Uhr-Symbol auf der Karte. Das Blatt zeigt oben Rezept, Schritt und den bisherigen Zeitpunkt („Bisher“) und, sobald Du Minuten eingegeben hast, den neuen („Neu“):

1. Minuten eingeben (maximal 1440, also 24 Stunden).
2. Richtung wählen: **Früher** oder **Später**.
3. **Betroffene Schritte** wählen: **Nur dieser Schritt** oder **Alle nachfolgenden** (alle späteren Schritte desselben Plans wandern um denselben Betrag mit, auch „Backvorgang ist beendet“ und Schritte, die zur selben Minute beginnen, aber in der Reihenfolge dahinter stehen). Ein Hinweis unter der Auswahl sagt, was sie bewirkt.
   Liegen frühere Schritte desselben Plans schon in der Vergangenheit und sind nicht erledigt, fragt die App vor dem Verschieben: **Als erledigt markieren und verschieben** nimmt sie aus dem Plan und verschiebt dann; **Abbrechen** lässt alles, wie es ist.
4. **Übernehmen**.

Die zugehörigen Erinnerungen werden automatisch mitverschoben. Liegt der neue Zeitpunkt in der Vergangenheit, lehnt die App das mit „Verschieben nicht möglich“ ab.

**Einen Schritt als erledigt abhaken** – über das **Häkchen-Symbol** auf der Karte oder durch Wischen der Zeile **nach rechts** und Tippen auf „Erledigt“. Der Schritt verschwindet aus dem Plan, seine Erinnerung wird mit entfernt, und die Leiste „Als Nächstes“ im Tab Rezepte sowie das Widget rücken zum nächsten Schritt weiter. Das ist dieselbe Aktion wie „Erledigt“ in der Mitteilung, nur direkt in der Liste.

**Löschen:**

- **Einzelner Schritt**: Zeile nach links wischen. Die zugehörige Erinnerung wird mit entfernt.
- **Alle Schritte**: Papierkorb-Schaltfläche unten rechts, dann „Alle löschen“. Das entfernt alle geplanten Schritte **und** alle anstehenden Erinnerungen – auch die von Rezepten, die Du nicht mehr backen willst.

**In Kalender eintragen.** „In Kalender eintragen“ im Teilen-Knopf der Leiste unten trägt die geplanten Schritte in Deinen Standardkalender ein, je Schritt einen Termin „Rezept: Schritt“ in seiner Dauer, mindestens eine Viertelstunde – so sieht der Haushalt, wann der Ofen belegt ist. Mit aktivem Rezeptfilter kannst Du nur dieses Rezept eintragen, sonst alle Pläne. iOS fragt beim ersten Mal um Erlaubnis; BakePlanner braucht nur Schreibzugriff und sieht Deine Termine nicht. Deshalb legt ein erneutes Eintragen neue Termine an statt alte zu ändern; verschobene Schritte trägst Du bei Bedarf noch einmal ein und löschst die alten Termine im Kalender.

**Backtag-Zettel.** Der Teilen-Knopf in der Leiste unten (er enthält auch „In Kalender eintragen“) bietet **Backtag-Zettel teilen**: ein PDF mit allen geplanten Schritten, Tag für Tag – Uhrzeit, Rezept, Schritt, Dauer und unter einem Anmisch-Schritt die Zutaten in der geplanten Menge. Zum Aufhängen in der Küche, wenn mehrere Brote an einem Tag gebacken werden. Mit aktivem Rezeptfilter enthält der Zettel nur dieses Rezept. Wie das Rezept-PDF gehört er zu BakePlanner Pro.

### Ansicht „Timeline“

Dieselben Schritte als **Ablaufplan**, wie ein Projektplan: Jeder Plan bekommt eine eigene Spur mit Rezeptbild und Name, jeder Schritt einen Balken, der so lang ist, wie der Schritt dauert. Die Farbe sagt, was zu tun ist – Mischen grün, Ruhen und Gare grau, Formen violett, Ofen blau, Backen gelb; eine Legende steht oben. Im Balken stehen Uhrzeit und Anweisung. Teilschritte, die in einen anderen Schritt fallen – das Dehnen und Falten während der Teigruhe, „Backofen anstellen“ während der Stückgare, das Zurückdrehen beim Einschießen –, erscheinen als Marke mit Uhrzeit auf dem Balken ihres Schritts. Eine karierte Fahne markiert „Backvorgang ist beendet“, eine rote Linie den jetzigen Zeitpunkt.

Die Zeitachse zeigt die vollen Stunden, am Tageswechsel mit Wochentag und Datum. Kurze Schritte bekommen so viel Platz, dass ihre Uhrzeit lesbar bleibt; eine lange Pause ohne jeden Schritt – die Nacht, in der der Sauerteig reift – wird zu einem schraffierten Band zusammengeschoben, das nennt, welche Zeit es überspringt („22:45 – 08:35 · 10h“). Mit **S / M / L** oben rechts wählst Du den Maßstab.

Im Hochformat läuft die Zeit von oben nach unten: Die Zeitachse steht links, die Pläne sind Spalten, und Du scrollst wie in der Liste. Im Querformat läuft die Zeit von links nach rechts mit einer Zeile je Plan, auf dem iPad genauso wie auf dem iPhone. Schritte, die gleichzeitig laufen – das Brühstück, während der Sauerteig reift –, teilen sich die Spur nebeneinander. Ein Tippen auf einen Balken oder eine Marke öffnet die Detailansicht des Schritts – mischt der Schritt eine Komponente an, stehen dort auch deren Zutaten in der geplanten Menge. Langes Drücken zeigt den vollständigen Text des Schritts samt Zutaten und bietet **Erledigt**, **Verschieben** und **Zutaten anzeigen** an, wie die Karte in der Liste. Langes Drücken auf den Kopf einer Spur (Bild und Name) bietet für diesen einen Plan **Backtag-Zettel teilen**, **In Kalender eintragen** und **Löschen** – das, wofür die Liste den Rezeptfilter hat. Mit Maus oder Trackpad genügt es, über einen Balken zu fahren, um den ganzen Text zu sehen.

![Geplante Schritte als Ablaufplan: Zeitachse links, ein Plan je Spalte, Balken in Schrittlänge](images/geplante-schritte-timeline.png)

*Oben wechselst Du zwischen Timeline und Liste.*

Sind keine Schritte geplant, steht in beiden Ansichten: „Keine geplanten Schritte – Setze Erinnerungen in der Backanleitung eines Rezepts.“

### Backmodus

Für die Arbeit in der Küche gibt es die Schaltfläche **Backmodus starten**: In Liste und Timeline schwebt dieselbe Leiste am unteren Rand, neben ihr der Papierkorb für „Geplante Schritte löschen“ und das Teilen-Symbol mit **Backtag-Zettel teilen** und **In Kalender eintragen**. Sie öffnet den aktuellen Schritt bildschirmfüllend in großer Schrift: oben Rezeptname und „Schritt 3 von 12“, darunter die Uhrzeit mit Countdown („in 42 Min.“) beziehungsweise „seit 5 Min.“, sobald der Schritt fällig ist, dann der Schritttext. Mischt der Schritt eine Komponente an, stehen deren Zutaten mit Mengen direkt darunter – dieselben wie hinter dem i-Symbol. Hat das Rezept nur eine Komponente, zeigt jeder Schritt die Zutaten, die er nennt – bei Gougères etwa „Eier, Käse und Sahne unterrühren“ genau diese drei; was kein Schritt nennt, steht beim ersten. Mengen in anderen Einheiten als g, kg und ml tragen den ungefähren Wert in Gramm dahinter, etwa „2 TL (≈ 10 g) Salz“ – so auch auf der Rezeptseite, in den Gesamtzutaten, der Einkaufsliste, den Erinnerungen und im PDF.

Unten liegen große Tasten, die sich auch mit Mehl an den Händen treffen lassen:

- **Zurück** und **Weiter** blättern durch alle Schritte des Plans.
- **Vorlesen** liest den Schritt und gegebenenfalls die Zutaten über den Lautsprecher vor, in der eingestellten App-Sprache. Ein zweiter Tipp (**Stopp**) bricht ab. Die Sprachausgabe ertönt auch bei stummgeschaltetem Gerät.
- **Erledigt** entfernt den Schritt samt Erinnerung aus dem Plan und springt zum nächsten.
- **Freihändig** (Mikrofon-Symbol oben links) lässt den Backmodus zuhören: Sage **„Weiter“**, **„Zurück“**, **„Erledigt“**, **„Vorlesen“**, **„Zutaten“**, **„Wie lange“** oder **„Stopp“** – auf Deutsch, Englisch oder Französisch, je nach App-Sprache. Die App antwortet mit Stimme, liest jeden neuen Schritt von selbst vor und meldet „Erledigt“ samt dem nächsten Schritt. Beim ersten Mal fragt iOS nach dem Mikrofon; die Spracherkennung läuft auf dem Gerät (iOS 26, das Sprachmodell wird einmal geladen). Solange die App selbst spricht, hört sie nicht zu. Ein Anruf oder der Wechsel in eine andere App beendet das Zuhören. Gehört zu BakePlanner Pro.

Der Backmodus öffnet mit dem Schritt, der gerade dran ist, und respektiert den Rezeptfilter der Liste. Solange er geöffnet ist, bleibt der Bildschirm an. **Schließen** oben rechts führt zurück zur Liste.

Solange der Backmodus geöffnet ist, ertönt zum Start jedes Schritts ein kurzer **Signalton**, auch wenn das iPhone stumm ist; im freihändigen Modus liest die App den Schritt danach vor. Die Mitteilung des Schritts kommt dann ohne eigenen Ton. Schritte, die schon fällig waren, als Du den Backmodus geöffnet hast, und Schritte mit [Wecker](#wecker) bekommen keinen Signalton. Abschalten lässt er sich unter *Einstellungen → Backplanung → Signalton im Backmodus*.

### Backmodus auf der Apple Watch

Auf einer gekoppelten Apple Watch gibt es BakePlanner als eigene App: den Backmodus fürs Handgelenk. Sie zeigt die geplanten Schritte so, wie das iPhone sie zuletzt übertragen hat – ein Schritt pro Seite, zu blättern mit der Krone: Rezeptname, „Schritt 3 von 12“, der Schritttext, die Uhrzeit mit „in 42 Min.“ beziehungsweise „seit 5 Min.“ und, wenn der Schritt eine Komponente anmischt, deren Zutaten mit Mengen (bei eigenen Rezepten). Die App öffnet mit dem Schritt, der gerade dran ist.

**Erledigt** nimmt den Schritt auf der Uhr sofort aus dem Plan und meldet ihn ans iPhone, das ihn samt Erinnerung aus dem Plan entfernt – ist das iPhone gerade nicht in Reichweite, holt es das nach, sobald die Verbindung wieder steht. Verschieben und Vorlesen bleiben dem iPhone vorbehalten. Der Plan kommt vom iPhone; auf dem iPad geplante Schritte erreichen die Uhr nicht (siehe Kapitel 11).

### Widget „Nächster Backschritt“

Den nächsten Schritt siehst Du auch ohne die App zu öffnen: BakePlanner bringt ein Widget für den Homescreen und den Sperrbildschirm mit. Es zeigt dieselbe Information wie die Leiste „Als Nächstes“ im Tab Rezepte – den anstehenden Schritt mit Uhrzeit und einem laufenden Countdown („in 1:42:10“), oder nach Ablauf der Zeit **„Jetzt fällig“** mit der verstrichenen Zeit. Ein Tippen öffnet direkt „Geplante Schritte“.

- **Klein**: Schritttext, Tag und Uhrzeit, Countdown.
- **Mittel**: zusätzlich der Rezeptname und zwei Knöpfe: **Erledigt** hakt den Schritt ab, ohne die App zu öffnen – das Widget rückt sofort zum nächsten Schritt weiter, die App nimmt den Schritt beim nächsten Öffnen aus dem Plan und entfernt seine Erinnerung. **Verschieben** öffnet die App mit dem Blatt „Schritt verschieben“ für diesen Schritt, weil die Erinnerungen mitwandern müssen.
- **Sperrbildschirm**: als rechteckiges Widget mit Schritttext und Countdown oder als einzeilige Anzeige neben der Uhr.

So fügst Du es hinzu: Homescreen lange gedrückt halten → **Bearbeiten** → **Widget hinzufügen** → **BakePlanner** auswählen → Größe wählen → **Widget hinzufügen**. Das Widget aktualisiert sich von selbst, sobald ein Schritt beginnt oder fällig wird, und bei jeder Änderung am Plan in der App. Ohne geplante Schritte zeigt es „Kein Schritt geplant“.

Das Widget verwendet die **Systemsprache** des Geräts, nicht die in den Einstellungen gewählte App-Sprache.

---

### Steuerelemente im Kontrollzentrum und auf der Aktionstaste

BakePlanner bringt zwei **Steuerelemente** mit, die Du im Kontrollzentrum, auf dem Sperrbildschirm oder auf der Aktionstaste ablegen kannst (Kontrollzentrum bearbeiten → Steuerelement hinzufügen → BakePlanner): **Schritt erledigt** hakt den gerade fälligen Schritt ab, genau wie der Knopf auf dem Widget, und **Geplante Schritte** öffnet die App bei den geplanten Schritten. Ist kein Schritt fällig oder in Reichweite, tut „Schritt erledigt“ nichts.

### Backtag planen

**Mehr → Backtag planen** in der Rezeptliste plant mehrere Brote auf einmal. Du wählst die Rezepte, die Uhrzeit, zu der das letzte fertig sein soll, und die Zahl der Backöfen (vorbelegt aus den Einstellungen). **Backtag berechnen** legt die Startzeiten: Das Brot mit dem längsten Backen ist zur Wunschzeit fertig, jedes weitere bekommt die späteste Viertelstunde davor, zu der sein Backen noch in einen Ofen passt – nicht mehr Brote gleichzeitig als Öfen, die **Backpause** aus den Einstellungen zwischen zwei Backvorgängen im selben Ofen eingehalten. Zwei Brote teilen sich einen Ofen nur, wenn der Ofen während der ganzen gemeinsamen Zeit auf derselben Temperatur steht – ein Brot, das von 250 auf 220 °C zurückdreht, teilt ihn nicht mit einem, das weiter 250 °C braucht. Außerdem werden nie zwei Teige zugleich geknetet, gefaltet oder geformt: Fällt die Handarbeit zusammen, rückt das zweite Brot um Viertelstunden weiter nach vorn. Schon geplante Backvorgänge und Arbeitsschritte anderer Rezepte zählen ebenso. Mit Ofenprofilen steht in jeder Zeile, in welchen Ofen das Brot kommt – die App verteilt sie nach der Reihenfolge der Backzeiten, ein Tipp auf den Ofen ändert ihn; **Alle planen** plant jedes Brot mit seinem Ofen.

Je Brot stehen Start, Fertig und die Ofenzeit. Ein Mond warnt vor Schritten in der Nacht, zwei Hände, wenn sich Handarbeit trotzdem nicht trennen ließ, ein rotes Dreieck, wenn innerhalb eines Tages kein Ofen frei wird, ein rotes Uhrensymbol, wenn das Brot schon hätte beginnen müssen – dann die Wunschzeit später wählen. **Alle planen** legt für jedes Brot Schritte, Erinnerungen und den Eintrag in der Backhistorie an, wie „Jetzt planen“ auf der Rezeptseite; ein Brot, das schon einen Plan hat, bekommt den neuen an dessen Stelle. Anstellgut-Rezepte stehen nicht zur Wahl, sie werden gefüttert, nicht gebacken. Gehört zu BakePlanner Pro.


---

## 11. Erinnerungen auf dem Sperrbildschirm

> **Android:** Erinnerungen kommen als Android-Benachrichtigung mit denselben Aktionen. Zustellzeit, Wecker und Sperrbildschirm sind anders, siehe [Kapitel 19](#19-bakeplanner-auf-android).

Jede Erinnerung erscheint als Mitteilung mit dem Titel **„Backhinweis“**, dem Untertitel „Gedrückt halten für Erledigt oder Verschieben“ und dem Schritttext als Inhalt.

**Zutaten in der Erinnerung.** Gehört der Schritt zum Anmischen einer Komponente, stehen unter dem Schritttext die Zutaten dieser Komponente mit ihren Mengen – dieselben, die in „Geplante Schritte“ hinter dem i-Symbol liegen:

> **Backhinweis**
> Vorteig A herstellen
>
> Zutaten für „Vorteig A“:
> • 200 g Weizenmehl 550
> • 200 g Wasser
> • 2 g Hefe

Das Banner zeigt nur die ersten Zeilen. Halte die Mitteilung gedrückt oder klappe sie im Mitteilungszentrum auf, um die ganze Liste zu sehen. Die Mengen entsprechen der Portionsgröße, die beim Setzen der Erinnerungen in der Backanleitung gewählt war.

**Halte die Mitteilung gedrückt**, um zwei Aktionen zu erhalten:

- **Erledigt** – der Schritt wird aus „Geplante Schritte“ entfernt.
- **Verschieben um …** – gib die Minuten direkt in der Mitteilung ein. Danach folgt eine Rückfrage: **„Sollen alle nachfolgenden Schritte dieses Rezepts ebenfalls verschoben werden?“** mit den Optionen **Nur diesen Schritt** und **Alle nachfolgenden**.

Beim Verschieben wird immer ab **jetzt** gerechnet: „30 Minuten“ heißt „in 30 Minuten von jetzt an“. Bei „Alle nachfolgenden“ wandern alle späteren Schritte desselben Rezepts um dieselbe Differenz mit – so bleibt eine Teigführung in sich schlüssig, auch wenn Du mal später dran bist.

Mitteilungen werden auch angezeigt, während die App im Vordergrund läuft.

### Wecker

Eine Mitteilung ist leise, wenn das iPhone stumm oder in einem Fokus ist – um drei Uhr nachts bleibt das Brot dann im Ofen. Unter *Einstellungen → Backplanung → Wecker* lässt Du ausgewählte Schritte zusätzlich als **Wecker** klingeln, die durch Stumm und Fokus hindurchgehen: **Ofenschritte** sind „Backofen anstellen“, der Schritt, mit dem der Teig in den Ofen kommt, und das Backende (bei einer Anstellgut-Fütterung klingelt nichts); **Alle Schritte** weckt bei jedem Schritt jedes Plans. Beim Einschalten fragt iOS einmal um Erlaubnis; lehnst Du ab, springt die Einstellung auf Aus zurück und sagt, wo Du es ändern kannst.

Der Wecker zeigt Rezept und Schritt, **Stopp** und **Erledigt**. Erledigt stoppt den Wecker und nimmt den Schritt aus dem Plan, samt Erinnerung, wie auf dem Widget. Die Wecker folgen dem Plan: Verschiebst Du einen Schritt, wandert sein Wecker mit; löschst Du den Plan oder hakst einen Schritt ab, ist der Wecker weg. Ein Wecker, dessen Zeit schon vorbei ist, wird nicht neu gestellt. Wecker gibt es nur auf dem Gerät, das den Plan gesetzt hat, wie die Erinnerungen.

### Live-Aktivität

Läuft ein Plan, zeigt BakePlanner den anstehenden Schritt zusätzlich als **Live-Aktivität**: auf dem Sperrbildschirm als eigene Kachel und auf iPhones mit Dynamic Island oben am Display. Zu sehen sind Schritttext, Rezeptname, Uhrzeit, der nächste Schritt danach („Danach 00:36 · Weizensauerteig …“) und ein laufender Countdown. Ist die Zeit gekommen, wechselt die Kachel auf **„Jetzt fällig“** und zählt die verstrichene Zeit hoch. Ein Tipp öffnet „Geplante Schritte“; auf der Dynamic Island klappt ein langer Druck die Ansicht auf.

Die Live-Aktivität erscheint, sobald ein Schritt weniger als acht Stunden entfernt ist – iOS beendet Live-Aktivitäten spätestens nach acht Stunden, deshalb nicht früher. Sie wird aktualisiert, wenn Du die App öffnest, einen Schritt als erledigt markierst oder verschiebst, und endet, wenn kein Schritt mehr in Reichweite ist. Beim ersten Mal fragt iOS, ob BakePlanner Live-Aktivitäten zeigen darf. Unter *Einstellungen → Backplanung → Live-Aktivität auf dem Sperrbildschirm* lässt sie sich ganz abschalten.

**Apple Watch.** Die Backhinweise erscheinen auf der Uhr, wenn Du die Erinnerungen auf dem **iPhone** gesetzt hast – Mitteilungen des iPhones werden an die gekoppelte Uhr weitergereicht. Auf dem iPad gesetzte Erinnerungen bleiben auf dem iPad. Mehr dazu in [Kapitel 7](#7-backanleitung-und-erinnerungen).

### Siri

Mit Teig an den Händen musst Du das Gerät nicht anfassen: BakePlanner versteht einige Sätze über **Siri**, ohne dass Du etwas einrichtest. Jeder Satz nennt den App-Namen, daran erkennt Siri, dass BakePlanner gemeint ist. Den Namen darfst Du deutsch oder englisch („Beik-Plänner“) aussprechen. Die Sätze gibt es auf Deutsch, Englisch und Französisch; Siri versteht die in ihrer eigenen Sprache.

| Was Du sagst | Was passiert |
|---|---|
| „Nächster Schritt in BakePlanner“ · „Was steht in BakePlanner als Nächstes an“ | Siri nennt den anstehenden Schritt mit Rezept und Uhrzeit, oder „Jetzt fällig“, wenn er dran ist. |
| „Schritt erledigt in BakePlanner“ | Markiert den fälligen Schritt als erledigt und nennt den nächsten. Ist der Schritt noch nicht fällig, fragt Siri nach. |
| „Nächsten Schritt in BakePlanner verschieben“ · „… nach hinten“ · „… vorziehen“ · „… nach vorne“ | Verschiebt den anstehenden Schritt um einige Minuten nach hinten oder nach vorne. Siri fragt „Um wie viele Minuten?“, die folgenden Schritte wandern mit. |
| „Wann muss ich in BakePlanner in den Ofen“ | Nennt den geplanten Backbeginn mit Uhrzeit. |
| „Roggensauer in BakePlanner gefüttert“ · „Sauerteig gefüttert in BakePlanner“ | Trägt eine Fütterung in das Anstellgut-Tagebuch ein. Ohne Namen fragt Siri, welcher Sauerteig gemeint ist; es zählen die Anstellgut-Rezepte (siehe [Kapitel 9](#9-rezept-bearbeiten)). |
| „Alle Sauerteige in BakePlanner gefüttert“ | Trägt für jeden Sauerteig eine Fütterung ein. Einer, der in der letzten Stunde schon eingetragen wurde, wird übersprungen. |
| „Wann habe ich Roggensauer in BakePlanner zuletzt gefüttert“ · „Letzte Fütterung in BakePlanner“ | Nennt Datum und Uhrzeit der letzten Fütterung. |

Dieselben Befehle stehen in der App **Kurzbefehle** unter BakePlanner und lassen sich dort in eigene Abläufe einbauen. Alles läuft im Hintergrund, die App muss dafür nicht geöffnet sein. Was Siri ändert, sieht man sofort in „Geplante Schritte“, im Widget und in der Live-Aktivität.

---

## 12. Backhistorie

### Backhistorie

**Tab Backhistorie.** Alle Backvorgänge in fünf Darstellungen, umschaltbar über die Symbole unter dem Titel; die Wahl bleibt gespeichert. **Liste**: neueste zuerst, mit Datum, Rezeptname, Kommentar und Fotos. **Galerie**: Kacheln mit dem ersten Foto des Backvorgangs (ersatzweise dem Rezeptbild), Rezeptname, Datum, Bewertung und Kommentar, auf dem iPhone zwei nebeneinander, auf dem iPad mehr. **Hit-Liste** und **Fotowolke** fassen die Historie je Rezept zusammen (siehe unten). Suche, Tags und Bewertungsfilter gelten in allen vier. Solange noch kein Backvorgang vorliegt, erklärt die leere Ansicht, woher Einträge kommen, und führt zu Deinen Rezepten.

- **Eintrag antippen** (Zeile oder Kachel) → „Backanmerkungen- / hinweise“: Kommentar bearbeiten, **Messwerte und Ergebnis** eintragen (siehe unten) und über **Fotomediathek** Fotos hinzufügen. Fotos lassen sich antippen und groß durchblättern. **Speichern** bestätigt mit „Historie wurde gespeichert“.
- **Eintrag löschen**: Zeile nach links wischen.
- **Suchen und filtern**: Suchfeld (Name/Tags) und Bewertungsfilter oben rechts.

In Liste und Galerie stehen die Messwerte eines Eintrags in einer Zeile unter dem Kommentar, etwa „Raum 22 °C · Teig 25 °C · Stockgare 3h 30m · Stückgare 1h 00m · Weizen 550 · offen, guter Ofentrieb“.

### Messwerte und Ergebnis

Freitext und Sterne allein reichen nicht, um beim nächsten Mal besser zu werden. Jeder Eintrag hat deshalb einen Abschnitt **Messwerte und Ergebnis**:

| Feld | Inhalt |
|------|--------|
| **Bewertung** | 1 bis 5 Sterne für diesen Backvorgang, unabhängig von den Sternen des Rezepts. Nochmaliges Tippen auf den gewählten Stern nimmt die Bewertung zurück. Die Sterne stehen in der Historie vorn in der Zeile der Messwerte und bei den **Varianten** eines Rezepts, damit sich deren Ergebnisse vergleichen lassen. |
| **Raumtemperatur**, **Teigtemperatur** | In °C, mit Komma oder Punkt („22,5“). Leer heißt „nicht gemessen“. |
| **Stockgare**, **Stückgare** | Die tatsächliche Dauer in Minuten; ab 60 Minuten wird darunter die Umrechnung gezeigt („= 3h 30m“). |
| **Mehl** | Das verwendete Mehl, als Freitext („Weizen 550, Dinkel 630“). |
| **Krume / Ofentrieb** | Zwei, drei Stichworte, durch Komma getrennt. Darunter stehen Wort-Chips für **Krume** (offen, dicht, saftig, trocken, gleichmäßig, großporig, klitschig) und **Ofentrieb** (guter Ofentrieb, wenig Ofentrieb, eingerissen, flach geblieben); Antippen setzt das Wort ins Feld oder nimmt es wieder heraus, ein gesetztes Wort trägt ein Häkchen. Eigene Worte kannst Du dazuschreiben. |

Die Zahlenfelder haben keine Return-Taste; neben dem gerade bearbeiteten Feld erscheint **Fertig**, um die Tastatur zu schließen.

Diese Angaben zeigt die Rezeptseite als Karte **Letztes Mal** (siehe [Kapitel 7](#7-backanleitung-und-erinnerungen)). Stock- und Stückgare samt Raumtemperatur fließen beim nächsten Planen in die Karte **Gare heute** ein, die daraus die Gärzeiten für die heutige Temperatur schätzt und sie auf Wunsch ins Rezept schreibt.

### Einen Backvorgang nachtragen

**Rezept → Backvorgang eintragen.** Backdatum wählen (bis zu 10 Jahre zurück), Kommentar schreiben, Messwerte und Ergebnis eintragen, Fotos aus der Mediathek hinzufügen, **Speichern**.

Ein Eintrag entsteht außerdem automatisch, wenn Du in der Backanleitung Erinnerungen setzt – zunächst mit dem Platzhalter „kein Kommentar erfasst“ und ohne Messwerte. Nach dem Backen erinnert die Karte „Letztes Mal“ auf der Rezeptseite daran, ihn zu ergänzen. Ersetzt oder löschst Du den Plan vor dem Backen, verschwindet dieser Eintrag wieder – es sei denn, Du hast schon einen Kommentar, ein Foto oder einen Messwert eingetragen. Dasselbe gilt für die Fütterung, die das Planen eines Anstellguts in sein Tagebuch schreibt.

### Hit-Liste und Fotowolke

**Backhistorie → Hit-Liste.** Alle Rezepte, die schon einmal gebacken wurden, sortiert nach der Anzahl der Backvorgänge – oben Deine Klassiker; bei gleicher Anzahl zuerst das zuletzt gebackene. Je Rezept stehen Platz, Rezeptbild, Name, „3× gebacken · zuletzt 12.10.2026“, die Bewertung, die neuesten Fotos aus den Backhistorien und rechts groß die Anzahl. Ein Tippen öffnet das Rezept. Die Hit-Liste war früher ein eigener Menüpunkt; sie ist dieselbe Historie, nach Rezept gruppiert.

**Backhistorie → Fotowolke.** Dieselben Rezepte als runde Wolke: Jedes Rezept ist ein Kreis mit dem Foto seines letzten Backvorgangs (ersatzweise dem Rezeptbild) und der Anzahl in der Ecke. Die Fläche des Kreises folgt der Anzahl – ein viermal so oft gebackenes Rezept bekommt einen doppelt so breiten Kreis. Das meistgebackene liegt in der Mitte, die anderen schmiegen sich spiralförmig darum. In größeren Kreisen steht der Name auf einem dunklen Band; die ganze Wolke wird auf den Bildschirm eingepasst. Ein Tippen öffnet das Rezept.

![Backhistorie als Fotowolke: ein Kreis je Rezept mit dem Foto des letzten Backvorgangs, das meistgebackene Brot groß in der Mitte, die selteneren klein darum](images/backhistorie-fotowolke.png)

*Die Fotowolke: Je öfter gebacken, desto größer der Kreis.*

---

### Statistik

**Backhistorie → Statistik.** Was Deine Backhistorie zusammengerechnet ergibt – immer für die Einträge, die Suche und Bewertungsfilter gerade zeigen, und nur für Backvorgänge, die schon vorbei sind (ein geplantes Backen in der Zukunft zählt noch nicht): Die Statistik gehört zu BakePlanner Pro.

- Oben vier Zahlen: **Brote gesamt**, **Dieses Jahr**, **Pro Monat** (seit dem ersten Backen) und, sobald Du Backvorgänge bewertet hast, die **Ø Bewertung** in Sternen.
- **Brote je Monat:** die letzten zwölf Monate als Balken, stille Monate bleiben leer.
- **Meistgebacken:** die sieben Rezepte mit den meisten Backvorgängen und ihrer Anzahl.
- **Bewertungen:** wie viele Backvorgänge ein bis fünf Sterne bekommen haben – erscheint, sobald ein Eintrag Sterne trägt.
- **Stückgare und Raumtemperatur:** jeder Backvorgang mit Raumtemperatur und gemessener Stückgare als Punkt, warme Küchen rechts, lange Garen oben – erscheint ab zwei solchen Einträgen und zeigt mit der Zeit, wie Dein Teig auf die Temperatur reagiert.
- **Krume und Ofentrieb:** wie oft Du „offen“, „dicht“, „guter Ofentrieb“ und die anderen Stichwörter vergeben hast.

Die Statistik lebt von den Messwerten in [Kapitel 12](#12-backhistorie): Je öfter Du Raumtemperatur, Garzeiten, Sterne und Stichwörter einträgst, desto mehr zeigt sie.

### Backjahr-Buch

**Backhistorie → Filter-Menü (⋯) → Backjahr-Buch …** macht aus einem Jahr Deiner Backhistorie ein PDF-Buch im A4-Format – zum Drucken, Binden oder Verschenken. Du wählst das Jahr (angeboten werden alle Jahre mit einem abgeschlossenen Backvorgang) und kannst einen Namen für das Titelblatt eintragen; das Blatt zeigt vorab, was das Buch enthält. **Backjahr-Buch teilen** erzeugt das PDF und öffnet das Teilen-Blatt. Das Buch gehört zu BakePlanner Pro.

### Backhistorie aus Fotos

**Backhistorie → Filter-Menü (⋯) → Backhistorie aus Fotos …** holt Jahre alter Brotfotos in die Backhistorie. Du wählst die Fotos aus der Mediathek, bis zu 200 auf einmal. Aus jedem liest die App das **Aufnahmedatum** (aus den Bilddaten, sonst aus der Mediathek, wenn Du den Zugriff erlaubst) und, wenn das Foto einen trägt, den **Titel** oder die Bildbeschreibung. Das **Rezept** schlägt sie nach dem Titel vor („Bergkruste 2021“ findet „Bergkruste (Sauerteigbrot …)“), sonst vergleicht sie das Foto auf dem Gerät mit Deinen Rezeptbildern und nimmt das ähnlichste – mit dem Hinweis, wie sicher der Vorschlag ist. In der Liste prüfst Du jede Zeile: Datum ändern oder nachtragen, Rezept im Menü wechseln, Zeile ausschalten oder wischen. Ein Rezept, das an diesem Tag schon einen Eintrag hat, wird übersprungen. **N Backvorgänge anlegen** schreibt die Einträge mit dem Foto und dem Titel als Kommentar; Bewertung und Messwerte trägst Du danach wie gewohnt nach. Ist ein Foto beim falschen Rezept gelandet, öffnest Du den Eintrag und wechselst oben im Menü **Rezept** – das geht bei jedem Eintrag der Backhistorie. Gehört zu BakePlanner Pro.

Was drinsteht:

- **Titelblatt:** „Mein Backjahr 2026“, das Foto des bestbewerteten Backvorgangs, Brote und Backtage, Dein Name, das meistgebackene Rezept.
- **Das Jahr in Zahlen:** Brote, Backtage, verbackenes Mehl und gekneteter Teig in Kilogramm (aus den Rezepten), Ø Bewertung, Lieblingsmehl (aus dem Feld *Mehl* der Backvorgänge), das längste Brot, dazu die zwölf Monate als Balken.
- **Monat für Monat:** jeder Monat mit Backvorgängen auf eigener Seite – die Fotos als Raster mit Datum, Rezept, Sternen, Stichwörtern und der ersten Zeile des Kommentars; Backvorgänge ohne Foto als Zeilen darunter.
- **Lieblingsrezepte:** die bis zu fünf meistgebackenen Rezepte als vollständige Rezeptseiten wie beim Rezept-PDF, mit dem besten Backfoto des Jahres, der Anzahl, der Ø Bewertung und den mittleren Messwerten.
- **Gelernt:** die Stückgare nach Raumtemperatur in Bändern von drei Grad („Bei 21 bis 23 °C: Stückgare im Mittel 1h 05m“), sobald zwei Backvorgänge gemessen sind, und die Häufigkeit der Stichwörter zu Krume und Ofentrieb.
- **Anstellgut:** Fütterungen im Jahr, die längste Pause, die Reifezeit im Winterhalbjahr und im Sommer – aus dem Anstellgut-Tagebuch.
- **Vorsätze:** eine Seite mit Linien für das nächste Jahr.

Je mehr Fotos, Sterne und Messwerte die Backhistorie hat, desto dicker wird das Buch. Ein Buch für das laufende Jahr lässt sich jederzeit erzeugen und am Jahresende noch einmal.

## 13. Einkaufsliste

### Zutaten auf eine Liste setzen

Gibt es noch keine Liste, erklärt die leere Ansicht unter „Einkaufsliste“ den Weg und führt mit **Eigene Rezepte öffnen** direkt zu den Rezepten.

**Rezept → Einkaufsliste** – bei eigenen wie bei öffentlichen Rezepten; das Blatt öffnet sich über dem Rezept.

1. **Portionsgröße.** Oben steht dieselbe Portionsgrößen-Steuerung wie unter Details und Backen, mit dem Gesamtgewicht. Die Zutaten kommen **mit diesem Faktor oder Teiggewicht** auf die Liste; bei ×2 also die doppelten Mengen. Der Fußtext nennt den Faktor.
2. **Neue Liste**: Datum wählen, **Erstellen**. Existiert für dieses Datum schon eine Liste, werden die Zutaten dort ergänzt.
3. **Bestehende Liste**: umschalten auf „Bestehende Liste“ und bei der gewünschten Liste **+** tippen. Zum Löschen die Zeile nach links wischen.

Bestätigt wird mit „Zutaten wurden auf die Einkaufsliste gesetzt“, bei einem Faktor ungleich 1,0 mit dem Zusatz „Die Mengen entsprechen dem Faktor …“. Anschließend erscheint der Verweis **„Einkaufslisten anzeigen“**.

### Die Liste spricht Deine Sprache

Die Zutatennamen stehen auf der Liste **immer in der App-Sprache**, auch wenn das Rezept englisch oder französisch ist. Bei öffentlichen Rezepten nimmt die App die bereits vorhandene Übersetzung; sonst übersetzt sie die Namen beim Erstellen auf dem Gerät – kurz erscheint „Zutatennamen werden übersetzt …“. Dabei gilt das Glossar der Bäckerbegriffe (siehe [Kapitel 5](#5-rezept-datenbank)). Gelingt die Übersetzung nicht, etwa ohne Sprachpaket und ohne Netz, kommen die Namen in der Rezeptsprache auf die Liste, und die Bestätigung sagt das. So lassen sich auch Zutaten aus einem deutschen und einem englischen Rezept auf einer Liste zusammenführen.

### Was auf die Liste kommt – und was nicht

Die App filtert bewusst, und zwar in jeder Sprache:

- **Nicht aufgenommen** werden **Wasser** (auch Schüttwasser, water, eau), **Salz** (auch Meersalz, salt, sel) und alles, was man selbst ansetzt: **Anstellgut, Sauerteig, Levain, Lievito Madre, Poolish, Biga**. Gekauft wird dagegen, was nur so klingt – Rosenwasser, Kokosmilch, gesalzene Butter, Sauerteigpulver oder Sauerteigextrakt bleiben auf der Liste.
- **Nicht aufgenommen** werden Zutaten ohne Einheit oder ohne verwertbare Menge.
- **Eier zählt die Liste in Stück**, in jeder Sprache: „120 g Eier“ werden zu „2 St Eier“, aufgerundet, bei ×2 zu 4 Stück.
- **Gleiche Zutaten werden zusammengefasst.** Dabei werden Temperaturangaben aus dem Namen entfernt: „Milch 30 °C“ und „Milch“ gelten als dieselbe Zutat, ebenso „Frischhefe“ und „Hefe“, „Eier“ und „Ei“, „Weizenmehl Type 550“ und „Weizenmehl 550“ oder „Walnüsse, gehackt“ und „Walnüsse“. Groß-/Kleinschreibung und Umlaute spielen keine Rolle.
- **Einheiten werden umgerechnet**, wenn sie dieselbe Basiseinheit haben: 0,5 kg + 200 g werden zusammengerechnet, EL und ml ebenfalls. g und ml bleiben getrennt.

### Einkaufslisten ansehen

**Tab Einkaufslisten.** Je Liste stehen das Datum („Einkaufsliste vom …“), die enthaltenen Rezepte und darunter die Zutaten mit Menge und Einheit – **nach Regalen gruppiert**, in der Reihenfolge eines Gangs durch den Laden: Mehl & Getreide, Milchprodukte & Eier, Backzutaten, Nüsse, Saaten & Trockenfrüchte, Obst & Gemüse, Gewürze & Kräuter, Öle, Fette & Flüssiges, Sonstiges. Die Zuordnung liest die App aus dem Zutatennamen, deshalb sind auch ältere Listen gruppiert.

Ein Tipp auf eine Zutat öffnet **Menge ändern**: Menge, Einheit und Bruch gelten dann für diese Liste, das Rezept bleibt unverändert; dort lässt sich die Zutat auch entfernen. Das Papierkorb-Symbol neben der Zeile entfernt sie direkt. **Löschen** entfernt die ganze Liste nach Rückfrage.

**Gebindegrößen.** Die Liste nennt, was Du im Laden wirklich kaufst: Vor der Zutat steht die übliche Packung, die den Bedarf deckt, der Bedarf selbst in Klammern – „1 kg Weizenmehl 550 (200 g)“, „42 g Frischhefe (6 g)“, „6 Stück Eier (2 St)“. Mehl gibt es in 1 kg, 2 kg und 2,5 kg (darüber mehrere Packungen), Flocken, Grieß und Schrot ab 500 g, Hefe im 42-g-Würfel, Trockenhefe im 7-g-Päckchen, Backpulver im 15-g-Päckchen, Butter in 250 g, Salz und Zucker in 500 g und 1 kg, Honig, Sirup und Malz in 250 g und 500 g, Quark und Joghurt in 250 g und 500 g, Nüsse, Saaten und Trockenfrüchte ab 100 g, Eier zu 6 oder 10. Flüssiges, Gewürze, Obst und Gemüse stehen weiter mit dem Bedarf da; deckt sich der Bedarf mit einer Packung, entfällt die Klammer. „An Erinnerungen senden“ übernimmt die Zeilen so, wie sie dastehen.

### Vorrat

Der Tab **Vorrat** führt, was Du zu Hause hast: Mehle, Saaten, Hefe – nach denselben Regalen wie die Einkaufsliste. Je Posten stehen Name, Menge in g, kg oder Stück, auf Wunsch die **Mindesthaltbarkeit** und eine Notiz. **+** legt einen Posten an; beim Namen schlägt die App die Zutaten Deiner Rezepte vor, damit Vorrat und Rezepte dasselbe meinen („Weizenmehl 550“). Ein Tipp auf einen Posten ändert ihn, Wischen nach links entfernt ihn.

Posten, die in den nächsten 14 Tagen ablaufen oder schon abgelaufen sind, stehen oben unter **Bald aufbrauchen** und sind orange beziehungsweise rot markiert.

**Aus der Einkaufsliste in den Vorrat.** Jede Zeile einer Einkaufsliste hat neben dem Papierkorb ein Paket-Symbol **In den Vorrat übernehmen**, die Kopfzeile der Liste eines für **Eingekauft**. Beide öffnen das Blatt **Eingekauft**: Je Zeile stehen der Bedarf („Benötigt: 200 g“) und die gekaufte Menge in g, kg oder Stück, vorbelegt mit der Packung von der Liste – trage ein, was Du wirklich gekauft hast; ein Wechsel von g auf kg rechnet die Zahl um. **Buchen** bucht jede Zeile mit Menge auf den Posten gleichen Namens – oder legt ihn an; Gramm und Kilogramm werden dabei zusammengerechnet – und nimmt sie von der Liste. Eine Zeile mit leerer Menge bleibt auf der Liste; bleibt nichts übrig, wird die Liste gelöscht.

**Abgleich mit den Rezepten.** Sobald etwas im Vorrat steht, zeigt die Rezeptseite eine Karte **Vorrat**: „Alle 5 Zutaten sind im Vorrat“ oder „3 von 5 Zutaten im Vorrat“ mit dem, was fehlt – „Es fehlen 200 g Roggenmehl 1150“ –, gerechnet in der gewählten Portionsgröße. Wasser, Salz und Anstellgut zählen nicht, sie stehen auch nicht auf der Einkaufsliste. Zutaten treffen sich über den Namen – „Frischhefe“ und „Hefe“, „Eier“ und „Ei“, „Walnusskerne“ und „Walnüsse“, „Meersalz“ und „Salz“ gelten dabei als dasselbe, „Trockenhefe“ oder „Eigelb“ nicht; Typenangaben zählen gleich („Weizenmehl 550“, „Type 550“, „T550“; italienisch „Farina 00“ und „Farina tipo 00“), „Weizenmehl Vollkorn“ ist „Weizenvollkornmehl“, und Zusätze wie „frisch“, „gehackt“, „zart“ oder „weich“ spielen keine Rolle; nutze beim Anlegen die Vorschläge aus den Rezepten, dann passt es. Mengen ab 1000 g zeigt der Vorrat in Kilogramm. Die vollständige Sicherung (siehe [Kapitel 14](#14-einstellungen)) nimmt den Vorrat mit; Reservierungen gehören zu den Plänen des Geräts und bleiben draußen.

- **Einkaufsliste:** Im Formular steht der Schalter **Vorrat abziehen** (voreingestellt an). Was im Vorrat ist, kommt nicht auf die Liste, Teilmengen werden gekürzt – 500 g gebraucht, 300 g da, 200 g auf die Liste. Ist alles da, sagt die App das statt eine leere Liste anzulegen.
- **Filter und Sammlung:** Das Filtermenü hat den Schalter **Aus dem Vorrat**, die Chip-Reihe die gleichnamige Sammlung: nur Rezepte, deren Zutaten in der gespeicherten Menge vollständig da sind.
- **Beim Planen – Reservierungen:** Sobald Du ein Brot planst („Jetzt planen“, Backtag, wiederkehrende Pläne), reserviert die App, was es in der geplanten Portionsgröße verbraucht. Der Bestand selbst bleibt, aber **Verfügbar = Bestand − Reservierungen**: Rezeptkarte, Einkaufsliste und die Sammlung „Aus dem Vorrat“ rechnen mit dem Verfügbaren, und beim Backtag siehst Du vor „Alle planen“, was für alle gewählten Brote zusammen fehlt. Im Vorrat steht unter dem Posten „davon 250 g reserviert“. Wird ein Plan gelöscht oder ersetzt, sind seine Mengen sofort wieder frei. Erreicht ein Plan sein Ende („Backvorgang ist beendet“), wird die Reservierung zur Abbuchung: der Bestand sinkt. Das passiert beim nächsten Öffnen der App oder wenn Du im Backmodus einen Schritt erledigst – auch für Pläne, die ein anderes Gerät angelegt oder gelöscht hat.
- **Letzte Abbuchungen:** Der Vorrat führt die Abbuchungen beendeter Pläne auf. **Rückgängig** bucht die Menge zurück, wenn ein Brot doch nicht gebacken wurde.
- **Nach dem Backen ohne Plan:** Trägst Du einen Backvorgang für ein Rezept ein, das keinen Plan hatte, fragt die App **Vorrat abbuchen?** und zeigt, was von welchem Posten abgeht – bei zwei Packungen desselben Mehls zuerst von der, die früher abläuft. Ein geplantes Brot wird nicht noch einmal gefragt, es ist über seinen Plan abgebucht.
- **Fütterungen:** Auch eine Fütterung des Anstellguts verbraucht Mehl. Trägst Du sie im Anstellgut-Tagebuch ein oder planst Du das Anstellgut-Rezept, reserviert die App das Mehl des Rezepts (Anstellgut und Wasser zählen nicht) und bucht es zur Zeit der Fütterung ab – eine schon gemachte Fütterung sofort. Eine geplante Fütterung, die Du vorher löschst, gibt ihr Mehl wieder frei; eine gebuchte machst Du unter **Letzte Abbuchungen** rückgängig.

**Haltbarkeit.** Unter *Einstellungen → Vorrat → Erinnerung vor Ablauf* schickt BakePlanner 14 Tage vor der Mindesthaltbarkeit eines Postens eine Mitteilung, morgens um 9 Uhr. Die Sammlung **Vorrat aufbrauchen** in der Chip-Reihe – auch als Schalter im Filtermenü – zeigt die Rezepte, die etwas von dem verbrauchen, was bald abläuft oder schon abgelaufen ist, das Rezept mit dem größten Verbrauch zuerst. Unter jedem steht, was es aufbraucht: „Verbraucht 450 g Roggenmehl 1150, haltbar bis 20.11.2026“.

Der Vorrat liegt wie Rezepte und Einkaufslisten in Deiner iCloud und gehört zu BakePlanner Pro.


---

## 14. Einstellungen

> **Android:** Einige Einstellungen gibt es dort nicht, die Sprache wählst Du in den Android-Einstellungen, und Pro entfällt – siehe [Kapitel 19](#19-bakeplanner-auf-android).

**Tab Rezepte → Mehr (⋯) → Einstellungen.** Die Einstellungen gelten auf allen Deinen Geräten: Sie wandern über iCloud mit, zusammen mit den gesicherten Sammlungen und den eigenen Einheiten. Nur die Sprache, die Einwilligung zur Cloud-Analyse und die Listenfilter bleiben je Gerät.

![Einstellungen von BakePlanner: oben BakePlanner Pro mit „Pro freischalten“ und „Käufe wiederherstellen“, darunter Allgemein mit Sprache und dem Schalter „Neue Rezepte veröffentlichen“ und Rezepte mit Standard-Portionsgröße, Detailansicht, Bäckerprozenten, „Gesamtzutaten zuerst zeigen“ und Anstellgut TA 200](images/einstellungen.png)

*Oben steht BakePlanner Pro, darunter – wenn CookPlanner oder CremePlanner noch fehlen – „Weitere Apps“, dann Sprache, Standardwerte und Vorgaben für die Backplanung. Weiter unten folgen die Bereiche Datenschutz & KI, Moderation, Konto und Hilfe.*

**An Erinnerungen senden.** Der Checklisten-Knopf neben „Löschen“ (**Einkaufsliste an Erinnerungen senden**) schickt alle Einträge der Liste in die App Erinnerungen. Beim ersten Mal wählst Du die Liste dort – am besten Deine Einkaufsliste: Eine Liste vom Typ „Einkaufsliste“ ordnet die Zeilen nach Abteilungen und lässt sich mit der Familie teilen – oder eine eigene Liste „BakePlanner“, die dann angelegt wird. Erneutes Senden ergänzt neue Zeilen und ändert geänderte Mengen; was dort schon steht oder abgehakt ist, bleibt, doppelt wird nichts. Die Meldung danach sagt, wie viel neu, geändert oder schon da war; **Andere Liste wählen** wechselt die Liste. iOS fragt einmal um Erlaubnis für die Erinnerungen.

### Allgemein

| Einstellung | Beschreibung |
|-------------|--------------|
| **Sprache** | Systemsprache, Deutsch, Englisch oder Französisch. Wirkt auf die Oberfläche sowie auf Datums- und Zeitformate. |
| **Neue Rezepte veröffentlichen** | Vorbelegung des Schalters **Veröffentlichen** beim Anlegen eines Rezepts. Standard: aus – neue Rezepte bleiben auf dem Gerät. |

### Rezepte

| Einstellung | Beschreibung |
|-------------|--------------|
| **Standard-Portionsgröße** | Wert, mit dem Rezepte geöffnet werden: 0,5 / 1,0 / 1,5 / 2,0. Standard: 1,0. |
| **Detailansicht verwenden** | Ein: Komponenten und Schritte aller öffentlichen Rezepte werden schon beim Laden der Liste mitgeladen – Rezepte öffnen sich schneller, der erste Ladevorgang dauert länger und braucht mehr Daten. Aus: Details werden erst beim Öffnen eines Rezepts geladen. Standard: ein. |
| **Bäckerprozente anzeigen** | Ergänzt in der Komponentenansicht hinter jeder gewogenen Zutat ihren Anteil am Mehl der Komponente (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)). Standard: aus. |
| **Gesamtzutaten zuerst zeigen** | Stellt die Gesamtzutaten an den Anfang der Rezeptansicht, noch vor Bild, Bewertung und Beschreibung – praktisch beim Abwiegen. Gilt für eigene und öffentliche Rezepte. Standard: aus. |
| **Gesamtzutaten vollständig** | Nimmt Wasser und Salz in die Gesamtzutaten auf, stellt die Mehle an den Anfang und ergänzt hinter jeder gewogenen Zutat ihren Anteil am gesamten Mehl des Rezepts – die Bäckerformel des ganzen Rezepts, etwa „350 g Wasser · 70 %“. Gilt auch für das PDF. Standard: aus. |
| **Anstellgut** | Teigausbeute Deines Anstellguts, mit der die App eine Anstellgut-Menge ohne TA-Angabe im Rezept in Mehl und Wasser aufteilt. 120 bis 300 in Fünferschritten. Standard: TA 200. |
| **Lievito Madre** | Dasselbe für Lievito Madre. Standard: TA 150. |
| **Meine Anstellgut-TAs** | Die Teigausbeuten, bei denen Du Deine Anstellgute führst, durch Komma getrennt („190, 210, 220“). Sie erscheinen beim Anpassen der Anstellgut-TA als Schnellwahl (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)). Standard: 150, 180, 200, 220. |
| **Eigene Einheiten** | Zeigt, wie viele Du angelegt hast, und führt zur Verwaltung. Siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen). |

### Sicherung

Die **vollständige Sicherung** steht in den Einstellungen im Abschnitt **Sicherung**: **Vollständige Sicherung erstellen** schreibt alle eigenen Rezepte samt Bildern, die Backhistorie mit Fotos, das Anstellgut-Tagebuch und den Vorrat in eine Datei und bietet sie im Teilen-Blatt an – für „In Dateien sichern“, iCloud Drive oder Mail. **Sicherung wiedereinspielen** liest eine solche Datei zurück: Rezepte und Vorratsposten, die noch fehlen, kommen dazu, Vorhandenes wird nie überschrieben. Jedes Rezept erkennt die App dabei an seiner Kennung wieder, auch wenn Du es inzwischen umbenannt hast; ein anderes Rezept gleichen Namens bleibt unberührt, und das aus der Sicherung kommt daneben dazu. Fehlende Backvorgänge und Fütterungen werden ergänzt. Gelingt das Einspielen nicht ganz, bleibt alles, wie es war. Einstellungen und geplante Schritte sind nicht Teil der Datei. Die Auswahl einzelner Rezepte bleibt im Menü **Mehr (⋯)** der Rezeptliste, wie auf Android. Der Export der eigenen Rezepte ist frei – Deine Daten bleiben immer übertragbar.

| Eintrag | Wirkung |
|---------|---------|
| **Rezepte exportieren** | Zeigt Deine eigenen Rezepte zum Anhaken, mit **Alle auswählen** oben rechts. **Exportieren** schreibt die Auswahl samt Bildern in eine Datei und bietet sie im Teilen-Blatt an – etwa für „In Dateien sichern“, Mail oder AirDrop. Der Schalter **Mit Backhistorie, Anstellgut-Tagebuch und Vorrat** nimmt Deine Einträge mit (Fotos auf Bildschirmgröße verkleinert) und dazu den Vorrat mit Mengen, Haltbarkeit und Notizen. Alle auswählen und den Schalter einschalten ergibt die vollständige Sicherung – etwa vor einem Gerätewechsel; einige Rezepte ohne Schalter sind eine Weitergabe. |
| **Rezepte importieren** | Liest eine solche Datei oder ein einzeln exportiertes Rezept ein. Importierte Rezepte landen als **neue** eigene Rezepte, mit Backhistorie und Anstellgut-Tagebuch aus der Datei; bestehende werden nie überschrieben. Enthält die Datei einen Vorrat, kommen die Posten dazu, die Dein Vorrat dem Namen nach noch nicht hat – vorhandene Posten bleiben, wie sie sind, auch beim zweiten Einlesen derselben Datei; die Meldung nennt beide Zahlen. Eine Sicherung mit Backhistorie, Anstellgut-Tagebuch oder Vorrat liest erst diese App-Version; ältere melden, die Datei stamme aus einer neueren Version. |

Ein einzelnes Rezept exportierst Du auf seiner Seite über **Rezept exportieren** (neben „Rezept teilen“) – ohne Backhistorie und Anstellgut-Tagebuch, die gehören Dir. Die Datei lässt sich an andere weitergeben, die sie über **Mehr (⋯) → Rezepte importieren** einlesen – ein Weg außerhalb der Rezept-Datenbank, etwa für Rezepte aus Büchern.


Die Sicherungsdatei bleibt unter **5 MB**, damit sie sich per Mail, AirDrop und Teilen-Menü problemlos weitergeben lässt: Wird sie mit den Bildern in voller Kameraauflösung größer, verkleinert die App die Rezeptbilder und Fotos der Backhistorie beim Schreiben schrittweise – nur so weit wie nötig, eine kleine Sicherung behält scharfe Bilder. Reicht das bei sehr vielen Fotos nicht, lässt sie die Fotos der Backhistorie weg; die Rezeptbilder bleiben immer dabei. Rezepte und Einträge selbst ändern sich nicht.

### Übersetzung

| Einstellung | Beschreibung |
|-------------|--------------|
| **Öffentliche Rezepte automatisch übersetzen** | Betrifft nur die Rezept-Datenbank. Ein: Rezepte werden automatisch in Deine App-Sprache übersetzt, das Globus-Symbol entfällt. Aus: ein Rezept zeigt zunächst die Sprache, in der es geschrieben wurde, und Du wählst die Sprache selbst über das Globus-Symbol (siehe [Kapitel 5](#5-rezept-datenbank)). Standard: ein. |

### Backplanung

| Einstellung | Beschreibung |
|-------------|--------------|
| **Vorheizzeit** | 0–120 Minuten in 5er-Schritten. Wird beim Setzen der Erinnerungen verwendet, um den automatischen Schritt „Backofen anstellen“ vor den letzten Schritt zu legen. Standard: 15 Minuten. |
| **Vorheizzeit mit Backstein** | 0–180 Minuten in 5er-Schritten. Ersetzt die Vorheizzeit, wenn ein Schritt des Rezepts einen Backstein oder Backstahl nennt. Standard: 45 Minuten. |
| **Backöfen** (eigener Abschnitt über der Backplanung) | Deine Öfen als Profile: Name, Vorheizzeit, Vorheizzeit mit Backstein, ob der Ofen heißer oder kälter läuft, als der Regler zeigt (bis ±30 °C in 5er-Schritten), und der **Umluft-Abschlag** (5–40 °C, Standard 20 °C) – um wie viel der Regler bei Umluft weiter herunter geht. Ob Umluft läuft, wählst Du bei jedem Backvorgang im Planungsblatt, nicht hier. **Geplant wird mit** ist der Ofen, den das Planungsblatt vorschlägt; dort und beim Backtag wählst Du je Brot einen anderen. Der Plan nimmt dessen Vorheizzeiten, und die Ofenschritte nennen die Reglereinstellung – „Backofen anstellen (250 °C, am Regler 240 °C)“, „Backofen auf 220 °C zurückdrehen (am Regler 210 °C)“. Der Backmodus zeigt die Reglereinstellung auch bei Schritten, die selbst eine Temperatur nennen. Mit Ofenprofilen entfallen die Zeilen Vorheizzeit, Vorheizzeit mit Backstein und Backöfen; die Zahl der Öfen ist die Zahl der Profile. **Ofen hinzufügen** gehört zu BakePlanner Pro; Wischen nach links löscht einen Ofen. |
| **Backpause** | 0–120 Minuten. Mindestabstand zwischen zwei Backvorgängen im selben Ofen. Standard: 10 Minuten. |
| **Backöfen** | 1–6. Wie viele Backvorgänge gleichzeitig laufen dürfen. Die Planprüfung meldet erst dann einen Fehler, wenn mehr Rezepte zur selben Zeit backen, als Öfen da sind; die Backpause gilt je Ofen. Standard: 1. |
| **Tagesbeginn** | 0–23 Uhr. Ab wann Du morgens ansprechbar bist. Standard: 6 Uhr. |
| **Tagesende** | Zwischen Tagesbeginn und 23 Uhr. Standard: 23 Uhr. |
| **Live-Aktivität auf dem Sperrbildschirm** | Zeigt den anstehenden Schritt als Live-Aktivität auf Sperrbildschirm und Dynamic Island. Aus beendet eine laufende sofort. Standard: an. |
| **Kalender beim Planen prüfen** | Liest beim Planen Deine Kalendertermine und meldet im Planungsblatt und beim Backtag, wenn ein Termin auf einen Moment fällt, an dem Du gebraucht wirst: Kneten, Falten, Formen, das Einschalten des Ofens, das Ein- und Ausschießen. Ruhezeiten zählen nicht, ganztägige Termine und als „frei“ markierte auch nicht. iOS fragt beim ersten Mal nach dem vollen Kalenderzugriff; die App liest nur, sie ändert nichts. Gehört zu BakePlanner Pro. Standard: aus. |
| **Wecker** | Aus, Ofenschritte oder Alle Schritte: Welche Schritte zusätzlich zur Erinnerung als Wecker klingeln, auch bei Stumm und in einem Fokus (siehe [Kapitel 11](#11-erinnerungen-auf-dem-sperrbildschirm)). Beim Einschalten fragt iOS einmal um Erlaubnis. Standard: aus. |
| **Signalton im Backmodus** | Ist der Backmodus offen, ertönt zum Start jedes Schritts ein Signalton, auch bei Stumm (siehe [Backmodus](#backmodus)). Schritte mit Wecker klingeln mit dem Wecker. Standard: an. |
| **Vorrat → Erinnerung vor Ablauf** | Eine Mitteilung 14 Tage vor der Mindesthaltbarkeit eines Postens, morgens um 9 Uhr (siehe [Kapitel 13](#13-einkaufsliste)). Beim Einschalten fragt iOS einmal um Erlaubnis. Pro. Standard: aus. |

> **Hinweis:** Nur die beiden **Vorheizzeiten** verschieben tatsächlich Schritte. **Backpause, Backöfen, Tagesbeginn und Tagesende** verändern den Plan nicht – die App prüft ihn aber dagegen und warnt in der Backanleitung, wenn ein Schritt in Deine Nachtruhe fällt oder mehr Backvorgänge zusammentreffen, als Öfen da sind (siehe [Kapitel 7](#7-backanleitung-und-erinnerungen)).

### Datenschutz & KI

Hier steht, ob die **geschützte Cloud-KI** beim Rezeptimport benutzt werden darf (siehe [Kapitel 8](#8-neues-rezept-anlegen)).

| Eintrag | Wirkung |
|---------|---------|
| **KI-Analyse beim Rezeptimport** | **Zugelassen**, wenn Du der Cloud-KI zugestimmt hast, sonst **Nur lokal**. Ein Tippen öffnet die Seite **Datenschutz bei KI**. |
| **Einwilligung zur Cloud-KI widerrufen** | Erscheint nur nach einer Einwilligung. Nimmt sie zurück und stellt die Analyseart auf „Nur auf diesem Gerät“. |

Die Seite **Datenschutz bei KI** erklärt, welche Daten eine Cloud-Analyse überträgt, an wen, wozu und was davon gespeichert bleibt (Kurzfassung in [Kapitel 16](#16-datenschutz-moderation-und-nutzungsbedingungen)). Auch dort lässt sich die Einwilligung widerrufen. Erteilt wird sie nur beim Import selbst, nachdem die App die Übertragung erklärt hat. Ein Widerruf gilt für alle künftigen Analysen; bereits abgeschlossene bleiben davon unberührt.

### Konto

Hier meldest Du Dich mit Apple an. Die Anmeldung ist **freiwillig** und erfüllt zwei Zwecke:

- **Autorenkennung.** Ohne Anmeldung gehören Deine veröffentlichten Rezepte der anonymen Kennung dieser Installation – sie geht mit der App verloren und ist auf einem zweiten Gerät eine andere. Mit der Anmeldung gehören sie Deinem Apple-Konto: Du kannst sie auf jedem Gerät, auf dem Du angemeldet bist, bearbeiten und löschen, auch nach einer Neuinstallation.
- **Moderationsrechte.** Ist Deine Kennung dafür freigeschaltet, erscheint zusätzlich der Hinweis **Administrator**, und öffentliche Rezepte lassen sich löschen – über das ⋯-Menü, die Rezeptseite oder ein Wischen in der Rezept-Datenbank.

Es werden **weder Name noch E-Mail-Adresse abgefragt** – die App braucht nur die Kennung selbst. War Deine bisherige Nutzung anonym, bleibt sie beim Anmelden erhalten: bereits von diesem Gerät veröffentlichte Rezepte gehören danach weiter Dir.

| Schaltfläche | Wirkung |
|--------------|---------|
| **Mit Apple anmelden** | Erzeugt bzw. verbindet Dein Konto. |
| **Abmelden** | Zurück zur anonymen Nutzung. Die unter dem Konto veröffentlichten Rezepte bleiben in der Datenbank; bearbeiten kannst Du sie wieder, sobald Du erneut angemeldet bist. Die App bestätigt mit **„Du bist abgemeldet“**; eine erneute Anmeldung zur Bestätigung verlangt sie **nicht** – die gehört allein zum Löschen des Kontos. |
| **Konto löschen** | Entfernt das Konto endgültig (siehe unten). |

**Konto löschen** fragt zuerst nach. Danach passiert Folgendes:

- Die Anmeldung wird aufgehoben und das Konto gelöscht; die App läuft anonym weiter.
- **Veröffentlichte Rezepte bleiben** für alle Nutzer sichtbar. Sie gehören danach keinem Konto mehr, Du kannst sie also selbst nicht mehr löschen – tu das vorher, wenn Du sie nicht in der Datenbank lassen willst.
- **Rezepte auf dem Gerät bleiben erhalten.** Sie gehören dem Gerät und Deiner iCloud, nicht dem Konto.

Das lässt sich nicht widerrufen. Liegt Deine letzte Anmeldung länger zurück, verlangt Apple aus Sicherheitsgründen eine erneute Anmeldung – das Blatt „Erneut anmelden“ erscheint, danach läuft das Löschen von selbst weiter.

Für das normale Backen, die eigenen Rezepte und das Stöbern in der öffentlichen Datenbank ist **keine Anmeldung erforderlich**.

### Moderation

Hier nimmst Du zurück, was Du in der Rezept-Datenbank ausgeblendet hast.

| Eintrag | Wirkung |
|---------|---------|
| **Blockierte Autoren** | Anzahl der Autoren, die Du blockiert hast. |
| **Blockierungen aufheben** | Hebt alle Blockierungen auf. Die Rezepte dieser Autoren erscheinen **sofort** wieder in der Liste. |
| **Von Dir gemeldete Rezepte** | Anzahl der Rezepte, die Du gemeldet hast. |
| **Meldungen auf diesem Gerät zurücknehmen** | Entfernt die Ausblendung, die Dein Gerät sich gemerkt hat. |

**Der Unterschied ist wichtig:** Blockieren ist eine reine Geräteeinstellung, deshalb wirkt das Aufheben unmittelbar. Eine Meldung blendet das Rezept dagegen für alle Nutzer aus – zurücknehmen kann das nur ein Administrator. Dein Zurücknehmen hier greift also erst, *nachdem* das Rezept wieder freigegeben wurde; bis dahin bleibt es unsichtbar, auch für Dich.

Beide Listen gelten nur für dieses Gerät und werden nicht über iCloud abgeglichen.

### Hilfe

Von hier aus öffnest Du im Browser das **Benutzerhandbuch** (dieses Dokument), die Seite **Hilfe und Kontakt** mit der E-Mail-Adresse für Fragen und Fehlermeldungen, die **Datenschutzerklärung** und das **Impressum**. Alle Seiten erscheinen in der Sprache, die in der App eingestellt ist. Darunter stehen **Benutzerkennung teilen** – schickt die anonyme Kennung dieser Installation über das Teilen-Menü, etwa wenn der Support danach fragt – und die **Version** der App mit Build-Nummer, die Du bei Fehlermeldungen nennen kannst.

### BakePlanner Pro

Sobald der Kauf freigeschaltet ist, zeigen die Einstellungen den Abschnitt **BakePlanner Pro** mit dem Preis, **Pro freischalten**, **Käufe wiederherstellen** und **Code einlösen**. Mit **Code einlösen** gibst Du einen Angebotscode ein, den Du vom Entwickler bekommen hast; er schaltet Pro kostenlos frei, genau wie ein Kauf. Pro ist ein **Einmalkauf**, kein Abo, gilt auf allen Geräten mit Deinem Apple-Konto und lässt sich in der Familienfreigabe teilen. Dazu gehören: Rezepte als PDF teilen, Rezepte weitergeben, wiederkehrende Backpläne, Einkaufslisten, Widgets, Live-Aktivität, Vorrat, Backtag planen, eigene Sammlungen mit „Fertig bis“, Backstatistik, Rezept nach Bäckerprozent, das Backjahr-Buch, Ofenprofile, der freihändige Backmodus, das Anstellgut-Diagramm, die Kalender-Konfliktprüfung und die Backhistorie aus Fotos, außerdem Cloud-Importe ohne Monatslimit. Der Kern der App bleibt frei: Rezepte, Zeitplan mit Erinnerungen, Backmodus, Backhistorie, Rezept-Datenbank, die Rechner und die Sicherung.

**Wer die App schon hatte, bevor es Pro gab,** behält, was die App an seinem Installationstag konnte – dauerhaft und ohne Kauf. Funktionen, die erst später dazukamen, gibt es wie für alle anderen mit dem Kauf; der Abschnitt in den Einstellungen sagt das dazu. Erkannt wird das am Installationsdatum bei Apple, es übersteht also auch einen Gerätewechsel.

### Weitere Apps

Unter dem Pro-Abschnitt stellt **Weitere Apps** die beiden Schwester-Apps vor: **CookPlanner** (Kochen gegen die Uhr) und **CremePlanner** (Kosmetik selbst rühren). Ein Tipp öffnet die Seite der App im Browser, von dort geht es in den App Store. Eine App, die schon auf dem iPhone ist, fehlt in der Liste; sind beide da, entfällt der Abschnitt.

---

## 15. Einheiten, Mengen und Portionsgrößen

### Portionsgröße oder Teiggewicht

Jede Rezeptansicht skaliert die Mengen auf zwei Arten:

- **Portionsgröße** – der Faktor 0,5 / 1,0 / 1,5 / 2,0 wie bisher; 1,0 ist das Rezept, wie es gespeichert ist.
- **Teiggewicht** – daneben steht ein Feld mit dem aktuellen Gesamtgewicht als Vorgabe. Tippst Du ein Zielgewicht in Gramm ein, etwa 2000, rechnet die App alle Zutaten auf dieses Teiggewicht um; der Portionsregler zeigt dann keine Auswahl mehr. Ein Tipp auf einen Faktor löscht das Feld wieder.

Umgerechnete Mengen werden so gerundet, wie man sie abwiegt: ab 10 g auf ganze Gramm, darunter auf eine Nachkommastelle („2,7 g Hefe“). Bruchangaben wie „1/2 Würfel“ bleiben bei den Faktoren 0,5 bis 2,0 Brüche („3/4 Würfel“) und werden bei einem freien Teiggewicht zu Dezimalzahlen („0,7 Würfel“). Portionsgröße und Teiggewicht gelten für **das ganze Rezept** – Rezeptseite, Backanleitung und Einkaufsliste –, für die Zutaten in den Erinnerungen, die Du anschließend setzt, und für die Rechner „Mehl ersetzen“ und „Anstellgut-TA anpassen“, wenn Du sie aus dem Rezept heraus öffnest.

### Bäckerprozente

Unter *Einstellungen → Rezepte → Bäckerprozente anzeigen* ergänzt die Komponentenansicht hinter jeder gewogenen Zutat ihren Anteil am Mehl der Komponente, etwa „319 g Wasser · 62 %“. Als Mehl zählt, was „Mehl“, „Schrot“, „Grieß“, „Dunst“, „Flour“ oder „Farine“ im Namen trägt, außerdem Altbrot und Semmelbrösel (einmal gebackenes Mehl, etwa im Brühstück) – nicht aber Leinsamenschrot, Flocken, Kleie oder Nuss- und Mandelmehle. Eine Komponente ohne Mehl zeigt keine Prozente; Stückangaben und ganze Komponenten als Zutat („1 gesamtes Brühstück“) ebenfalls nicht. Die Prozente ändern sich nicht mit der Portionsgröße. Dieselben Prozente über das ganze Rezept – bezogen auf alles Mehl aller Komponenten – zeigen die Gesamtzutaten mit *Gesamtzutaten vollständig*.

### Teigausbeute und Hydration

Auf der Rezeptseite steht unter dem Gewicht die Zeile **„TA 172 · Hydration 72 %“**: die Teigausbeute (TA = Mehl plus Wasser je 100 g Mehl) und die Hydration (Wasser je Mehl) über **alle Komponenten** des Rezepts. Ein Tipp öffnet die Aufschlüsselung mit Mehl und Wasser in Gramm, dem Wert jeder einzelnen Komponente, den Anstellgut-Anteilen und den Zutaten, die nicht mitgezählt wurden.

Gerechnet wird nach der Bäckerkonvention:

- **Mehl** ist, was auch die Bäckerprozente als Mehl zählen (siehe oben).
- **Schüttflüssigkeit zählt voll**: Wasser, Milch, Buttermilch, Bier, Wein, Molke, Saft und Hefewasser – auch wenn Milch physikalisch nur zu knapp 90 % aus Wasser besteht. So passen die Zahlen zu dem, was Backbücher und Blogs angeben. Milchpulver und Weinstein zählen nicht.
- **Anstellgut wird aufgeteilt**: 20 g Anstellgut mit TA 200 sind 10 g Mehl und 10 g Wasser, mit TA 150 sind es 13 g Mehl und 7 g Wasser. Die TA nimmt die App aus dem Zutatennamen, wenn dort „TA 200“ oder „100 % Hydration“ steht; sonst aus *Einstellungen → Rezepte → Anstellgut* bzw. *Lievito Madre*. Biga (TA 150), Poolish (TA 200) und Pâte fermentée (TA 165) haben ihre TA per Definition. Die Aufschlüsselung sagt bei jedem Anstellgut, woher die TA stammt.
- **Saaten, Flocken, Fett, Eier, Zucker und Salz** zählen weder als Mehl noch als Wasser. Schwerere davon stehen in der Aufschlüsselung unter „Nicht gezählt“, damit Du siehst, was die Zahl nicht enthält.
- **Komponenten zählen genau einmal.** Steht im Hauptteig „gesamter Sauerteig“, geht der Sauerteig über diese Zeile ein, nicht doppelt. Steht dort „200 g Sauerteig“, obwohl die Komponente 300 g ergibt, zählt sie zu zwei Dritteln. Nennt der Hauptteig den Sauerteig gar nicht, werden die Komponenten einfach addiert.

Die Zeile fehlt bei Rezepten ohne erkanntes Mehl. Beim Bild-Import vergleicht die App dieselbe Rechnung mit der im Buch gedruckten Teigausbeute und warnt bei Abweichung.

**Vorfermentiertes Mehl und Hinweise.** Die Aufschlüsselung nennt außerdem, wie viel Mehl schon vor dem Hauptteig gärt – in Sauerteig, Poolish, Biga oder Vorteig und im Anstellgut selbst – in Gramm und als Anteil am gesamten Mehl; Brüh- und Quellstücke zählen nicht dazu. Darunter stehen **Hinweise**, wenn Salz oder Hefe weit von den üblichen Bäckerprozenten abweichen: Salz unter 1,5 oder über 2,5 Prozent des Mehls (üblich sind 1,8 bis 2,2), Frischhefe über 2 Prozent, Trockenhefe über 1 Prozent. Nach einem Import fängt das eine falsch gelesene Menge ab; bei einem eigenen Rezept ist es nur ein Fingerzeig. Ein Rezept ganz ohne Salz bekommt keinen Hinweis.

### Mehl ersetzen

Du hast kein Weizenmehl 1050, aber Dinkelmehl 630? Mehle werden **1:1 nach Gewicht** getauscht; was sich ändert, ist das Wasser, weil jedes Mehl anders bindet. Zwei Wege:

- **Im Rezept:** Auf der Rezeptseite sind Mehlzeilen antippbar (Pfeil-Symbol dahinter). Das Blatt **Mehl ersetzen** zeigt die erkannte Mehlsorte, lässt das Ersatzmehl nach Getreide und Type wählen und rechnet vor: die Wasseränderung der Komponente („+20 g“ oder „−20 g“), Teigausbeute und Hydration vorher und nachher. Hat die Komponente kein Wasser, nimmt die App ihre Schüttflüssigkeit (Milch, Bier); hat sie keine, sagt sie es. **Kopie mit Ersatz anlegen** schreibt den Tausch in eine neue Variante des Rezepts („Landbrot V1“, siehe [Kapitel 9](#9-rezept-bearbeiten)) und öffnet sie; das Original bleibt unverändert. Nur die Kopie eines öffentlichen Rezepts, das kein eigenes Ursprungsrezept hat, trägt weiter das Datum im Namen. In dieser Kopie heißt die Schaltfläche **Änderung übernehmen**: Ein zweites Mehl oder eine Anstellgut-Anpassung ändert die Kopie direkt, der Name bleibt, und es entsteht keine weitere Kopie.
- **Als Rechner:** **Rezepte → Mehr (⋯) → Rechner → Mehl ersetzen** für eine freie Menge – Menge, Mehl im Rezept, Ersatzmehl.

Dazu kommen Hinweise zur Führung: Dinkel kürzer kneten und ein Quell- oder Kochstück erwägen, Roggen versäuern, Emmer und Einkorn in der Kastenform, Vollkorn quellen lassen, grobes Schrot über Nacht einweichen oder brühen, zusätzliches Wasser nach und nach einarbeiten. Die Wasserwerte sind Richtwerte relativ zu Weizen 550 (Dinkel 630 −4 %, Weizenvollkorn +10 %, Roggen 1150 +12 % …) – Mehle schwanken je nach Mühle und Ernte, der Teig hat das letzte Wort. Neben den Typenmehlen und Vollkorn stehen für Weizen, Dinkel, Roggen, Emmer und Einkorn auch **Schrot, mittel** und **Schrot, grob** zur Wahl; Schrot bindet so viel Wasser wie das Vollkornmehl desselben Getreides, grobes Schrot lässt Du über Nacht quellen oder brühst es.

### Anstellgut-TA anpassen

Verlangt ein Rezept „100 g Anstellgut TA 150“, Du führst Deines aber bei TA 210, stimmt die Rechnung nicht mehr: Dein weicheres Anstellgut bringt weniger Mehl und mehr Wasser mit. Die App gleicht das aus, sodass **das Mehl aus dem Anstellgut gleich bleibt**: Anstellgutmenge = Rezeptmenge × TA vorhanden ÷ TA im Rezept, hier 140 g statt 100 g, und die zusätzlichen 40 g Wasser kommen aus dem Wasser derselben Komponente heraus. Teigausbeute und Gesamtgewicht des Teigs bleiben, wie das Rezept sie meint; bei festerem Anstellgut läuft es umgekehrt.

- **Im Rezept:** Auf der Rezeptseite sind Zeilen mit Anstellgut, Sauerteig oder Lievito Madre antippbar (Tropfen-Symbol). Das Blatt **Anstellgut-TA anpassen** zeigt die erkannte TA – aus dem Zutatennamen oder, wenn dort keine steht, aus den Einstellungen, was das Blatt dazusagt. Darunter wählst Du die vorhandene TA: Deine **Anstellgut-TAs** aus den Einstellungen als Schnellwahl, daneben ein Stepper für jeden anderen Wert. Das Ergebnis nennt Anstellgut vorher → nachher, die Wasseränderung, Teigausbeute und Hydration. **Kopie mit Anpassung anlegen** schreibt alles in eine neue Variante des Rezepts („… V2“) und öffnet sie – in einer schon angepassten Kopie heißt die Schaltfläche **Änderung übernehmen** und ändert die Kopie direkt; die neue TA steht dann im Zutatennamen („Anstellgut TA 210“), damit die Teigausbeute sie weiter richtig liest.
- **Als Rechner:** **Rezepte → Mehr (⋯) → Rechner → Anstellgut-TA** für eine freie Menge – Menge, TA im Rezept, vorhandene TA.

Nicht angeboten wird die Anpassung bei Zeilen, die auf eine Komponente des Rezepts verweisen („200 g Sauerteig“ bei einer Komponente „Sauerteig“): deren TA ergibt sich aus der Komponente selbst. Poolish und Biga haben ihre TA per Definition. Reicht das Wasser der Komponente nicht aus, geht die App nicht unter null und nennt die fehlenden Gramm. Dazu kommen Hinweise: weicheres Anstellgut gärt schneller und milder, festeres langsamer und kräftiger; bei großen TA-Sprüngen das Anstellgut vorher in ein bis zwei Fütterungen umstellen.

### Teigtemperatur

**Rezepte → Mehr (⋯) → Rechner → Teigtemperatur** rechnet nach der Bäckerformel aus, wie warm das **Schüttwasser** sein muss, damit der Teig nach dem Kneten die gewünschte Temperatur hat. Du gibst die **Zieltemperatur** des Teigs ein, die **Raumtemperatur**, die Mehltemperatur (meist gleich der Raumtemperatur) und bei Rezepten mit Sauerteig oder Vorteig dessen Temperatur. Die **Reibungswärme** ist die Wärme, die der Teig beim Kneten zusätzlich aufnimmt: Vergleiche nach dem Kneten die gemessene Teigtemperatur mit der Zieltemperatur und passe den Wert an – einmal kalibriert, gilt er für jedes Rezept und bleibt gespeichert. Ergibt die Rechnung Wasser, das zu kalt oder zu heiß wäre, sagt der Rechner das.

### Teigeinlage aus der Form

**Rezepte → Mehr (⋯) → Rechner → Teigeinlage** rechnet aus, wie viel Teig in eine Form passt, und öffnet auf Wunsch ein Rezept gleich auf dieses Gewicht skaliert.

- **Kastenform und runde Form:** Innenmaße in Zentimetern (Länge, Breite, Höhe beziehungsweise Durchmesser und Höhe); bei schrägen Wänden die Breite auf halber Höhe. Daraus das Volumen und mit dem **Füllfaktor** die Teigeinlage: Weizen hell und Toast etwa 0,35–0,40 g je ml, Mischbrot 0,45, Roggen, Vollkorn und Saaten 0,50–0,55. Die **Teigart** setzt den Faktor, ein Stepper lässt ihn Dich feinjustieren – nach dem ersten Backen weißt Du, ob Deine Form mehr oder weniger verträgt. Beispiel: 30 × 11 × 8 cm sind 2,6 l, für Mischbrot etwa 1.190 g Teig.
- **Gärkörbchen rund und oval:** Hier gibt es keine Formel, sondern die Nennwerte der Anbieter, nach dem Durchmesser (rund) beziehungsweise der Länge (oval) am oberen Rand: 500 g bei Ø 18 cm, 750 g bei Ø 20 cm, 1.000 g bei Ø 22 cm, 1.500 g bei Ø 25 cm, 2.000 g bei Ø 28 cm; oval 22, 25, 28, 32 und 35 cm. Zwischen den Größen rechnet die App linear. Die Teigart korrigiert den Nennwert: Roggen- und Vollkornteig +20 %, lockerer Weizenteig −10 %.
- **Rezept auf dieses Gewicht skalieren** öffnet eines Deiner Rezepte mit der Teigeinlage als Zielgewicht; Zutaten, Plan und Einkaufsliste rechnen damit, das Rezept selbst bleibt unverändert.
- **Vom Rezept aus:** Das Waagen-Symbol neben dem Feld **Teiggewicht** auf der Rezeptseite öffnet denselben Rechner als Blatt, auch bei öffentlichen Rezepten. **Als Teiggewicht übernehmen** trägt das Ergebnis in das Feld ein und schließt das Blatt. Die **Teigart** ist dabei aus den Mehlen und Saaten des Rezepts vorbelegt: bis 10 % Roggen, Vollkorn und dunkle Mehle am Mehl gilt als Weizen hell, ab 50 % Roggen, Vollkorn und Schrot oder ab 15 % Saaten, Flocken und Nüssen als Roggen/Vollkorn, dazwischen Mischbrot. Mehl in Vorteigen und Sauerteigen zählt mit, Anstellgut nicht.

Die Maße und die Teigart merkt sich die App, denn man hat ein paar Formen, nicht jedes Mal eine neue.

### Kühlgare

**Rezepte → Mehr (⋯) → Rechner → Kühlgare** rechnet eine Kühlschrankgare auf Deinen Kühlschrank um. Ein Rezept führt den Teig etwa 48 Stunden bei 2 °C, Dein Kühlschrank hat aber 6 °C: Dann gärt der Teig deutlich schneller.

- **Rezept:** Temperatur und Dauer aus dem Rezept, dazu auf Wunsch die Hefe in Gramm.
- **Dein Kühlschrank:** seine Temperatur (die App merkt sie sich, sie gilt auch für die Karte **Kühlgare heute**) und wie umgerechnet wird: **Zeit behalten** nennt die Hefe für dieselbe Dauer (48 h bei 6 °C: 44 % der Hefe), **Hefe behalten** die Dauer mit derselben Hefe (etwa 21 h), **Eigene Zeit** die Hefe für eine Dauer, die Du wählst.
- **Abkühlen mitrechnen:** Ein warm eingestellter Teig braucht Stunden, bis er kalt ist, und gärt in dieser Zeit kräftig weiter – Teiglinge etwa 1½ Stunden, eine Teigwanne 3 bis 4. Mit der **Teigtemperatur beim Einstellen** und der Größe (**Teiglinge** oder **Teigwanne**) rechnet die App diese Phase mit; der Unterschied zwischen zwei Kühlschränken wird dadurch kleiner.

Unter 0,5 g Hefe schlägt der Rechner vor, die Hefe in Wasser aufzulösen und einen Teil davon abzunehmen, weil sich so kleine Mengen kaum wiegen lassen. Die Werte sind Faustwerte: Stell den Teig an den kältesten Platz, prüf die Temperatur mit einem Thermometer und achte auf den Teig.

### Verfügbare Einheiten

Die Einheit wählst Du über ein **Auswahlmenü** (Kurzform – Langform). Eintippen kannst Du sie nicht: eine Einheit trägt eine Umrechnung und nicht bloß einen Namen, und die muss die App kennen. Fehlt Dir eine, legst Du sie als **eigene Einheit** an (siehe unten).

Steht in einem importierten oder aus der Datenbank übernommenen Rezept eine Einheit, die die App nicht kennt, zeigt das Feld ein **Warndreieck** und einen roten Rahmen. Dann fehlt die Umrechnung, und diese Zutat geht nicht ins Gesamtgewicht ein.

**In anderen Sprachen.** Gespeichert wird immer das deutsche Kürzel aus der Tabelle unten. Auf Englisch und Französisch zeigt die App dafür eigene Kürzel und Namen, etwa „tsp“ und „c. à c.“ für TL, „tbsp“ und „c. à s.“ für EL oder „cup“ und „tasse“ für Tas, mit Plural („2 cups“). Die Rezepte selbst ändern sich dabei nicht: Ein Wechsel der Sprache wirkt sofort auf alle Rezepte, auch auf öffentliche anderer Autoren.

**Beim Import** aus Bildern oder von einer Internetseite stellt die App englische und französische Einheiten auf die eigenen um: „tsp“, „teaspoon“ und „c. à c.“ werden TL, „tbsp“ und „c. à s.“ werden EL, „cup“ wird Tas, „pinch“ und „pincée“ werden Pr und so fort. Pfund- und Unzenangaben (lb, oz) rechnet sie gleich in Gramm um, weil das englische Pfund (454 g) nicht das deutsche (500 g) ist. Einheiten, die sie nicht kennt, übernimmt sie unverändert; sie tragen dann das Warndreieck.

**Gewichtsbasiert (Basis Gramm)**

| Kurz | Einheit | entspricht |
|---|---|---|
| g | Gramm | 1 g |
| kg | Kilogramm | 1000 g |
| mg | Milligramm | 0,001 g |
| pfd | Pfund | 500 g |
| Pr | Prise | 1 g |
| Msp | Messerspitze | 0,05 g |
| Bd | Bund | 10 g |
| Sc | Scheibe | 25 g |
| Rolle | Rolle | 275 g |
| Pck | Päckchen | 11 g |
| Handvoll | Handvoll | 25 g |
| ei | Ei | 60 g |
| ei(s) | Ei, Größe S | 50 g |
| ei(m) | Ei, Größe M | 60 g |
| ei(l) | Ei, Größe L | 70 g |
| ei(xl) | Ei, Größe XL | 80 g |

**Volumenbasiert (Basis Milliliter)**

| Kurz | Einheit | entspricht |
|---|---|---|
| ml | Milliliter | 1 ml |
| cl | Zentiliter | 10 ml |
| dl | Deziliter | 100 ml |
| l | Liter | 1000 ml |
| mass | Mass | 1000 ml |
| TL | Teelöffel | 5 ml |
| EL | Esslöffel | 15 ml |
| Tas | Tasse | 200 ml |
| Ss | Schuss | 10 ml |
| Sp | Spritzer | 0,27 ml |
| Tr | Tropfen | 0,067 ml |

**Gezählt**

| Kurz | Einheit | entspricht |
|---|---|---|
| St | Stück | gezählt |

### Eigene Einheiten

Fehlt eine Einheit – etwa „Becher“ oder „Würfel“ für Hefe – legst Du sie selbst an: **Einstellungen → Rezepte → Eigene Einheiten**.

| Feld | Bedeutung |
|------|-----------|
| **Name** | Die Langform, etwa „Becher“. |
| **Kürzel** | Was im Auswahlmenü und in den Zutatenlisten steht, etwa „Be“. Muss noch frei sein. |
| **Gemessen in** | **Gramm**, **Milliliter** oder **gezählt**. |
| **Umrechnung** | Wie viel eine Einheit davon enthält – bei einem Becher etwa 250 Milliliter. Bei „gezählt“ entfällt das Feld. |

Warum die Umrechnung Pflicht ist: davon leben die Gesamtzutaten, die Bäckerprozente und die Einkaufsliste. Ohne sie würde „2 Becher Mehl“ als 2 Gramm zählen.

Deine eigenen Einheiten stehen danach im Auswahlmenü neben den mitgelieferten. Zum Entfernen wischst Du den Eintrag nach links oder tippst oben rechts auf **Bearbeiten**. Sie gelten nur auf diesem Gerät und werden nicht über iCloud abgeglichen.

> **Vorsicht beim Löschen:** Rezepte, die eine gelöschte Einheit verwenden, behalten sie als Text – die App kennt sie dann aber nicht mehr und zeigt das Warndreieck. Lege sie in diesem Fall einfach wieder an.

### Umrechnung in Gewicht

Für das **Gesamtgewicht** des Rezepts rechnet die App Volumenangaben in Gramm um und berücksichtigt dabei die Dichte gängiger Backzutaten – zum Beispiel Mehl 0,66, Wasser 1,0, Öl 0,8, Honig 1,3, Zucker 1,0, Puderzucker 0,6, Butter 1,0, Kakao 0,6, Stärke 0,6, Nüsse und Mandeln 0,5, Grieß 0,5, Milch 1,0, Saft 1,0, Konfitüre 1,33. Der Faktor wird über den Zutatennamen erkannt: „Weizenmehl 550“ wird als Mehl behandelt.

Eine Tasse Mehl wird also als 200 ml × 0,66 = 132 g gewertet, eine Tasse Wasser als 200 g.

### Brüche (Z / N)

Für Angaben wie „½ Ei“ oder „¾ Würfel Hefe“ nutze die Felder **Z** (Zähler) und **N** (Nenner). Die App skaliert Brüche mit der Portionsgröße und kürzt sie automatisch; aus 2/2 wird 1, und der Rest wird als Bruch dargestellt („1 1/2“).

### Skalierung

Die Portionsgröße wirkt auf Gesamtzutaten, Komponenten-Zutatenlisten und das angezeigte Gesamtgewicht. Sie wirkt **nicht** auf Dauern – Teige gehen nicht schneller auf, nur weil man weniger davon macht.

**1,0 ist immer das gespeicherte Rezept.** Die Portionsgröße ist eine reine Anzeigeoption: Sie verändert das Rezept nicht.

---

## 16. Datenschutz, Moderation und Nutzungsbedingungen

### Wo Deine Daten liegen

- **Eigene Rezepte, geplante Schritte, Einkaufslisten und Backhistorien** liegen auf dem Gerät und in Deiner privaten iCloud-Datenbank. Sie sind nur für Dich und Deine eigenen Geräte sichtbar, nicht für andere Nutzer der App.
- **Öffentliche Rezepte** liegen in der gemeinsamen Cloud-Datenbank und sind für alle Nutzer der App sichtbar. Andere Rezepte liegen nicht in der Cloud.
- **Übersetzungen** entstehen auf dem Gerät.
- **Rezeptimport:** Mit „Nur auf diesem Gerät“ bleiben Bilder, Seitentext und eingefügter Text auf dem Gerät. Nur wenn Du der **geschützten Cloud-KI** zugestimmt hast, gehen die gewählten Bilder bzw. der Rezepttext (einer Internetseite oder von Dir eingefügt) und die Adresse der Seite verschlüsselt über eine Firebase-Funktion von BackPlaner (Region europe-west1) an Google Vertex AI (Gemini, Standort EU). Dort werden sie nur für den Rezeptentwurf verarbeitet und nicht gespeichert. Gespeichert bleibt allein ein Zähler für die stündliche Nutzungsbegrenzung mit Deiner pseudonymen Kennung. Widerrufen kannst Du die Einwilligung unter *Einstellungen → Datenschutz & KI*.
- Die App verwendet eine anonyme Kennung, damit Du eigene öffentliche Rezepte löschen kannst und andere Nutzer Autoren blockieren können. Ein Benutzerkonto ist für das Backen nicht erforderlich. Die Anmeldung mit Apple ist freiwillig – sie macht Dein Apple-Konto zum Autor Deiner veröffentlichten Rezepte und schaltet Moderationsrechte frei; dabei werden weder Name noch E-Mail-Adresse abgefragt.
- **Dein Konto kannst Du jederzeit selbst löschen** – Einstellungen → Konto → „Konto löschen“. Details in [Kapitel 14](#14-einstellungen).

### Nutzungsbedingungen für öffentliche Rezepte

Bevor Du zum ersten Mal ein Rezept öffentlich speicherst, musst Du die Bedingungen akzeptieren. Kern:

- Ein öffentlich geteiltes Rezept ist für alle Nutzer der Rezept-Datenbank sichtbar.
- Es gilt **Null-Toleranz** gegenüber anstößigen, beleidigenden, rechtswidrigen oder urheberrechtsverletzenden Inhalten.
- Du bist allein verantwortlich für die von Dir geteilten Inhalte.
- Gemeldete Inhalte werden geprüft und **innerhalb von 24 Stunden** entfernt.
- Autoren, die wiederholt verstoßen, können ausgeschlossen werden.

Mit **Ablehnen** wird nichts hochgeladen; das Rezept bleibt im Formular und kann auf dem Gerät gespeichert werden.

### Was Du gegen unerwünschte Inhalte tun kannst

Über das Menü „…“ in einem öffentlichen Rezept: **Rezept melden** (mit Grund) oder **Autor blockieren**. Beides wirkt sofort – die Meldung blendet das Rezept **für alle Nutzer** aus, die Blockierung nur auf Deinem Gerät. Zurücknehmen kannst Du beides unter *Einstellungen → Moderation*. Details in [Kapitel 5](#5-rezept-datenbank) und [Kapitel 14](#14-einstellungen).

---

## 17. Häufige Fragen und Fehlerbehebung

**Es kommen keine Erinnerungen.**
Prüfe in *Einstellungen → Mitteilungen → BakePlanner*, ob Mitteilungen erlaubt sind. Prüfe außerdem, ob unter „Geplante Schritte“ überhaupt Schritte stehen – nur ein Tippen auf „Erinnerungen setzen“ erzeugt Erinnerungen. Und: Erinnerungen für Zeitpunkte in der Vergangenheit werden nicht ausgelöst.

**Auf der Apple Watch kommt nichts an.**
Die Erinnerungen bleiben auf dem Gerät, auf dem Du sie gesetzt hast. An die Uhr weitergereicht werden nur Mitteilungen des gekoppelten **iPhones** – hast Du auf dem iPad geplant, erscheinen die Backhinweise ausschließlich dort. Setz die Erinnerungen in diesem Fall noch einmal auf dem iPhone.

**Die Watch-App zeigt einen alten Plan oder „Keine geplanten Schritte“, obwohl auf dem iPhone geplant ist.**
Öffne die Watch-App, während das iPhone in Reichweite ist: Sie holt sich dann den Plan, wie er gerade auf dem iPhone steht. Auch BakePlanner auf dem iPhone in den Vordergrund zu holen schickt den Plan erneut an die Uhr. Prüfe außerdem in der Watch-App des iPhones, dass BakePlanner auf der Uhr installiert und auf demselben Stand ist wie auf dem iPhone.

**Die Rezept-Datenbank ist leer („Keine Rezepte geladen“).**
Beim Start bestand keine Internetverbindung. Zieh die Liste nach unten, um erneut zu laden.

**Ich habe mein Rezept in die Datenbank hochgeladen und will es korrigieren.**
Öffne das Rezept in der Rezept-Datenbank und wähle „…“ → **Rezept bearbeiten** (siehe [Kapitel 5](#5-rezept-datenbank)). Das geht bei allen Rezepten, die von Deinem Konto stammen. Die Fassung auf dem Gerät ändert sich dabei nicht; willst Du sie angleichen, bearbeite sie getrennt unter „Eigene Rezepte“.

**„Rezept bearbeiten“ fehlt bei einem Rezept, das ich selbst veröffentlicht habe.**
Das Rezept gehört einer anderen Kennung – etwa der anonymen Kennung eines anderen Geräts oder einer früheren Installation. Hast Du es angemeldet veröffentlicht, melde Dich mit demselben Apple-Konto an: *Einstellungen → Konto → Mit Apple anmelden*, danach die Liste einmal nach unten ziehen.

**Ich habe versehentlich zweimal „Erinnerungen setzen“ getippt.**
Beim zweiten Tippen fragt die App, ob der neue Plan den bestehenden ersetzen oder zusätzlich angelegt werden soll. Hast Du „Zusätzlich planen“ gewählt, obwohl Du nur einen Plan wolltest, wähle in „Geplante Schritte“ den überzähligen Plan über seinen Chip aus und lösche ihn mit dem Papierkorb über „Nur ‚…‘ löschen“.

**Ich will dasselbe Rezept für zwei verschiedene Termine einplanen.**
Setze die Erinnerungen für den ersten Termin, stelle dann den zweiten ein und tippe erneut auf „Erinnerungen setzen“: Die App fragt, ob der neue Plan den bestehenden ersetzen oder **zusätzlich** angelegt werden soll (siehe [Kapitel 7](#7-backanleitung-und-erinnerungen)).

**Das Gesamtgewicht passt nicht.**
Meist liegt es an einer Einheit, die die App nicht kennt – das Einheitenfeld zeigt dann ein **Warndreieck** – oder an einer Zutat ohne Einheit. Prüfe die Zutaten unter „Bearbeiten“ und wähle die Einheit aus dem Menü. Gibt es sie dort nicht, lege sie unter *Einstellungen → Rezepte → Eigene Einheiten* an (siehe [Kapitel 15](#15-einheiten-mengen-und-portionsgrößen)).

**Eine Zutat fehlt auf der Einkaufsliste.**
Wasser, Salz und alles, was man selbst ansetzt (Anstellgut, Sauerteig, Poolish, Biga), werden absichtlich weggelassen – in jeder Sprache –, ebenso Zutaten ohne Einheit oder ohne Menge. Siehe [Kapitel 13](#13-einkaufsliste).

**Die Mengen auf der Einkaufsliste stimmen nicht mit dem Rezept überein.**
Die Liste übernimmt die Portionsgröße beziehungsweise das Teiggewicht, das im Rezept eingestellt ist – das Blatt „Einkaufsliste“ zeigt den Faktor oben an. Stelle ihn dort um, bevor Du die Zutaten auf die Liste setzt.

**Ein Fachbegriff ist falsch übersetzt.**
Bäckerbegriffe wie Brühstück oder Anstellgut übersetzt ein Glossar in der App (siehe [Kapitel 5](#5-rezept-datenbank)). Fällt Dir trotzdem eine falsche Übersetzung auf, öffne das Rezept einmal neu: Eine ältere Übersetzung ohne das Glossarwort wird dabei neu erstellt. Bleibt der Fehler, melde das Wort – es kommt dann ins Glossar.

**Eine Zutat fehlt in den „Gesamtzutaten“.**
Wasser wird dort nicht aufgeführt; ebenso Zutaten, die selbst das Erzeugnis einer Komponente sind (z. B. „Sauerteig“ als Zutat im Hauptteig), damit Mengen nicht doppelt zählen. In der Komponentenliste darunter stehen sie vollständig.

**Ein Schritt beginnt zu einem unplausiblen Zeitpunkt.**
Prüfe die Schrittnummern: Nachkommaschritte (2.1, 2.2) laufen parallel, ganze Zahlen nacheinander. Ein versehentliches „3“ statt „2.2“ verlängert die Gesamtdauer erheblich.

**Der Import aus Bildern erkennt kaum etwas.**
Fotografiere gerade, gut ausgeleuchtet, eine Seite pro Bild und ohne starke Schatten. Die Erkennung ist auf ein zweispaltiges Layout mit Planungsbeispiel optimiert. Bei ungeeigneter Vorlage ist das manuelle Anlegen schneller.

**Die Übersetzung schlägt fehl.**
Die Übersetzung nutzt Apples On-Device-Übersetzung. Beim ersten Mal muss iOS das Sprachpaket bereitstellen – dafür kann eine Internetverbindung nötig sein. Versuche es später erneut oder wechsle zurück zur Originalsprache.

---

## 18. Bekannte Einschränkungen

- **Rezepte in der Datenbank bearbeitet nur ihr Autor** (oder ein Administrator). Die Fassung auf dem Gerät und die in der Datenbank sind nach dem Hochladen zwei getrennte Rezepte; Änderungen an der einen übernimmt die andere nicht.
- **Ein Rezept wird nur einmal veröffentlicht.** Danach änderst Du die veröffentlichte Fassung in der Rezept-Datenbank, nicht über „Eigene Rezepte“.
- **Ohne Anmeldung ist die Autorschaft an das Gerät gebunden.** Ein auf dem iPhone veröffentlichtes Rezept lässt sich auf dem iPad erst bearbeiten, wenn beide Geräte mit demselben Apple-Konto angemeldet sind.
- **Beim Löschen des Kontos bleiben veröffentlichte Rezepte in der Datenbank.** Sie gehören danach keinem Konto mehr und können nur noch von einem Administrator entfernt werden.
- **Backpause, Backöfen, Tagesbeginn und Tagesende** verschieben keine Schritte. Die App prüft den Plan gegen sie und warnt. Fällt ein Schritt in die Nacht, schlägt sie einen anderen Zeitpunkt für den ganzen Plan vor (siehe [Kapitel 7](#7-backanleitung-und-erinnerungen)); einzelne Schritte verlängert oder verkürzt sie dabei nicht.
- **Pläne, die vor diesem Update gesetzt wurden,** tragen noch keine Plan-Kennung und gelten gemeinsam als ein Plan je Rezept. Beim nächsten „Erinnerungen setzen“ mit „Bestehenden Plan ersetzen“ wird das bereinigt.
- **Änderst Du ein Rezept nach dem Planen** (Schritte, Dauern), bleibt der bereits gesetzte Plan unverändert stehen – geplante Schritte sind eine Momentaufnahme. „Geplante Schritte“ zeigt dann oben einen Hinweis „… wurde seit der Planung geändert“ mit der Schaltfläche **Neu planen**, die das Rezept öffnet. Nicht erkannt werden nur Schritte, die dem Rezept nachträglich hinzugefügt wurden.
- **Die Zutaten in einer Erinnerung** werden beim Setzen der Erinnerungen festgeschrieben. Änderst Du danach Zutaten oder Portionsgröße, zeigt die Erinnerung weiterhin die alten Mengen; das i-Symbol in „Geplante Schritte“ liest dagegen immer den aktuellen Stand des Rezepts, rechnet ihn aber mit der Portionsgröße des Plans um. Erinnerungen, die vor diesem Update gesetzt wurden, enthalten noch keine Zutaten – einmal neu planen genügt.
- Die Zuordnung von geplanten Schritten zu Rezepten erfolgt über den **Rezeptnamen**. Zwei eigene Rezepte mit identischem oder stark ähnlichem Namen können bei Bild und Verschieben durcheinandergeraten – vergib eindeutige Namen.
- **Erinnerungen erreichen die Apple Watch nur vom iPhone aus.** Sie entstehen auf dem Gerät, auf dem Du „Erinnerungen setzen“ tippst, und ein iPad ist mit der Uhr nicht gekoppelt. Ein bestehender Plan lässt sich nicht auf ein anderes Gerät umziehen – dort neu setzen.
- **Der Import aus Bildern** liest Kochbuchseiten, Rezeptkarten, Web-Ausdrucke und zweispaltige Backblog-Seiten mit Planungsbeispiel. Wie viel davon ankommt, hängt aber von der Texterkennung des Geräts ab: Dieselbe Datei kann auf dem iPhone weniger Zeilen ergeben als auf dem Mac, und bei Web-Rezepten mit hellgrauen Nummern-Kreisen fehlen mitunter ganze Absätze. Prüfe die Schritte deshalb immer im Rezeptformular, bevor Du speicherst.
- **Der Import von einer Internetseite** liest nur, was die Seite ohne Anmeldung an eine App ausliefert. Seiten mit Bezahlschranke, Login oder Cookie-Pflicht und Seiten, die den Abruf durch Apps sperren, lassen sich nicht einlesen. Ohne Cloud-KI und ohne Apple Intelligence werden nur die strukturierten Rezeptdaten der Seite übernommen; Vorteig und Hauptteig landen dann oft in einer gemeinsamen Komponente. Lädt eine Seite ihr Rezept erst nach („kein Rezept gefunden“, obwohl Du es siehst), markiere das Rezept auf der Seite, kopiere es und nimm **Rezept aus Text importieren**.
- **Eigene Einheiten erscheinen in jeder Sprache so, wie Du sie angelegt hast.** Übersetzt werden nur die mitgelieferten.
- **Eine Einkaufsliste behält die Sprache, in der sie erstellt wurde.** Wechselst Du danach die App-Sprache, bleiben bestehende Listen in der alten; neue Listen entstehen in der neuen.
- **Blockierte Autoren** werden nur auf dem jeweiligen Gerät ausgeblendet; auf einem zweiten Gerät erscheinen sie weiter. Ein **gemeldetes** Rezept ist dagegen für alle unsichtbar, bis ein Administrator es freigibt – auch für Dich, und auch dann, wenn Du die Meldung unter *Einstellungen → Moderation* zurücknimmst.
- **Eigene Einheiten gelten nur auf dem Gerät, auf dem Du sie angelegt hast.** Sie werden nicht über iCloud abgeglichen. Ein Rezept, das eine solche Einheit verwendet, zeigt auf einem anderen Gerät das Warndreieck, bis Du sie dort ebenfalls anlegst.

---

## 19. BakePlanner auf Android

BakePlanner gibt es auch für Android-Telefone und -Tablets. Rezepte, Planung, Rechner, Backhistorie, Einkaufslisten und die öffentliche Rezept-Datenbank sind dieselben, und dieses Handbuch gilt für beide Fassungen: Begriffe, Abläufe und Schaltflächen heißen auf Android gleich. Die Oberfläche folgt den Android-Gewohnheiten – oben rechts stehen **Mehr (⋯)** und auf Rezeptseiten **Weitere Aktionen**, wo das iPhone einzelne Knöpfe zeigt. Dieses Kapitel nennt, was auf Android anders ist oder fehlt. Stand: Android-Fassung 2.4. Ein eigenes Handbuch nur für die Android-Fassung steht auf der Website: [BakePlanner für Android – Benutzerhandbuch](android-manual-de.html).

### Daten, Sicherung und Gerätewechsel

- **Alles liegt auf dem Gerät.** Eigene Rezepte, geplante Schritte, Einkaufslisten, Backhistorie und Anstellgut-Tagebuch werden auf dem Android-Gerät gespeichert. Es gibt **keinen Abgleich** mit anderen Geräten – weder mit einem zweiten Android-Gerät noch mit einem iPhone. Auch Androids automatische Sicherung in Google Drive ist für BakePlanner abgeschaltet, weil sie auf 25 MB begrenzt ist und mit Fotos stillschweigend scheitern würde.
- **Sichere deshalb selbst:** **Einstellungen → Sicherung → Vollständige Sicherung erstellen** – und die Datei in Google Drive, per Mail oder auf den Rechner geben (siehe [Kapitel 14](#14-einstellungen)). Auf dem neuen Gerät: **Einstellungen → Sicherung → Sicherung wiedereinspielen**.
- **Gerätewechsel zwischen iPhone und Android** geht über dieselbe Datei in beide Richtungen. Was nicht mitkommt: gesetzte Pläne und Erinnerungen (auf dem neuen Gerät neu planen), eigene Einheiten (neu anlegen) und Einstellungen; der Vorrat kommt mit – Posten, die der Vorrat des neuen Geräts dem Namen nach noch nicht hat, werden ergänzt.
- **Fotos** für Rezeptbild und Backhistorie werden auf Android schon beim Auswählen auf Bildschirmgröße verkleinert, nicht erst in der Sicherungsdatei.
- **Rezept-Datenbank und Konto** sind dieselben wie auf dem iPhone. **Mit Apple anmelden** öffnet die Apple-Anmeldung im Browser und kehrt danach in die App zurück; ein auf dem iPhone veröffentlichtes Rezept lässt sich so auch vom Android-Gerät aus bearbeiten.
- **BakePlanner Pro auf Android** ist ein eigener Kauf über Google Play. Er umfasst die Pro-Funktionen, die es auf Android gibt; ein Kauf auf dem iPhone gilt dort nicht und umgekehrt. Einzelheiten im [Handbuch für Android](android-manual-de.html).

### Oberfläche

- Die fünf Tabs **Rezepte**, **Einkaufslisten**, **Backhistorie**, **Zeitleiste** und **Vorrat** sind dieselben wie in [Kapitel 4](#4-die-tab-leiste), ebenso **Mehr (⋯) → Rechner** in der Rezeptliste; der Tab Einkaufslisten heißt auf Android kurz **Einkauf**. Im Tab Zeitleiste schaltest Du oben zwischen **Timeline** und **Liste** um; der **Backmodus** startet von dort.
- Auf der Seite eines eigenen Rezepts heißt der Dateiexport **Rezept sichern** (auf dem iPhone „Rezept exportieren“); **Rezept teilen** erzeugt das PDF, **Veröffentlichen** stellt es in die Datenbank. Weitere Befehle – Bearbeiten, Melden, Autor blockieren, Löschen – stehen unter **Weitere Aktionen**.
- **Sprache:** *Einstellungen → Allgemein → Sprache* öffnet Androids Einstellung „App-Sprache“ (ab Android 13). Dort wählst Du Deutsch, Englisch oder Französisch; ohne Auswahl folgt die App der Systemsprache. In der App selbst gibt es keine Sprachauswahl.
- **Dunkelmodus** folgt der Systemeinstellung; **Schriftgröße** der Android-Einstellung „Schriftgröße“.

### Erinnerungen, Wecker und Backmodus

- **Erinnerungen** kommen als Android-Benachrichtigung mit Titel „Backhinweis“, dem Schritttext und den Zutaten der Komponente, mit den Aktionen **Erledigt** und **Verschieben um …** samt der Rückfrage zu den nachfolgenden Schritten – wie in [Kapitel 11](#11-erinnerungen-auf-dem-sperrbildschirm). Die Erlaubnis für Mitteilungen fragt die App beim ersten Planen ab; ohne sie wird der Plan gesetzt, es erscheinen aber keine Erinnerungen, und ein Hinweis führt in die Android-Einstellungen.
- **Zustellzeit:** Android liefert die Erinnerungen über seinen Aufgabenplaner aus, nicht als Wecker. Liegt das Telefon lange unbenutzt im Energiesparmodus, kann eine Erinnerung einige Minuten später kommen als geplant. Für Schritte, die auf die Minute kommen müssen, lass den **Backmodus** geöffnet oder stelle zusätzlich einen Wecker der Uhr-App.
- **Nicht auf Android:** die echten **Wecker** für Ofenschritte ([Kapitel 7](#7-backanleitung-und-erinnerungen), Einstellung „Wecker“), die **Live-Aktivität** auf dem Sperrbildschirm, **Widgets**, die Schaltfläche im **Kontrollzentrum**, **Siri**, die **Apple Watch** und die Suche über **Spotlight**.
- Der **Backmodus** ist vorhanden, mit **Vorlesen** über die Android-Sprachausgabe. Fehlt eine Stimme in Deiner Sprache, installierst Du sie in den Android-Einstellungen unter „Sprachausgabe“ (Google Sprachausgabe).

### Rezepte importieren

- **Aus Fotos** liest Android nur über die **Cloud-KI** ([Kapitel 16](#16-datenschutz-moderation-und-nutzungsbedingungen)); eine Texterkennung auf dem Gerät gibt es in der Android-App nicht. Wählst Du „Nur auf diesem Gerät“, erklärt die App das, und der Import bleibt aus. Mit **Aufnehmen** fotografierst Du Seite für Seite, bis zu zehn.
- **Von einer Internetseite:** Teile eine Seite aus Chrome über **Teilen → BakePlanner**, dann öffnet sich der Import mit der Adresse. Ohne Cloud-KI übernimmt die App nur die strukturierten Rezeptdaten der Seite, **Aus Text** liest dann nach festen Regeln.
- **Rezeptbild und Backfotos** nimmst Du aus den Dateien des Geräts oder direkt mit der Kamera auf.

### Was auf Android fehlt

| Funktion | Handbuch | Auf Android |
|----------|----------|-------------|
| iCloud-Abgleich zwischen Geräten | [Kapitel 2](#2-systemvoraussetzungen) | Kein Abgleich; Sicherungsdatei (oben) |
| Automatische Übersetzung öffentlicher Rezepte, Menü „Rezept übersetzen“ | [Kapitel 5](#5-rezept-datenbank) | Fehlt. Die Liste zeigt eine hinterlegte Übersetzung in Deiner App-Sprache, sonst die Originalsprache |
| Wecker für Ofenschritte | [Kapitel 7](#7-backanleitung-und-erinnerungen) | Fehlt; Erinnerungen wie oben |
| Backtag-Zettel als PDF | [Kapitel 10](#10-geplante-schritte-liste-und-timeline) | Fehlt |
| Schritte in den Kalender, Einkaufsliste an Erinnerungen | [Kapitel 10](#10-geplante-schritte-liste-und-timeline), [13](#13-einkaufsliste) | Fehlt |
| Live-Aktivität, Widgets, Kontrollzentrum, Siri, Spotlight, Apple Watch | [Kapitel 10](#10-geplante-schritte-liste-und-timeline), [11](#11-erinnerungen-auf-dem-sperrbildschirm) | Nicht vorgesehen |
| Einstellungen „Neue Rezepte veröffentlichen“, „Detailansicht verwenden“, „Öffentliche Rezepte automatisch übersetzen“, „Live-Aktivität“, „Wecker“ | [Kapitel 14](#14-einstellungen) | Fehlen. Neue Rezepte sind zunächst privat und werden über **Veröffentlichen** auf der Rezeptseite in die Datenbank gestellt |
| Ofenprofile (Einstellungen → Backöfen) | [Kapitel 14](#14-einstellungen) | Vorhanden: Abschnitt **Backöfen** mit „Geplant wird mit“, Ofen-Editor und „Ofen hinzufügen“; im Planungsblatt und beim Backtag die Auswahl „Ofen“ und der Schalter „Umluft“, im Backmodus die Zeile „Am Regler …“. Das Rezept merkt sich den Ofen nicht; vorbelegt ist immer der Ofen aus den Einstellungen |
| Freihändiger Backmodus (Mikrofon im Backmodus) | [Kapitel 7](#7-backanleitung-und-erinnerungen) | Fehlt; Vorlesen ist vorhanden |
| Signalton im Backmodus zum Start eines Schritts | [Kapitel 7](#7-backanleitung-und-erinnerungen) | Fehlt; es kommt die Erinnerung |
| Anstellgut-Diagramm (Tagebuch → Diagramm) | [Kapitel 9](#9-rezept-bearbeiten) | Fehlt; die Reifezeit-Schätzung im Tagebuch ist vorhanden |
| Kalender beim Planen prüfen | [Kapitel 14](#14-einstellungen) | Fehlt |
| Backhistorie aus Fotos | [Kapitel 12](#12-backhistorie) | Vorhanden über das Foto-Symbol der Backhistorie, mit einem Unterschied: Android schlägt das Rezept nur nach dem **Titel oder der Beschreibung des Fotos** vor, nicht nach der Ähnlichkeit mit dem Rezeptbild. Der Rezeptname sollte also im Foto stehen (Google Fotos → Info → Beschreibung); Datum und Titel liest Android aus JPEG-Dateien |
| BakePlanner Pro | [Kapitel 14](#14-einstellungen) | Eigener Kauf über Google Play, ohne Widgets, Live-Aktivität, Backjahr-Buch, freihändigen Backmodus, Anstellgut-Diagramm und Kalenderprüfung, die Android nicht hat |
| Rezept nach Bäckerprozent anlegen | [Kapitel 8](#8-neues-rezept-anlegen) | Vorhanden: **+ → Nach Bäckerprozent** mit Rezeptname, Mehl gesamt oder Teiggewicht, Komponenten und Zutaten in Prozent; **Weiter** öffnet den Rezept-Editor mit den Gramm |
| Statistik der Backhistorie | [Kapitel 12](#12-backhistorie) | Vorhanden: **Backhistorie → Darstellung → Statistik** mit denselben Kennzahlen und Abschnitten wie auf dem iPhone; die Diagramme sind einfache Balken und Punkte ohne Achsenbeschriftung. Das **Backjahr-Buch** fehlt noch |
| Backtag planen (Mehr → Backtag planen) | [Kapitel 10](#10-geplante-schritte-liste-und-timeline) | Vorhanden: **Mehr (⋯) → Backtag planen** mit Rezeptauswahl, Wunschzeit, Backöfen, „Backtag berechnen“, Hinweisen je Brot (Nacht, Handarbeit, Ofen, Vorrat) und „Alle planen“; die Zeilen zeigen die Hinweise als Text ohne Symbole |
| Vorrat (Tab Vorrat, Gebindegrößen auf der Einkaufsliste, Übernahme aus der Einkaufsliste mit Blatt „Eingekauft“, Abgleich mit Rezepten, Abziehen auf der Einkaufsliste, Reservierungen durch Pläne mit Abbuchung am Planende, Erinnerung vor Ablauf, Sammlung „Vorrat aufbrauchen“) | [Kapitel 13](#13-einkaufsliste) | Vorhanden: Tab **Vorrat** mit Posten, Haltbarkeit und Vorschlägen aus den Rezepten, Gebindegrößen auf der Einkaufsliste, **Eingekauft** für die ganze Liste (Knopf oben) oder eine Zeile (in **Menge ändern** → **In den Vorrat übernehmen**), Vorrat-Karte auf der Rezeptseite, **Vorrat abziehen**, Reservierungen durch Pläne mit Abbuchung am Planende und **Letzte Abbuchungen** mit Rückgängig; die Sicherung nimmt den Vorrat mit. Es fehlen: Erinnerung vor Ablauf und „Vorrat abbuchen?“ nach dem Backen ohne Plan |
| Facetten, vorgegebene und eigene Sammlungen, „Fertig bis“ in der Rezeptliste | [Kapitel 6](#6-eigene-rezepte) | Vorhanden: die Sammlungs-Chips über der Liste („Für morgen früh“, „Schnelles Brot“, „Reiner Sauerteig“, „Lange nicht gebacken“, „Lieblinge“, mit Vorrat auch „Aus dem Vorrat“ und „Vorrat aufbrauchen“), die Facetten, „Wenig Arbeit“, „Fertig bis“ mit Startzeit je Rezept und die eigenen Sammlungen im Blatt **Filter …** des Bewertungs-Menüs (★) statt im Filtermenü; eigene Sammlungen werden dort gesichert, umbenannt und gelöscht (auch durch langes Drücken auf den Chip) |
| Übersetzung der Zutaten in Einkaufslisten | [Kapitel 13](#13-einkaufsliste) | Nicht vorgesehen |

### Voraussetzungen

| Punkt | Wert |
|-------|------|
| Android | 9.0 oder neuer; App-Sprache getrennt von der Systemsprache ab Android 13 |
| Bezug | Google Play (zurzeit als geschlossener Test) |
| Größe | Rund 55–60 MB Download, rund 190 MB installiert – die App bringt ihre eigene Laufzeit mit |
| Berechtigungen | Mitteilungen (Erinnerungen), Kamera (Rezeptbilder, Backfotos, Import aus Fotos), Internet (Rezept-Datenbank, Cloud-KI, Import von Internetseiten) |
