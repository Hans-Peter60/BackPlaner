# BakePlanner für Google Play – Veröffentlichung

Was für die erste Ausgabe der Android-App im Play Store vorbereitet ist, wie der Store-Build entsteht und was in der Play Console und der Firebase Console noch von Hand zu tun ist. Stand 03.11.2026 (Fortschritt in Abschnitt 7). Ergänzt `docs/bakeplanner/Android-Uebergabe.md` (Arbeitsweise, Stolpersteine) und `docs/bakeplanner/AppStore-Beschreibung.md` (die App-Store-Texte, aus denen die Play-Texte abgeleitet sind).

## 1. Was im Repository vorbereitet ist

| Punkt | Wo | Stand |
|---|---|---|
| Version | `Android/BakePlannerAndroid/Skip.env`: `MARKETING_VERSION = 2.2`, `CURRENT_PROJECT_VERSION = 1` (Play: versionName / versionCode) | gesetzt; vor jedem weiteren Upload `CURRENT_PROJECT_VERSION` um 1 erhöhen |
| Paketname | `de.hpm64625.bakeplanner` (`PRODUCT_BUNDLE_IDENTIFIER` in `Skip.env`) | fest, nach dem ersten Upload nicht mehr änderbar |
| App-Icon | `Android/app/src/main/res/mipmap-*/ic_launcher*.png` (Legacy-Bild, Vordergrund, schwarzer Hintergrund), `mipmap-anydpi-v26/ic_launcher.xml` | das iPhone-Icon (`BakePlanner/BackPlaner/Assets.xcassets/AppIcon`) als adaptives Icon: Bild auf 80 % der Fläche auf dem schwarzen Rand des Bildes; ohne Monochrom-Ebene (siehe Hinweis unten) |
| Manifest | `Android/app/src/main/AndroidManifest.xml` | Berechtigungen `INTERNET`, `POST_NOTIFICATIONS`, `CAMERA`; `allowBackup="false"` (siehe unten); Sprachen je App über `xml/locales_config.xml` (de, en, fr); `targetSdk` 36, `minSdk` 28 (aus dem Skip-Plugin) |
| Release-Build | `Android/app/build.gradle.kts` | signiert mit `keystore.properties`, R8 mit `proguard-rules.pro` (`-keep class bake.planner.**`), Ressourcen geschrumpft, nicht debuggbar |
| App Check | `Android/app/src/main/kotlin/Main.kt`, `installAppCheck()` | Debug-Build: Debug-Anbieter; Release-Build: **Play Integrity** (Schritt 11f) |
| Store-Texte | `Android/fastlane/metadata/android/{de-DE,en-US,fr-FR}/` | `title.txt`, `short_description.txt` (≤ 80 Zeichen), `full_description.txt` (≤ 4000), `changelogs/1.txt`; aus den App-Store-Texten ohne Siri, Watch, Widgets, Live-Aktivität und Übersetzung auf dem Gerät |
| Datenschutz | `docs/website/privacy.html` | Zeilen für Android ergänzt (keine Cloud-Sicherung eigener Rezepte, App Check über Play Integrity); Anker `#konto-loeschen` / `#account-deletion` / `#suppression-du-compte` für die Konto-Löschung |
| Signierschlüssel | `Android/app/keystore.jks` + `Android/app/keystore.properties` | **lokal, nicht im Repository** (`.gitignore`); siehe Abschnitt 2 |

**Icon im Launcher des Emulators:** Der Launcher des Emulators (Android 17, API 37) zeichnet das Icon verkleinert in einen Kreis mit einem hellen Rand in der Farbe des Bildes – mit `@color`- wie mit Bitmap-Hintergrund gleich, die APK enthält das adaptive Icon korrekt (`aapt2 dump badging`: `res/mipmap-anydpi-v26/ic_launcher.xml`). Das ist die Darstellung dieses Launchers für Icons ohne Monochrom-Ebene; Einstellungen, Play Store und ältere Launcher zeigen das Bild formatfüllend. Wer das vermeiden will, braucht eine **Monochrom-Ebene**: eine einfarbige Silhouette (Brot mit Kalender) als Vektorgrafik, 108 dp mit Motiv in den inneren 66 dp – ein Gestaltungsauftrag, kein Code.

**Kein Android-Auto-Backup:** Android sichert pro App höchstens 25 MB in Google Drive; die Rezept- und Backfotos überschreiten das schnell, und eine Sicherung, die stillschweigend scheitert, ist schlechter als keine. Die Sicherung ist „Alle eigenen Rezepte sichern“ (Menü „Mehr“), auch für den Gerätewechsel.

## 2. Signierschlüssel

Am 02.11.2026 mit `keytool` erzeugt: `Android/app/keystore.jks`, Alias `bakeplanner-upload`, RSA 2048, 10 000 Tage; die Passwörter stehen in `Android/app/keystore.properties`. Beide Dateien liegen nur auf diesem Mac.

