# Vorschlag: Kühlgare bei anderer Temperatur („Kühlschrank-Umrechner“)

Stand 14.12.2026: **Stufen 1–3 gebaut** (siehe „Umsetzung“ am Ende), Stufe 4 offen. Vorschlag vom 10.12.2026. Anlass: ein Pizzateig-Rezept eines Profis führt den Teig viele Stunden bei 2 °C. Ein Hobbybäcker hat meistens nur einen Kühlschrank mit 5–7 °C. Die App soll ihm sagen, wie er das Rezept trotzdem nachbacken kann.

## Was es heute gibt

- `ProofTiming` (Paket) rechnet Vorteig-Reife, Stock- und Stückgare mit der Q10-Regel (2,5 je 10 °C, Bezug 22 °C) auf die heutige Raumtemperatur um. Angezeigt wird das in der Karte „Gare heute“ im Planungsblatt.
- **Kühlschrankschritte bleiben dabei bewusst unverändert** (`isColdStep`). Eine Temperatur im Schritttext zählt nur zwischen 15 und 40 °C (`statedTemperatureRange`). „48 Stunden bei 2 °C“ wird also gar nicht als Temperatur gelesen.
- `DoughComposition` kennt die Anteile an Frisch- und Trockenhefe, `DoughPlausibility` warnt bei viel Hefe.
- `DoughTemperatureCalculator` rechnet die Schüttwassertemperatur für eine Ziel-Teigtemperatur aus.
- Die Rechner stehen auf einer Seite hinter „Mehr → Rechner“ (`CalculatorsView`) und gehören zum kostenlosen Kern.

## Die Idee in einem Satz

Ein Teig, der beim Profi *t* Stunden bei *T₁* gärt, braucht bei *T₂* entweder **weniger Hefe bei gleicher Zeit** oder **eine kürzere Zeit bei gleicher Hefe**. Die App rechnet beides aus, und optional eine Mischung aus beiden.

## Rechenmodell

### Gärgeschwindigkeit in der Kälte

Für 15–30 °C passt die Q10-Regel gut. In der Nähe von 0 °C bremst die Hefe aber stärker ab, als Q10 = 2,5 annimmt. Vorschlag: für die Kühlgare das **Ratkowsky-Modell** nehmen, das in der Lebensmittelmikrobiologie für Wachstum bei niedrigen Temperaturen üblich ist:

```
r(T) = (T − Tmin)²        Tmin ≈ −6 °C (zu kalibrieren)
```

Mit Tmin = −6 °C ergibt das zwischen 12 und 22 °C einen Faktor von etwa 2,4. Bei Raumtemperatur stimmt es also mit der bisherigen Q10-Regel überein, in der Kälte fällt es steiler ab.

### Umrechnung

Annahme: Die Gärung ist (bei kleinen Mengen) ungefähr proportional zu Hefemenge × Geschwindigkeit × Zeit.

- **Zeit behalten → Hefe anpassen:** `Hefe₂ = Hefe₁ · r(T₁) / r(T₂)`
- **Hefe behalten → Zeit anpassen:** `t₂ = t₁ · r(T₁) / r(T₂)`
- **Eigene Zeit wählen → Hefe dazu:** `Hefe₂ = Hefe₁ · r(T₁)·t₁ / (r(T₂)·t₂)`

### Beispiel: Rezept 48 h bei 2 °C (stationär, ohne Abkühlphase)

| Eigener Kühlschrank | Faktor (Ratkowsky, Tmin −6 °C) | Hefe bei 48 h | Zeit bei voller Hefe | zum Vergleich Q10 = 2,5: Hefe |
|---|---|---|---|---|
| 4 °C | 1,56 | 64 % | 31 h | 83 % |
| 6 °C | 2,25 | 44 % | 21 h | 69 % |
| 8 °C | 3,06 | 33 % | 16 h | 58 % |

Die beiden Modelle liegen deutlich auseinander. Meine erste Faustzahl im Gespräch (50–65 % Hefe bei 6 °C) liegt dazwischen. **Das ist die wichtigste offene Frage** (siehe unten): Bevor Zahlen in der App stehen, braucht es einen Probebacken oder belastbare Werte aus Hefetabellen.

### Abkühlphase (Stufe 2 des Rechners)

