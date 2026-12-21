# Design

## Context

Siehe proposal.md – Why. Ausgangslage im Repo:

- `.github/workflows/app-ci.yml` analysiert, testet und baut Debug-Builds (iOS mit `--no-codesign`). Kein Signieren, kein Upload.
- App-Konfiguration liegt lokal und nicht eingecheckt in `app/.secrets/app.json` (per `--dart-define-from-file`, Gradle liest daraus zusätzlich `ADMOB_APP_ID_ANDROID`) und `app/ios/Flutter/Local.xcconfig` (`GOOGLE_REVERSED_CLIENT_ID`, `ADMOB_APP_ID`, per `#include?` aus `Debug/Release.xcconfig`).
- Android-Signatur: `build.gradle.kts` liest `app/.secrets/upload.properties`; ohne Datei signiert Release mit dem Debug-Schlüssel (für `./do install` im Emulator gewollt). Ein Upload-Keystore existiert noch nicht.
- iOS: Bundle-ID `org.smartdeer.revenuewatch`, `CODE_SIGN_STYLE = Automatic`, kein `DEVELOPMENT_TEAM`, kein eingechecktes `Podfile` (Flutter erzeugt es bei Bedarf bzw. nutzt Swift Package Manager).
- Version `1.0.0+1` in `pubspec.yaml`.
- Vorhanden: Apple Developer Program, App-Eintrag in App Store Connect, Play-Console-Konto mit angelegter App (noch ohne Upload), Codemagic-Konto mit verbundenem GitHub-Repo.

## Goals / Non-Goals

**Goals:**
- Ein Befehl (`./do release …`) erzeugt aus dem gepushten `main` signierte Builds in TestFlight und Play „Interner Test“.
- Keine Signiergeheimnisse im Repo; lokales Arbeiten (`./do install`, `./do bundle`) bleibt unverändert.

**Non-Goals:**
- Tests in Codemagic (bleiben in GitHub Actions).
- Einreichung zur Store-Prüfung, Produktions-Track, Store-Einträge, Metadaten oder Screenshots (Change `app-store-release`).
- Automatische Auslöser, Release-Notes-Generierung, Benachrichtigungen über E-Mail hinaus.

## Decisions

### `codemagic.yaml` in der Repo-Wurzel, Workflows mit `working_directory: app`
Codemagic erwartet die Datei in der Wurzel. Zwei Workflows `ios-release` und `android-release` statt eines gemeinsamen, damit sie einzeln startbar sind und – bei ausreichender Parallelität im Codemagic-Plan – parallel laufen. Der Gratis-Plan erlaubt nur einen gleichzeitigen Build: Bei `./do release all` wartet der zweite Build in `queued`, bis der erste fertig ist (beobachtet im ersten `all`-Lauf); `./do release` verfolgt beide trotzdem bis zum Ende. Beide laufen auf `mac_mini_m2`: Linux-Instanzen (`linux_x2`) gibt es laut Codemagic-Dokumentation nur mit aktiviertem Billing, das Gratis-Kontingent (250 macOS-M2-Minuten pro Monat) deckt dagegen beide Plattformen ab. Wechsel auf Linux später durch Ändern von `instance_type`. Keine `triggering`-Sektion. Flutter ist in beiden Workflows fest auf die lokal genutzte Version (`3.47.8`) gesetzt statt `stable`: der erste echte Android-Lauf scheiterte, weil das neuere `stable` auf Codemagic AGP ≥ 9.1.1 verlangte; eine feste Version hält Release-Builds gleich mit dem lokal getesteten Stand.
*Alternative:* Workflow-Editor in der Codemagic-Oberfläche – verworfen, weil nicht versioniert und für das Unterverzeichnis `app/` unhandlich.

### Start per Codemagic-REST-API aus `./do release`
`./do release ios|android|all` prüft `git` (Branch `main`, sauber, gleich `origin/main` nach `git fetch`), startet je Workflow einen Build über `POST https://codemagic.io/api/v3/apps/{app_id}/builds` mit `workflow_id` und `branch: main` (Header `x-auth-token`, Build-ID in `data.id`), gibt die Build-Links aus und fragt `GET /api/v3/builds/{build_id}` (`data.status`) periodisch ab, bis alle Builds in einem Endstatus sind (`finished` = Erfolg; `failed`, `canceled`, `timeout`, `skipped` = Fehlschlag). Exit-Code ≠ 0, sobald ein Build nicht erfolgreich endet.
Token und App-ID stehen in `app/.secrets/codemagic.env` (`CM_API_TOKEN`, `CM_APP_ID`), analog zu den übrigen lokalen Geheimnissen. Benötigt werden nur `curl` und `jq` bzw. `python3` (in WSL vorhanden).
*Alternative:* Git-Tags oder Push als Auslöser – vom Nutzer verworfen (nur bewusste, manuelle Releases).