- **Sichern:** `keystore.jks` und `keystore.properties` an einen zweiten Ort (Passwortmanager, verschlüsseltes Laufwerk). Ohne sie lässt sich kein Update hochladen – Google kann den Upload-Schlüssel auf Antrag zurücksetzen (Play App Signing), das dauert aber Tage.
- **Play App Signing:** Google signiert die ausgelieferte App mit einem eigenen Schlüssel; der hier ist nur der Upload-Schlüssel. Beide SHA-256-Fingerabdrücke braucht Firebase (App Check, Anmeldung mit Apple):
  - Upload-Schlüssel: `keytool -list -v -keystore Android/BakePlannerAndroid/Android/app/keystore.jks -alias bakeplanner-upload` (Passwort aus `keystore.properties`).
  - Play-App-Signing-Schlüssel: Play Console → Testen und veröffentlichen → App-Integrität → App-Signatur.
- **Neuer Mac:** Dateien kopieren, fertig; `build.gradle.kts` liest `keystore.properties` relativ zu `Android/app`.

## 3. Store-Build erzeugen

```sh
cd BakePlannerAndroid
ANDROID_HOME=$HOME/Library/Android/sdk skip export --release --no-ios -d .build/export
```

Das baut die Swift-Module für Android, transpiliert die Brückenmodule und lässt Gradle `bundleRelease` laufen; das AAB liegt danach unter `.build/export/` (Pfad siehe Ausgabe des Befehls, Abschnitt 6 unten nennt den letzten Stand). `gradle bundleRelease` direkt in `Android/` funktioniert **nicht** außerhalb des Xcode-Builds: die erzeugten Paketverweise unter `.build/plugins/outputs/…/Packages/` zeigen dann ins Leere (Stolperstein, 02.11.2026).

Vor jedem Upload:

1. `CURRENT_PROJECT_VERSION` in `Skip.env` erhöhen (Play verlangt einen höheren `versionCode`), bei einer neuen Fassung auch `MARKETING_VERSION`.
2. `python3 scripts/check-repo.py` und die Unit-Tests müssen grün sein.
3. Export wie oben; das AAB nicht umbenennen, Play liest Version und Paketname aus der Datei.

**Hintergrund-Lauf:** Dauert der Export länger als ein Tool-Zeitlimit, ihn aus einer Login-Shell starten (`zsh -lc` oder ein Skript, das `~/.zshrc` lädt). Aus einer nackten `nohup env ANDROID_HOME=… skip export …`-Umgebung bricht der Swift-Build mit „No Android NDK is installed at any of the standard locations“ ab (Stolperstein, 05.11.2026).

**16-KB-Seiten:** Seit November 2025 nimmt Play nur Apps mit nativen Bibliotheken an, die mit 16-KB-Speicherseiten laufen (Zielversion 35 und höher). Prüfen an einem `.so` aus dem Export: `$ANDROID_HOME/ndk/<version>/toolchains/llvm/prebuilt/darwin-x86_64/bin/llvm-readelf -l lib/arm64-v8a/libBakePlanner.so | grep LOAD` – `Align` muss `0x4000` sein, nicht `0x1000`. Ergebnis für den aktuellen Export: siehe Abschnitt 6.

## 4. Play Console – was von Hand zu tun ist

Reihenfolge wie im Dashboard der Play Console. Konto: das Google-Entwicklerkonto, mit dem auch Firebase („back-planer“) verwaltet wird.

### 4.1 App anlegen

- Name **BakePlanner**, Standardsprache **Deutsch (Deutschland)**, App (kein Spiel), kostenlos. Eine kostenlose App kann später nicht kostenpflichtig werden (In-App-Käufe gehen weiterhin).
- Paketname wird beim ersten Upload aus dem AAB übernommen.

### 4.2 Store-Eintrag („Hauptseite des Store-Eintrags“)

