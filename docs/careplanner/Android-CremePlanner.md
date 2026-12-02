# CremePlanner auf Android

Stand 02.12.2026. Auftrag von Hans-Peter: CremePlanner auch für Android bauen. Vorbild ist der Weg von CookPlanner Android ([Android-CookPlanner.md](../cookplanner/Android-CookPlanner.md)): eine Skip-Fuse-App mit eigenen Views auf demselben Paket und demselben Speicher wie das iPhone, gebaut in kleinen Schritten mit je einem Branch.

## Aufbau

| Teil | Wo | Herkunft |
|---|---|---|
| App (Skip Fuse, nativ) | `Android/CarePlannerAndroid`: Modul `CarePlanner`, Paketname `de.hpm64625.careplanner`, Android-Paket `care.planner`. Angezeigt wird „CremePlanner“ (`android:label` im Manifest). | eigene Views wie bei BakePlanner und CookPlanner; der interne Name bleibt wie auf dem iPhone CarePlanner |
| Rezepte, Rechnung, INCI, Haltbarkeit, Vorrat, Rührtag | `BakePlannerCore` (Symlink `Android/BakePlannerCore`), Typen `Cosmetic…` | geteilt mit der iPhone-App |
| Daten in SQLite | `Android/CarePlannerStorage`: eigenes Manifest, die Quellen sind ein Symlink auf `CarePlanner/CarePlannerStorage/Sources/CarePlannerStorage` | dieselbe Datenbank wie auf dem iPhone (`careplanner.sqlite`, Schema 3) |
| Texte | `Android/CarePlannerAndroid/Sources/CarePlanner/Resources/Localizable.xcstrings`, erzeugt von `scripts/careplanner/android-catalog.py`; Englisch und Französisch kommen aus dem iPhone-Katalog | `check-repo.py` prüft, dass der Katalog aktuell und vollständig ist |
| Einstellungen, Einkaufsliste | `settings.json` neben der Datenbank (`SettingsFile`, wie CookPlanner) | UserDefaults trägt auf Android nicht |
| Symbol | `swift scripts/careplanner/android-icon.swift`: adaptives Symbol aus dem iPhone-Symbol, dazu `docs/careplanner/appstore/android/play-icon-512.png` | |
| Hintergrund | `CareBackdrop`/`CareBackdropDark` in `Module.xcassets`, dieselben Bilder wie auf dem iPhone, mit Schleier (`WarmBackground` in `Theme.swift`) | |
| Symbole | Skip kennt nur rund 80 SF-Symbole; `flask` und `drop` liegen als `.symbolset` (Material Icons „science“, „water_drop“, Apache 2.0) in `Module.xcassets` | |

Bauen und Prüfen wie bei CookPlanner:
- Schneller Compiler-Check: `cd Android/CarePlannerAndroid && skip android build`.
- APK für das Pixel: `zsh -lc 'ANDROID_HOME=$HOME/Library/Android/sdk skip export --release --no-ios --arch aarch64 -d .build/export'`. Der erste Lauf dauert über zehn Minuten, deshalb im Hintergrund starten. Danach `adb install -r .build/export/CarePlanner-release.apk` und `adb shell am start -n de.hpm64625.careplanner/care.planner.MainActivity`.
- Beispieldaten: wie `-CareDemoData` auf dem iPhone, hier als Intent-Extra: `adb shell am force-stop de.hpm64625.careplanner`, dann `adb shell am start -n de.hpm64625.careplanner/care.planner.MainActivity --ez CareDemoData true`. `Main.kt` liest das Extra, `CareDemoData.swift` (vom iPhone übernommen) legt nur an, was fehlt. Ohne `force-stop` landet das Extra bei der laufenden Instanz und wirkt nicht.
- **Export hängt beim Download (gefunden 02.12.):** Der erste Export zog für das erzeugte Paket Skip 1.9.24. Die beiden parallelen `swift-build` warteten dann ohne Ende auf dieselbe Sperrdatei im Artefakt-Cache von SwiftPM; die CPU-Zeit blieb bei 0,4 s. Ausweg: alles beenden und die ZIP-Datei selbst in den Cache legen (`curl -L -o ~/Library/Caches/org.swift.swiftpm/artifacts/https___github_com_skiptools_skip_releases_download_<version>_skip_macos_zip https://github.com/skiptools/skip/releases/download/<version>/skip-macos.zip`), dann neu starten.
- Neue Texte: `python3 scripts/careplanner/android-catalog.py`. Fehlende Übersetzungen meldet das Skript; sie kommen von Hand in den Android-Katalog.

