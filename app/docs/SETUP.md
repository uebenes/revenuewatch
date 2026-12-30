# Einrichtung für Entwicklung und Tests

## Entwicklerbefehle (`./do` im Repo-Wurzelverzeichnis)

| Befehl | Wirkung |
|---|---|
| `./do test` | Alle Unit- und Widget-Tests mit Coverage (`app/coverage/lcov.info`), Ausgabe der Zeilenabdeckung ohne generierten Code |
| `./do test --live` | Zusätzlich Live-Tests gegen echte APIs (Zugangsdaten aus `app/.secrets/live_test.json`) |
| `./do test test/domain` | Nur einen Ordner/eine Datei testen (weitere Argumente gehen an `flutter test`) |
| `./do install` | Release-APK für die Architektur des Emulators bauen und installieren, signiert mit dem Debug-Schlüssel wie bei `./do run`; App-Daten bleiben erhalten |
| `./do run` | App im Emulator starten (Debug, Hot Reload); `./do run --release` für einen Release-Lauf |
| `./do emulator reset` | Emulator schließen und kalt starten, ohne den gespeicherten Schnellstart-Zustand; hilft, wenn die App dort nur schwarz erscheint. App-Daten bleiben erhalten |
| `./do build` | Universelle Release-APK bauen → `app/build/app/outputs/flutter-apk/app-release.apk` |
| `./do bundle` | App Bundle für den Play Store bauen, signiert mit dem Upload-Schlüssel → `app/build/app/outputs/bundle/release/app-release.aab` (siehe „Play Store: Upload-Schlüssel“) |
| `./do release ios\|android\|all` | Signierte Release-Builds in Codemagic für den gepushten Stand von `main` starten → TestFlight bzw. Play „Interner Test“; zeigt die Build-Links und verfolgt den Status bis zum Ende (Exit-Code 0 nur, wenn alle Builds erfolgreich waren). Siehe „Release über Codemagic“ |

Läuft kein Emulator, startet das Skript den ersten verfügbaren (anderer per `RW_EMULATOR=<id> ./do run`).
Unter WSL wird automatisch das Windows-Flutter verwendet.

**Emulator-Speicher:** Die Debug-APK ist rund 150 MB groß. Meldet `./do run`
`INSTALL_FAILED_INSUFFICIENT_STORAGE`, im Android Studio Device Manager beim Emulator
„Edit → Advanced Settings → Internal Storage“ auf mindestens 8 GB stellen oder „Wipe Data“ ausführen.
Bis dahin funktionieren `./do install` und `./do run --release` (ca. 24 MB).

## Lokale Konfiguration (nie einchecken)

Der Ordner `app/.secrets/` ist in `.gitignore` eingetragen.

### `app/.secrets/app.json` – App-Konfiguration

```json
{
  "GOOGLE_SERVER_CLIENT_ID": "1234-abc.apps.googleusercontent.com",
  "GOOGLE_IOS_CLIENT_ID": "1234-def.apps.googleusercontent.com",
  "ADMOB_APP_ID_ANDROID": ""
}
```

- Wird von `./do run/install/build` per `--dart-define-from-file` eingebunden.
- `ADMOB_APP_ID_ANDROID` liest Gradle direkt. Das ist die AdMob-App-ID **dieser** App für ihr eigenes
  Werbebanner (AdMob → Apps → App-Einstellungen), Format `ca-app-pub-<16 Ziffern>~<10 Ziffern>`, also
  **nicht** die RevenueCat-App-ID (`app…`). Leer oder ungültig: Googles offizielle **Test**-App-ID
  (nur Testanzeigen); bei ungültigem Wert warnt Gradle. Für die Entwicklung leer lassen.
- Enthält keine Geheimnisse (Client-IDs sind öffentlich), aber kontobezogene Werte.

Optionale Schlüssel in derselben Datei (fehlt ein Wert, wird der zugehörige Eintrag nicht angezeigt).
Die Rechtstexte liegen auf der Projekt-Website (`website/`, Deutsch auf `revenuewatch.smartdeer.de`,
alle anderen Sprachen auf `revenuewatch.smartdeer.org`); dort verlinkt jede Seite die übrigen Sprachen.
In App Store Connect und der Play Console gehören dieselben Adressen in „Datenschutzrichtlinie“ und
als Entwickler-/Marketing-Website `https://revenuewatch.smartdeer.org/`.