- **Texte:** je Sprache aus `Android/fastlane/metadata/android/<Sprache>/` (Titel, Kurzbeschreibung, Vollständige Beschreibung). Sprachen: Deutsch (de-DE), Englisch (en-US), Französisch (fr-FR). Seit 29.12.2026 endet jede Beschreibung mit dem Abschnitt „BAKEPLANNER PRO“ (was frei bleibt, was der Einmalkauf auf Android freischaltet, nach `ProFeature.android`). Ihn erst in die Console übernehmen, wenn `config/monetizationAndroid` die Kaufseite zeigt (`storeVisible`), sonst verspräche der Eintrag etwas, das es nicht zu kaufen gibt.
- **App-Symbol:** 512 × 512 PNG, 32 Bit, ohne Transparenz: `docs/bakeplanner/appstore/2.2/android/play-icon-512.png` (aus dem iPhone-Icon).
- **Funktionsgrafik:** 1024 × 500, Pflicht: `docs/bakeplanner/appstore/2.2/android/<de|en|fr>/feature-graphic.png` – das Hintergrundfoto der App unter dem Schleier, das Icon links, Name und Satz „Sag, wann das Brot fertig sein soll.“ rechts in der Schrift der Screenshots. Erzeugt mit `swift scripts/bakeplanner/play-feature-graphic.swift <de|en|fr> <ziel.png>`; die Texte stehen im Skript. Play nimmt je Sprache eine eigene Grafik.
- **Screenshots:** mindestens 2, höchstens 8 je Gerätetyp, 16:9 bis 9:16, 320 bis 3840 px. Telefon ist Pflicht; 7"- und 10"-Tablet nur, wenn die App dort beworben werden soll. Aufgenommen am 02.11.2026 im Emulator „Medium Phone“ (1080 × 2400) mit `adb exec-out screencap -p`, je Sprache zehn Bilder in `docs/bakeplanner/appstore/2.2/android/<de|en|fr>/` mit denselben Motiven und Nummern wie die iPhone-Bilder (`docs/bakeplanner/AppStore-Screenshots.md`); die Rohbilder liegen in `roh/` daneben (git-ignoriert). Die Überschriften stehen in `docs/bakeplanner/appstore/play-captions.json` (von `captions.json` abgeleitet, ohne Apple Watch, mit der Rezeptliste als Bild 02) und werden mit `swift scripts/bakeplanner/appstore-captions.swift docs/bakeplanner/appstore/play-captions.json <sprache> <roh-ordner> <ziel-ordner>` über die Bilder gelegt. Für Play acht davon hochladen, Vorschlag in der Reihenfolge der Nummern 01–08. Die Sprache der App wird im Emulator mit `adb shell cmd locale set-app-locales de.hpm64625.bakeplanner --locales en-US` umgestellt; der Kalender beginnt auf Englisch sonntags, die Tipp-Positionen verschieben sich.
- **Screenshots ab 2.5 mit Pro (29.12.2026):** acht Bilder je Sprache in `docs/bakeplanner/appstore/2.5/android/<de|en|fr>/`, für den Produktionsstart; sie ersetzen die Bilder von 2.2 in der Console. Motive: 01 Fertig bis mit „Gare heute“, 02 Zeitleiste, 03 Backmodus, **04 Backtag**, **05 Vorrat**, **06 Einkaufsliste**, **07 Backstatistik** (die vier Pro-Funktionen tragen die „PRO“-Marke, Liste `pro` in `play-captions.json`), 08 Rezept anlegen (Hand, Bäckerprozent, Internetseite, Fotos, Text). Aufgenommen im Emulator „Medium Phone API 37“ (1080 × 2400) mit der Release-APK aus `skip export --release --no-ios --no-export-project --arch aarch64 -d /tmp/bp-export`, je Sprache frisch (`pm clear`, `cmd locale set-app-locales … --locales en-US`), Demo-Daten aus `scripts/bakeplanner/appstore-demo-data.py <sprache>` über Einstellungen → Sicherung wiedereinspielen, Statusleiste im Demo-Modus (9:41), exakte Wecker per `appops set … SCHEDULE_EXACT_ALARM allow`, damit die Zeitleiste ohne Hinweis erscheint. Pro muss frei sein: `proRequired` in `config/monetizationAndroid` für die Aufnahme auf `false`. Fertig bis am übernächsten Tag 15:00, Backtag (Emmer-Dinkel, Großer Bauernlaib, Roggenkruste) am Tag danach 15:00 – das Kartoffelbrot hätte dort „Hat schon einen Plan“ gezeigt; die Einkaufsliste ohne „Vorrat abziehen“ (sonst bleibt sie leer) mit Kartoffelbrot und Dinkelbrötchen; Bild 08 in en/fr ohne „Öffentlich“, weil die öffentlichen Rezepte deutsche Namen haben. Die Berechnung des Backtags braucht im Emulator rund drei Minuten. Beschriftet mit `swift scripts/bakeplanner/appstore-captions.swift docs/bakeplanner/appstore/play-captions.json <sprache> <roh> <ziel>`.
- **Kategorie:** App → Essen & Trinken. **Tags:** Rezepte, Kochen & Backen.
- **Kontaktdaten:** E-Mail `BakePlanner@gmx.info`, Website `https://hans-peter60.github.io/bakeplanner/`.

### 4.3 App-Inhalte (Richtlinien-Fragebogen)

