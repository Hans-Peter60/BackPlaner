# CremePlanner für Google Play – Veröffentlichung

Stand 03.12.2026. Was für die erste Ausgabe von CremePlanner im Play Store vorbereitet ist und was in der Play Console noch von Hand zu tun ist. Der Ablauf ist derselbe wie bei BakePlanner ([docs/bakeplanner/Android-Play-Release.md](../bakeplanner/Android-Play-Release.md)); hier steht, was für CremePlanner anders ist.

## 1. Was im Repository vorbereitet ist

| Punkt | Wo | Stand |
|---|---|---|
| Version | `Android/CarePlannerAndroid/Skip.env`: `MARKETING_VERSION = 1.0`, `CURRENT_PROJECT_VERSION = 1` | vor jedem weiteren Upload `CURRENT_PROJECT_VERSION` um 1 erhöhen |
| Paketname | `de.hpm64625.careplanner` | fest |
| Upload-Schlüssel | `Android/CarePlannerAndroid/Android/app/keystore.jks` + `keystore.properties`, Alias `cremeplanner-upload`, RSA 2048, 10 000 Tage, erzeugt am 03.12.2026 | **nur auf diesem Mac**, nicht im Repository (`.gitignore`); bitte sichern (Passwortmanager), sonst kein Update ohne Antrag bei Google |
| SHA-256 des Upload-Schlüssels | `BD:BA:DD:C5:E1:C0:F6:EE:FF:46:F5:A2:A4:C5:31:16:E4:FA:41:2A:12:4C:A3:9C:41:71:A9:E8:7C:2C:EA:E7` | für Firebase (siehe 4) |
| Store-Texte | `Android/CarePlannerAndroid/Android/fastlane/metadata/android/{de-DE,en-US,fr-FR}/`: `title.txt`, `short_description.txt` (≤ 80), `full_description.txt` (≤ 4000), `changelogs/1.txt` | aus den App-Store-Texten (`CremePlanner-Store.md`) ohne iCloud, Widget, Siri, Safari |
| App-Symbol 512 × 512 | `docs/careplanner/appstore/android/play-icon-512.png` | `swift scripts/careplanner/android-icon.swift` |
| Funktionsgrafik 1024 × 500 | `docs/careplanner/appstore/android/<de\|en\|fr>/feature-graphic.png` | `swift scripts/bakeplanner/play-feature-graphic.swift <de\|en\|fr> <ziel.png> cremeplanner` |
| Screenshots (Telefon) | `docs/careplanner/appstore/android/de/01…07-*.png`, 1080 × 2400, Rohbilder in `roh/` | aufgenommen am 03.12.2026 auf dem Pixel 7 mit den Beispieldaten; Überschriften aus `docs/careplanner/appstore/play-captions.json` (die des iPhones ohne Widget): `swift scripts/bakeplanner/appstore-captions.swift docs/careplanner/appstore/play-captions.json de docs/careplanner/appstore/android/de/roh docs/careplanner/appstore/android/de`. Englisch und Französisch zeigen vorerst die deutschen Bilder |
| AAB | `skip export --release --no-ios -d .build/export-play` (alle Architekturen, gut neun Minuten) → `Android/CarePlannerAndroid/.build/export-play/CarePlanner-release.aab` (213 MB) | am 03.12.2026 gebaut: versionCode 1, signiert mit `cremeplanner-upload`, 16-KB-Seiten (`Align 0x4000`) |
| Datenschutz | `https://hans-peter60.github.io/bakeplanner/cremeplanner-privacy.html` | gilt auch für Android: kein Konto, Daten auf dem Gerät, nur Rezepttext zur Analyse |

## 2. Upload

Am 03.12.2026 hat Hans-Peter dem Dienstkonto Zugriff gegeben; das AAB 1.0 (1) liegt seitdem als **Entwurf im internen Test** (hochgeladen mit dem Skript unten). Nächster Upload: versionCode 2. Die beiden Wege:

- **Von Hand:** Play Console → CremePlanner → Testen und veröffentlichen → Interner Test (oder Geschlossener Test) → Neuen Release erstellen → das AAB hochladen, Release-Notizen aus `changelogs/1.txt`.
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
2. Play Console → **App-Signatur**: die SHA-256 des **App-Signaturschlüssels** von Google abschreiben (entsteht mit dem ersten Upload).
3. Firebase Console → Projekteinstellungen → Android-App `de.hpm64625.careplanner` → SHA-256 des Upload-Schlüssels (Abschnitt 1) **und** des App-Signaturschlüssels eintragen.
4. Firebase Console → App Check → Apps → CremePlanner (Android) → **Play Integrity** registrieren. Den Debug-Anbieter mit dem Token des Pixel 7 stehen lassen (für von Hand installierte APKs).

## 5. Interner Test

1. Release im internen Test, eigene Gmail-Adresse als Tester, die App über den Opt-in-Link **aus Play** installieren.
2. Prüfen: Beispieldaten fehlen in der Play-Fassung (nur über `--ez CareDemoData true`); ein Rezept anlegen, Import aus Text (Play Integrity), Rührmodus mit Timer-Mitteilung, Etikett drucken, Sichern und Wiederherstellen.
3. Danach geschlossener Test bzw. Produktion wie bei BakePlanner (neue Privatkonten: 14 Tage geschlossener Test mit 12 Testern).
