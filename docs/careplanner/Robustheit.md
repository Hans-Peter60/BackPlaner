# CremePlanner: Robustheits-Check

Stand 02.12.2026. Drei Durchsichten nebeneinander: Datenschicht (Speicher, iCloud, Sicherung, Dateien), Rechenlogik im Paket (`Cosmetic…`) und Bedienabläufe (Editoren, Rührmodus, Import, Widget, Siri). Jeder Fund wurde im Code nachverfolgt; die Rechenfunde sind mit Wegwerf-Tests bestätigt.

## Paket 1 – Datenverlust und Abstürze (gebaut)

| # | Fund | Behoben durch |
|---|---|---|
| 1 | Eine Foto-Kennung aus einer Datei oder aus iCloud konnte aus dem Foto-Ordner hinausführen („../careplanner.sqlite“); beim Löschen des Rezepts wäre die Datenbank gelöscht worden | `CarePhotoStore.url` nimmt nur den letzten Namensteil |
| 2 | Dichte, Schüttgewicht oder Tropfen je ml von 0 (im Editor eintippbar) gaben ∞ Gramm: ganzer Vorrat abgebucht, Charge nicht speicherbar, Absturz in „reichen für“ | 0, negativ und unendlich gelten als „nicht angegeben“ (Setter und Umrechnung), `uses(of:)` begrenzt |
| 3 | Ein iCloud-Abruf überschrieb Änderungen dieses Geräts, die noch nicht gesendet waren | Abruf überspringt Einträge mit neuerer lokaler Änderung; die spätere Änderung gewinnt wie beim Senden |
| 4 | Ohne Datenbankdatei (Ersatz im Speicher) lief der Abgleich weiter; Abgerufenes ging verloren, der Abgleich-Stand rückte trotzdem vor | Kein Abgleich ohne Datenbank |
| 5 | Ein fehlgeschlagener Eintrag brach das Übernehmen der übrigen iCloud-Einträge ab | Eintrag für Eintrag |
| 6 | Fehlgeschlagenes Speichern ließ die Listen auf dem alten Stand; Foto und Erinnerung wurden auch bei fehlgeschlagenem Löschen entfernt | Nach Fehlern neu laden; Foto und Erinnerung erst nach Erfolg |
| 7 | Ein Halbfertigprodukt ließ sich wegwischen, obwohl Rezepte es verwenden; deren Gewicht, INCI und Etikett verloren die Fettphase stillschweigend | Rückfrage „Halbfertigprodukt wird verwendet“ |
| 8 | Ein gelöschter Rohstoff ließ Vorrat ohne Namen zurück (Widget, Siri, Erinnerung) und eine Kennung auf der Einkaufsliste | Vorrat und Einkaufszeile gehen mit |
| 9 | Eine gewählte Duft-Variante oder Konservierung, die im Editor oder auf einem anderen Gerät gelöscht wurde, ließ die ganze Gruppe wegfallen bzw. die Auswahl leer | Fallback auf die erste der Gruppe; die Auswahl der Rezeptseite passt sich an (`CosmeticSelection.fitted`) |
| 10 | Kleine Ansätze rundeten den Konservierer auf 0 g, der Hinweis „ohne Konservierung“ blieb trotzdem aus; fehlende Mengen (0) wurden beim Vergrößern zu 1 Tropfen | Unter 1 g auf 0,01 g, nie auf 0; 0 bleibt 0; Konservierer zählt nur mit Menge |
| 11 | Der Timer im Rührmodus meldete sich bei offener App ohne Ton und Banner | Mitteilungen auch im Vordergrund |
| 12 | Der Import aus Safari konnte zweimal aufgehen; eine weggewischte Analyse lief weiter und kostete eine Analyse | Gleiche Adresse nur einmal; Analyse endet mit dem Fenster |
| 13 | Wiederherstellen plante die Erinnerungen an Rohstoffe nicht neu | Auch Rohstoff-Erinnerungen |

## Paket 2 – größerer Umbau (gebaut)

