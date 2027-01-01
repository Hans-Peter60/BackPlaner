# CremePlanner: Datenmodell (Vorschlag)

Stand 01.12.2026. Schritte 1 (Structs und Rechnungen im Paket, #293) und 2 (Speicherpaket, #294) gebaut, Schritt 3 (App-Gerüst) zum Teil. Grundlage sind die sechs Beispielrezepte und die Punkte 1–26 in `Idee-Kosmetik.md`. CremePlanner ist eine eigene App; ihre Daten liegen getrennt von BakePlanner und CookPlanner (siehe „Aufbau“ dort).

## Grundsätze

- Plattformneutrale Structs im Paket `BakePlannerCore` mit Präfix `Cosmetic…`, wie `Kitchen…` für CookPlanner. Rechnungen sind reine Funktionen mit Unit-Tests.
- Speicherung in SQLite über ein eigenes Paket (wie `CookPlannerStorage`), hinter einem Store-Protokoll im Paket, damit iOS und Android dieselben Daten lesen.
- Mengen werden so gespeichert, wie sie im Rezept stehen (ml, ML, TL, Tropfen, g). Gramm, Prozent und INCI sind **abgeleitet** und werden nie gespeichert; sie ändern sich, wenn eine Dichte im Rohstoff korrigiert wird.
- Umgerechnete Werte, die auf geschätzten Dichten oder Tropfengrößen beruhen, tragen die Kennzeichnung „geschätzt“ und werden mit „≈“ angezeigt.

## Übersicht

```
Rohstoff ──< INCI-Teil
   │
   │ wird verwendet in
   ▼
Rezept ──< Baustein ──< Position ──> Rohstoff | Rezept (Halbfertigprodukt)
   │            │            └─< Alternative
   │            └ Art: fest | Wahl | optional
   ├──< Konservierungsoption ──< Position
   ├──< Schritt ──> Positionen
   └ Produkttyp

Charge ──> Rezept, gewählte Alternativen und Optionen, tatsächliche Mengen,
       └─< verbrauchte Charge (Fettphase)
Vorrat ──> Rohstoff oder Charge
```

## Rohstoff (`CosmeticMaterial`)

| Feld | Typ | Beispiel | Wozu |
|---|---|---|---|
| id | Text (UUID) | | |
| name | Text | Tensoderm | Anzeige |
| synonyms | [Text] | Rewoderm | Import, Vorrat, Suche |
| category | Aufzählung | thickener | Prüfungen, Gruppierung |
| inci | [INCI-Teil] | | INCI-Liste |
| density | g/ml? | 0,92 (Öl) | ml → g |
| bulkDensity | g/ml? | 0,6 (Wachspastillen) | ML/TL fester Stoffe → g |
| dropsPerMl | Zahl? | 22 | Tropfen → ml |
| usageRange | %-Spanne? | 0,5–1,0 | Plausibilität |
| dosingRule | Regel? | 1 Tr. je 10 ml | Konservierer skalieren |
| maxTemperature | °C? | 40 | „erst unter 40 °C zugeben“ |
| makesProductSensitive | Bool | true (Fluidlecithin) | Haltbarkeits-Hinweis |
| notes | [Hinweis] | „vorher im Wasserbad erwärmen“ | erscheint in jedem Rezept |
| builtIn | Bool | | mitgelieferter Eintrag, vom Nutzer änderbar |

Kategorien: Wasser, Tensid, Öl, Butter, Wachs, Emulgator, Verdicker, Konservierer, Duft, Wirkstoff, pH-Regler, Sonstiges.

**INCI-Teil:** Name und Anteil am Rohstoff (ohne Anteil: zu gleichen Teilen bzw. unbekannt). Ein Handelsname kann mehrere INCI-Namen haben (Euxyl, Emulsan); bis der Nutzer die Zuordnung bestätigt, erscheint der Rohstoff in der INCI-Liste mit seinem Handelsnamen und dem Vermerk „INCI unbekannt“.

**Hinweis:** Art (Verarbeitung, Wirkung, „Was tun, wenn …“) und Text. Beispiele: „Kakaobutter macht den Stift härter“, „Kamillenöl färbt blau“.

**Mitgelieferte Rohstoffe:** etwa 40 übliche Hobbythek-Rohstoffe mit geschätzten Dichten, Tropfengrößen und Einsatzspannen; INCI nur, wo der Name eindeutig ist. Alle Werte änderbar.

## Menge (`CosmeticQuantity`)

| Feld | Typ | Beispiel |
|---|---|---|
| amount | Zahl | 1 |
| amountMax | Zahl? | 2 (Spanne „1–2 ML“) |
| unit | Aufzählung | g, ml, measuringSpoon (2,5 ml), teaspoon (5 ml), drop, piece |
| approximate | Bool | „ca. 16 ml“ |

Umrechnung `CosmeticQuantityConverter`: Menge + Rohstoff → Gramm (und ml), mit Kennzeichnung, ob geschätzt. ML und TL feste Volumen; Tropfen über `dropsPerMl` (Standard 20, ätherische Öle 25); Volumen → g über `bulkDensity` bei festen Stoffen, sonst `density` (Standard 1,0 für Wasser und wässrige Stoffe).

## Rezept (`CosmeticRecipe`)

| Feld | Typ | Beispiel |
|---|---|---|
| id, name | Text | Creme für reife, trockene Haut |
| productType | Aufzählung | surfactant, emulsion, gel, anhydrous |
| isIntermediate | Bool | true für die Fettphase |
| yield | Menge? | 35 ml, 5 Stück |
| pieceSize | g? | 4,5 g je Stift |
| blocks | [Baustein] | |
| preservationOptions | [Konservierungsoption] | |
| steps | [Schritt] | |
| targetPH | Spanne? | 5,5–6; nil beim Natron-Deo |
| storageLife | Tage? | 365 für die Fettphase im Kühlschrank |
| source, notes, photos, tags | | „Jean Pütz, Hobbythek“ |

Der **Produkttyp** liefert Vorgaben, wenn das Rezept nichts sagt: Standardschritte beim Anlegen, Ziel-pH, ob ein Konservierer nötig ist, Standard-Haltbarkeit (vorsichtig gewählt).

**Halbfertigprodukt:** ein Rezept mit `isIntermediate`, z. B. die Fettphase. Es hat eine eigene Haltbarkeit und wird als Charge in den Vorrat gelegt.

## Baustein (`CosmeticBlock`)

| Feld | Typ | Beispiel |
|---|---|---|
| id, name | Text | Duftmischung „Guten Morgen“ |
| role | Aufzählung | base, fatPhase, waterPhase, actives, fragrance, adjustment |
| kind | fest / Wahl / optional | |
| choiceGroup | Text? | „Duft“: von allen Bausteinen der Gruppe wird einer gewählt |
| condition | Text? | „bei trockener Haut“ |
| positions | [Position] | |

Wahlbausteine decken die zwei Duftmischungen ab, optionale die Rückfettung.

## Position (`CosmeticPosition`)

| Feld | Typ | Beispiel |
|---|---|---|
| id | Text | |
| material | Rohstoff-id? | Weizenkeimöl |
| intermediate | Rezept-id? | Fettphase (genau eins von beiden) |
| quantity | Menge | 45 ml |
| alternatives | [[Position]] | Jojoba **oder** Avocado; Bienenwachs 6 g **oder** (Kakaobutter 3 g + Bienenwachs 3 g) |
| optional | Bool, condition Text? | „eventuell“ |
| replaces | Position-id + Menge? | nur in Konservierungsoptionen, siehe unten |

Eine Alternative ist eine Liste von Positionen; so passt „eine Zutat gegen eine Gruppe“ ohne Sonderfall.

## Konservierungsoption (`CosmeticPreservation`)

| Feld | Typ | Beispiel |
|---|---|---|
| id, name | Text | Biogard / Euxyl / Alkohol / Basiswasser / ohne / einfrieren |
| positions | [Position] | 13 Tr. Biogard; 11 ml Basiswasser mit `replaces` = Wasser 11 ml |
| shelfLifeDays | Zahl | 90, 45, 7 |
| storage | Raum / Kühlschrank / Gefrierfach | |

Die gewählte Option bestimmt das Haltbarkeitsdatum der Charge. Hat eine Position eine Dosierregel am Rohstoff, rechnet die App die Menge aus der Ansatzgröße.

## Schritt (`CosmeticStep`)

| Feld | Typ | Beispiel |
|---|---|---|
| id, text | Text | „Wasser in die Fettphase rühren“ |
| positions | [Position-id] | Q10 in den Schritt der heißen Fettphase |
| targetTemperature | °C + Richtung? | auf 70 °C erwärmen, auf 30 °C abkühlen |
| waitMinutes | Spanne? | 2–3 (Timer) |
| restHours | Spanne? | „einige Stunden durchhärten“ (Erinnerung) |
| after | [Schritt-id] | „wenn beide 70 °C haben“: wartet auf zwei parallele Schritte |
| troubleshooting | [Text] | „zu dick → etwas Wasser“ |

Ohne `after` folgt ein Schritt dem vorigen.

## Charge (`CosmeticBatch`)

| Feld | Typ | Beispiel |
|---|---|---|
| id | Text | |
| recipe | Rezept-id + Name zum Zeitpunkt | |
| madeAt | Datum | |
| scale | Faktor oder Zielmenge | 2× / 200 g / 10 Stück |
| choices | [Gruppe → Baustein-id], [Position → Alternative] | Duft „Abend“, Avocadoöl |
| preservation | Option-id | Biogard |
| actuals | [Position-id → Menge] | Tensoderm tatsächlich 1,5 ML |
| usedBatches | [Charge-id + Menge] | 30 g Fettphase vom 3. Nov. |
| measuredPH | Zahl? | 5,7 |
| bestBefore | Datum | errechnet, änderbar |
| remaining | Menge? | bei Halbfertigprodukten: noch 74 g |
| rating, notes, photos | | |

**Haltbarkeit:** Herstelldatum + Haltbarkeit der gewählten Konservierung (oder des Produkttyps), höchstens bis zum frühesten Ablaufdatum der verwendeten Chargen. Beim Halbfertigprodukt zusätzlich nicht später als das früheste Ablaufdatum der verwendeten Öle aus dem Vorrat, sofern bekannt.

## Vorrat

Gebaut (01.12.2026) mit eigenem Typ `CosmeticStockItem` statt `PantryItem`: CremePlanner rechnet in Gramm und braucht die Kennung des Rohstoffs, nicht einen Namen mit Einheit. Halbfertigprodukte bleiben Chargen mit Restmenge („reicht für 7 Ansätze“). `PantryShelfLife` aus dem Paket wird für die Haltbarkeitsanzeige wiederverwendet.

## Rechnungen im Paket (je mit Tests)

| Typ | Aufgabe |
|---|---|
| `CosmeticQuantityConverter` | Menge + Rohstoff → g/ml, geschätzt ja/nein |
| `CosmeticBatchScaler` | Zielmenge oder Stückzahl → Mengen aller Positionen; Dosierregeln; „ersetzt“-Positionen |
| `CosmeticComposition` | Rezept + Auswahl → Gramm je Rohstoff, Halbfertigprodukte anteilig aufgelöst, Gesamtmenge, Prozent |
| `CosmeticInciList` | Zusammensetzung → INCI-Liste: Teile aufsummiert, absteigend, unter 1 % am Ende |
| `CosmeticPlausibility` | Einsatzspannen, fehlender Konservierer, anfällige Zutat ohne Konservierung, Wachsanteil, Duftanteil, Widersprüche aus dem Import |
| `CosmeticShelfLife` | Haltbarkeit der Charge (Regel oben) |

## Speicherung (Schritt 2)

`CarePlanner/CarePlannerStorage` (SQLite über SkipSQLPlus, wie `CookPlannerStorage`; `swift test` dort). Protokolle `CosmeticMaterialStore`, `CosmeticRecipeStore`, `CosmeticBatchStore` im Paket, `InMemoryCosmeticStore` für Tests und Vorschauen, `CosmeticStoreContract` prüft beide Stores gleich.

Entschieden 01.12.2026: je Eintrag eine Zeile mit den Spalten, nach denen Listen sortieren und filtern (Name, Kategorie, Produkttyp, Rezept, Datum), und dem Eintrag selbst als JSON-Dokument (`body`) mit Formatnummer (`format`, jetzt 1). Ein Rezept wird immer ganz gelesen, und seine Teile ändern sich öfter, als ein Tabellenschema sollte. Ein Dokument in einem neueren Format wird beim Lesen abgelehnt, nicht halb verstanden; eine Datei mit neuerem Schema wird nicht geöffnet. Chargen behalten die Rezept-Kennung ohne Fremdschlüssel und überleben ein gelöschtes Rezept (mit dem Rezeptnamen zum Zeitpunkt der Charge). Der Vorrat folgt in Schritt 5.

## Sicherung

Gebaut (01.12.2026): eigene Datei `.cremeplanner` (früher `.careplanner`, öffnet weiter; `CosmeticBackup`, JSON, `format` 1, `app` = "CarePlanner" – bleibt der Arbeitstitel, damit alte Dateien lesbar bleiben): Rohstoffe, Rezepte, Chargen, Vorrat, Einkaufsliste; Daten als Sekunden seit 2001 (verlustfrei). Nur in CremePlanner lesbar; fremde Dateien und neuere Formate werden abgelehnt. Wiederherstellen führt zusammen (`CosmeticRestore.merge`): Vorhandenes bleibt, nur Neues kommt dazu. Im Menü „Mehr“ der Rezeptliste.

## Vorgeschlagene Schritte

1. Structs und Rechnungen im Paket mit Tests, die sechs Beispielrezepte als Testdaten in eigenen Worten (nicht als Pütz-Text). **Erledigt (#293).**
2. Speicherpaket (SQLite) mit Store-Protokoll. **Erledigt.**
3. App-Gerüst: Rohstoffe, Rezepte (Liste, Detail, Bearbeiten), Ansatzrechner. **Erster Teil gebaut:** Rezeptliste (Produkte und Halbfertigprodukte getrennt), Rezeptseite mit Auswahl, Ansatzgröße (Faktor oder Stück), Mengen mit Gramm, Gesamt, INCI, Haltbarkeit und Hinweisen, Rezept- und Rohstoff-Editor, 42 mitgelieferte Rohstoffe (`CosmeticStarterMaterials`). **Editor vollständig (01.12.2026):** jede Zutat eine Zeile mit eigener Seite (Zutat, Menge, ca., nur wenn gewählt mit Bedingung, nach Dosierregel, Alternativen auch als Gruppe, bei Konservierungen „ersetzt … von …“), jeder Schritt eine Seite (Temperatur, Warten, Ruhen, Zutaten des Schritts, „erst wenn fertig“, „Was tun, wenn …“); Mehrzahlformen im Katalog.
4. Rührmodus mit Temperaturzielen, Timer, Abhilfe-Hinweisen. **Gebaut (01.12.2026):** „Rühren“ auf der Rezeptseite; „Bereitstellen“ zum Abhaken, dann Seiten mit den Schritten, die nebeneinander laufen (`CosmeticStirPlan`: wartet ein Schritt auf mehrere, laufen diese nebeneinander), je Schritt seine Zutaten, „70 °C erreicht“, Timer (mit Mitteilung, falls das iPhone weggelegt ist), Erinnerung für lange Ruhezeiten, Tipps; Zutaten, die kein Schritt nennt, stehen beim letzten Schritt unter „Noch einrühren“; am Ende „Charge herstellen“. Bildschirm bleibt an.
5. Chargen, Vorrat, Halbfertigprodukte, Haltbarkeits-Erinnerung. **Chargen gebaut:** „Charge herstellen“ auf der Rezeptseite (`CosmeticBatchMaking`: Halbfertigprodukte aus dem Vorrat, zuerst die Charge, die zuerst abläuft; Fehlmenge wird gemeldet; Haltbarkeit nie länger als die verwendete Fettphase), Tab „Chargen“ mit Vorrat, Hergestellt, Aufgebraucht, Seite mit pH, Bewertung, Notizen, Restmenge; Erinnerung um 9 Uhr eine Woche vor Ablauf; Löschen gibt die entnommene Fettphase zurück. **Rohstoff-Vorrat gebaut:** je Flasche oder Tüte ein Eintrag (`CosmeticStockItem`: Gramm, Haltbarkeit; Tabelle `stock`, Schema 2), Eingabe in g oder ml im Rohstoff-Editor; „Charge herstellen“ bucht die Rohstoffe ab (`CosmeticStockKeeping`, zuerst was zuerst abläuft, Abgelaufenes zählt nicht, nur Rohstoffe mit mindestens einem Eintrag; was über eine Fettphase kommt, wurde schon bei ihr abgebucht), die Charge merkt sich die Buchungen (`stockBookings`, optional, Format bleibt 1) und gibt sie beim Löschen zurück; „Fehlt im Vorrat“ auf der Rezeptseite, Einkaufsliste (UserDefaults) mit Teilen und Abhaken. Offen: Erinnerung für ablaufende Rohstoffe.
6. INCI-Liste und Etikett. **Gebaut (01.12.2026):** `CosmeticLabel` (Name, hergestellt, haltbar bis, Gewicht, Lagerung, INCI, Handelsnamen ohne INCI), Etikett 90 × 55 mm auf der Chargenseite, drucken oder als PDF teilen.
7. Import (Text, Foto, Web) mit eigener Anweisung für Kosmetik; Cloud Function nur nach Rückfrage deployen.
8. Android (Skip Fuse, wie CookPlanner).

## Übernahme aus BakePlanner und CookPlanner (Plan vom 02.12.2026)

| # | Funktion | Vorbild | Stand |
|---|---|---|---|
| A | Einstellungen (Erinnerungen, Sicherung, mitgelieferte Rohstoffe, Hinweise), Erinnerung für ablaufende Rohstoffe, Datenschutz-Manifest | beide Apps | gebaut |
| B | Fotos zu Chargen und Rezepten | Backhistorie | gebaut: je ein Foto (Kamera oder Mediathek, 1600 px), Vorschau in den Listen, im iCloud-Abgleich als Asset „photo“, in der Sicherung als `photos` (optional, Format bleibt 1) |
| C | Suche, Favoriten, Schlagworte in der Rezeptliste | Sammlungen | gebaut: Suche nach Name, Schlagwort, Notiz, Quelle und Rohstoff (Name, Synonym, INCI, auch über verwendete Halbfertigprodukte), Chips für Favoriten, Produkttyp, Schlagwort (`CosmeticRecipeFilter`); `tags`/`isFavorite` optional gespeichert |
| D | Einzelnes Rezept als Datei teilen | `.cookplanner` | gebaut: Teilen-Knopf auf der Rezeptseite, Datei `<Name>.cremeplanner` (`CosmeticRecipeShare`, Format 1, `kind` „recipe“) mit Halbfertigprodukten, Rohstoffen und Fotos; beim Öffnen (Antippen in Mail/Dateien oder „Wiederherstellen“) werden vorhandene Rohstoffe über Name/Synonym und Halbfertigprodukte mit gleicher Rezeptur verwendet (`CosmeticShareImport`); Sicherungen tragen dieselbe Endung |
| E | Spotlight und Siri/Kurzbefehle | CookPlanner | gebaut: Rezepte im Spotlight-Index (`RecipeEntity`, Name, Produkttyp, Schlagworte, Rohstoffe, Foto), Tippen öffnet das Rezept; Siri/Kurzbefehle „Was läuft bald ab“ (Chargen und Rohstoffe in 14 Tagen, `CosmeticExpiry`), „Was fehlt für <Rezept>“ (Vorrat) und „Rührmodus starten“; Link `cremeplanner://recipe/<id>?stir=1` (`careplanner://` geht weiter). Die Intents öffnen das Rezept in der App (`CareRequests`), weil das System `OpenURLIntent` für das eigene Schema ablehnt |
| F | Widget „läuft bald ab“ | BakePlanner | gebaut: Extension `CarePlannerWidgetsExtension` (klein, mittel, Sperrbildschirm rechteckig und Zeile); die App legt nach jedem Laden `expiry.json` in die App Group `group.de.hpm64625.CarePlanner` (`CosmeticExpirySnapshot`, 60 Tage voraus), der Widget-Zeitplan zählt jeden Tag neu; gleiche Chargen eines Tages als „2× …“; Tippen öffnet Chargen bzw. Rohstoffe (`cremeplanner://batches`, `…/materials`) |
| G | Share-Extension für Webseiten | beide Apps | gebaut: Extension `CarePlannerShare` im Teilen-Menü von Safari; legt die Adresse in die App Group (`PendingCareImport`) und öffnet CremePlanner über `cremeplanner://import-web?url=…`; der Import startet dort auf „Webseite“ von selbst (ein fremder Link füllt nur die Adresse); lässt sich die App nicht öffnen, holt sie die Adresse beim nächsten Start ab |
| H | iCloud-Abgleich iPhone ↔ iPad | CookPlanner | gebaut (02.12.2026, von Hans-Peter freigegeben) |
| I | Handbuch DE/EN/FR | beide Apps | gebaut: `Benutzerhandbuch.md`, `User-Manual.md`, `Manuel-utilisateur.md` in `docs/careplanner/` mit Bildschirmfotos in `images/iphone/`; HTML `cremeplanner-manual-<lang>.html` über `docs/bakeplanner/build-manual-html.py`, dazu Hilfe- und Datenschutzseite `cremeplanner.html`, `cremeplanner-privacy.html` |
| J | Rührtag: mehrere Rezepte zusammen | BakePlanner (Backtag) | gebaut 02.12.2026 auf Hans-Peters Wunsch: Vorschläge aus aufgebrauchten Produkten und leeren Halbfertigprodukten, Größe und Auswahl der letzten Charge, fehlende Halbfertigprodukte automatisch eingeplant (in Vierteln), Rohstoffe des Tages gegen den Vorrat, Rührmodus mit allem Heißen (ab 50 °C) zusammen und einer zweiten Runde für Produkte aus heute gerührten Halbfertigprodukten, alle Chargen in einem Schritt (`CosmeticStirDay`, `CosmeticStirDayPlanning`); Plan in der Datenbank (Schema 3, Tabelle `stirday`) und über iCloud (Datensatztyp `StirDay`) |

## Version 2.0 (Plan vom 16.12.2026)

Von Hans-Peter freigegeben: vom Nachrühren zum Entwickeln eigener Rezepturen. Neue Felder sind optional (Format bleibt 1), damit ältere Versionen, Sicherungen und der iCloud-Abgleich sie lesen.

| # | Funktion | Stand |
|---|---|---|
| 1 | Rezeptur in Prozent mit Rest-Zutat | gebaut: `CosmeticPercentFormula`; Rezept `percentBaseGrams` (Ansatzgröße, nil = Mengen), Position `storedFillsRest`; Mengen bleiben in Gramm gespeichert, die Prozente zeigt nur der Editor; Summe über feste Bausteine, den ersten jeder Wahl und die erste Konservierung |
| 2 | HLB-Rechner für Emulsionen | gebaut: Rohstoff `hlb` (bei Öl, Butter, Wachs der erforderliche HLB, beim Emulgator sein eigener; mitgelieferte Öle mit üblichen Werten, `refreshed` ergänzt sie), `CosmeticHLBCheck` auf der Rezeptseite von Emulsionen: Bedarf der Ölphase, HLB der Emulgatoren, Aufteilung zweier Emulgatoren, Emulgator-Anteil an der Ölphase |
| 3 | Duftbibliothek | gebaut: ein Rezept mit `storedIsFragranceBlend` ist eine Duftmischung (Mengen für 100 g Produkt, eigener Abschnitt in der Liste, kein Rühren, keine Charge); `CosmeticFragranceBlend.insert` setzt sie als Kopie in ein anderes Rezept ein, auf dessen Größe umgerechnet, bei vorhandenen Wahl-Düften in deren Gruppe; Allergene, Vorrat und Einkaufsliste über die Rohstoffe wie bisher. Als Rezept gespeichert, daher ohne neue Tabelle, neuen CloudKit-Typ oder neues Sicherungsfeld |
| 5 | Chargen vergleichen | gebaut: `CosmeticBatchComparison` (die letzten sechs Chargen eines Rezepts, unterschiedliche Größe/Auswahl, abweichende Positionen), `CosmeticSelection.chosenNames`; iPhone als Tabelle, Android je Wert ein Abschnitt |
| 6 | Beobachtungen nach 1, 4, 12 Wochen | gebaut: Charge `storedObservations` (`CosmeticBatchObservation`: Datum, unverändert, Notiz), `CosmeticObservationPlan` (Termine bis zum Haltbarkeitsdatum, nächster offener, Erinnerung um 9 Uhr), Schalter „Chargen nach 1, 4 und 12 Wochen ansehen“ (`observationReminders`) |
| 12 | CremePlanner Pro | gebaut 17.12.2026: Einmalkauf (Preis offen), Pro sind Rezeptur in Prozent, HLB-Prüfung, Duftmischungen und Chargen vergleichen; wer CremePlanner vor Pro hatte, behält alles (`CosmeticProAccess`, siehe [CremePlanner-Pro.md](CremePlanner-Pro.md)) |

Kosten je Charge (Vorschlag 7) gab es schon (`CosmeticCost`).

## iCloud-Abgleich

`CareSync` (App) wie `CloudSync` in CookPlanner: **CKSyncEngine** in der privaten CloudKit-Datenbank, Container `iCloud.de.hpm64625.CarePlanner`, Zone „CarePlanner“. Je Eintrag ein Record: „Material“, „Recipe“, „Batch“, „Stock“, Name `<art>-<id>`, Feld `payload` = der Eintrag als JSON, Feld `format` = 1 (ein Record mit neuerem Format wird nicht gelesen und nie überschrieben). Jede Änderung meldet `SyncingCosmeticStore` (Hülle um den SQLite-Store), Änderungen anderer Geräte schreibt `CareLibrary.applyRemote`/`removeRemote` in den Store darunter, ohne sie zurückzuschicken. Beim ersten Start wird alles hochgeladen; abgerufen wird beim Start, beim Wechsel in den Vordergrund und über stille Pushes. Konflikt: die spätere Änderung gewinnt. Einkaufsliste und Einstellungen bleiben je Gerät. Einstellungen → „Abgleich“ zeigt den Stand und „Jetzt abgleichen“; ein Wechsel der Apple-ID fragt, ob die Daten hochgehen.

**CloudKit-Schema in Production:** Material, Recipe, Batch, Stock und StirDay sind von Hans-Peter am 02.12.2026 nach Production übernommen. Kommt ein neuer Record-Typ oder ein neues Feld dazu, vor dem nächsten TestFlight-Build wieder übernehmen – Entwickler-Builds nutzen die Development-Umgebung, und ein Record-Typ entsteht dort erst mit dem ersten gespeicherten Eintrag.

## Offene Fragen

- Bundle-ID (Vorschlag `de.hpm64625.CarePlanner`) und eigene Firebase-App erst, wenn der Import gebaut wird.
- ~~Soll Pro auch hier ein Einmalkauf sein?~~ Entschieden 16.12.2026: ja, siehe [CremePlanner-Pro.md](CremePlanner-Pro.md).
