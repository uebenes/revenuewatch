# Tasks

Schritte mit „(Nutzer)“ erfordern Zugänge des Inhabers (Apple, Google Play, Codemagic) und werden vom Nutzer ausgeführt; die Anleitung dazu entsteht in Gruppe 1. Annahmen über Codemagic-API, CLI-Befehle und YAML-Schlüssel vor dem Festschreiben gegen die aktuelle Codemagic-Dokumentation prüfen.

## 1. Repo: Signatur, Plattformdateien und Einrichtungsanleitung

- [x] 1.1 `app/android/app/build.gradle.kts`: Signatur in der Reihenfolge `CM_KEYSTORE_*` → `app/.secrets/upload.properties` → Debug-Schlüssel, in CI (`CI=true`) ohne Upload-Schlüssel Abbruch des Release-Builds; prüfen: `./do build` ohne `upload.properties` signiert weiterhin mit Debug-Schlüssel, ein Release-Build mit gesetztem `CI=true` und ohne Schlüssel bricht mit verständlicher Meldung ab
- [x] 1.2 `app/ios/Runner/Info.plist`: `ITSAppUsesNonExemptEncryption` = `false` ergänzen; prüfen: `plutil`/XML-Parse in der CI (`ios-debug` in `app-ci.yml`) grün
- [x] 1.3 `app/docs/SETUP.md`: Abschnitt „Release über Codemagic“ mit einmaliger Einrichtung (Upload-Keystore inkl. Sicherung, erster manueller Play-Upload und SHA-1 des App-Signaturschlüssels als OAuth-Client, App-Store-Connect-API-Key als Codemagic-Integration, Distributionszertifikat in Codemagic, Play-Service-Konto, Variablengruppe `revenuewatch_release` mit `APP_CONFIG_JSON` und `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS`, Keystore als Code-Signing-Identität, `app/.secrets/codemagic.env`) und Pflichtschlüsseln von `APP_CONFIG_JSON` (inkl. neuem `ADMOB_APP_ID_IOS`); prüfen: keine Geheimnisse im Text, alle in `codemagic.yaml` referenzierten Namen kommen vor

## 2. Codemagic-Workflows

- [x] 2.1 Konfigurationsskript (z. B. `app/tool/ci/write_release_config.sh`): schreibt `app/.secrets/app.json` aus `APP_CONFIG_JSON`, leitet `app/ios/Flutter/Local.xcconfig` ab (umgekehrte iOS-Client-ID, `ADMOB_APP_ID_IOS`), prüft Pflichtschlüssel je Plattform auf Vorhandensein, Format und Google-Test-IDs und gibt nur Schlüsselnamen aus; prüfen: lokal mit Beispielwerten (vollständig, Schlüssel fehlt, Test-App-ID) ausgeführt – Erfolg bzw. Abbruch mit Schlüsselnamen, keine Werte in der Ausgabe
- [x] 2.2 `codemagic.yaml` in der Repo-Wurzel, Workflow `android-release` (`mac_mini_m2`, siehe Design; `working_directory: app`, ohne `triggering`): Konfigurationsskript, `pub get`, `build_runner`, Versionsname aus `pubspec.yaml`, Build-Nummer aus `google-play get-latest-build-number` + 1 (Rückfall, wenn keiner existiert), `flutter build appbundle --release --dart-define-from-file`, `android_signing`, Artefakte (AAB, Mapping), `publishing.google_play` Track `internal`, keine E-Mail-Empfänger im Repo (siehe Design); prüfen: YAML-Schlüssel gegen aktuelle Codemagic-Dokumentation abgeglichen, Datei wird von Codemagic ohne Fehler eingelesen
- [x] 2.3 Workflow `ios-release` (`mac_mini_m2`): Integration `app_store_connect`, `ios_signing` (`app_store`, `org.smartdeer.revenuewatch`), Konfigurationsskript, `xcode-project use-profiles`, Build-Nummer aus `app-store-connect get-latest-testflight-build-number` + 1, `flutter build ipa --release` mit Export-Optionen von Codemagic, Artefakte (IPA, dSYM, Xcode-Logs), `publishing.app_store_connect` mit `auth: integration`, ohne Beta-Review (siehe Design); prüfen: YAML-Schlüssel und CLI-Aufrufe gegen aktuelle Codemagic-Dokumentation abgeglichen, Datei wird von Codemagic ohne Fehler eingelesen