Alle Stolpersteine aus [Android-Uebergabe.md](../bakeplanner/Android-Uebergabe.md) (Abschnitt „Android und Skip“) und aus der CookPlanner-Datei gelten auch hier. Die wichtigsten:
- `@State` nicht `private`.
- Blätter mit `appSheet`, Datum und Zahlen mit `.locale(AppSettings.locale)`.
- Pickers ohne optionale Tags: „keine“ ist `""`.
- `★`/`☆` als Zeichen statt `star`.
- `ForEach` über Arrays, nicht über Bereiche.

## Schritte

| Schritt | Inhalt | Stand |
|---|---|---|
| 1 | Grundgerüst mit drei Tabs wie auf dem iPhone:<br>• Rezepte: Suche, Chips für Favoriten, Produktarten und Schlagworte; Produkte und Halbfertigprodukte.<br>• Rezeptseite: Auswahl, Ansatzgröße, alle Positionen mit Gramm, Fehlendes im Vorrat mit „Auf die Einkaufsliste“, Gesamt, Haltbarkeit, Ziel-pH, INCI, Hinweise, Herstellung, Notizen; Favorit; „Charge herstellen“ bucht Vorrat und Halbfertigprodukte ab.<br>• Chargen: Vorrat, Hergestellt, Aufgebraucht; Seite mit Haltbarkeit, Rest, Verwendetem, pH, Sternen, Notizen; „Aufgebraucht“; Löschen mit der Frage nach dem Zurückbuchen.<br>• Rohstoffe: nach Kategorie, Suche, Menge im Vorrat, Seite mit INCI, Umrechnung, Anteil, Vorrat, Notizen, „Verwendet in“; Einkaufsliste.<br>• Einstellungen: mitgelieferte Rohstoffe wiederherstellen, Hinweis zum Eigengebrauch, Hilfe-Links.<br>Die 42 Grundrohstoffe kommen beim ersten Start dazu. | erledigt 02.12., im Emulator (API 37) und auf dem Pixel 7 geprüft |
| 2 | Bearbeiten wie auf dem iPhone:<br>• Rezept-Editor (`RecipeEditor.swift`) für Name, Produkttyp, Halbfertigprodukt mit Haltbarkeit, Stückzahl, Bausteine (immer, wahlweise, zur Wahl mit Gruppe und Bedingung), Konservierungen (Haltbarkeit, Lagerung, Konservierer), Schritte, Schlagworte, Quelle und Notizen.<br>• Eine Zutat hat eine eigene Seite: Rohstoff oder Halbfertigprodukt, Menge mit „bis“ und Einheit, ca., „nur wenn gewählt“, Dosierregel, Alternativen aus einer oder mehreren Zutaten, Ersatz in einer Konservierung.<br>• Ein Schritt hat ebenfalls eine eigene Seite: Temperatur, Warten, Ruhen, Zutaten des Schritts, „Erst wenn fertig“, Hinweise; nach oben, nach unten, löschen. Android hat keinen Listen-Bearbeitungsmodus, deshalb sind das Knöpfe.<br>• Rezeptseite ⋮ → „Bearbeiten“ und „Rezept löschen“, mit Hinweis, wenn ein Halbfertigprodukt verwendet wird; „+“ in der Rezeptliste legt ein neues Rezept an.<br>• Rohstoffe: „+“ legt einen neuen an. Auf der Seite eines Rohstoffs wird der Vorrat direkt gebucht (Menge in g oder ml, Datum, Löschen); „Bearbeiten“ öffnet den Editor (`MaterialEditor.swift`) mit Zusammenführen und Löschen, Löschen nur, wenn kein Rezept den Rohstoff nutzt.<br>Zahlen tippt man als Text mit Komma oder Punkt (`DecimalField`). | erledigt 02.12., auf dem Pixel 7 geprüft (Rezept mit Zutat und Schritt angelegt und gelöscht, 100 g Glycerin in den Vorrat) |
| 3 | Sicherung und Teilen (`CareTransfer.swift`):<br>• „Sichern“ im Menü ⋮ der Rezeptliste und in den Einstellungen: alles in einer `.cremeplanner`-Datei mit Fotos und Einkaufsliste, gespeichert über Androids „Speichern unter“ (SkipKit, `contentType: .data`, ohne Rückmeldung wie bei CookPlanner).<br>• „Wiederherstellen“ liest über die Dateiauswahl eine Sicherung oder ein geteiltes Rezept. Bei einer Sicherung bleibt alles Vorhandene, nur Neues kommt dazu; ein geteiltes Rezept nutzt die vorhandenen Rohstoffe und Halbfertigprodukte.<br>• Rezeptseite ⋮ → „Rezept teilen“ übergibt die Datei mit Halbfertigprodukten und Rohstoffen an den Teilen-Dialog (`ContentFile.share` aus `BakePlannerMedia`, FileProvider mit `file_paths.xml`).<br>• Fotos aus einer Datei landen im Fotoordner des iPhones (`CarePlanner/photos`, `CarePhotoStore`) und gehen mit der nächsten Sicherung wieder mit; angezeigt werden sie ab Schritt 6.<br>• Eine Datei aus einer anderen App (Gmail, Dateien) direkt mit CremePlanner öffnen geht noch nicht: Android kennt die Endung nicht, und ein Filter auf `application/octet-stream` böte die App für jede unbekannte Datei an. Bis dahin: Datei speichern, dann „Wiederherstellen“. | erledigt 02.12., auf dem Pixel 7 geprüft (Sicherung gespeichert und gelesen, Rezeptdatei eingelesen mit vorhandener Fettphase, Teilen-Dialog) |
| 4 | Rührmodus (`StirModeView.swift`) wie auf dem iPhone:<br>• „Bereitstellen“ mit allem zum Abhaken, dann Seite für Seite die Schritte, die nebeneinander laufen, jeweils mit Zutaten, „70 °C erreicht“ oder „Erledigt“, Timer für kurzes Warten, Ruhezeit und Hinweisen; zum Schluss „Charge herstellen“.<br>• Der Bildschirm bleibt an. Verlassen nur über „Beenden“: Die Zurück-Taste ist gesperrt (`appSheet(…, backDismissDisabled: true)`), und die Uhr stoppt mit `hasEnded`, weil Skip ein geschlossenes Blatt weiterlaufen lässt.<br>• Auf der Rezeptseite „Rühren“, wenn das Rezept Schritte hat.<br>Rührtag (`StirDayView.swift`) im Tab Chargen über „Rührtag“ (● zeigt einen offenen Plan):<br>• Vorschläge „Nachfüllen“, „Rezept hinzufügen“, Größe und Auswahl je Rezept, Halbfertigprodukte automatisch, Rohstoffe für den Tag mit Fehlendem und Einkaufsliste.<br>• „Rühren“ zeigt zuerst alles Heiße zusammen, dann Rezept für Rezept; „Alle Chargen herstellen“ und „Plan verwerfen“.<br>Mitteilungen für Timer und Ruhezeiten kommen mit Schritt 5; bis dahin läuft der Timer, solange die App offen ist. | erledigt 02.12., auf dem Pixel 7 geprüft (Handcreme durchgerührt bis „Fertig“, Zurück-Taste gesperrt; Rührtag mit Duschgel und Handcreme, Seite „Erwärmen“) |
| 5 | Erinnerungen: Chargen eine Woche und Rohstoffe zwei Wochen vor Ablauf, um 9 Uhr (AlarmManager wie BakePlanner Android); Schalter in den Einstellungen | offen |
| 6 | Fotos an Rezept und Charge (Kamera und Auswahl, verkleinert, in der Sicherung); Etikett 90 × 55 mm als PDF zum Drucken oder Teilen | offen |
| 7 | Import aus Text, Webseite und Foto über die Function `analyzeCosmeticRecipe` (skip-firebase, App Check, Texterkennung auf dem Telefon) | offen, braucht Firebase (unten) |
| 8 | Google Play: Store-Texte und -Bilder, Datenschutzangaben, Upload-Schlüssel, Android-Handbuch, erste Veröffentlichung | offen, braucht Play Console (unten) |

Nicht auf Android, wie bei den anderen Apps: iCloud-Abgleich (die Daten bleiben auf dem Telefon, die Sicherungsdatei bringt sie auf ein anderes Gerät), Siri und Spotlight, Widget, Share-Extension (dafür später ein Android-Teilen-Ziel möglich).

## Was Hans-Peter beisteuern muss

1. **Firebase (vor Schritt 7):**
   - Android-App `de.hpm64625.careplanner` im Projekt back-planer anlegen und `google-services.json` herunterladen; sie kommt nach `Android/CarePlannerAndroid/Android/app/`.
   - In App Check das Debug-Token des Pixel 7 eintragen; es steht beim ersten Start im Log.
   - Die Function muss die Android-App kennen. Das ist eine Änderung an `functions/` und braucht vor dem Deploy seine Zustimmung.
2. **Play Console (vor Schritt 8):** App „CremePlanner“ mit dem Paketnamen `de.hpm64625.careplanner` anlegen und dem Dienstkonto von `play-console.py` Zugriff geben.
3. **Upload-Schlüssel (vor dem ersten Upload):** ein eigener Keystore außerhalb des Repositorys, wie bei BakePlanner und CookPlanner.
