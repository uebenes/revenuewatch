# Playbook: Flutter-Release-Pipeline mit Codemagic, AdMob und RevenueCat

Wiederverwendbare Anleitung, um eine Flutter-App **ohne eigenen Mac** signiert nach **TestFlight**
und **Google Play „Interner Test“** zu bringen. Dazu kommen **Google AdMob** (Banner mit
DSGVO-Einwilligung), **RevenueCat** (In-App-Kauf) und **Google Sign-In**.

Entstanden beim Projekt RevenueWatch (Dezember 2026). Beispielwerte stammen von dort. Für ein
neues Projekt die Platzhalter ersetzen:

| Platzhalter | Bedeutung | Beispiel RevenueWatch |
|---|---|---|
| `<PAKET>` | Android-Paketname = iOS-Bundle-ID | `org.smartdeer.revenuewatch` |
| `<APP>` | Kurzname für Gruppen und Identitäten | `revenuewatch` |
| `<ASC_KEY_NAME>` | Name des App-Store-Connect-API-Keys in Codemagic | `SmartDeer GmbH` |
| `<FLUTTER_VERSION>` | lokal genutzte Flutter-Version | `3.47.8` |
| `<PRODUKT_ID>` | ID des In-App-Kaufs | `revenuewatch_premium` |
| `<ENTITLEMENT>` | RevenueCat-Entitlement | `premium` |

Konkrete Werte und Namen dieses Projekts: `app/docs/SETUP.md`, Abschnitt „Release über Codemagic“.
Ergebnisse der ersten Läufe: `app/docs/VERIFICATION.md`.

---

## 1. Gesamtbild

```mermaid
flowchart LR
    subgraph Lokal["Lokaler Rechner (WSL/Windows, kein Mac)"]
        DEV["Entwickler"] -->|"./do release ios / android / all"| DO["do-Skript"]
        ENV[".secrets/codemagic.env<br/>CM_API_TOKEN, CM_APP_ID"] --> DO
    end

    DO -->|"git-Abgleich: main == origin/main"| GH[("GitHub<br/>Branch main")]
    DO -->|"REST API v3: Build starten,<br/>Status abfragen"| CM["Codemagic"]

    subgraph CM_BOX["Codemagic (mac_mini_m2)"]
        CM --> CLONE["Repo klonen"]
        CLONE --> CFG["Konfig prüfen und schreiben<br/>(APP_CONFIG_JSON)"]
        CFG --> BUILD["flutter build appbundle / ipa"]
        BUILD --> ART["Artefakte sammeln"]
        ART --> PUB["Publishing"]
    end

    GH --> CLONE
    VG[["Variablengruppe<br/>APP_CONFIG_JSON<br/>GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS"]] --> CFG
    SIG[["Code-Signing-Identitäten<br/>Keystore, Zertifikat, Profil"]] --> BUILD
    INT[["Integration<br/>App-Store-Connect-API-Key"]] --> BUILD

    PUB -->|"AAB"| PLAY["Google Play<br/>Track internal"]
    PUB -->|"IPA"| ASC["App Store Connect<br/>TestFlight"]
```

Grundsätze:

- **Nur manuell starten.** `codemagic.yaml` hat keine `triggering`-Sektion, ein Push löst also
  nichts aus. Gestartet wird ausschließlich mit `./do release`.
- **Codemagic baut immer den gepushten Stand von `main`**, nie lokale Dateien. Deshalb prüft das
  Skript vor dem Start, ob lokal und GitHub übereinstimmen.
- **Keine Geheimnisse im Repo.** Alle App-Schlüssel liegen als eine JSON-Variable in Codemagic.
  Ein Prüfskript validiert sie im Build und gibt nur Schlüsselnamen aus, nie Werte.
- **Build-Nummer automatisch:** höchste im Store vergebene + 1. Versionsname aus `pubspec.yaml`.

---

## 2. Reihenfolge der Einrichtung

Einige Schritte hängen voneinander ab, zum Beispiel der SHA-1 von Play App Signing, den es erst
nach dem ersten Upload gibt. Diese Reihenfolge hat sich bewährt:

```mermaid
flowchart TD
    A["A. Repo vorbereiten<br/>Gradle-Signatur, Info.plist,<br/>Konfig-Skript, codemagic.yaml, do release"] --> B1
    B1["B1. Upload-Keystore erzeugen<br/>und sichern"] --> B2["B2. Erster AAB-Upload manuell<br/>Interner Test, Release einführen"]
    B2 --> B3["B3. SHA-1 aller App-Signaturschlüssel<br/>als Android-OAuth-Clients"]
    B2 --> B4["B4. Play-Service-Account<br/>für Codemagic-Upload"]
    C1["C1. App in App Store Connect anlegen<br/>Apple-ID = APP_STORE_ID"] --> C2["C2. ASC-API-Key (App Manager)"]
    C2 --> C3["C3. Key als Integration in Codemagic"]
    C3 --> C4["C4. Distribution-Zertifikat<br/>und App-Store-Profil"]
    B1 --> D2["D2. Keystore als Signing-Identität"]
    D1["D1. Codemagic-App<br/>mit GitHub-Repo"] --> D3["D3. Variablengruppe"]
    E["E. AdMob-Apps und Banner<br/>DSGVO-Mitteilung je App"] --> D3
    F["F. RevenueCat-Projekt<br/>SDK-Keys"] --> D3
    B4 --> D3
    C1 --> D3
    D3 --> G["G. API-Token lokal<br/>.secrets/codemagic.env"]
    C4 --> R
    D2 --> R
    G --> R(["./do release all"])
    R --> P["Produkte in Stores und RevenueCat<br/>dann Kauftest"]
```

Zeitbedarf beim ersten Mal: etwa ein Tag, plus Wartezeiten bei Google und Apple (OAuth-Clients,
RevenueCat-Zugangsdaten, Verarbeitung in TestFlight).

---

## 3. Teil A – Repo vorbereiten

### A1. Android-Signatur in `android/app/build.gradle.kts`

Reihenfolge der Quellen für den Upload-Schlüssel:

1. **Codemagic-Variablen** `CM_KEYSTORE_PATH`, `CM_KEYSTORE_PASSWORD`, `CM_KEY_ALIAS`,
   `CM_KEY_PASSWORD`. Codemagic setzt sie, wenn im Workflow `android_signing` angegeben ist.