## 3. Start über `./do release`

- [x] 3.1 `./do release ios|android|all`: liest `app/.secrets/codemagic.env` (`CM_API_TOKEN`, `CM_APP_ID`), bricht ohne Token mit Verweis auf `SETUP.md` ab, prüft Branch `main`, saubere App-Dateien und Gleichstand mit `origin/main` (nach `git fetch`), startet die Workflows per REST-API (`POST /api/v3/apps/{app_id}/builds`), gibt Build-Links aus, verfolgt den Status bis zum Endstatus und endet nur bei Erfolg aller Builds mit 0; unbekanntes Argument zeigt Hilfe mit Exit ≠ 0; `./do --help` listet den Befehl; prüfen: Fälle „Token fehlt“, „anderer Branch“, „nicht gepusht“, „unbekannte Plattform“ lokal ausgeführt; Endpunkte und Statuswerte gegen aktuelle Codemagic-API-Dokumentation abgeglichen
- [x] 3.2 Hilfe-Kopf von `./do` und Abschnitt „Entwicklerbefehle“ in `app/docs/SETUP.md` um `release` ergänzen; prüfen: `./do --help` und `SETUP.md` nennen dieselben Argumente

## 4. Einrichtung bei Apple, Google und Codemagic (Nutzer)

- [x] 4.1 (Nutzer) Upload-Keystore nach `SETUP.md` erzeugen und gesichert ablegen, `app/.secrets/upload.properties` anlegen; prüfen: `./do bundle` erzeugt ein signiertes AAB (Build-Nummer 1)
- [x] 4.2 (Nutzer) Dieses AAB manuell in Play „Interner Test“ hochladen, Play App Signing aktiv; SHA-1 des App-Signaturschlüssels als Android-OAuth-Client in Google Cloud eintragen; prüfen: Release im Track „Interner Test“ sichtbar
- [x] 4.3 (Nutzer) Play-Service-Konto mit Release-Rechten für die App anlegen; App-Store-Connect-API-Key (App Manager) als Codemagic-Integration; Distributionszertifikat in Codemagic; Keystore als Code-Signing-Identität; Variablengruppe `revenuewatch_release`; `app/.secrets/codemagic.env` lokal; prüfen: alle in `codemagic.yaml` referenzierten Namen in Codemagic vorhanden

## 5. Erste Läufe und Abnahme

- [x] 5.1 `./do release android` ausführen; prüfen: Build erfolgreich, Release mit Build-Nummer 2 und Versionsname aus `pubspec.yaml` in Play „Interner Test“, App aus dem Play-Test installiert, startet mit Release-Konfiguration (Kaufseite, Banner) und Google-Anmeldung funktioniert; Ergebnis in `app/docs/VERIFICATION.md`
- [x] 5.2 `./do release ios` ausführen; prüfen: Build in TestFlight ohne Rückfrage zur Verschlüsselung verfügbar, App startet auf dem iPhone aus TestFlight mit Release-Konfiguration; bei Fehlern Xcode-Logs aus den Artefakten auswerten und Workflow anpassen; Ergebnis in `app/docs/VERIFICATION.md`
- [x] 5.3 Fehlerfall prüfen: Variablengruppe vorübergehend ohne eine Banner-ID bzw. mit Test-App-ID – Build bricht vor dem Kompilieren ab, Log nennt nur den Schlüssel, `./do release` endet mit Exit ≠ 0; danach Wert wiederherstellen
- [x] 5.4 `./do release all` ausführen; prüfen: beide Builds starten und werden bis zum Ende verfolgt (parallel, soweit der Codemagic-Plan es erlaubt; Gratis-Plan: nacheinander), Build-Nummern jeweils Store + 1, Exit-Code 0
- [x] 5.5 Change `app-store-release` auf diese Pipeline umstellen (Task 1.1, 6.2 und Risiko „Kein Mac“ im Design verweisen auf `./do release` statt auf einen macOS-Runner der GitHub-CI); prüfen: `openspec validate app-store-release` grün

## Workflow follow-up

- Change archivieren, nachdem die ersten Releases auf beiden Plattformen erfolgreich waren.
