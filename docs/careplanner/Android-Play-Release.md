# CremePlanner für Google Play – Veröffentlichung

Stand 17.12.2026 (2.0 mit CremePlanner Pro, Play-Produkt `pro`, siehe [CremePlanner-Pro.md](CremePlanner-Pro.md)). Was für die erste Ausgabe von CremePlanner im Play Store vorbereitet ist und was in der Play Console noch von Hand zu tun ist. Der Ablauf ist derselbe wie bei BakePlanner ([docs/bakeplanner/Android-Play-Release.md](../bakeplanner/Android-Play-Release.md)); hier steht, was für CremePlanner anders ist.

## 1. Was im Repository vorbereitet ist

| Punkt | Wo | Stand |
|---|---|---|
| Version | `Android/CarePlannerAndroid/Skip.env`: `MARKETING_VERSION = 2.0`, `CURRENT_PROJECT_VERSION = 8` | vor jedem weiteren Upload `CURRENT_PROJECT_VERSION` um 1 erhöhen |
| Paketname | `de.hpm64625.careplanner` | fest |
| Upload-Schlüssel | `Android/CarePlannerAndroid/Android/app/keystore.jks` + `keystore.properties`, Alias `cremeplanner-upload`, RSA 2048, 10 000 Tage, erzeugt am 03.12.2026 | **nur auf diesem Mac**, nicht im Repository (`.gitignore`); bitte sichern (Passwortmanager), sonst kein Update ohne Antrag bei Google |
| SHA-256 des Upload-Schlüssels | `BD:BA:DD:C5:E1:C0:F6:EE:FF:46:F5:A2:A4:C5:31:16:E4:FA:41:2A:12:4C:A3:9C:41:71:A9:E8:7C:2C:EA:E7` | für Firebase (siehe 4) |
| SHA-256 aus der Play App-Signatur | `65:37:33:BB:98:2A:19:19:2F:F0:90:EB:D2:17:74:8F:2F:07:88:04:A8:33:A2:6B:69:DD:4C:FD:55:6E:CA:8A`, `02:83:0C:29:AB:D7:AC:1F:23:3B:82:6F:64:52:1C:F1:88:C5:93:98:0B:62:B0:3F:D8:76:50:61:39:96:C3:89`, `27:D1:F4:75:69:DC:99:B9:C8:8B:87:EB:EC:5E:21:81:17:B3:34:4D:7D:ED:64:F8:D1:4A:FA:60:A8:2D:75:34` | von Hans-Peter am 03.12.2026 aus der Play Console (Mit Google Play geschützt → Google Play Store-Schutz → App-Signatur); alle drei zusätzlich zum Upload-Schlüssel in Firebase eintragen |
| Store-Texte | `Android/CarePlannerAndroid/Android/fastlane/metadata/android/{de-DE,en-US,fr-FR}/`: `title.txt`, `short_description.txt` (≤ 80), `full_description.txt` (≤ 4000), `changelogs/<versionCode>.txt` | aus den App-Store-Texten (`CremePlanner-Store.md`) ohne iCloud, Widget, Siri, Safari |
| App-Symbol 512 × 512 | `docs/careplanner/appstore/android/play-icon-512.png` | `swift scripts/careplanner/android-icon.swift` |
| Funktionsgrafik 1024 × 500 | `docs/careplanner/appstore/android/<de\|en\|fr>/feature-graphic.png` | `swift scripts/bakeplanner/play-feature-graphic.swift <de\|en\|fr> <ziel.png> cremeplanner` |
| Screenshots (Telefon) | `docs/careplanner/appstore/android/de/01…07-*.png`, seit 2.0 dazu `09-prozent` und `10-vergleich` mit „PRO“-Marke (Emulator, 17.12.2026), 1080 × 2400, Rohbilder in `roh/` | aufgenommen am 03.12.2026 auf dem Pixel 7 mit den Beispieldaten; Überschriften aus `docs/careplanner/appstore/play-captions.json` (die des iPhones ohne Widget): `swift scripts/bakeplanner/appstore-captions.swift docs/careplanner/appstore/play-captions.json de docs/careplanner/appstore/android/de/roh docs/careplanner/appstore/android/de`. Englisch und Französisch in `android/en/` und `android/fr/` (Emulator mit `adb shell cmd locale set-app-locales de.hpm64625.careplanner --locales en-US`, Rezeptnamen der Beispieldaten bleiben deutsch), Überschriften aus demselben `play-captions.json` (Abschnitte `en`, `fr`) |
| AAB | `skip export --release --no-ios -d .build/export-play` (alle Architekturen, gut neun Minuten) → `Android/CarePlannerAndroid/.build/export-play/CarePlanner-release.aab` (213 MB) | zuletzt am 13.12.2026 gebaut: versionCode 7, signiert mit `cremeplanner-upload`, 16-KB-Seiten (`Align 0x4000`) |
| Datenschutz | `https://hans-peter60.github.io/bakeplanner/cremeplanner-privacy.html` | gilt auch für Android: kein Konto, Daten auf dem Gerät, nur Rezepttext zur Analyse |