| Fund | Behoben durch |
|---|---|
| Charge herstellen, Charge löschen, Rohstoff löschen und zusammenführen, Wiederherstellen schreiben mehrere Einträge; brach einer ab, blieb ein halber Stand | `CosmeticTransactionalStore`: SQLite-Savepoint, Speicher-Ersatz mit Rücksetzen; der iCloud-Abgleich erfährt die Änderungen erst nach dem Festschreiben |
| Ein unbekannter Wert einer späteren Version (Einheit, Produkttyp, Kategorie, Lagerung …) machte ein Rezept, eine Datei oder über eine Zeile die ganze Liste unlesbar | Tolerantes Lesen mit vorsichtigem Ersatzwert (Einheit → Stück, Produkttyp → Emulsion, Lagerung → Kühlschrank); die Datenbank liest Zeile für Zeile und lässt unlesbare unberührt liegen |
| Geteilte Rezepte enthielten nur eine Ebene Halbfertigprodukte; ein empfangenes konnte ein eigenes Rezept gleicher Kennung überschreiben | Alle Ebenen, je einmal; vergebene Kennungen bekommen eine neue, auch in den Halbfertigprodukten und Konservierungen umgestellt |
| Ein Ersatz in anderer Einheit (10 g Basiswasser statt Wasser in ml) zog nur die Gramm ab; bei gewählter Alternative ging er verloren | Die Menge zum Abmessen schrumpft mit; bei einer Alternative trifft der Ersatz deren ersten Teil |
| Ein Halbfertigprodukt ohne bekanntes Gewicht fiel still aus der Summe | Zählt als „Gewicht unbekannt“ |
| Der Namensabgleich warf Zahlen weg („Vitamin B3“ = „Vitamin B5“) | Zahlen bleiben, nur Prozentangaben fallen weg |
| „Gleiche Rezeptur“ mit festen ±2 Prozentpunkten war bei kleinen Anteilen zu großzügig (0,5 % = 2,4 % Vitamin E) | Höchstens 2 Punkte, bei kleinen Anteilen relativ (ein Viertel, mindestens 0,5 Punkte) |
| Editor-Entwurf überschrieb unbemerkt eine inzwischen auf einem anderen Gerät geänderte Fassung | Rückfrage „Inzwischen geändert“ |
| Wischen nach unten verwarf Eingaben; Siri/Spotlight schlossen einen offenen Editor | Wischen gesperrt, solange etwas geändert ist; der Editor bleibt offen, die Rezeptseite öffnet sich darunter |
| Löschen einer Alternative mit fokussiertem Feld (bekanntes Absturzmuster) | Sichere Bindungen, Eingabe zuerst beenden |
| Ungeprüfte Zahlen (negative Mengen, „5–3 g“, pH 20) | `CosmeticRecipe.normalized` beim Sichern, pH und Bewertung begrenzt |
| Chargen-Seite setzte nach der Kamera Eingaben zurück | Entwurf nur beim ersten Öffnen |
| Sehr große Dateien und Fotos ganz im Speicher | Dateien über 200 MB abgelehnt, empfangene Fotos auf 1600 px verkleinert |
| Spotlight las nach jedem Speichern alle Fotos; Listen dekodierten Fotos in voller Größe | Neuer Index nur bei geänderten Rezepten; kleine Vorschaubilder im Zwischenspeicher |
| Lange INCI-Liste auf dem Etikett ohne Hinweis gekürzt; langer Name sprengte Etikett und Dateinamen | Hinweis vor dem Drucken, Name höchstens zwei Zeilen, Dateiname bereinigt und gekürzt |
| Konflikt beim Senden konnte einen Eintrag einer späteren Version überschreiben | Wird nie überschrieben |

Bewusst nicht umgebaut (gering): die Sync-Zusatzdatei wird bei vielen Änderungen oft geschrieben; verwaiste Fotodateien nach einem Foto-Wechsel auf einem anderen Gerät; der Knopf „Charge herstellen“ liegt ohne Scrollen hinter der Tableiste.

## Paket 3 – Produkte aufbrauchen (gebaut, entschieden 02.12.2026)

Eine Produkt-Charge (Creme, Duschgel) ließ sich nicht als aufgebraucht markieren: Abgelaufene Chargen blieben für immer im Widget und bei Siri, und der einzige Ausweg, Löschen, buchte die längst verbrauchten Rohstoffe zurück in den Vorrat.

- `CosmeticBatch.usedUpAt` (optional, ältere Daten lesen sich als „in Gebrauch“) und `isUsedUp`: Halbfertigprodukte zählen weiter ihre Gramm, Produkte die Markierung. Aufgebrauchte Chargen fallen aus der Ablaufliste (Widget, Siri) und bekommen keine Erinnerung.
- Schalter **Aufgebraucht** auf der Seite einer Produkt-Charge, in der Liste auch per Wischen nach rechts („Aufgebraucht“ / „In Gebrauch“); Abschnitt „Aufgebraucht“ zeigt beide Arten, ohne Ablaufwarnung.
- **Charge löschen** fragt, wenn die Charge etwas aus dem Vorrat genommen hat: „Löschen, Vorrat zurückbuchen“ (nie gerührt) oder „Nur löschen“ (verbraucht) – in der Liste wie auf der Seite.
- Nebenbei: Löschen per Wischen hatte die Rolle „destructive“; dann nimmt die Liste die Zeile sofort weg, auch wenn die Rückfrage abgebrochen wird. In Chargen, Rezepten und Rohstoffen jetzt ein rot getönter Knopf.