| Frage | Antwort |
|---|---|
| Datenschutzerklärung | `https://hans-peter60.github.io/bakeplanner/privacy.html` |
| Werbung | Nein, die App enthält keine Werbung |
| App-Zugriff | Alle Funktionen sind ohne besondere Zugangsdaten verfügbar (die Anmeldung mit Apple ist freiwillig; Moderation ist nur für den Betreiber) |
| Inhaltsfreigabe (IARC) | Kategorie „Dienstprogramm, Produktivität, Kommunikation oder Sonstiges“; alle Fragen zu Gewalt, Sexualität, Drogen, Glücksspiel mit Nein; **nutzergenerierte Inhalte: Ja** (öffentliche Rezepte; Nutzer können melden und blockieren, siehe Handbuch Kapitel 5) → voraussichtlich USK 0 / PEGI 3 / Everyone |
| Zielgruppe und Inhalte | Altersgruppen **18 und älter** wählen (nicht „für Kinder“: sonst gelten die Family-Richtlinien; die App richtet sich an Erwachsene, auch wenn sie unbedenklich ist) |
| Nachrichten- und Nachrichten-App | Nein |
| COVID-19 | Nein |
| Finanzfunktionen | Nein |
| Staatliche Apps | Nein |
| Gesundheit | Nein |
| Löschung von Konten | Ja, die App erlaubt das Anlegen eines Kontos (Apple-Anmeldung) → Löschung **in der App** (Einstellungen → Konto → Konto löschen) und **per Link**: `https://hans-peter60.github.io/bakeplanner/privacy.html#konto-loeschen`; dort steht auch, dass veröffentlichte Rezepte auf Wunsch per E-Mail gelöscht werden |

### 4.4 Datensicherheit (Data safety)

Grundlage ist die Datenschutzerklärung. Antworten, die zur App passen:

- **Erhebt oder teilt die App Nutzerdaten?** Ja.
- **Verschlüsselt übertragen:** Ja (Firebase, TLS).
- **Löschung anfordern:** Ja (in der App und per E-Mail).
- **Datentypen:**
  - *Geräte- oder andere IDs* – die anonyme Firebase-Nutzerkennung und der App-Check-Nachweis; erhoben, nicht geteilt; Zweck App-Funktionen und Betrugsprävention/Sicherheit; nicht optional (ohne sie keine öffentlichen Rezepte).
  - *Personenbezogene Daten → E-Mail-Adresse* – nur bei freiwilliger Anmeldung mit Apple, als die Adresse, die Apple an Firebase weitergibt (oft eine Weiterleitungsadresse von Apple); optional; Zweck Kontoverwaltung. **Vor dem Ausfüllen prüfen**, ob in Firebase Console → Authentication bei angemeldeten Nutzern eine E-Mail steht; steht keine, diese Zeile weglassen.
  - *Fotos und Videos* – Rezeptbilder, die der Nutzer selbst veröffentlicht (geteilt mit anderen Nutzern) und Rezeptfotos, die er ausdrücklich an die Cloud-KI gibt; optional; Zweck App-Funktionen.
  - *App-Aktivitäten → Von Nutzern erstellte Inhalte* – veröffentlichte Rezepte und Meldungen; optional; Zweck App-Funktionen.
  - *App-Informationen und -Leistung → Absturzprotokolle, Diagnose* – **Nein**: die App bindet weder Crashlytics noch Analytics ein (nur Firebase Auth, Firestore, Storage, Functions, App Check).
- **Datenverarbeitung durch Dritte:** Google (Firebase, Vertex AI für die Cloud-KI nach Einwilligung) als Auftragsverarbeiter, wie in der Datenschutzerklärung.

### 4.5 Play Integrity und App Check (aus Schritt 11f der Übergabe)

1. Play Console → **Mit Google Play geschützt** (früher „App-Integrität“) → Play Integrity API → „Jetzt loslegen“ → vorhandenes Cloud-Projekt **back-planer** verknüpfen. Die Zertifikate stehen auf derselben Seite unter „App-Signatur“ (Google Play Store-Schutz).
2. Firebase Console → **App Check → Apps**: bei der Android-App zusätzlich zum Debug-Anbieter **Play Integrity** registrieren; unter Projekteinstellungen → Android-App die SHA-256-Fingerabdrücke des Upload-Schlüssels **und** des Play-App-Signing-Schlüssels eintragen (die Anmeldung mit Apple braucht sie ebenfalls). Den Debug-Anbieter mit dem Emulator-Token stehen lassen, sonst geht der Debug-Build nicht mehr.
3. Erst wenn die Metriken aus dem Testtrack verifizierte Android-Anfragen zeigen, App Check für Firestore/Storage/Functions „erzwingen“. Stand 02.11.2026 ist es für Firestore **nicht** erzwungen: der Release-Build liest die öffentlichen Rezepte auch im Emulator, wo Play Integrity keinen Nachweis liefern kann. Solange das so bleibt, schützt App Check nur die Cloud Functions.

### 4.6 Interner Test, dann Produktion