2. **Lokal** `app/.secrets/upload.properties`, für `./do bundle`.
3. Sonst der **Debug-Schlüssel**, nur für Emulator und Tests.

Wichtig ist eine **Sperre in CI**: Ist `CI=true` gesetzt (Codemagic tut das) und kein
Upload-Schlüssel vorhanden, bricht ein `bundle…Release`/`assemble…Release` mit einer
`GradleException` ab. Ohne diese Sperre landet still ein mit dem Debug-Schlüssel signiertes Paket
im Build, und Play lehnt es erst beim Upload ab.

```kotlin
fun uploadSigning(): UploadSigning? {
    val cmNames = listOf("CM_KEYSTORE_PATH", "CM_KEYSTORE_PASSWORD", "CM_KEY_ALIAS", "CM_KEY_PASSWORD")
    val cm = cmNames.associateWith { System.getenv(it) }
    if (!cm["CM_KEYSTORE_PATH"].isNullOrBlank()) {
        val missing = cmNames.filter { cm[it].isNullOrBlank() }
        if (missing.isNotEmpty()) throw GradleException("Codemagic-Signatur unvollständig, es fehlen $missing")
        // … UploadSigning aus den CM-Variablen
    }
    // … sonst .secrets/upload.properties, sonst null
}

// in android { … }:
if (upload == null && System.getenv("CI") == "true") {
    gradle.taskGraph.whenReady {
        // bundle*/assemble* *Release im Graph → GradleException("Kein Upload-Schlüssel in CI …")
    }
}
```

Die AdMob-App-ID kommt über einen Manifest-Platzhalter ins Manifest. Gradle liest sie aus
`.secrets/app.json`, dieselbe Datei wie für `--dart-define-from-file`:

```kotlin
manifestPlaceholders["admobAppId"] = admobAppId()   // ADMOB_APP_ID_ANDROID
```

```xml
<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="${admobAppId}" />
```

### A2. iOS: `Info.plist` und xcconfig

- `ITSAppUsesNonExemptEncryption` = `false` (sofern die App nur Standard-HTTPS nutzt). Ohne diesen
  Eintrag fragt App Store Connect bei **jedem** Build nach der Exportkonformität, und der Build
  hängt in TestFlight.
- `GADApplicationIdentifier` = `$(ADMOB_APP_ID)`.
- `CFBundleURLSchemes` enthält `$(GOOGLE_REVERSED_CLIENT_ID)` für Google Sign-In.
- `NSUserTrackingUsageDescription` und `SKAdNetworkItems` für AdMob.
- `ios/Flutter/Release.xcconfig` enthält Platzhalter (Google-Test-App-ID) und am Ende
  `#include? "Local.xcconfig"`. Die nicht eingecheckte `Local.xcconfig` schreibt lokal der
  Entwickler und in Codemagic das Konfig-Skript.

### A3. Konfig-Prüfskript `tool/ci/write_release_config.py`

Erster Build-Schritt in beiden Workflows. Es liest die Umgebungsvariable `APP_CONFIG_JSON` und
**prüft je Plattform**:

- dass alle Pflichtschlüssel vorhanden sind,
- das Format: Client-IDs `\d+-[a-z0-9]+\.apps\.googleusercontent\.com`, AdMob-App-ID
  `ca-app-pub-<16>~<10>`, Banner `ca-app-pub-<16>/<10>`, RevenueCat `goog_`/`appl_`, URLs
  `https://`, `APP_STORE_ID` numerisch,
- dass **keine Google-Test-IDs** verwendet werden (Publisher `3940256099942544`),
- dass **keine Debug-Schalter** gesetzt sind (`UMP_DEBUG_EEA`, `UMP_TEST_DEVICE`).

Danach schreibt es `.secrets/app.json` (mit `umask 077`) und setzt `APP_VERSION` aus
`pubspec.yaml`. Für iOS schreibt es zusätzlich `ios/Flutter/Local.xcconfig` mit
`GOOGLE_REVERSED_CLIENT_ID` (aus der iOS-Client-ID umgedreht) und `ADMOB_APP_ID`.

**Regeln:** Ausgaben nennen nur Schlüsselnamen. Bei einem JSON-Fehler nur Zeile und Spalte
ausgeben. Bei einem Fehler nichts schreiben und mit Exit 1 enden. Die Funktion
`validate(config, platform)` lässt sich importieren, damit man eine lokale Release-Datei **vor**
dem Kopieren nach Codemagic prüfen kann:

```bash
cd app && python3 - <<'EOF'
import json, sys
sys.path.insert(0, 'tool/ci')
from write_release_config import validate
cfg = json.load(open('.secrets/app.release.json'))
for p in ("android", "ios"):
    print(p, validate(cfg, p) or "OK")
EOF
```

### A4. `codemagic.yaml` (Repo-Wurzel)