### Versionsname aus `pubspec.yaml`, Build-Nummer aus dem Store
Im Build wird der Versionsname aus `pubspec.yaml` gelesen (Teil vor `+`) und per `--build-name` übergeben. Build-Nummer:
- iOS: `app-store-connect get-latest-testflight-build-number "$APP_STORE_ID"` + 1 (Authentifizierung über die Integration),
- Android: `google-play get-latest-build-number --package-name org.smartdeer.revenuewatch` (ohne `--tracks`: höchste Nummer über alle Tracks; Zugang über `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS`) + 1,
jeweils mit Rückfall auf 1 bzw. die nächste freie Nummer, wenn noch kein Build existiert. Übergabe per `--build-number`. `pubspec.yaml` bleibt unverändert; es wird nichts zurückcommittet.
*Alternative:* `$PROJECT_BUILD_NUMBER` von Codemagic – verworfen, weil es nicht weiß, was im Store liegt (z. B. der manuelle erste Play-Upload).

### App-Konfiguration aus einer Variablengruppe
Variablengruppe `revenuewatch_release` (geheim) mit:
- `APP_CONFIG_JSON`: vollständiger Inhalt der Release-`app.json` (gleiche Schlüssel wie lokal, zusätzlich `ADMOB_APP_ID_IOS`),
- `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS`: JSON-Key des Play-Service-Kontos.