1. **Interner Test**: Release anlegen, AAB hochladen, Release-Notizen aus `changelogs/1.txt`, eigene Gmail-Adresse als Tester, den Opt-in-Link auf dem Android-Telefon öffnen und die App **über Play** installieren (Play Integrity bestätigt nur, was über Play kam; eine nebenbei installierte APK bekommt keinen gültigen Nachweis).
2. Auf dem Gerät prüfen: öffentliche Rezepte laden (App Check), Anmeldung mit Apple, Planen mit Erinnerungen (Erlaubnis „Mitteilungen“), Kamera-Import, Teilen aus Chrome, PDF teilen, Sicherung schreiben und lesen, Dunkelmodus, Sprache Englisch/Französisch in den Systemeinstellungen der App.
3. **Vorabbericht** der Play Console (automatische Tests auf echten Geräten) auf Abstürze und Barrierefreiheitshinweise durchsehen.
4. Downloadgröße je Gerät in der Console nachsehen (erwartet rund 55–60 MB, siehe Übergabe „Größe der Android-App“).
5. **Produktion**: Länder wählen (zunächst Deutschland, Österreich, Schweiz, Frankreich, Belgien, Luxemburg, Großbritannien, Irland, USA, Kanada – überall, wo de/en/fr gesprochen wird; der Rest kann später dazu), Release mit demselben AAB oder einem neuen mit höherem `versionCode`, Prüfung durch Google abwarten (bei einem neuen Konto bis zu sieben Tage; neue Privatkonten brauchen vorher 14 Tage geschlossenen Test mit 12 Testern – in der Console nachsehen, ob das für dieses Konto gilt).

### 4.7 Versionshinweise des ersten Produktions-Release (2.5, versionCode 18)

Neue Nutzer kennen keine Vorversion; statt der Alpha-Hinweise aus `changelogs/18.txt` stellt der erste Produktions-Release die App vor (je Sprache unter 500 Zeichen). Der Block wird so in das Feld „Versionshinweise“ kopiert:

```
<de-DE>
BakePlanner ist jetzt bei Google Play:
• Sag, wann das Brot fertig sein soll – die App rechnet jeden Schritt zurück und erinnert Dich pünktlich
• Backmodus mit großer Schrift und Zutaten, auf Wunsch vorgelesen
• Rezepte aus Fotos, Internetseiten oder Text übernehmen
• Bäckerrechner, Anstellgut-Tagebuch und Backhistorie
• Sicherung auch von und zu BakePlanner auf dem iPhone
</de-DE>
<en-US>
BakePlanner is now on Google Play:
• Say when the bread should be ready – the app works every step back and reminds you on time
• Bake mode in big type with the ingredients, read aloud on request
• Take recipes from photos, web pages or text
• Baker's calculators, starter diary and baking history
• Backups to and from BakePlanner on the iPhone
</en-US>
<fr-FR>
BakePlanner arrive sur Google Play :
• Dites quand le pain doit être prêt – l’app remonte chaque étape à rebours et vous rappelle à l’heure
• Mode cuisson en grand avec les ingrédients, lu à voix haute si vous voulez
• Recettes à partir de photos, de pages web ou de texte
• Calculateurs du boulanger, journal du levain et historique de cuisson
• Sauvegarde aussi vers et depuis BakePlanner sur iPhone
</fr-FR>
```

Ab dem zweiten Produktions-Release gelten wieder die Hinweise aus `changelogs/<versionCode>.txt`.

## 5. Entscheidungen, die noch offen sind

- **Pro / Play Billing – entschieden am 02.11.2026:** Android erscheint mit allen Funktionen frei („Pro-Modus“ für alle). Play Billing kommt erst, wenn auch die iPhone-App auf Pro umgestellt wird – dort schaltet das Firestore-Dokument `config/monetization` (`proRequired`, `storeVisible`) die Sperre fern, und es steht auf „frei“. Beide Plattformen bleiben so gleich; der Schritt „Pro über Play Billing“ (Bestandsaufnahme, Pro-Kauf) wartet, bis dieser Schalter umgelegt werden soll, und wird dann zusammen mit ihm gebaut.
- **Echtes Gerät:** der Testtrack ist nur mit einem Android-Telefon zu prüfen (Play Integrity, Kamera, Benachrichtigungen im Doze).

## 6. Letzter Export

Wird nach jedem `skip export --release` hier nachgetragen: Datum, Version, Pfad des AAB, Größe, Ergebnis der 16-KB-Prüfung.