```yaml
workflows:
  android-release:
    name: Android Release (Play Interner Test)
    instance_type: mac_mini_m2          # linux_x2 nur mit aktiviertem Billing
    max_build_duration: 60
    working_directory: app              # Flutter-Projekt liegt in app/
    environment:
      groups:
        - <APP>_release                 # APP_CONFIG_JSON, GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS
      android_signing:
        - <APP>_upload                  # → CM_KEYSTORE_* im Build
      vars:
        PACKAGE_NAME: <PAKET>
      flutter: <FLUTTER_VERSION>        # NICHT stable (siehe Fallstricke)
      java: 21
    scripts:
      - name: Release-Konfiguration prüfen und schreiben
        script: python3 tool/ci/write_release_config.py android
      - name: Abhängigkeiten
        script: flutter pub get
      - name: Code generieren
        script: dart run build_runner build --delete-conflicting-outputs
      - name: App Bundle bauen
        script: |
          set -euo pipefail
          VERSION_NAME="$(sed -n 's/^version: *\([^+[:space:]]*\).*/\1/p' pubspec.yaml)"
          if LATEST="$(google-play get-latest-build-number --package-name "$PACKAGE_NAME")" \
              && [[ "$LATEST" =~ ^[0-9]+$ ]]; then :; else
            echo "WARNUNG: keine Build-Nummer aus Google Play – verwende 1"; LATEST=0
          fi
          flutter build appbundle --release \
            --build-name="$VERSION_NAME" --build-number="$((LATEST + 1))" \
            --dart-define-from-file=.secrets/app.json
    artifacts:                          # ABSOLUT über $CM_BUILD_DIR (siehe Fallstricke)
      - $CM_BUILD_DIR/app/build/app/outputs/bundle/release/*.aab
      - $CM_BUILD_DIR/app/build/app/outputs/mapping/release/mapping.txt
    publishing:
      google_play:
        credentials: $GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS
        track: internal

  ios-release:
    name: iOS Release (TestFlight)
    instance_type: mac_mini_m2
    max_build_duration: 90
    working_directory: app
    integrations:
      app_store_connect: "<ASC_KEY_NAME>"   # exakt der Name in Codemagic
    environment:
      groups:
        - <APP>_release
      ios_signing:
        distribution_type: app_store
        bundle_identifier: <PAKET>
      flutter: <FLUTTER_VERSION>
      xcode: latest
      cocoapods: default
    scripts:
      - name: Release-Konfiguration prüfen und schreiben
        script: python3 tool/ci/write_release_config.py ios
      - name: Abhängigkeiten
        script: flutter pub get
      - name: Code generieren
        script: dart run build_runner build --delete-conflicting-outputs
      - name: Signierprofile einrichten
        script: xcode-project use-profiles --export-options-plist="$HOME/export_options.plist"
      - name: IPA bauen
        script: |
          set -euo pipefail
          VERSION_NAME="$(sed -n 's/^version: *\([^+[:space:]]*\).*/\1/p' pubspec.yaml)"
          APP_STORE_ID="$(python3 -c 'import json; print(json.load(open(".secrets/app.json"))["APP_STORE_ID"])')"
          if LATEST="$(app-store-connect get-latest-testflight-build-number "$APP_STORE_ID")" \
              && [[ "$LATEST" =~ ^[0-9]+$ ]]; then :; else
            echo "WARNUNG: keine Build-Nummer aus TestFlight – verwende 1"; LATEST=0
          fi
          flutter build ipa --release \
            --build-name="$VERSION_NAME" --build-number="$((LATEST + 1))" \
            --dart-define-from-file=.secrets/app.json \
            --export-options-plist="$HOME/export_options.plist"
    artifacts:
      - $CM_BUILD_DIR/app/build/ios/ipa/*.ipa
      - $CM_BUILD_DIR/app/build/ios/archive/Runner.xcarchive/dSYMs/*.dSYM
      - /tmp/xcodebuild_logs/*.log
    publishing:
      app_store_connect:
        auth: integration
        # kein submit_to_testflight: das wäre die Beta-Review für EXTERNE Tester
```

### A5. Startskript `./do release`

Ablauf von `cmd_release` im Root-Skript `do`:

```mermaid
flowchart TD
    S(["./do release ios / android / all"]) --> L["codemagic.env laden<br/>CM_API_TOKEN, CM_APP_ID, curl, python3"]
    L -->|fehlt| X1["Abbruch: Verweis auf SETUP.md"]
    L --> B{"Branch main?"}
    B -->|nein| X2["Abbruch: git switch main"]
    B --> D{"app/ oder codemagic.yaml<br/>uncommittet?"}
    D -->|ja| X3["Abbruch: erst committen und pushen"]
    D --> F["git fetch origin main"]
    F --> C{"HEAD == origin/main?"}
    C -->|"lokal weiter"| X4["Abbruch: git push"]
    C -->|"GitHub weiter"| X5["Abbruch: git pull"]
    C -->|"auseinander"| X6["Abbruch: zusammenführen"]
    C -->|gleich| P["POST /api/v3/apps/APP_ID/builds<br/>je Workflow, Link ausgeben"]
    P --> W["alle 30 s GET /api/v3/builds/ID"]
    W --> E{"Status"}
    E -->|"leer / Netzfehler"| R["bis 10x wiederholen"] --> W
    E -->|"queued, building, publishing …"| W
    E -->|"failed, canceled, timeout, skipped"| N["✖ mit failure_message"]
    E -->|finished| A{"Artefakte vorhanden?"}
    A -->|nein| N2["✖ ohne Artefakte:<br/>nichts hochgeladen"]
    A -->|ja| OK["✔ erfolgreich"]
    N --> Z(["Exit 1"])
    N2 --> Z
    OK --> Z0(["Exit 0, wenn alle ✔"])
```

Codemagic-API, gegen echte Läufe geprüft:

| Zweck | Aufruf | Feld |
|---|---|---|
| Host | `https://codemagic.io` (nicht `api.codemagic.io`, der liefert 404) | |
| Auth | Header `x-auth-token: <CM_API_TOKEN>` | |
| Build starten | `POST /api/v3/apps/{appId}/builds` mit `{"workflow_id": "...", "branch": "main"}` | `data.id` |
| Status | `GET /api/v3/builds/{id}` | `data.status`, `data.failure_message`, `data.artifacts` |
| Schritte | `GET /api/v3/builds/{id}/actions` | `data[].id`, `name`, `status` |
| Schritt-Log | `GET /api/v3/builds/{id}/actions/{actionId}/log` | `data.text` |
| Link | `https://codemagic.io/app/{appId}/build/{id}` | |

Status-Werte: **laufend** sind `initializing`, `queued`, `waiting`, `preparing`, `fetching`,
`testing`, `building`, `publishing` und `finishing`. **Endzustand** sind `finished` (Erfolg),
`failed`, `canceled`, `timeout` und `skipped`.

### A6. `.gitignore`

`app/.secrets/` komplett ignorieren, außerdem `ios/Flutter/Local.xcconfig`. Mit
`git check-ignore -v <Datei>` prüfen.

---

## 4. Teil B – Google Play

### B1. Upload-Keystore

```bash
keytool -genkey -v -keystore app/.secrets/upload-keystore.jks -keyalg RSA -keysize 2048 \
        -validity 10000 -alias upload
```

Keystore-Datei, Alias und beide Passwörter **sofort im Passwortmanager sichern**. Codemagic gibt
einen hochgeladenen Keystore nicht wieder heraus. Ein verlorener Upload-Schlüssel lässt sich nur
über den Play-Support zurücksetzen.