Ein Teig mit 22 °C braucht Stunden, bis er die Kühlschranktemperatur erreicht hat, und gärt in dieser Zeit kräftig. Das gilt beim Profi und zu Hause gleichermaßen und mildert den Unterschied. Die Abkühlung lässt sich nach Newton modellieren: `T(t) = T_K + (T_Teig − T_K) · e^(−t/τ)`, wobei τ von der Teigform abhängt. Vorschlag: etwa 1,5 h für Pizzaballen bis 300 g, etwa 3–4 h für eine Teigwanne ab 1,5 kg. Die Gärung ist dann das Integral von `r(T(t))` über die Zeit. Das Paket rechnet es in Schritten von 5 Minuten aus.

Daraus ergibt sich ein zweiter praktischer Rat: **Teig kalt anteigen.** Der Rechner verlinkt auf „Teigtemperatur“ mit dem Ziel 18–20 °C und zeigt, wie viel Hefe man damit spart.

## Stufen

### Stufe 1 – Logik im Paket (iOS + Android gemeinsam)

- Neuer Typ `ColdProof` in `BakePlannerCore`:
  - `rate(at:)`, `factor(from:to:)` (stationär),
  - `yeastForSameTime(...)`, `timeForSameYeast(...)`, `yeastForTime(...)`,
  - `effectiveHours(...)` mit Abkühlphase (Teigtemperatur, τ).
- Konstanten `minimumTemperature` (Tmin), Bereich 0–12 °C für die Kühlgare, τ je Teigform.
- Unit-Tests: Symmetrie (hin und zurück ergibt 1), Übereinstimmung mit Q10 bei Raumtemperatur auf ±10 %, Tabellenwerte von oben, Grenzen (T ≤ Tmin, sehr lange Zeiten).

### Stufe 2 – Rechner „Kühlgare“ auf der Rechner-Seite (beide Apps)

- Eingaben: Rezept-Temperatur und Dauer, Hefe (g oder % vom Mehl, Frisch-/Trockenhefe), eigene Kühlschranktemperatur; optional Teigtemperatur beim Einstellen und Teigform (Ballen / Wanne).
- Wahl: „Zeit behalten“ / „Hefe behalten“ / „eigene Zeit“.
- Ergebnis: Hefemenge oder Dauer, kleine Mengen in Zehntelgramm, dazu der Hinweis „Hefe in Wasser auflösen und einen Teil davon nehmen“, wenn weniger als 0,5 g herauskommt.
- Hinweise: kältester Platz (Null-Grad-Fach, Rückwand), Thermometer, auf den Teig achten (Volumenzunahme).
- Neuer Eintrag in `CalculatorsView` und das Gegenstück auf Android. Neue Texte in de/en/fr. Kostenlos, wie alle Rechner.

### Stufe 3 – im Rezept und im Plan

- `ProofTiming` liest Kühltemperaturen aus dem Schritttext („bei 2 °C“, „à 3 °C“, „at 38 °F“) in einem eigenen Bereich 0–12 °C. Ohne Angabe gilt der Schritt als „Kühlschrank“ und wird wie bisher nicht umgerechnet.
- Neue Einstellung „Temperatur meines Kühlschranks“ (Standard: aus, synchronisiert über iCloud-KVS wie die übrigen Einstellungen).
- In „Gare heute“ eine Zeile je Kühlschrankschritt mit angegebener Temperatur: „Rezept: 48 h bei 2 °C → bei deinen 6 °C: 21 h *oder* 44 % der Hefe“. „Dauer übernehmen“ wirkt nur auf diesen Plan, wie heute bei der Raumtemperatur.
- Die Hefe im Plan anzupassen, würde Zutaten je Plan bedeuten. Das gibt es heute nicht, deshalb nur als Hinweis mit Link zum Rechner (vorbelegt). Alternativ als Variante: „Variante für meinen Kühlschrank anlegen“ erzeugt eine Rezept-Variante mit angepasster Hefe und Dauer. Dafür gibt es die Varianten (`RecipeVariants`) schon, und das Datenmodell bleibt unverändert.

### Stufe 4 – Rückkopplung aus der Historie (später, braucht Freigabe)