- **02.11.2026, Version 2.2 (1):** `skip export --release --no-ios --no-export-project -d .build/export` (5 min 12 s). `Android/BakePlannerAndroid/.build/export/BakePlanner-release.aab` (190 MB, alle Architekturen) und `BakePlanner-release.apk` (558 MB, nur zum Prüfen). `aapt2 dump badging`: `versionCode=1`, `versionName=2.2`, `targetSdkVersion=36`. Signiert mit dem Upload-Schlüssel (SHA-256 `48:32:fe:b6:a4:82:6d:36:81:9f:ab:53:a0:bd:06:16:48:c4:17:d9:db:00:a3:9a:04:3f:4a:2b:b7:30:77:d4`). 16-KB-Prüfung: `LOAD`-Segmente von `libBakePlanner.so`, `libswiftCore.so`, `libFoundation.so` mit `Align 0x4000`; `zipalign -c -P 16 -v 4` meldet „Verification successful“. Im Emulator installiert (nach Deinstallation des Debug-Builds, andere Signatur): startet, Rezeptliste mit öffentlichen Rezepten, Hintergrundfoto, Icon. Das AAB ist bereit für den internen Testtrack.
- **05.11.2026, Version 2.3 (2):** derselbe Befehl (8 min 10 s; der erste Lauf dauerte mehr als 10 Minuten, weil Gradle nach den vielen Änderungen seit 2.2 alles neu baute). `BakePlanner-release.aab` 192 MB, `BakePlanner-release.apk` 563 MB; `aapt2 dump badging`: `versionCode=2`, `versionName=2.3`, `targetSdkVersion=36`; Upload-Schlüssel wie oben; `libBakePlanner.so` mit `Align 0x4000`. Das APK per `adb install -r` auf dem Pixel 7 (Android 16) über die am 02.11. direkt installierte 2.2 (1) gelegt – gleiche Signatur, Daten bleiben – startet und zeigt Rezepte. Inhalt gegenüber 2.2: Rezept-Varianten, Rezept aus Text, Backtag-Vorschläge, Teigeinlage-Rechner (auch aus dem Rezept, mit Teigart aus den Zutaten), Raumtemperatur und Reifezeit im Anstellgut-Tagebuch. Das AAB ist für ein zweites Release im geschlossenen Test gedacht.
- **10.11.2026, Version 2.4 (3):** derselbe Befehl (11 min 30 s: Assemble 450 s, Bundle 222 s). `BakePlanner-release.aab` 193 MB, `BakePlanner-release.apk` 566 MB; `aapt2 dump badging`: `versionCode=3`, `versionName=2.4`, `targetSdkVersion=36`; Upload-Schlüssel wie oben; `libBakePlanner.so` mit `Align 0x4000`. Das APK per `adb install -r` auf dem Pixel 7 über 2.3 (2) gelegt, startet ohne Fehler im Log. Inhalt gegenüber 2.3 (2): alles aus dem gemeinsamen Paket und den Android-Ansichten seit dem 5.11., u. a. Ofenangaben je Schritt (Temperatur, Fallend auf, Schwaden) im Editor und unter dem Schritt, zweite Vorheizzeit für den Backstein, Zutaten eines Einzelkomponenten-Rezepts am ersten Arbeitsschritt. Ersetzt das nicht hochgeladene AAB 2.3 (2).
- **10.11.2026, Version 2.4 (4):** derselbe Befehl (10 min 17 s). `BakePlanner-release.aab` 193 MB, `BakePlanner-release.apk` 566 MB; `aapt2 dump badging`: `versionCode=4`, `versionName=2.4`, `targetSdkVersion=36`; Upload-Schlüssel wie oben; `libBakePlanner.so` mit `Align 0x4000`. Per `adb install -r` auf dem Pixel 7 über 2.4 (3) gelegt, startet ohne Fehler im Log. Inhalt gegenüber 2.4 (3): Menü „Mehr“ ohne „Alle eigenen Rezepte sichern“, „Rezepte importieren“ statt „Importieren“, Leertext verweist auf „Rezepte exportieren“. Der erste Versuch scheiterte zweimal (Waagen-SVG ohne `Regular-M`-Glyphe für `actool`, R8-`NullPointerException` im wiederverwendeten Gradle-Daemon – siehe Übergabe, Stolpersteine). Ersetzt 2.4 (3) als Kandidat für Release 2.

## 7. Fortschritt in der Play Console