### B2. Erster Upload von Hand

Google Play nimmt den **ersten** Upload einer App nicht über die API an.

1. In `pubspec.yaml` die Version auf `…+1` setzen und lokal `./do bundle` ausführen.
2. Play Console → App → **Testen und veröffentlichen → Interner Test → Neuen Release erstellen**.
3. Play App Signing aktiv lassen (Standard) und das AAB hochladen.
4. Den Release **einführen**, nicht als Entwurf liegen lassen. Sonst meldet die API später
   „Only releases with status draft may be created on draft app“.

Ab jetzt übernimmt die Pipeline, mit Build-Nummer 2.

### B3. Zertifikate und SHA-1, das wichtigste Konzept

```mermaid
flowchart LR
    subgraph Schlüssel
        DBG["Debug-Keystore<br/>~/.android/debug.keystore"]
        UPL["Upload-Schlüssel<br/>.secrets/upload-keystore.jks"]
        ASK["App-Signaturschlüssel (Google)<br/>klassisch + Post-Quanten"]
        OLD["Frühere App-Signaturschlüssel<br/>nach Schlüsselwechsel"]
    end
    DBG -->|signiert| EMU["flutter run / ./do install<br/>Emulator, lokale APK"]
    UPL -->|signiert| AAB["AAB → Upload zu Play"]
    AAB -->|"Play prüft Upload-Signatur,<br/>signiert NEU"| ASK
    ASK -->|signiert| INST["App aus dem Play Store<br/>auf dem Gerät"]
    OLD -.->|"Geräte erkennen die App<br/>teils noch hierüber"| INST

    subgraph GC["Google Cloud: OAuth-Clients Typ Android, je Paketname + EIN SHA-1"]
        C1["Client Debug"]
        C2["Client Play (klassisch)"]
        C3["Client Play (Post-Quanten)"]
        C4["Client Play (früherer Schlüssel)"]
        C5["Client Upload (optional)"]
    end
    EMU -.-> C1
    INST -.-> C2
    INST -.-> C3
    INST -.-> C4
    AAB -.-> C5
```

Google Sign-In prüft **Paketname und SHA-1 des Zertifikats, mit dem die installierte App signiert
ist**. Was aus dem Play Store kommt, hat Google mit dem **App-Signaturschlüssel** signiert, nicht
mit dem Upload-Schlüssel.

So findest du die SHA-1-Werte (Stand Dezember 2026, die Play Console wurde umgebaut):
**Play Console → App → „Mit Google Play geschützt“ → „Google Play Store-Schutz“ aufklappen →
„Play App Signing verwalten“**. Die frühere Seite „App-Integrität“ gibt es nicht mehr.

Für **jeden** dort angezeigten Schlüssel legst du in Google Cloud einen **eigenen**
Android-OAuth-Client an (je Client ist nur ein SHA-1 möglich):

- App-Signaturschlüssel, **klassisch**,
- App-Signaturschlüssel, **Post-Quanten-Kryptografie** (falls „Quantenbereit“ angezeigt wird),
- jeden Eintrag unter **„Frühere App-Signaturschlüssel“** (SHA-1 über ⋮ in der Zeile).

Den **Debug-Client nie überschreiben**, sonst geht die Anmeldung im Emulator kaputt. Alle Clients
gehören in **dasselbe Projekt** wie der Web-Client (`GOOGLE_SERVER_CLIENT_ID`); die Nummer vor
dem Bindestrich der Client-ID ist bei allen gleich. Android-Client-IDs werden nirgends
eingetragen, Google ordnet sie über Paketname und SHA-1 zu. Den SHA-1 eines lokalen Keystores
liest du so aus:

```bash
keytool -list -v -keystore <keystore> -alias <alias>          # Passwort per -storepass:env VAR
apksigner verify --print-certs app-release.apk                  # SHA-1 einer fertigen APK
```

### B4. Play-Service-Account für Codemagic

1. In Google Cloud im selben Projekt die **Google Play Android Developer API** aktivieren.
2. Unter **IAM → Dienstkonten** ein Dienstkonto anlegen, **ohne Projektrollen**. Dann unter
   **Schlüssel → JSON** einen Schlüssel erstellen und herunterladen.
3. In der Play Console unter **Nutzer und Berechtigungen → Neue Nutzer einladen** die E-Mail des
   Dienstkontos eintragen. Unter App-Berechtigungen nur diese App freigeben, mit:
   „App-Informationen ansehen“, „Releases für Test-Tracks erstellen, bearbeiten und löschen“ und
   „Apps in Test-Tracks veröffentlichen“.
4. Den JSON-Inhalt in Codemagic als `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS` hinterlegen (Secure),
   danach die Datei löschen.

Für RevenueCat ein **eigenes** Dienstkonto anlegen, siehe Teil F. Getrennte Schlüssel trennen die
Rechte: Release-Upload auf der einen Seite, Finanzdaten auf der anderen.

---

## 5. Teil C – Apple / App Store Connect

1. **App anlegen:** App Store Connect → Apps → + mit Bundle-ID `<PAKET>`. Die **Apple-ID** unter
   App-Informationen ist eine reine Zahl. Sie wird `APP_STORE_ID` und dient für die Build-Nummer
   aus TestFlight.
2. **API-Key:** Öffne **Benutzer und Zugriff → Integrationen → App Store Connect API →
   Team-Schlüssel** und lege einen Schlüssel mit der Rolle **App Manager** an. Notiere Issuer-ID
   und Key-ID. Die `.p8`-Datei kannst du **nur einmal** herunterladen, also sofort sichern.
3. **In Codemagic:** Öffne **Team settings → Integrations → Developer Portal → Key hinzufügen**.
   Der dort vergebene **Name** muss exakt dem Wert von `integrations.app_store_connect` in
   `codemagic.yaml` entsprechen.
4. **Zertifikat ohne Mac:** Öffne in Codemagic **Code signing identities → iOS certificates** und
   lass ein **Apple Distribution**-Zertifikat über den API-Key erzeugen. Das `.p12` zusätzlich
   herunterladen und im Passwortmanager sichern.
