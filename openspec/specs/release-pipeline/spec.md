# release-pipeline Specification

## Purpose

Signierte Release-Builds der App für iOS und Android ohne eigenen Mac: Codemagic baut, signiert und lädt nach TestFlight und Google Play „Interner Test“ hoch, gestartet ausschließlich manuell über das Entwicklerskript `./do`.

## Requirements

### Requirement: Manueller Start über das Entwicklerskript
`./do release` MUST mit den Argumenten `ios`, `android` oder `all` die zugehörigen Codemagic-Release-Workflows für den Branch `main` starten. Die Pipeline MUST keine automatischen Auslöser (Push, Tag, Pull Request, Zeitplan) haben. `./do --help` MUST den Befehl auflisten.

#### Scenario: Release für beide Plattformen
- **WHEN** der Entwickler `./do release all` ausführt
- **THEN** startet je ein Build der Workflows für iOS und Android, und das Skript gibt für jeden den Link zum Build aus

#### Scenario: Push ohne Release
- **WHEN** ein Commit auf `main` gepusht wird
- **THEN** startet in Codemagic kein Build

#### Scenario: Unbekannte Plattform
- **WHEN** der Entwickler `./do release web` ausführt
- **THEN** zeigt das Skript die Hilfe und endet mit einem Fehlercode ungleich 0

### Requirement: Nur gepushter Stand wird gebaut
`./do release` MUST vor dem Start abbrechen, wenn der lokale Stand von `main` nicht mit `origin/main` übereinstimmt oder es uncommittete Änderungen an der App gibt, und MUST dabei den Grund nennen.

#### Scenario: Lokale Commits nicht gepusht
- **WHEN** `main` lokal Commits enthält, die auf `origin/main` fehlen
- **THEN** startet kein Build und das Skript weist darauf hin, zuerst zu pushen

#### Scenario: Anderer Branch ausgecheckt
- **WHEN** ein anderer Branch als `main` ausgecheckt ist
- **THEN** startet kein Build und das Skript nennt den ausgecheckten Branch

### Requirement: Statusverfolgung
`./do release` MUST den Status der gestarteten Builds bis zum Ende verfolgen und MUST mit Exit-Code 0 nur enden, wenn alle gestarteten Builds erfolgreich waren. Fehlt das Codemagic-API-Token, MUST das Skript vor jedem Start mit einem Hinweis auf die Einrichtung abbrechen.

#### Scenario: Build schlägt fehl
- **WHEN** einer der gestarteten Builds fehlschlägt oder abgebrochen wird
- **THEN** endet `./do release` mit einem Fehlercode ungleich 0 und nennt den betroffenen Workflow und den Link

#### Scenario: Token fehlt
- **WHEN** kein Codemagic-API-Token eingerichtet ist
- **THEN** startet kein Build und das Skript verweist auf `app/docs/SETUP.md`

### Requirement: Versionierung
Der Versionsname eines Release-Builds MUST aus `app/pubspec.yaml` stammen. Die Build-Nummer MUST je Plattform um 1 höher sein als die höchste im jeweiligen Store bereits vergebene (TestFlight bzw. alle Play-Tracks); die Build-Nummer in `pubspec.yaml` MUST dafür keine Rolle spielen.

#### Scenario: Folge-Build
- **WHEN** in TestFlight zuletzt Build 7 der App vorliegt und ein iOS-Release gestartet wird
- **THEN** hat der neue Build die Build-Nummer 8 und den Versionsnamen aus `pubspec.yaml`

#### Scenario: Plattformen unabhängig
- **WHEN** in Google Play zuletzt Build 3 und in TestFlight Build 7 vorliegt
- **THEN** erhält der Android-Build die Nummer 4 und der iOS-Build die Nummer 8

### Requirement: Release-Konfiguration vollständig
Ein Release-Build MUST die App-Konfiguration (Werte von `app/.secrets/app.json` und `app/ios/Flutter/Local.xcconfig`) aus den in Codemagic hinterlegten Variablen erzeugen und MUST vor dem Kompilieren abbrechen, wenn ein für einen Release nötiger Wert fehlt oder offensichtlich ein Platzhalter bzw. eine Test-ID ist. Geheimnisse MUST NOT im Build-Log erscheinen.