## 2. Upload

Am 03.12.2026 hat Hans-Peter dem Dienstkonto Zugriff gegeben; das AAB 1.0 (1) wurde am selben Tag als Entwurf in den internen Test geladen, am Nachmittag ersetzt durch **1.0 (2)** (Gefäß füllen, Noch einmal rühren, Läuft bald ab, Dateien öffnen, Einkaufsliste teilen; Notizen in `changelogs/2.txt`), am Abend ersetzt durch **1.0 (3)** (Allergene, Konservierungs-Hinweis, Kosten, pH-Verlauf, INCI-Vorschlag, Varianten; Notizen in `changelogs/3.txt`), ebenfalls als **Entwurf im internen Test**. Nächster Upload: versionCode 4. Die beiden Wege:

- **Von Hand:** Play Console → CremePlanner → Testen und veröffentlichen → Interner Test (oder Geschlossener Test) → Neuen Release erstellen → das AAB hochladen, Release-Notizen aus `changelogs/<versionCode>.txt`.
- **Über das Skript:** Play Console → Nutzer und Berechtigungen → `play-publisher@back-planer.iam.gserviceaccount.com` → App-Berechtigungen → CremePlanner hinzufügen (Releases in Testtracks veröffentlichen, App-Informationen ansehen). Danach:

```sh
python3 scripts/bakeplanner/play-console.py --app cremeplanner status
python3 scripts/bakeplanner/play-console.py --app cremeplanner upload Android/CarePlannerAndroid/.build/export-play/CarePlanner-release.aab --track internal
```

`--app` gibt es seit dem 03.12.2026; ohne die Angabe bleibt es BakePlanner.

## 3. Play Console – Angaben

### Store-Eintrag

- Name **CremePlanner**, Standardsprache Deutsch, App, kostenlos.
- Texte, Symbol, Funktionsgrafik und Screenshots aus Abschnitt 1.
- **Kategorie:** App → Beauty (alternativ Lifestyle). **Kontakt:** E-Mail wie bei BakePlanner, Website `https://hans-peter60.github.io/bakeplanner/cremeplanner.html`.

### App-Inhalte

| Frage | Antwort |
|---|---|
| Datenschutzerklärung | `https://hans-peter60.github.io/bakeplanner/cremeplanner-privacy.html` |
| Werbung | Nein |
| App-Zugriff | Alle Funktionen ohne Zugangsdaten |
| Inhaltsfreigabe (IARC) | Dienstprogramm/Produktivität; alles Nein; keine nutzergenerierten Inhalte, die andere sehen |
| Zielgruppe | 18 und älter |
| Gesundheit | Nein (Hinweise zu selbst gerührter Kosmetik, keine medizinische App) |
| Löschung von Konten | Die App hat kein Konto, das man anlegt; die anonyme Firebase-Kennung dient nur der Analyse. Antwort: keine Konten |
| Nachrichten, Finanzen, staatliche Apps, COVID-19 | Nein |

### Datensicherheit

- **Erhebt oder teilt die App Nutzerdaten?** Ja.
- **Verschlüsselt übertragen:** Ja.
- **Datentypen:**
  - *Geräte- oder andere IDs*: die anonyme Firebase-Nutzerkennung und der App-Check-Nachweis. Erhoben, nicht geteilt; Zweck App-Funktionen und Betrugsprävention; nur beim Import.
  - *App-Aktivitäten → Andere von Nutzern erstellte Inhalte*: der Text eines Rezepts, das man analysieren lässt. Erhoben, nicht gespeichert; optional; Zweck App-Funktionen.
  - **Fotos: nein.** Sie werden auf dem Telefon gelesen und verlassen es nicht.
  - **Absturzberichte, Analytics: nein.**
- Rezepte, Chargen, Vorrat und Fotos bleiben auf dem Telefon.

## 4. Firebase und Play Integrity

Eine Kopie aus Google Play weist sich mit **Play Integrity** aus (`Main.kt`); ohne die folgenden Schritte lehnt die Function Anfragen aus der Play-Fassung ab:

1. Play Console → CremePlanner → **Mit Google Play geschützt** → Play Integrity API → mit dem Cloud-Projekt **back-planer** verknüpfen.
2. Play Console → **Mit Google Play geschützt** → „Google Play Store-Schutz“ aufklappen → **App-Signatur**: die SHA-256 der Schlüssel von Google abschreiben (stehen in Abschnitt 1).
3. Firebase Console → Projekteinstellungen → Android-App `de.hpm64625.careplanner` → SHA-256 des Upload-Schlüssels (Abschnitt 1) **und** des App-Signaturschlüssels eintragen.
4. Firebase Console → App Check → Apps → CremePlanner (Android) → **Play Integrity** registrieren. Den Debug-Anbieter mit dem Token des Pixel 7 stehen lassen (für von Hand installierte APKs).

## 5. Interner Test

1. Release im internen Test, eigene Gmail-Adresse als Tester, die App über den Opt-in-Link **aus Play** installieren.
2. Prüfen: Beispieldaten fehlen in der Play-Fassung (nur über `--ez CareDemoData true`); ein Rezept anlegen, Import aus Text (Play Integrity), Rührmodus mit Timer-Mitteilung, Etikett drucken, Sichern und Wiederherstellen.
3. Danach geschlossener Test bzw. Produktion wie bei BakePlanner (neue Privatkonten: 14 Tage geschlossener Test mit 12 Testern).

## 6. Geschlossener Test (alpha)

Für ein neues Privatkonto verlangt Google vor dem Produktionszugang **je App** einen geschlossenen Test mit mindestens 12 Testern, die 14 Tage am Stück angemeldet sind. Der interne Test zählt dafür nicht.

- **13.12.2026:** **1.0 (6)** gebaut (`skip export --release --no-ios -d .build/export-play`, gut zwölf Minuten, AAB 214 MB, `aapt2`: `versionCode=6`). Mit `play-console.py --app cremeplanner upload … --track alpha` als **Entwurf im Track „alpha“** hochgeladen, Notizen in `changelogs/6.txt`. Die APK liegt per `adb install -r` auf dem Pixel 7. Der Entwurf 1.0 (5) im internen Test bleibt liegen, er wird nicht mehr gebraucht. Nächster Upload: versionCode 7.
- **13.12.2026, später:** **1.0 (7)** ersetzt den Entwurf 1.0 (6) im Track „alpha“: Rezepte lassen sich in der Liste durch Wischen löschen (mit Rückfrage), der Rezepteditor erreicht alles über Kennungen (`CosmeticRecipeEditing` im Paket). Auf dem Pixel 7 geprüft: Löschen in der Liste und Abbrechen, ersten und letzten Baustein löschen, Konservierungsmöglichkeit löschen, Alternativen anlegen und löschen, Zutat entfernen, Schritt verschieben und löschen, Sichern. Für die Testversion musste die Play-Fassung deinstalliert werden (andere Signatur). Nächster Upload: versionCode 8.
- **17.12.2026:** **2.0 (8)** gebaut: Rezeptur in Prozent, HLB-Prüfung, Duftmischungen, Nachsehen nach 1, 4 und 12 Wochen, Chargen vergleichen, CremePlanner Pro über Google Play (Einmalprodukt `pro`, Schalter `config/careplannerMonetizationAndroid`; ohne das Dokument bleibt alles frei). Notizen in `changelogs/8.txt`, Beschreibung mit Pro-Abschnitt. Im Emulator gefunden und behoben: „Chargen vergleichen“ stürzte ab, weil jede Zeile im gemeinsamen Lazy-Container von Compose die Chargen-ID als Schlüssel nahm – in jedem Abschnitt dieselbe; die Schlüssel tragen jetzt den Abschnitt vorn. Das AAB enthält den Fix (gebaut am 17.12.2026 nach dem Fix). Hochladen als Entwurf im Track „alpha“ (`play-console.py --app cremeplanner upload … --track alpha`), sobald Hans-Peter zustimmt; das Produkt `pro` legt er in der Play Console an (Monetarisieren → Produkte → In-App-Produkte), bevor `proRequired` eingeschaltet wird. Nächster Upload danach: versionCode 9.
- **Von Hand in der Play Console** (Testen und veröffentlichen → Geschlossener Test → Alpha):
  1. Tester festlegen: E-Mail-Liste oder Google-Gruppe. Die Liste „BakePlanner Test“ von BakePlanner kann wiederverwendet werden.
  2. Länder wählen: mindestens Deutschland, wie bei BakePlanner.
  3. Feedback-Adresse angeben.
  4. Den Entwurf 1.0 (6) prüfen und „Roll-out starten“. Google prüft das erste Release im geschlossenen Test, das kann einige Tage dauern.
  5. Den Opt-in-Link an die Tester schicken. Die 14 Tage laufen erst, wenn 12 Tester angemeldet sind.