5. **Profil:** Leg im Apple-Developer-Portal ein **App Store**-Profil für `<PAKET>` mit diesem
   Zertifikat an (oder lass es in Codemagic erzeugen) und hol es in Codemagic unter
   **iOS provisioning profiles** ab. `ios_signing` wählt Zertifikat und Profil anhand von
   `distribution_type` und Bundle-ID.
6. **Vereinbarung für kostenpflichtige Apps:** Unter **Business** muss sie den Status **Aktiv**
   haben, mit Bank- und Steuerdaten. Ohne sie liefert StoreKit keine Produkte, auch nicht in
   TestFlight.
7. **TestFlight:** Füge dich einer **internen** Testgruppe hinzu. Interne Tester bekommen Builds
   ohne Beta-Review.

---

## 6. Teil D – Codemagic

1. **App anlegen:** Add application → GitHub-Repo wählen, Konfiguration über `codemagic.yaml`.
2. **Keystore:** Öffne **Team settings → codemagic.yaml settings → Code signing identities →
   Android keystores**. Lade den Keystore hoch, trag Passwort, Alias und Key-Passwort ein und gib
   als Reference name `<APP>_upload` an.
3. **Variablengruppe:** Unter App → **Environment variables** fügst du jede Variable einzeln
   hinzu. Den Gruppennamen `<APP>_release` tippst du im Feld „Select group“ neu ein, dadurch wird
   die Gruppe angelegt. Beide Variablen kommen als **Secret**:
   - `APP_CONFIG_JSON` mit dem vollständigen JSON (Abschnitt 9),
   - `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS` mit dem JSON aus B4.
4. **Secret ändern:** Ein Secret lässt sich nicht bearbeiten. Lösche es mit dem Papierkorb und leg
   es mit gleichem Namen und gleicher Gruppe neu an.
5. **API-Token:** Kopiere es unter Account settings → API token. Die App-ID steht in der Adresse
   (`https://codemagic.io/app/<App-ID>/…`). Beides kommt nach `app/.secrets/codemagic.env`:
   ```
   CM_API_TOKEN=<Token>
   CM_APP_ID=<App-ID>
   ```

**Kosten im Gratis-Plan:** 250 macOS-M2-Minuten pro Monat und **ein** gleichzeitiger Build.
Die Codemagic-API liefert kein Minuten-Guthaben. Den Verbrauch kann man aber aus
`GET /api/v3/teams/{team_id}/builds` schätzen (`team_id` aus `GET /api/v3/apps/{app_id}`, Dauer
`started_at` → `finished_at`, je Build aufgerundet, nur `instance_type` `mac_mini_m2`). Das macht
`./do check-credits`. `…/analytics/summary` antwortet für persönliche Konten mit 403.
Richtwerte: Android etwa 13 Minuten, iOS etwa 8–11 Minuten, ein Lauf, der in der
Konfigurationsprüfung abbricht, etwa 3 Minuten. `./do release all` läuft daher nacheinander,
zusammen etwa 27 Minuten.

---

## 7. Teil E – Google AdMob

```mermaid
flowchart TD
    subgraph AdMob["AdMob-Konto"]
        AA["App Android<br/>App-ID ca-app-pub-X~A"] --> BA["Banner Android<br/>ca-app-pub-X/B"]
        AI["App iOS<br/>App-ID ca-app-pub-X~C"] --> BI["Banner iOS<br/>ca-app-pub-X/D"]
        MSG["Datenschutz und Mitteilungen:<br/>DSGVO-Mitteilung"]
        MSG -->|"muss JEDER App<br/>zugeordnet sein"| AA
        MSG -->|"muss JEDER App<br/>zugeordnet sein"| AI
    end
    AA -->|ADMOB_APP_ID_ANDROID| MAN["AndroidManifest<br/>Manifest-Platzhalter"]
    AI -->|"ADMOB_APP_ID_IOS → Local.xcconfig"| PL["Info.plist<br/>GADApplicationIdentifier"]
    BA -->|ADMOB_BANNER_ANDROID| DART["Dart: String.fromEnvironment"]
    BI -->|ADMOB_BANNER_IOS| DART

    subgraph Laufzeit["Ablauf in der App"]
        U1["UMP: requestConsentInfoUpdate"] --> U2["Einwilligungsdialog (EU)"]
        U2 --> U3{"canRequestAds?"}
        U3 -->|nein| NO["kein Banner, kein Fehler"]
        U3 -->|ja| INIT["MobileAds.initialize"] --> LOAD["BannerAd.load"]
        LOAD --> FILL{"AdMob liefert?"}
        FILL -->|"App 'Überprüfung nötig'"| EMPTY["leerer Banner"]
        FILL -->|ja| SHOW["Banner sichtbar"]
    end
```

Schritte:

1. **Je Plattform eine App** in AdMob anlegen. Die Frage „Ist die App veröffentlicht?“ mit **Nein**
   beantworten, damit geht es schon vor dem Store-Eintrag.
2. **Je App einen Anzeigenblock vom Typ „Banner“**, Standardeinstellungen. „Erweiterte native
   Anzeigen“ funktionieren nur, wenn die App `NativeAd` mit eigenem Layout umsetzt. Eine
   Native-ID in einer `BannerAd` zeigt einfach nichts an.
3. **Ein Banner für alle Seiten** reicht. Mehrere Anzeigenblöcke bringen nur getrennte
   Statistiken, keine Mehreinnahmen.
4. **App-ID** (`~`) und **Anzeigenblock-ID** (`/`) nicht verwechseln.
5. Unter **Datenschutz und Mitteilungen → Europäische Vorschriften (DSGVO)** eine Mitteilung
   erstellen, **beiden Apps zuordnen** und veröffentlichen.
6. Nach der Store-Veröffentlichung die App in AdMob mit dem Store **verknüpfen**. Erst dann prüft
   AdMob sie („App-Bereitschaft“) und liefert voll aus. Danach `app-ads.txt` auf der Website
   veröffentlichen.

Für Tests ohne echte Anzeigen gibt es die Google-Test-IDs (Publisher `3940256099942544`). Das
Konfig-Skript lässt sie in einem Release **nicht** zu.

---

## 8. Teil F – RevenueCat