- **03.11.2026 – Konto und App:** Entwicklerkonto „HPM BakePlanner Dev“ (Privatkonto, Google-Konto wie Firebase), Gerätebestätigung über die Play-Console-App auf einem Android-Telefon. App „BakePlanner“ mit Paketname `de.hpm64625.bakeplanner` angelegt, Store-Eintrag in de-DE, en-US, fr-FR mit Icon, Funktionsgrafik und Screenshots 01–08, App-Inhalte-Fragebogen nach Abschnitt 4.3/4.4 ausgefüllt.
- **03.11.2026 – Geschlossener Test (Alpha):** Release 1 (2.2) mit dem AAB aus Abschnitt 6 hochgeladen, Play App Signing mit von Google erzeugtem Schlüssel, Testerliste „BakePlanner Test“, Feedback `BakePlanner@gmx.info`, Land Deutschland (weitere Länder bei Bedarf nachtragen). Zur Prüfung durch Google eingereicht. **Weil das Konto ein neues Privatkonto ist, gilt die Testpflicht:** 12 Tester 14 Tage durchgehend im geschlossenen Test, erst danach Antrag auf Produktionszugang; der interne Test aus Abschnitt 4.6 entfällt, geprüft wird im Alpha-Track.
- **03.11.2026 – Play Integrity und App Check (Abschnitt 4.5):** App-Signaturschlüssel von Play (SHA-256 beginnt mit `99:55:49:75`) und Upload-Schlüssel in Firebase unter der Android-App eingetragen, zusätzlich zum Debug-Schlüssel (`3c:45:6e:31…`). In App Check ist die Android-App mit **Play Integrity** registriert (Token 1 h), Debug-Tokens bleiben. Die Play Integrity API ist in der Play Console mit dem Cloud-Projekt `back-planer` verknüpft. App Check wird weiterhin nicht erzwungen (siehe Abschnitt 4.5 Punkt 3).
- **05.11.2026 – Build 2.3 (2):** AAB exportiert (Abschnitt 6), noch nicht hochgeladen; auf dem Pixel 7 direkt per `adb` installiert. Von den Screenshots hat sich für 2.3 nur **07 rezept-details** geändert (Waagen-Symbol neben dem Teiggewicht); neu aufgenommen im Emulator mit dem Release-Build in de, en, fr nach `docs/bakeplanner/appstore/2.3/android/<sprache>/` (Überschrift wie gehabt über `play-captions.json`). Die anderen sieben Bilder bleiben in der Console aus 2.2 stehen. Hochladen zusammen mit Release 2, sobald Google Release 1 geprüft hat.
- **10.11.2026 – Build 2.4 (3):** AAB exportiert (Abschnitt 6), auf dem Pixel 7 direkt per `adb` installiert; löst 2.3 (2) als Kandidat für Release 2 ab.
- **10.11.2026 – Build 2.4 (4):** AAB exportiert (Abschnitt 6), auf dem Pixel 7 direkt per `adb` installiert; löst 2.4 (3) ab.
- **10.11.2026 – Prüfung von Release 1 durch, API eingerichtet:** Googles Freigabe kam laut Console-Benachrichtigung schon am **05.11.2026** („Das App-Update wurde veröffentlicht“ – eine Mail dazu gab es nicht, die Benachrichtigung steht nur in der Console unter der Glocke). Das Dashboard hakt „Veröffentliche einen Release in einem geschlossenen Test“ ab; der Track `alpha` zeigt Release „1 (2.2)“ als `completed`. Dienstkonto `play-publisher@back-planer.iam.gserviceaccount.com` angelegt, API aktiviert, in der Play Console eingeladen – `scripts/bakeplanner/play-console.py status` funktionierte sofort (Abschnitt 8). **Release 2 (2.4, versionCode 4)** per `scripts/bakeplanner/play-console.py upload` als Entwurf in den Alpha-Track geladen (Upload 2 min, Release-Notizen aus `changelogs/4.txt` de/en/fr); in der Console fehlt nur „Überprüfen“ → „Roll-out starten“. Tester: **0 von 12** angemeldet – die 14 Tage laufen erst ab 12 Testern.
- **10.11.2026 – Release 2 (2.4, versionCode 4) ausgerollt:** Hans-Peter hat den Entwurf in der Console ausgerollt; `scripts/bakeplanner/play-console.py status` zeigt im Track `alpha` nur noch „2.4 completed“ (Release 1 ist damit abgelöst). Ob Google das Update noch prüft, zeigt die Console; die Tester bekommen 2.4, sobald es durch ist.
- **17.11.2026 – Build 2.4 (7) als Entwurf im Alpha-Track:** `skip export --release --no-ios` (13 min), AAB 198 MB, `aapt2 dump badging`: `versionCode=7`, `versionName=2.4`. Die APK per `adb install -r` auf dem Pixel 7 über 2.4 (6) gelegt, die Daten blieben (SQLite-Schema-Schritt 13 lief durch, Webimport geprüft). Upload mit `scripts/bakeplanner/play-console.py upload`, Release-Notizen aus `changelogs/7.txt` de/en/fr; der Entwurf löst den Entwurf 2.4 (6) ab, `status` zeigt im Track `alpha` „2.4 draft versionCode 7“ neben „2.4 completed versionCode 4“. In der Console fehlt nur „Überprüfen“ → „Roll-out starten“. Inhalt seit 2.4 (6): #148–#157.
- **18.11.2026 – Build 2.4 (8) als Entwurf im Alpha-Track:** `skip export --release --no-ios` (13 min), AAB 198 MB, `aapt2 dump badging`: `versionCode=8`, `versionName=2.4`. Die APK per `adb install -r` auf dem Pixel 7 über 2.4 (7) gelegt, die App startet, die Daten blieben. Upload mit `scripts/bakeplanner/play-console.py upload`, Release-Notizen aus `changelogs/8.txt` de/en/fr; `status` zeigt im Track `alpha` „2.4 draft versionCode 8“ neben „2.4 completed versionCode 7“. In der Console fehlt nur „Überprüfen“ → „Roll-out starten“. Inhalt seit 2.4 (7): #159–#165.
- **18.12.2026 – Build 2.5 (18) als Entwurf im Alpha-Track:** `skip export --release --no-ios` (gut 16 min), AAB 228 MB, `versionCode=18`, `versionName=2.5`. Die APK per `adb install -r` auf dem Pixel 7 geprüft: Hinweis in der Zeitleiste, wenn „Alarme & Erinnerungen“ fehlt (Erinnerungen können sich auf Samsung-Geräten um Stunden verspäten), Zeile „Akku“ und Version in den Einstellungen (#403). Upload mit `scripts/bakeplanner/play-console.py upload`, Release-Notizen aus `changelogs/18.txt` de/en/fr. In der Console fehlt nur „Überprüfen“ → „Roll-out starten“. Nächster Upload: versionCode 19.
- **Offen:** Opt-in-Link an mindestens 12 Tester, Prüfung auf einem echten Gerät nach Abschnitt 4.6 Punkt 2–4, Produktionszugang nach den 14 Tagen, dann Produktion nach Abschnitt 4.6 Punkt 5.

## 8. Play Developer API: Status abfragen und AAB hochladen aus dem Terminal

`scripts/bakeplanner/play-console.py` spricht die Google Play Developer API an – nur Python-Standardbibliothek und `openssl`.

```sh
python3 scripts/bakeplanner/play-console.py status
python3 scripts/bakeplanner/play-console.py upload Android/BakePlannerAndroid/.build/export/BakePlanner-release.aab            # Entwurf im Track „alpha“
python3 scripts/bakeplanner/play-console.py upload … --rollout                                                        # sofort ausrollen (= zur Prüfung einreichen)
python3 scripts/bakeplanner/play-console.py upload … --track internal
```

`status` zeigt je Track die Releases (Name, Status `draft`/`inProgress`/`completed`/`halted`, versionCodes, Sprachen der Release-Notizen) und die Bundles, die Play kennt. **Googles Prüfung selbst steht nicht in der API** – ob ein Release noch „In Überprüfung“ ist, zeigt nur die Play Console. `upload` legt ein Edit an, lädt das AAB hoch, setzt es als Release auf den Track (Standard: Entwurf, Release-Notizen aus `Android/fastlane/metadata/android/<Sprache>/changelogs/<versionCode>.txt`, höchstens 500 Zeichen je Sprache) und bestätigt das Edit; schlägt etwas fehl, wird das Edit verworfen. Der Entwurf braucht in der Console nur noch „Überprüfen“ und „Roll-out starten“.

**Einmalige Einrichtung (von Hand, Stand 10.11.2026):**

1. **Google Cloud Console** (console.cloud.google.com), Projekt **back-planer** (das Firebase-Projekt, in der Play Console bereits für Play Integrity verknüpft): *APIs & Dienste → Bibliothek → „Google Play Android Developer API“ → Aktivieren*.
2. *IAM & Verwaltung → Dienstkonten → Dienstkonto erstellen*: Name `play-publisher`, keine Projektrollen nötig, fertigstellen. Beim Dienstkonto *Schlüssel → Schlüssel hinzufügen → Neuen Schlüssel erstellen → JSON*. Die heruntergeladene Datei nach `~/.config/bakeplanner/play-service-account.json` legen (`mkdir -p ~/.config/bakeplanner && chmod 600 …`). **Nicht ins Repository** – sie ist ein Passwort. Anderer Ort: Umgebungsvariable `PLAY_SERVICE_ACCOUNT`.
3. **Play Console** → *Nutzer und Berechtigungen → Neue Nutzer einladen*: die E-Mail des Dienstkontos (`play-publisher@back-planer.iam.gserviceaccount.com`), unter *App-Berechtigungen* die App BakePlanner hinzufügen mit *Releases: „Apps für Testtracks veröffentlichen“* und *„App-Informationen ansehen (nur Lesezugriff)“*; für spätere Produktions-Uploads zusätzlich *„Apps in Produktion veröffentlichen …“*. Einladung senden – bei Dienstkonten gilt sie sofort, kann aber bis zu 24 Stunden brauchen, bis die API sie kennt („The caller does not have permission“ = noch warten oder Berechtigung prüfen).
4. Prüfen: `python3 scripts/bakeplanner/play-console.py status` muss die Tracks zeigen.
