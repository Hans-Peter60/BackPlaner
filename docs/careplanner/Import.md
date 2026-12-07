# CremePlanner: Rezept-Import

Stand 01.12.2026. Rezepte aus eingefügtem Text, von einer Webseite oder von fotografierten Buchseiten übernehmen, statt sie abzutippen.

## Ablauf

1. **Text holen, auf dem Gerät:** eingefügter Text; die Webseite lädt die App selbst (nur ihr Text geht weiter); Fotos liest Vision auf dem iPhone (wie bei CookPlanner) – **Bilder verlassen das Gerät nicht**.
2. **Cloud Function `analyzeCosmeticRecipe`** (`functions/src/index.ts`, Region europe-west1, Gemini über Vertex AI in der EU): bekommt nur den Text (40 bis 60 000 Zeichen, optional die Quelladresse) und antwortet nach einem festen Schema (`cosmeticSchema`): Titel, Produkttyp, Bausteine, Zutaten in den Einheiten des Rezepts (g, ml, ML, TL, EL, Tr, Stück, Spannen, „ca.“), Alternativen auch als Gruppe, Halbfertigprodukte (Fettphase auf Vorrat), Konservierungsmöglichkeiten mit Haltbarkeit, Lagerung und Ersatzmenge, Schritte mit Temperatur, Warten, Ruhen, Zutaten, Reihenfolge und Tipps, Ziel-pH, Hinweise und Widersprüche. Die Anweisung (`cosmeticRules`) kennt die Hobbythek-Schreibweisen (Messl., Mssl., Tr., „½“, „6 g (4 ML)“).
3. **Umsetzen im Paket** (`CloudCosmeticImport.swift`, Tests in `CosmeticImportTests`): Halbfertigprodukte werden eigene Rezepte; Rohstoffe werden über Name und Synonyme den vorhandenen zugeordnet, unbekannte neu angelegt (Kategorie nach Vorschlag des Modells, Dichte leer = Schätzwert); jeder Index wird geprüft, leere Schritte fallen weg.
4. **Prüfen im Editor:** Das Rezept öffnet sich im Editor, mit den Hinweisen des Modells und den Zutaten ohne Menge; erst „Sichern“ legt es an.

Schutz wie bei BakePlanner und CookPlanner: angemeldeter (anonymer) Nutzer, App Check, 20 Analysen pro Stunde. CremePlanner hat keinen Kauf; es wird von der Monatsgrenze ausgenommen, sobald seine App-ID in `appIdsWithoutMonthlyLimit` steht (unten Schritt 5).

## Was Hans-Peter einrichten muss

1. ~~Firebase~~ erledigt 02.12.2026. **Firebase-Konsole**, Projekt wie BakePlanner/CookPlanner → Projekteinstellungen → App hinzufügen → iOS, Bundle-ID `de.hpm64625.CarePlanner`, Spitzname „CarePlanner“. `GoogleService-Info.plist` herunterladen und nach `CarePlanner/CarePlanner/` legen (Ordner wird vom Projekt automatisch übernommen).
2. ~~App Check~~ erledigt 02.12.2026. **App Check** → Apps → CarePlanner → App Attest registrieren. Für den Simulator später das Debug-Token eintragen, das die App beim ersten Start in die Konsole schreibt.
3. **Apple Developer:** App-ID `de.hpm64625.CarePlanner` mit App Attest; bei automatischer Signierung legt Xcode sie beim ersten Gerätebuild an.
4. **Deploy:** `cd functions && npm run build && firebase deploy --only functions:analyzeCosmeticRecipe`.
5. ~~App-ID eintragen~~ erledigt 02.12.2026: `1:936649524074:ios:65a3fec10ed33e0bd65b13` steht als `carePlannerAppId` in `appIdsWithoutMonthlyLimit`; mit dem Deploy aus Schritt 4 wirksam.

## In der App

Aus Safari: Teilen → „CremePlanner“ → „Importieren“ öffnet die App direkt im Import auf „Webseite“ und startet die Analyse. In der App: „+“ in der Rezeptliste → „Rezept importieren“: Quelle Text, Webseite oder Foto (Fotos auswählen oder Seiten scannen; der erkannte Text erscheint zum Prüfen unter „Text“). Nach „Analysieren“ zeigt die App die gefundenen Rezepte, neue Rohstoffe, Hinweise und Zutaten ohne Menge; „Übernehmen und bearbeiten“ legt alles an und öffnet das Rezept im Editor. Firebase startet nur, wenn `GoogleService-Info.plist` im Bundle liegt (`CareImportClient.configure`); ohne die Datei zeigt der Import „noch nicht eingerichtet“, die übrige App läuft unverändert. App Attest steht in `CarePlanner.entitlements`, im DEBUG-Build gilt der Debug-Anbieter von App Check.