```mermaid
flowchart TD
    subgraph RC["RevenueCat-Projekt (eins pro Produkt, NICHT pro Plattform)"]
        PA["App: Play Store<br/>SDK-Key goog_…"]
        IA["App: App Store<br/>SDK-Key appl_…"]
        PP["Produkt PRODUKT_ID<br/>(Play)"]
        IP["Produkt PRODUKT_ID<br/>(App Store)"]
        ENT["Entitlement ENTITLEMENT"]
        PA --- PP
        IA --- IP
        PP --> ENT
        IP --> ENT
    end
    SA["Eigener Service Account<br/>JSON-Schlüssel"] -->|"Kauf-Validierung"| PA
    IAP["In-App-Purchase-Key<br/>(.p8, kontoweit)"] -->|"Kauf-Validierung"| IA
    PUBSUB["Pub/Sub-Topic"] -->|"Echtzeit-Benachrichtigungen"| PA
    PC["Play Console:<br/>Einmalprodukt PRODUKT_ID"] -.->|Import| PP
    ASCP["App Store Connect:<br/>Nicht verbrauchbar PRODUKT_ID"] -.->|Import| IP
    PA -->|RC_SDK_KEY_ANDROID| APP["App: Purchases.configure"]
    IA -->|RC_SDK_KEY_IOS| APP
```

### F1. Projekt und Apps
- **Ein Projekt pro Produkt**, darin je eine App pro Store. Eine neue App gehört nicht in das
  Projekt einer anderen App, sonst vermischen sich Kunden, Umsätze und Entitlements.
- Die SDK-Keys stehen sofort unter **API keys** bereit, die App muss dafür nicht im Store sein.

### F2. Service Account für Play (eigener, nicht der von Codemagic)
1. In Google Cloud die **Google Play Android Developer API** und die **Google Play Developer
   Reporting API** aktivieren.
2. Ein Dienstkonto `revenuecat` anlegen mit den Rollen **Pub/Sub-Administrator** und
   **Monitoring-Betrachter**. „Pub/Sub-Bearbeiter“ reicht **nicht**, siehe Fallstricke.
3. Einen JSON-Schlüssel erzeugen.
4. Das Dienstkonto in der Play Console einladen, mit App-Berechtigung für die App und diesen
   Rechten: „App-Informationen ansehen und Bulk-Berichte herunterladen“, „Finanzdaten,
   Bestellungen und Antworten auf Kündigungsumfragen ansehen“ und „Bestellungen und Abos
   verwalten“.
5. Das JSON in RevenueCat bei der Play-Store-App hochladen. RevenueCat meldet es oft
   **bis zu 36 Stunden** lang als ungültig, das ist normal.
6. Unter **Google developer notifications → Connect to Google** legt RevenueCat ein Topic an. Den
   Topic-Namen trägst du in der Play Console unter **Monetarisierung einrichten →
   Echtzeit-Entwicklerbenachrichtigungen** ein und schickst eine Testbenachrichtigung.

### F3. App Store
- Der **In-App-Purchase-Key** gilt kontoweit. Ein vorhandener Key aus einem anderen Projekt lässt
  sich in RevenueCat direkt auswählen.

### F4. Produkte und Entitlement
1. **Play Console:** Unter Monetarisieren → Produkte → Einmalprodukte `<PRODUKT_ID>` anlegen und
   **aktivieren**. Unter Einstellungen → Lizenztests das eigene Konto eintragen, dann sind
   Testkäufe kostenlos.
2. **App Store Connect:** Unter In-App-Käufe einen Kauf vom Typ **Nicht verbrauchbar** mit
   `<PRODUKT_ID>` anlegen, mit Preis, Lokalisierung und Screenshot für die Prüfung. Der Status
   „Bereit zur Einreichung“ genügt für TestFlight.
3. **RevenueCat:** Die Produkte je App per **Import Products** übernehmen statt sie abzutippen.
   Dann das Entitlement `<ENTITLEMENT>` anlegen und beide Produkte daran hängen.
4. Die App lädt das Produkt direkt per ID (`Purchases.getProducts([...])`), ein Offering ist
   dafür nicht nötig.
5. Prüfen: In RevenueCat unter **Customers** sollten anonyme Kunden (`$RCAnonymousID:…`) von den
   Testgeräten auftauchen. Dann stimmen die SDK-Keys.

---

## 9. `APP_CONFIG_JSON`

Lokal als `app/.secrets/app.release.json` pflegen und mit `validate()` prüfen (A3). Danach den
kompletten Inhalt in Codemagic einfügen.

| Schlüssel | Android | iOS | Quelle |
|---|---|---|---|
| `GOOGLE_SERVER_CLIENT_ID` | Pflicht | Pflicht | Google Cloud, Web-Client |
| `GOOGLE_IOS_CLIENT_ID` | – | Pflicht | Google Cloud, iOS-Client |
| `ADMOB_APP_ID_ANDROID` / `_IOS` | Pflicht / – | – / Pflicht | AdMob, App-Einstellungen (`~`) |
| `ADMOB_BANNER_ANDROID` / `_IOS` | Pflicht / – | – / Pflicht | AdMob, Anzeigenblock (`/`) |
| `RC_SDK_KEY_ANDROID` / `_IOS` | Pflicht / – | – / Pflicht | RevenueCat, API keys |
| `PRIVACY_URL`, `TERMS_URL` | Pflicht | Pflicht | Website (`https://`) |
| `APP_STORE_ID` | – | Pflicht | App Store Connect, Apple-ID |
| `UMP_DEBUG_EEA`, `UMP_TEST_DEVICE` | verboten | verboten | nur für Testgeräte |

```json
{
  "GOOGLE_SERVER_CLIENT_ID": "<…>.apps.googleusercontent.com",
  "GOOGLE_IOS_CLIENT_ID": "<…>.apps.googleusercontent.com",
  "ADMOB_APP_ID_ANDROID": "ca-app-pub-<…>~<…>",
  "ADMOB_APP_ID_IOS": "ca-app-pub-<…>~<…>",
  "ADMOB_BANNER_ANDROID": "ca-app-pub-<…>/<…>",
  "ADMOB_BANNER_IOS": "ca-app-pub-<…>/<…>",
  "RC_SDK_KEY_ANDROID": "goog_<…>",
  "RC_SDK_KEY_IOS": "appl_<…>",
  "PRIVACY_URL": "https://<domain>/privacy/",
  "TERMS_URL": "https://<domain>/terms/",
  "APP_STORE_ID": "<Ziffern>"
}
```