Die Backhistorie kennt die Raumtemperatur, aber keine Kühlschranktemperatur. Ein Feld dafür hieße Core-Data-Modell, CloudKit-Schema, SQLite und Sicherungsformat ändern, also **nicht ohne Rückfrage**. Erst sinnvoll, wenn Stufe 2/3 genutzt werden. Dann ließe sich Tmin aus den eigenen Backvorgängen anpassen, so wie `StarterRipeness` seinen Q10-Wert fittet.

## Offene Entscheidungen

1. **Modell und Tmin.** Ratkowsky mit Tmin ≈ −6 °C oder einfach Q10 mit einem steileren Wert unterhalb von 10 °C? Vor dem Bau einen Vergleichsteig backen: gleiche Charge, halb bei 2–3 °C (Null-Grad-Fach), halb bei 6–7 °C, Volumen nach 24 und 48 h messen. Alternativ veröffentlichte Hefetabellen für Pizzateig zum Kalibrieren heranziehen.
2. **Umfang des ersten Schritts.** Vorschlag: Stufe 1 + 2 zusammen als ein Branch, Stufe 3 getrennt.
3. **Variante statt Hefe-Hinweis** in Stufe 3: ja oder nein?
4. **Fahrenheit**: Rezepte aus den USA geben Kühltemperaturen in °F an. Mitlesen ja, die Anzeige folgt der Einheiteneinstellung.
5. **Pro oder frei.** Vorschlag frei, weil Rechner und „Gare heute“ zum Kern gehören.

## Betroffene Stellen (Schätzung)

| Stufe | iOS | Android | Paket | Tests |
|---|---|---|---|---|
| 1 | – | – | `ColdProof.swift` (neu) | `ColdProofTests` (neu) |
| 2 | `ColdProofCalculatorView.swift` (neu, `project.pbxproj`), `CalculatorsView`, `MenuDestination` | Rechner-Seite + neue Ansicht | – | UI-Test optional |
| 3 | Karte „Gare heute“, Einstellungen | dito | `ProofTiming` (Kühltemperatur lesen, neue Zeilen) | Erweiterung `ProofTimingTests` |
| 4 | Historie | Historie | `ColdProof`-Fit | ja; Datenmodell nur nach Freigabe |

Handbücher (DE/EN/FR, iPhone und Android) bekommen ab Stufe 2 einen Absatz im Kapitel Rechner.

## Umsetzung (14.12.2026)

- **Paket:** `ColdProof` – Ratkowsky mit Tmin = −6 °C, Abkühlphase nach Newton (τ 90 min Teiglinge, 210 min Teigwanne, minutengenau integriert), Umrechnung „Zeit behalten“ / „Hefe behalten“ / „Eigene Zeit“, Rundung (5 min bis 3 h, sonst 15 min; Hefe 0,01 g unter 1 g), Hinweis unter 0,5 g Hefe. Kühlschrankschritte über `ProofTiming.isColdStep`, Temperatur aus dem Wortlaut (0–12 °C, °F, Spannen; Teig- und Wassertemperaturen zählen nicht). Tests `ColdProofTests`.
- **Einstellung:** `settings.fridgeTemperature` (Standard 5 °C, 0–12 °C), über iCloud-KVS synchronisiert wie die übrigen `settings.`-Schlüssel; gemeinsam für Rechner und Plan. Kein eigener Eintrag in den Einstellungen, der Wert wird dort eingestellt, wo er gebraucht wird.
- **Rechner „Kühlgare“** auf der Rechner-Seite beider Apps (iPhone in `DoughTemperatureCalculatorView.swift`, damit `project.pbxproj` unverändert bleibt; Android `ColdProofCalculator` in `CalculatorsView`).
- **„Kühlgare heute“** im Planungsblatt (iPhone eigene Karte neben „Gare heute“, auch bei öffentlichen Rezepten; Android eigener Abschnitt in `PlanView`): je Kühlschrankschritt mit Temperatur „Rezept: 48 h bei 2 °C“ und „Bei 6 °C: etwa 21 h 15 min · oder 48 h mit 44 % der Hefe“. „Kühlgare übernehmen“ setzt die Zeit mit der Hefe des Rezepts nur für diesen Plan.
- **Entscheidungen:** Modell Ratkowsky (1), Stufen 1–3 in einem Branch (2), keine Variante, nur der Hefe-Anteil als Hinweis (3), °F wird gelesen (4), frei (5).