Ein Skriptschritt schreibt `app/.secrets/app.json` und leitet `app/ios/Flutter/Local.xcconfig` daraus ab (`GOOGLE_REVERSED_CLIENT_ID` aus `GOOGLE_IOS_CLIENT_ID` umgedreht, `ADMOB_APP_ID` aus `ADMOB_APP_ID_IOS`). Danach prüft er die Pflichtschlüssel je Plattform (u. a. `GOOGLE_SERVER_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `ADMOB_APP_ID_*`, `ADMOB_BANNER_*`, `RC_SDK_KEY_*`, `PRIVACY_URL`, `TERMS_URL`, `APP_STORE_ID`) auf Vorhandensein, Format und Test-IDs und gibt nur Schlüsselnamen aus, nie Werte.
*Alternative:* ein Codemagic-Variable je Schlüssel – verworfen, weil die Datei dann an zwei Stellen gepflegt würde und Abweichungen zur lokalen `app.json` schwerer auffallen.

### iOS-Signierung automatisch über die App-Store-Connect-Integration
App-Store-Connect-API-Key (Rolle App Manager) als Team-Integration in Codemagic; im Workflow `integrations: app_store_connect: <Name>` und `ios_signing: { distribution_type: app_store, bundle_identifier: org.smartdeer.revenuewatch }`. Das Distributionszertifikat wird in Codemagic über den API-Key erzeugt bzw. hochgeladen (Code signing identities); kein Mac und keine CSR nötig. Vor dem Build `xcode-project use-profiles`, dann `flutter build ipa --release` mit den Export-Optionen von Codemagic. Upload über `publishing.app_store_connect` mit `auth: integration`, ohne `submit_to_testflight`: Diese Option reicht laut Codemagic zur TestFlight-Beta-Review ein, die nur externe Tester brauchen; interne Tester erhalten den Build nach Apples Verarbeitung ohne Review. `testFlightInternalTestingOnly` wird nicht gesetzt, damit derselbe Build später auch extern bzw. für den Store nutzbar bleibt.
`Info.plist` erhält `ITSAppUsesNonExemptEncryption = false` (die App nutzt nur Standard-HTTPS/Plattform-Kryptografie).

### Android-Signierung: Codemagic-Keystore mit Vorrang, lokale Datei als Rückfall
Upload-Keystore wird lokal mit `keytool` erzeugt (wie in `SETUP.md`), gesichert und als Code-Signing-Identität in Codemagic hochgeladen; im Workflow `android_signing: [<Referenz>]`. `build.gradle.kts` wählt die Signatur in dieser Reihenfolge:
1. `CM_KEYSTORE_PATH`, `CM_KEYSTORE_PASSWORD`, `CM_KEY_ALIAS`, `CM_KEY_PASSWORD` gesetzt → diese,
2. `app/.secrets/upload.properties` vorhanden → diese (lokal, `./do bundle`),
3. sonst Debug-Schlüssel – außer in CI (`CI=true`): dann bricht der Release-Build ab.
Upload über `publishing.google_play` mit `credentials: $GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS` und `track: internal`.
*Alternative:* im Build eine `upload.properties` schreiben – verworfen, weil Gradle-Pfade relativ zu `.secrets/` liegen und der Keystore dafür kopiert werden müsste; Umgebungsvariablen sind direkter.

### Erster Play-Upload manuell
Google Play nimmt den ersten Upload einer App nicht über die API an. Deshalb: Keystore erzeugen → `./do bundle` (Build-Nummer 1) → in der Play Console in „Interner Test“ hochladen und Play App Signing aktivieren → SHA-1 des App-Signaturschlüssels als Android-OAuth-Client eintragen. Danach übernimmt die Pipeline (Build-Nummer ab 2). Für iOS ist kein manueller erster Upload vorgesehen; schlägt der erste TestFlight-Upload aus Codemagic fehl, ist das ein Befund für Task 5.

### Artefakte
`artifacts` mit absoluten Pfaden über `$CM_BUILD_DIR` (Clone-Verzeichnis): `$CM_BUILD_DIR/app/build/ios/ipa/*.ipa`, `$CM_BUILD_DIR/app/build/ios/archive/Runner.xcarchive/dSYMs/*.dSYM`, `$HOME/Library/Developer/Xcode/DerivedData/**/Build/**/*.dSYM`, `/tmp/xcodebuild_logs/*.log` bzw. `$CM_BUILD_DIR/app/build/app/outputs/bundle/release/*.aab` und `$CM_BUILD_DIR/app/build/app/outputs/mapping/release/mapping.txt` (falls vorhanden). Der erste erfolgreiche Android-Lauf zeigte, dass relative Muster ab `working_directory` gelten: mit `app/`-Präfix fand Codemagic keine Artefakte, übersprang das Hochladen und meldete trotzdem `finished`. `./do release` wertet einen fertigen Build ohne Artefakte deshalb als Fehler. Keine E-Mail-Empfänger in `codemagic.yaml` (Codemagic dokumentiert dort nur feste Adressen, die Datei ist eingecheckt); Benachrichtigungen laufen über die Codemagic-Kontoeinstellungen, das Ergebnis zeigt `./do release` an.

## Risks / Trade-offs

- [Codemagic-API, CLI-Befehle oder YAML-Schlüssel weichen von der Annahme ab] → in der Umsetzung gegen die aktuelle Dokumentation prüfen (u. a. Build-Statuswerte, Form von `get-latest-testflight-build-number`, Export-Options-Pfad); Abweichungen im Design nachziehen.
- [Freikontingent an macOS-Minuten (250/Monat)] → nur manuelle Starts, kein Testlauf in Codemagic; iOS-Build voraussichtlich 15–25 Minuten, Android ca. 10 Minuten; bei Engpass Billing aktivieren und Android auf `linux_x2` umstellen.
- [Flutter-iOS-Build mit SPM bzw. CocoaPods verhält sich auf dem Runner anders als erwartet] → erster iOS-Lauf als eigener Task mit Auswertung der Xcode-Logs (Artefakt).
- [Fehldiagnose ohne Mac] → Xcode-Logs als Artefakte; lokale Reproduktion nicht möglich, Fehlersuche nur über weitere Codemagic-Läufe.
- [Upload-Keystore geht verloren] → Codemagic gibt hochgeladene Keystores nicht wieder heraus; Keystore und Passwörter im Passwortmanager sichern, Zurücksetzen nur über Play-Support.
- [Release mit Test-Konfiguration] → Pflichtwerte- und Test-ID-Prüfung im Build bricht vor dem Kompilieren ab.
- [Geheimnisse im Log] → Variablen als geheim markieren, Konfigurationsskript gibt nur Schlüsselnamen aus.
- [Google-Anmeldung in der Play-Version schlägt fehl] → SHA-1 des Play-App-Signaturschlüssels als OAuth-Client (Einrichtungsschritt, Prüfung in `app-store-release`).

## Migration Plan

1. Einrichtung durch den Nutzer (Keystore, erster Play-Upload, API-Key, Service-Konto, Codemagic-Gruppe/Identität/Integration, lokales Token).
2. Repo-Änderungen (`codemagic.yaml`, Gradle, `Info.plist`, `./do release`, `SETUP.md`).
3. Erste Läufe `./do release android` und `./do release ios`; danach Verweise in `app-store-release` (Tasks 1.1, 6.2, Design) auf diese Pipeline.

Rückweg: `codemagic.yaml` und `./do release` entfernen; Gradle fällt ohne `CM_*`-Variablen auf das bisherige Verhalten zurück.