---

## 10. Release durchführen

```mermaid
sequenceDiagram
    actor Dev as Entwickler
    participant Do as ./do release
    participant GH as GitHub
    participant CM as Codemagic
    participant Store as Play / App Store Connect

    Dev->>Dev: pubspec.yaml version (bei neuer Version)
    Dev->>GH: commit + push main
    Dev->>Do: ./do release all
    Do->>GH: git fetch, HEAD == origin/main?
    Do->>CM: POST builds (ios-release, android-release)
    CM-->>Do: Build-IDs → Links
    CM->>GH: Klonen von main
    CM->>CM: Konfig prüfen (APP_CONFIG_JSON)
    CM->>Store: höchste Build-Nummer abfragen
    CM->>CM: flutter build (Nummer + 1), signieren
    CM->>Store: Upload (Track internal / TestFlight)
    loop alle 30 s
        Do->>CM: GET Status
    end
    CM-->>Do: finished + Artefakte
    Do-->>Dev: ✔ / ✖ mit Grund, Exit-Code
    Store-->>Dev: Verarbeitung, dann Test auf dem Gerät
```

Nach dem Lauf:

- **Android:** Den Tester-Link aus „Interner Test“ öffnen und die App aus Play installieren. In
  den App-Details sollte die neue Build-Nummer stehen. Bis das Update auf dem Gerät ankommt, können
  einige Minuten bis eine Stunde vergehen.
- **iOS:** Apple verarbeitet den Build 5–30 Minuten, danach erscheint er in TestFlight.
- Prüfliste auf beiden Plattformen: App-Start, Google-Anmeldung, Einwilligungsdialog, Banner,
  Kaufseite mit Preis, Testkauf.

---

## 11. Fallstricke aus dem ersten Projekt

| # | Symptom | Ursache | Lösung |
|---|---|---|---|
| 1 | `App Store Connect integration "<name>" does not exist` | Name in `codemagic.yaml` ≠ Name des Keys in Codemagic | Exakt den Namen eintragen, den der Key in Codemagic trägt (auch Leerzeichen) |
| 2 | Linux-Instanz nicht verfügbar | `linux_x2` braucht aktiviertes Billing | Beide Workflows auf `mac_mini_m2` (Gratis-Kontingent) |
| 3 | `Android Gradle Plugin version 9.1.0 is lower than Flutter's minimum 9.1.1` | `flutter: stable` auf Codemagic ist neuer als lokal | Flutter in `codemagic.yaml` **fest** auf die lokale Version setzen; AGP anheben |
| 4 | Build `finished`, aber nichts im Store; Publishing-Log: „No artifacts were found“ | `artifacts`-Muster gelten **ab `working_directory`**, nicht ab dem Clone | Absolute Pfade mit `$CM_BUILD_DIR/…`; `./do release` wertet „ohne Artefakte“ als Fehler |
| 5 | API-Aufrufe liefern 404 | Falscher Host `api.codemagic.io` | `https://codemagic.io/api/v3/…` |
| 6 | Skript stürzt beim ersten Status-Abruf ab (`JSONDecodeError`) | Codemagic liefert direkt nach dem Start teils einen leeren Body | Ungültiges JSON als leeren Wert behandeln, bis zu 10× wiederholen |
| 7 | `submit_to_testflight` verzögert Builds | Das ist die **Beta-Review** für externe Tester | Weglassen; interne Tester bekommen Builds sofort |
| 8 | Build hängt in TestFlight bei „Exportkonformität“ | `ITSAppUsesNonExemptEncryption` fehlt | `<false/>` in `Info.plist` |
| 9 | Play-API: „Only releases with status draft may be created on draft app“ | Erster Upload nicht manuell oder Release nicht eingeführt | Ersten AAB von Hand hochladen und **einführen** |
| 10 | Anleitung zu „App-Integrität“ passt nicht zur Play Console | Play Console umgebaut | „Mit Google Play geschützt → Google Play Store-Schutz → Play App Signing verwalten“ |
| 11 | Google-Anmeldung in der Play-Version: Kontoauswahl erscheint, danach still zurück, **keine Fehlermeldung** | Kein Android-OAuth-Client für das Zertifikat, mit dem das Gerät die App identifiziert. Hier fehlte der **frühere** App-Signaturschlüssel (Play hatte den Schlüssel gewechselt, „Quantenbereit“). Android meldet das als Abbruch | Für **alle** Schlüssel der Seite „App-Signatur“ (klassisch, Post-Quanten, frühere) je einen Client anlegen; danach ging es sofort |
| 12 | Anmeldung im Emulator kaputt | Debug-Client mit Play-SHA-1 überschrieben | Debug-Client nie ändern, Play-Clients **zusätzlich** anlegen |
| 13 | Unsicher, ob ein SHA-1 der richtige ist | Debug-, Upload- und App-Signaturschlüssel verwechselt | Debug ist lokal fest; Upload per `keytool`; nur die App-Signaturschlüssel zählen für Play-Installationen |
| 14 | RevenueCat: „credentials do not have permission to add Google Play as a publisher to your Pub/Sub topic“ | Rolle **Pub/Sub-Bearbeiter** darf keine Topic-IAM setzen | Rolle **Pub/Sub-Administrator**; oder `google-play-developer-notifications@system.gserviceaccount.com` selbst als Publisher am Topic eintragen |
| 15 | RevenueCat meldet Play-Zugangsdaten als ungültig | Google braucht bis zu 36 h für neue Berechtigungen | Warten; App-Auswahl und die drei Rechte in der Play Console prüfen |
| 16 | Kaufseite unter iOS leer, unter Android ok | **Tippfehler im Produkt-Identifier** in RevenueCat | Produkte per **Import Products** übernehmen; App nach Änderungen ganz neu starten |
| 17 | Kaufseite unter iOS leer trotz richtiger ID | Vereinbarung für kostenpflichtige Apps nicht aktiv oder In-App-Kauf „Fehlende Metadaten“ | Unter Business prüfen; Preis, Lokalisierung und Screenshot ergänzen |
| 18 | iOS: kein Einwilligungsdialog, kein Banner, **keine Fehlermeldung**; AdMob zeigt 0 Anfragen | DSGVO-Mitteilung in AdMob nur der Android-App zugeordnet; ohne Mitteilung ist `canRequestAds` in der EU false | Mitteilung **jeder** App zuordnen und veröffentlichen |
| 19 | iOS-Banner bleibt leer trotz Einwilligung | AdMob-App „Überprüfung nötig“; Prüfung erst nach Store-Veröffentlichung und Verknüpfung | Erwartet bis zur Veröffentlichung; Konfiguration ist durch die Build-Prüfung abgesichert |
| 20 | AdMob-Statistik zeigt 0 Anfragen direkt nach dem Test | Berichte hängen Stunden hinterher | Am nächsten Tag erneut prüfen |
| 21 | Banner zeigt nichts | Anzeigenblock „Erweiterte native Anzeige“ statt „Banner“ | Typ „Banner“ für `BannerAd` |
| 22 | `./do release all` dauert doppelt so lange, zweiter Build `queued` | Gratis-Plan: ein gleichzeitiger Build | Erwartet; Builds laufen nacheinander |
| 23 | Erster iOS-Build bekommt Nummer 1 mit WARNUNG | TestFlight hat noch keinen Build | Erwartet; ab dem zweiten Lauf Store + 1 |
| 24 | `./do release` bricht mit „Uncommittete Änderungen“ ab, obwohl nur Doku geändert ist | Geprüft wird ganz `app/` (inkl. `app/docs/`) und `codemagic.yaml` | Committen und pushen; Release = sauberer Commit |
| 25 | Codemagic-Secret lässt sich nicht ändern | Secrets sind nach dem Speichern nicht editierbar | Löschen und mit gleichem Namen und gleicher Gruppe neu anlegen |
| 26 | RevenueCat-Projekt: alle Apps in eins? | Kunden, Umsätze und Entitlements würden sich vermischen | Ein Projekt pro Produkt, darin iOS- und Android-App |
| 27 | Warnungen: Gradle < 9.5, Kotlin Gradle Plugin bei Plugins | Kommende Flutter-Versionen verschärfen die Mindestversionen | Beim nächsten Flutter-Update Gradle und Plugins anheben, dann `flutter:` in `codemagic.yaml` nachziehen |
| 28 | Wiederherstellung unmöglich | Upload-Keystore oder `.p8` verloren | Keystore, Passwörter, `.p8` und `.p12` sofort im Passwortmanager sichern |