| Schlüssel | Wirkung |
|---|---|
| `PRIVACY_URL` | Link „Datenschutzerklärung“ in Onboarding und Einstellungen (`app-store-release` 2.1). Wert: `https://revenuewatch.smartdeer.org/privacy/` |
| `TERMS_URL` | Link „Nutzungsbedingungen“ in Onboarding und Einstellungen. Wert: `https://revenuewatch.smartdeer.org/terms/` |
| `SUPPORT_EMAIL` | Eintrag „Feedback senden“ (vorbereitete Mail mit Version, Plattform, Sprache) |
| `APP_STORE_ID` | numerische App-Store-ID; nötig, damit „App bewerten“ unter iOS die Store-Seite öffnet |
| `APP_VERSION` | angezeigte Version (sonst `1.0.0`) |
| `RC_SDK_KEY_ANDROID` / `RC_SDK_KEY_IOS` | öffentliche SDK-Keys (`goog_…`/`appl_…`) des **RevenueWatch-eigenen** RevenueCat-Projekts für den Premium-Kauf (`app-store-release` 1.5). Fehlen sie, ist „Werbung entfernen“ ausgeblendet. Nicht mit dem Secret Key aus der Nutzerverbindung verwechseln. |
| `ADMOB_BANNER_ANDROID` / `ADMOB_BANNER_IOS` | Banner-Ad-Unit-IDs dieser App. Debug-Builds nutzen immer Googles Test-Units. Release-Builds ohne Wert zeigen keine Werbung und fragen keine Einwilligung ab. |
| `UMP_DEBUG_EEA` | `true`: Einwilligungsformular wie im EWR erzwingen (nur Testgeräte) |
| `UMP_TEST_DEVICE` | Testgeräte-Hash für UMP (steht beim ersten Start im Log) |

### `app/.secrets/live_test.json` – nur für Live-Tests

```json
{
  "RC_API_KEY": "sk_…",
  "RC_API_KEY_2": "sk_…",
  "RC_PROJECT_ID": ""
}
```

- Hier den RevenueCat-Secret-Key (API v2, nur Lesen) für Tests eintragen. `RC_PROJECT_ID` darf leer
  bleiben, wenn der Key nur ein Projekt sieht.
- `RC_API_KEY_2` (optional): Key eines **zweiten** Projekts für die Prüfungen mit mehreren Projekten;
  fehlt er, werden diese übersprungen. Das Projekt darf leer sein (noch keine Käufe).
- Die Datei wird **nur** von den Live-Tests gelesen und nie in eine App-Version eingebaut.
- In der App selbst wird der Key über „Einstellungen → RevenueCat verbinden“ eingegeben und landet nur
  im sicheren Speicher des Geräts.

### iOS: `app/ios/Flutter/Local.xcconfig`

```
GOOGLE_REVERSED_CLIENT_ID = com.googleusercontent.apps.1234-def
ADMOB_APP_ID = ca-app-pub-…~…
```

`GOOGLE_REVERSED_CLIENT_ID` ist die iOS-Client-ID in umgekehrter Schreibweise (URL-Schema für die
Google-Anmeldung). Ohne Datei gelten Platzhalter bzw. die AdMob-Test-App-ID.

## Play Store: Upload-Schlüssel

Play verlangt signierte App Bundles. Mit **Play App Signing** signiert Google die ausgelieferte App
mit dem eigenen App-Signaturschlüssel; wir signieren nur den Upload mit einem **Upload-Schlüssel**.
Ohne `app/.secrets/upload.properties` signiert Gradle Release-Builds mit dem Debug-Schlüssel
(reicht für den Emulator, Play lehnt das ab), und `./do bundle` bricht ab.

1. Schlüssel einmalig anlegen (unter WSL das `keytool.exe` eines Windows-JDK verwenden):
   ```
   cd app/.secrets
   keytool -genkeypair -v -keystore upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 \
     -validity 10000 -alias upload
   ```
2. `app/.secrets/upload.properties` anlegen (`storeFile` relativ zu `app/.secrets/`):
   ```
   storeFile=upload-keystore.jks
   storePassword=<Passwort>
   keyAlias=upload
   keyPassword=<Passwort>
   ```
