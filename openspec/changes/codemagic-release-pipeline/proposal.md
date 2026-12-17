# Proposal

## Why

Es gibt keinen Mac. iOS-Release-Builds lassen sich deshalb lokal weder signieren noch nach TestFlight hochladen, und die bestehende GitHub-Actions-CI baut iOS nur unsigniert. Damit Releases für beide Plattformen reproduzierbar und ohne manuelle Signierschritte entstehen, sollen iOS und Android über Codemagic gebaut, signiert und in TestFlight bzw. Google Play „Interner Test“ hochgeladen werden.

## What Changes

- Neue Datei `codemagic.yaml` im Repo mit den Workflows `ios-release` und `android-release` (Arbeitsverzeichnis `app/`), ohne automatische Auslöser.
- iOS: automatische Signierung (Distribution `app_store`, Bundle-ID `org.smartdeer.revenuewatch`) über eine App-Store-Connect-API-Key-Integration, Build als IPA und Upload nach TestFlight.
- Android: Signierung mit dem Upload-Keystore als Codemagic-Code-Signing-Identity, Build als App Bundle und Upload in den Play-Track `internal` über ein Google-Service-Konto.
- Versionierung: Versionsname aus `app/pubspec.yaml`; Build-Nummer je Plattform aus dem jeweiligen Store (letzte vergebene Nummer + 1).
- App-Konfiguration im Build: `app/.secrets/app.json` und `app/ios/Flutter/Local.xcconfig` werden aus einer Codemagic-Variablengruppe erzeugt; fehlen Pflichtwerte für einen Release, bricht der Build ab.
- Gradle liest die Upload-Signatur zusätzlich aus den Codemagic-Variablen (`CM_KEYSTORE_*`); `./do bundle` mit `app/.secrets/upload.properties` funktioniert lokal unverändert.
- `Info.plist`: `ITSAppUsesNonExemptEncryption = false`, damit TestFlight-Builds ohne manuelle Exportangabe verarbeitet werden.
- Neuer Befehl `./do release ios|android|all`: startet die Codemagic-Workflows über die REST-API für den gepushten Stand von `main`, gibt den Build-Link aus und verfolgt den Status bis zum Ende.
- Dokumentation in `app/docs/SETUP.md`: einmalige Einrichtung (Upload-Keystore, erster manueller Play-Upload, App-Store-Connect-API-Key, Play-Service-Konto, Codemagic-Variablen und -Identitäten, lokales Codemagic-Token).
- Die GitHub-Actions-CI (`app-ci.yml`) bleibt für Analyse, Tests und Debug-Builds zuständig; Codemagic baut ausschließlich Releases.

## Capabilities

### New Capabilities
- `release-pipeline`: Signierte Release-Builds für iOS und Android über Codemagic, manueller Start über `./do release`, Versionierung, Bereitstellung der App-Konfiguration im Build und Upload nach TestFlight und Google Play „Interner Test“.

### Modified Capabilities
<!-- keine: das Verhalten der App ändert sich nicht -->

## Impact

- Neu: `codemagic.yaml` (Repo-Wurzel), Befehl `release` in `./do`.
- Geändert: `app/android/app/build.gradle.kts` (Signatur aus Umgebungsvariablen), `app/ios/Runner/Info.plist` (Exportangabe), `app/docs/SETUP.md`.
- Lokal, nicht eingecheckt: Codemagic-API-Token in `app/.secrets/`, Upload-Keystore in `app/.secrets/`.
- Externe Systeme: Codemagic (App, Variablengruppe, Code-Signing-Identitäten, Integration), App Store Connect (API-Key), Google Play Console (Service-Konto, erster manueller Upload), Google Cloud (OAuth-Client mit SHA-1 des App-Signaturschlüssels).
- Bezug zu `app-store-release`: deren Task 1.1 (iOS-Build und TestFlight-Upload) und 6.2 (Upload) nutzen diese Pipeline statt eines macOS-Runners der GitHub-CI.