#### Scenario: Banner-ID fehlt
- **WHEN** die Variable für die AdMob-Banner-Unit der Plattform nicht gesetzt ist
- **THEN** bricht der Build vor dem Kompilieren ab und nennt den fehlenden Schlüssel, nicht aber Werte anderer Schlüssel

#### Scenario: Test-App-ID
- **WHEN** als AdMob-App-ID die offizielle Test-App-ID von Google hinterlegt ist
- **THEN** bricht der Build ab, statt einen Release mit Testanzeigen hochzuladen

### Requirement: iOS-Release nach TestFlight
Der iOS-Workflow MUST ein mit einem App-Store-Distributionsprofil für `org.smartdeer.revenuewatch` signiertes IPA bauen und es nach TestFlight hochladen. Zertifikat und Profil MUST ohne Mac bezogen werden können. Der Build MUST die Exportangabe zur Verschlüsselung enthalten, sodass TestFlight keine manuelle Angabe verlangt.

#### Scenario: Erfolgreicher iOS-Release
- **WHEN** der iOS-Workflow mit vollständiger Konfiguration läuft
- **THEN** erscheint der Build in App Store Connect unter TestFlight und ist nach der Verarbeitung ohne weitere Angaben für interne Tester verfügbar

### Requirement: Android-Release in Play „Interner Test“
Der Android-Workflow MUST ein mit dem Upload-Schlüssel signiertes App Bundle bauen und es in den Track „Interner Test“ von Google Play hochladen. Ein Pipeline-Build ohne Upload-Schlüssel MUST fehlschlagen, statt mit dem Debug-Schlüssel zu signieren. Lokal MUST `./do bundle` weiterhin mit `app/.secrets/upload.properties` funktionieren und `./do install` ohne diese Datei weiterhin mit dem Debug-Schlüssel signieren.

#### Scenario: Erfolgreicher Android-Release
- **WHEN** der Android-Workflow mit vollständiger Konfiguration läuft
- **THEN** liegt in der Play Console im Track „Interner Test“ ein neuer Release mit dem App Bundle

#### Scenario: Upload-Schlüssel fehlt in Codemagic
- **WHEN** im Android-Workflow kein Upload-Schlüssel verfügbar ist
- **THEN** schlägt der Build fehl und es wird nichts hochgeladen

#### Scenario: Lokales Bundle
- **WHEN** der Entwickler lokal `./do bundle` mit vorhandener `app/.secrets/upload.properties` ausführt
- **THEN** entsteht wie bisher ein mit dem Upload-Schlüssel signiertes App Bundle

### Requirement: Artefakte
Jeder Release-Build MUST das erzeugte IPA bzw. App Bundle sowie die Symboldateien (dSYM bzw. Mapping/Debug-Symbole, soweit erzeugt) als Artefakt in Codemagic bereitstellen.

#### Scenario: Download nach dem Build
- **WHEN** ein Release-Build erfolgreich endet
- **THEN** kann das IPA bzw. AAB aus der Build-Seite in Codemagic heruntergeladen werden

### Requirement: Dokumentierte Einrichtung
`app/docs/SETUP.md` MUST die einmalige Einrichtung beschreiben: Upload-Keystore, erster manueller Play-Upload, App-Store-Connect-API-Key, Play-Service-Konto, Codemagic-App mit Variablengruppe, Code-Signing-Identität und Integration, lokales Codemagic-API-Token sowie den OAuth-Client mit dem SHA-1 des Play-App-Signaturschlüssels. Die Dokumentation MUST keine Geheimnisse enthalten.

#### Scenario: Neueinrichtung
- **WHEN** jemand die Pipeline anhand von `app/docs/SETUP.md` in einem leeren Codemagic-Konto einrichtet
- **THEN** sind danach alle Variablen, Identitäten und Integrationen vorhanden, die `codemagic.yaml` referenziert