3. **Keystore und Passwörter sicher sichern** (Passwortmanager). Bei Verlust kann der
   Upload-Schlüssel nur über den Play-Support zurückgesetzt werden.
4. Nur für lokale Uploads: vorher den Build-Code in `app/pubspec.yaml` erhöhen (`version: 1.0.0+2`,
   Zahl nach dem `+`), dann `./do bundle`. Releases über Codemagic vergeben die Build-Nummer selbst
   (siehe „Release über Codemagic“).
5. In der Play Console App anlegen, Play App Signing aktivieren (Standard) und das AAB in
   „Interner Test“ hochladen.
6. Danach für die Play-Version einen weiteren Android-OAuth-Client anlegen – sonst schlägt die
   Google-Anmeldung in der App aus Play fehl (Ablauf siehe „Google Cloud für die AdMob-Verbindung“,
   Punkt 4, „Play-Version“).

## Release über Codemagic

Release-Builds für iOS und Android baut, signiert und lädt [Codemagic](https://codemagic.io) hoch
(kein Mac nötig). Die Workflows stehen in `codemagic.yaml` in der Repo-Wurzel; gestartet wird nur
manuell mit `./do release ios|android|all`, und zwar immer der gepushte Stand von `main`. Die
GitHub-Actions-CI bleibt für Analyse, Tests und Debug-Builds zuständig.

- **Versionsname** aus `app/pubspec.yaml` (Teil vor dem `+`). Für eine neue Version dort z. B.
  `version: 1.1.0+1` setzen, committen, pushen.
- **Build-Nummer** je Plattform: höchste im Store vergebene (TestFlight bzw. alle Play-Tracks) + 1.
  Die Zahl nach dem `+` in `pubspec.yaml` spielt dafür keine Rolle; es wird nichts zurückcommittet.
- **Ziel:** iOS → TestFlight (für interne Tester nach Apples Verarbeitung, ohne Beta-Review),
  Android → Play-Track „Interner Test“.
- **Maschine:** beide Workflows auf `mac_mini_m2` (Gratis-Kontingent: 250 macOS-Minuten pro Monat;
  iOS ca. 15–25, Android ca. 10 Minuten). Linux-Instanzen gibt es nur mit aktiviertem Billing.
  Restminuten im laufenden Monat: `./do check-credits` (Schätzung aus der Build-Liste, je Build
  aufgerundet; Codemagic hat dafür keinen API-Endpunkt, maßgeblich bleibt die Abrechnung dort).
- **Flutter-Version:** fest `3.47.8` (wie lokal), nicht `stable` – sonst baut Codemagic mit einer
  neueren Version als lokal getestet. Bei einem lokalen Flutter-Update beide `flutter:`-Einträge in
  `codemagic.yaml` mitziehen.

### Namen, die `codemagic.yaml` erwartet

| Name | Art (in Codemagic) | Inhalt |
|---|---|---|
| `android-release`, `ios-release` | Workflows (aus `codemagic.yaml`) | werden von `./do release` gestartet |
| `revenuewatch_release` | Variablengruppe der App (alle Werte „Secure“) | `APP_CONFIG_JSON`, `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS` |
| `revenuewatch_upload` | Code signing identity → Android keystore (Reference name) | Upload-Keystore mit Passwörtern und Alias |
| `SmartDeer GmbH` | Team-Integration → App Store Connect (Developer Portal) | App-Store-Connect-API-Key |
| `app_store` / `org.smartdeer.revenuewatch` | Code signing identities → iOS-Zertifikat und -Profil | Apple-Distribution-Zertifikat, App-Store-Profil |

Lokal dazu `app/.secrets/codemagic.env` mit `CM_API_TOKEN` und `CM_APP_ID` (Schritt 8).

### Einmalige Einrichtung

1. **Upload-Keystore** wie unter „Play Store: Upload-Schlüssel“ (Schritte 1–3) erzeugen und
   `app/.secrets/upload.properties` anlegen. Keystore-Datei, Alias und beide Passwörter im
   Passwortmanager sichern: Codemagic gibt einen hochgeladenen Keystore nicht wieder heraus, und
   ein verlorener Upload-Schlüssel lässt sich nur über den Play-Support zurücksetzen.
2. **Erster Play-Upload (manuell)** – Google Play nimmt den ersten Upload einer App nicht über die
   API an:
   - `version` in `app/pubspec.yaml` steht auf `…+1`; `./do bundle` bauen.
   - Play Console → App → „Testen und veröffentlichen → Interner Test“ → neuen Release erstellen,
     Play App Signing aktiv lassen (Standard), AAB hochladen, Release **einführen** (nicht als
     Entwurf liegen lassen).
   - Für die Play-Version einen weiteren Android-OAuth-Client mit dem SHA-1 des
     App-Signaturschlüssels anlegen (siehe „Google Cloud für die AdMob-Verbindung“, Punkt 4,
     „Play-Version“). Sonst schlägt die Google-Anmeldung in der App aus Play fehl.
   - Ab jetzt übernimmt die Pipeline (Build-Nummer ab 2).
3. **Play-Service-Konto** für den Upload:
   - Google Cloud (dasselbe Projekt wie die AdMob-Verbindung): „Google Play Android Developer API“
     aktivieren; IAM → Dienstkonten → Dienstkonto anlegen (ohne Projektrollen) → Schlüssel →
     JSON-Schlüssel erstellen und herunterladen.
   - Play Console → „Nutzer und Berechtigungen“ → neue Nutzer einladen → E-Mail-Adresse des
     Dienstkontos; unter App-Berechtigungen nur diese App mit „App-Informationen ansehen“,
     „Releases für Test-Tracks erstellen, bearbeiten und löschen“ und „Apps in Test-Tracks
     veröffentlichen“.
   - Den Inhalt der JSON-Datei als `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS` hinterlegen
     (Schritt 7), danach die heruntergeladene Datei löschen.
4. **App-Store-Connect-API-Key** (Team-Key):
   - App Store Connect → „Benutzer und Zugriff“ → „Integrationen“ → „App Store Connect API“ →
     Team-Schlüssel erzeugen, Rolle **App Manager**. Issuer-ID und Key-ID notieren, die `.p8`-Datei
     herunterladen (geht nur einmal).
   - Codemagic → Team settings → Integrations → Developer Portal → Key hinzufügen; als Namen
     **`SmartDeer GmbH`** vergeben, Issuer-ID, Key-ID und `.p8` eintragen.
5. **iOS-Zertifikat und -Profil** (ohne Mac, über den API-Key):
   - Codemagic → Team settings → codemagic.yaml settings → Code signing identities →
     iOS certificates → Zertifikat vom Typ **Apple Distribution** über den Key `SmartDeer GmbH`
     erzeugen lassen. Codemagic bewahrt den privaten Schlüssel auf; er lässt sich dort als `.p12`
     herunterladen – zusätzlich im Passwortmanager sichern.
   - Im Apple-Developer-Portal (Browser) unter „Profiles“ ein **App Store**-Profil für die Bundle-ID
     `org.smartdeer.revenuewatch` mit diesem Zertifikat anlegen (oder in Codemagic erzeugen lassen),
     dann in Codemagic unter iOS provisioning profiles abrufen bzw. hochladen. `ios_signing` in
     `codemagic.yaml` wählt Zertifikat und Profil anhand von `app_store` und der Bundle-ID.
6. **Keystore als Code-Signing-Identität:** Codemagic → Team settings → codemagic.yaml settings →
   Code signing identities → Android keystores → Keystore aus Schritt 1 hochladen, Passwort, Alias
   und Key-Passwort eintragen, Reference name **`revenuewatch_upload`**. Im Build stehen die Werte
   dann als `CM_KEYSTORE_PATH`, `CM_KEYSTORE_PASSWORD`, `CM_KEY_ALIAS`, `CM_KEY_PASSWORD` bereit;
   `app/android/app/build.gradle.kts` bevorzugt sie vor `upload.properties`. Fehlen sie in CI
   (`CI=true`), bricht der Release-Build ab, statt mit dem Debug-Schlüssel zu signieren.
7. **Codemagic-App und Variablengruppe:**
   - Codemagic → Add application → GitHub-Repo wählen, Konfiguration über `codemagic.yaml`.
     `codemagic.yaml` hat keine `triggering`-Sektion, daher lösen Pushes keine Builds aus.
   - App → Environment variables → Gruppe **`revenuewatch_release`** mit zwei Variablen, beide
     als **Secure** markiert:
     - `APP_CONFIG_JSON`: vollständiger Inhalt der Release-`app.json` (Schlüssel siehe unten),
     - `GOOGLE_PLAY_SERVICE_ACCOUNT_CREDENTIALS`: Inhalt des JSON-Schlüssels aus Schritt 3.
8. **Lokales API-Token für `./do release`:**
   - Codemagic → Account settings → API token kopieren.
   - App-ID aus der Adresse der App in Codemagic ablesen (`https://codemagic.io/app/<App-ID>/…`).
   - `app/.secrets/codemagic.env` anlegen (nicht eingecheckt):
     ```
     CM_API_TOKEN=<Token>
     CM_APP_ID=<App-ID>
     ```

### Inhalt von `APP_CONFIG_JSON`

Dieselben Schlüssel wie die lokale `app/.secrets/app.json` (siehe „Lokale Konfiguration“), mit
Release-Werten. Der erste Build-Schritt (`app/tool/ci/write_release_config.py`) schreibt daraus
`app/.secrets/app.json` und für iOS `app/ios/Flutter/Local.xcconfig` (`GOOGLE_REVERSED_CLIENT_ID`
wird aus `GOOGLE_IOS_CLIENT_ID` abgeleitet, `ADMOB_APP_ID` aus `ADMOB_APP_ID_IOS`) und setzt
`APP_VERSION` auf den Versionsnamen aus `pubspec.yaml`. Vorher prüft er die Pflichtschlüssel der
Plattform auf Vorhandensein, Format und Google-Test-IDs; bei einem Fehler bricht der Build vor dem
Kompilieren ab und nennt nur die betroffenen Schlüssel, nie Werte.

| Schlüssel | Android | iOS | Format |
|---|---|---|---|
| `GOOGLE_SERVER_CLIENT_ID` | Pflicht | Pflicht | `<Nummer>-<id>.apps.googleusercontent.com` |
| `GOOGLE_IOS_CLIENT_ID` | – | Pflicht | `<Nummer>-<id>.apps.googleusercontent.com` |
| `ADMOB_APP_ID_ANDROID` | Pflicht | – | `ca-app-pub-<16 Ziffern>~<10 Ziffern>`, keine Test-ID |
| `ADMOB_APP_ID_IOS` (**neu**, nur Pipeline) | – | Pflicht | `ca-app-pub-<16 Ziffern>~<10 Ziffern>`, keine Test-ID |
| `ADMOB_BANNER_ANDROID` | Pflicht | – | `ca-app-pub-<16 Ziffern>/<10 Ziffern>`, keine Test-Unit |
| `ADMOB_BANNER_IOS` | – | Pflicht | `ca-app-pub-<16 Ziffern>/<10 Ziffern>`, keine Test-Unit |
| `RC_SDK_KEY_ANDROID` | Pflicht | – | `goog_…` |
| `RC_SDK_KEY_IOS` | – | Pflicht | `appl_…` |
| `PRIVACY_URL`, `TERMS_URL` | Pflicht | Pflicht | `https://…` |
| `APP_STORE_ID` | – | Pflicht | numerische Apple-ID der App (App Store Connect → App-Informationen); auch für die Build-Nummer aus TestFlight |
| `SUPPORT_EMAIL` | optional | optional | – |
| `UMP_DEBUG_EEA`, `UMP_TEST_DEVICE` | verboten | verboten | nur für Testgeräte |

Gerüst (Werte durch die echten ersetzen; Datei nur in Codemagic, nie im Repo):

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
  "PRIVACY_URL": "https://revenuewatch.smartdeer.org/privacy/",
  "TERMS_URL": "https://revenuewatch.smartdeer.org/terms/",
  "APP_STORE_ID": "<…>",
  "SUPPORT_EMAIL": "<…>"
}
```

### Release durchführen

1. Versionsname in `app/pubspec.yaml` setzen (falls neue Version), committen, auf `main` pushen.
2. `./do release all` (oder `ios` / `android`). Das Skript bricht ab, wenn ein anderer Branch
   ausgecheckt ist, App-Dateien uncommittete Änderungen haben oder `main` nicht mit `origin/main`
   übereinstimmt. Es gibt je Build den Link aus und verfolgt den Status; Strg+C beendet nur die
   Anzeige, die Builds laufen weiter.
3. Nach Erfolg: TestFlight bzw. Play „Interner Test“ prüfen (die Verarbeitung im Store kann einige
   Minuten dauern). IPA/AAB, dSYM bzw. `mapping.txt` und bei iOS die Xcode-Logs liegen als Artefakte
   auf der Build-Seite in Codemagic.

### Fehlersuche

- **„Release-Konfiguration unvollständig“:** Die genannten Schlüssel in `APP_CONFIG_JSON` ergänzen
  bzw. korrigieren (Tabelle oben).
- **Play: „Only releases with status draft may be created on draft app“:** Der erste manuelle
  Release in „Interner Test“ wurde nicht eingeführt (Schritt 2).
- **Play: Build-Code bereits vergeben:** Ein AAB wurde hochgeladen, aber keinem Track zugewiesen;
  in der Play Console dem Track zuordnen oder verwerfen und neu starten.
- **iOS-Signierung schlägt fehl:** Zertifikat und App-Store-Profil für `org.smartdeer.revenuewatch`
  in Codemagic prüfen (Schritt 5); Details in `/tmp/xcodebuild_logs/*.log` (Artefakt).
- **Kein Upload-Schlüssel in CI:** Code-Signing-Identität `revenuewatch_upload` fehlt oder ist
  anders benannt (Schritt 6).
- **„ohne Artefakte“:** Der Build lief durch, Codemagic fand aber keine Dateien unter den
  `artifacts`-Pfaden und hat deshalb nichts hochgeladen. Pfade in `codemagic.yaml` prüfen
  (absolut über `$CM_BUILD_DIR`, siehe Log-Schritt „Publishing“).

## Google Cloud für die AdMob-Verbindung

Die App liest AdMob-Daten per OAuth mit dem Scope `https://www.googleapis.com/auth/admob.readonly`
(nur Lesen; nötig für die App-Liste und ausreichend für Konto und Berichte; keine Zahlungs- oder
Kampagnendaten).

1. **Projekt anlegen** unter <https://console.cloud.google.com/> (z. B. „RevenueWatch“).
2. **AdMob API aktivieren:** APIs & Dienste → Bibliothek → „AdMob API“ → Aktivieren.
3. **OAuth-Zustimmungsbildschirm** (Google Auth Platform → Branding/Zielgruppe):
   - Nutzertyp **Extern**, Status **In Produktion** (Zielgruppe → „App veröffentlichen“). Im Status
     **Testing** laufen Verbindungen nach 7 Tagen ab, siehe unten.
   - App-Name „RevenueWatch“, Support-E-Mail, Entwicklerkontakt.
   - Unter **Data Access** den Scope `…/auth/admob.readonly` hinzufügen. Die Konsole zeigt dort, ob
     der Scope als „sensitive“ gilt; das ist für die spätere Veröffentlichung relevant.
   - Nur im Status Testing: unter **Zielgruppe → Testnutzer** das Google-Konto eintragen, dem dein
     AdMob-Konto gehört.
4. **OAuth-Clients** (Google Auth Platform → Clients → Client erstellen):
   - **Android:** Paketname `org.smartdeer.revenuewatch`, SHA-1 der Signatur.
     Debug-Keystore dieses Rechners:
     `8C:F1:23:FA:0F:E3:29:84:2E:92:38:75:98:43:F5:03:BA:52:4C:99`
     (gilt immer für `./do install`, für `./do build` nur ohne `upload.properties`).
   - **Play-Version:** Google prüft bei der Anmeldung Paketname **und** SHA-1 des Zertifikats, mit
     dem die installierte App signiert ist. Mit Play App Signing signiert Google die ausgelieferte
     App neu mit dem **App-Signaturschlüssel** – dessen SHA-1 kennt Google Cloud nicht automatisch.
     1. Play Console → App → im linken Menü **„Mit Google Play geschützt“** (ersetzt die frühere
        Seite „App-Integrität“) → Bereich **„Google Play Store-Schutz“** aufklappen →
        **„Play App Signing verwalten“** → Abschnitt **„App-Signaturschlüssel“**:
        SHA-1-Fingerabdruck kopieren.
     2. Hier einen weiteren Client vom Typ **Android** anlegen (z. B. „RevenueWatch Android
        (Play)“), Paketname `org.smartdeer.revenuewatch`, diesen SHA-1.
     3. **Für jeden weiteren Schlüssel der Seite ebenso** einen eigenen Android-Client anlegen
        (je Client ein SHA-1): bei „Quantenbereit“ zusätzlich den SHA-1 unter „Schlüssel für
        Post-Quanten-Kryptografie“ und jeden Eintrag unter **„Frühere App-Signaturschlüssel“**
        (SHA-1 über ⋮ der Zeile). Nach einem Schlüsselwechsel identifizieren Geräte die App
        teils noch über den früheren Schlüssel. Bei RevenueWatch fehlte genau dieser Client:
        Die Kontoauswahl erschien, danach ging es ohne Fehlermeldung nicht weiter (Android meldet
        das als Abbruch); mit dem Client für den früheren Schlüssel lief die Anmeldung sofort.
     4. Optional ebenso für das **Zertifikat des Upload-Schlüssels** (je Client nur ein SHA-1) –
        nur nötig, um ein lokal gebautes, mit dem Upload-Schlüssel signiertes Bundle direkt auf
        einem Gerät zu testen.
     Die Android-Client-IDs werden nirgends eingetragen (Google ordnet sie über Paketname und
     SHA-1 zu); `GOOGLE_SERVER_CLIENT_ID` bleibt der Web-Client. Fehlt der passende Client,
     scheitert die Anmeldung in der Play-Version: je nach Gerät mit `DEVELOPER_ERROR` (Code 10)
     oder still nach der Kontoauswahl.
   - **Webanwendung:** ohne Weiterleitungs-URIs. Die Client-ID als `GOOGLE_SERVER_CLIENT_ID` in
     `app/.secrets/app.json` eintragen (google_sign_in 7 verlangt sie unter Android als
     `serverClientId`; ein Client-Secret wird **nicht** verwendet).
   - **iOS** (erst für iOS-Builds nötig): Bundle-ID `org.smartdeer.revenuewatch`. Client-ID als
     `GOOGLE_IOS_CLIENT_ID`, umgekehrte Form als `GOOGLE_REVERSED_CLIENT_ID` (siehe oben).
5. SHA-1 eines Keystores selbst ermitteln:
   `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`

**Veröffentlichungsstatus:** RevenueWatch steht seit 2026-12-30 auf **In Produktion**.

- Im Status **Testing** lässt Google Autorisierungen von Testnutzern nach **7 Tagen** ablaufen
  (`invalid_grant`), höchstens 100 Testnutzer. Die App meldet dann „AdMob-Zugriff abgelaufen –
  erneut verbinden“.
- Nach dem Wechsel auf „In Produktion“ AdMob auf jedem Gerät **einmal neu verbinden**: Eine im
  Status Testing erteilte Autorisierung kann weiterhin nach 7 Tagen ablaufen.
- „In Produktion“ heißt nicht „von Google überprüft“. Gilt der Scope unter **Datenzugriff** als
  vertraulich, sehen Nutzer ohne abgeschlossene Überprüfung (**Überprüfungscenter**) eine Warnung,
  und es können sich über die gesamte Lebensdauer des Projekts höchstens 100 Nutzer verbinden.

## RevenueCat

Je Projekt, das die App zeigen soll, im RevenueCat-Dashboard unter Projekteinstellungen → API keys einen **Secret API key (v2)** mit
ausschließlich Lesezugriff auf *Charts & metrics*, *Customer information*, *Audiences*
(`audiences:audiences:read`) und *Project configuration* anlegen. Ein Secret Key gilt immer für genau
ein Projekt; Developer-Keys (`dk_…`) lehnt die App ab. Für Tests in
`app/.secrets/live_test.json` eintragen, in der App über den Verbinden-Dialog.

Die Audiences-Leseberechtigung ist empfohlen, aber nicht Pflicht: Mit ihr findet die App die
zahlenden Kunden direkt über die Audience-Abfrage (`POST …/audiences/actions/preview`, höchstens
60 Anfragen pro Minute), statt die vollständige Kundenliste zu prüfen. Fehlt sie, speichert die
App den Key trotzdem, weist in den Einstellungen und in den Transaktionen darauf hin und nutzt den
langsameren Rückfall über die Kundenliste. Nach einer Erweiterung des Keys versucht die App die
Audience-Abfrage spätestens nach 24 Stunden erneut, nach einer Key-Änderung sofort.