### Diagnose der Google-Anmeldung unter Android

```mermaid
flowchart TD
    S["Anmeldung in der Play-Version schlägt fehl"] --> K{"Kontoauswahl erscheint?"}
    K -->|nein| W["Web-Client / serverClientId prüfen,<br/>Google Play-Dienste auf dem Gerät"]
    K -->|"ja, danach still zurück<br/>oder DEVELOPER_ERROR (10)"| SHA["Zertifikat passt zu keinem Android-Client"]
    SHA --> P1{"Clients für ALLE Schlüssel<br/>der Seite App-Signatur?<br/>klassisch, Post-Quanten, frühere"}
    P1 -->|nein| FIX["fehlende Clients anlegen"]
    P1 -->|ja| P2{"selbes Projekt wie Web-Client?<br/>Paketname exakt?"}
    P2 -->|nein| FIX2["im richtigen Projekt neu anlegen"]
    P2 -->|ja| ADB["Handy per USB: apksigner auf installierte APK,<br/>logcat beim Anmeldeversuch"]
    W --> T{"Konto Testnutzer des<br/>Consent-Screens (Testing)?"}
```

---

## 12. Checkliste für ein neues Projekt

- [ ] `build.gradle.kts`: Signatur-Reihenfolge `CM_KEYSTORE_*` → `upload.properties` → Debug, Sperre in CI
- [ ] `Info.plist`: `ITSAppUsesNonExemptEncryption`, `GADApplicationIdentifier`, URL-Schema, ATT-Text, SKAdNetwork
- [ ] `Release.xcconfig` mit `#include? "Local.xcconfig"`
- [ ] `tool/ci/write_release_config.py` mit den Pflichtschlüsseln des Projekts
- [ ] `codemagic.yaml`: feste Flutter-Version, absolute Artefaktpfade, Integrationsname, kein `triggering`
- [ ] `./do release` mit Git-Abgleich, Status-Polling und Prüfung auf Artefakte
- [ ] `.gitignore`: `app/.secrets/`, `Local.xcconfig`
- [ ] Upload-Keystore erzeugt und gesichert
- [ ] Erster AAB manuell in „Interner Test“, Release eingeführt
- [ ] Android-OAuth-Clients: Debug, **alle** App-Signaturschlüssel (klassisch, PQ, frühere), optional Upload
- [ ] Play-Service-Account für Codemagic (nur Test-Track-Rechte)
- [ ] App in App Store Connect, `APP_STORE_ID` notiert
- [ ] ASC-API-Key (App Manager) als Integration in Codemagic, Name = YAML
- [ ] Distribution-Zertifikat und App-Store-Profil in Codemagic
- [ ] Keystore als Signing-Identität in Codemagic
- [ ] AdMob: Apps (iOS und Android), Banner, DSGVO-Mitteilung **beiden** Apps zugeordnet
- [ ] RevenueCat: Projekt, zwei Apps, SDK-Keys; eigener Service Account (Pub/Sub-**Administrator**), RTDN; IAP-Key
- [ ] Vereinbarung für kostenpflichtige Apps aktiv
- [ ] `APP_CONFIG_JSON` lokal validiert, in Codemagic als Secret hinterlegt
- [ ] `app/.secrets/codemagic.env` mit Token und App-ID
- [ ] `./do release android`, dann `ios`: Installation, Anmeldung, Einwilligung, Banner prüfen
- [ ] Produkte in Play Console und App Store Connect, Import in RevenueCat, Entitlement, Testkauf
- [ ] Nach der Veröffentlichung: AdMob-Apps mit den Stores verknüpfen, `app-ads.txt`
