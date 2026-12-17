# Einrichtung für Entwicklung und Tests

## Entwicklerbefehle (`./do` im Repo-Wurzelverzeichnis)

| Befehl | Wirkung |
|---|---|
| `./do test` | Alle Unit- und Widget-Tests mit Coverage (`app/coverage/lcov.info`), Ausgabe der Zeilenabdeckung ohne generierten Code |
| `./do test --live` | Zusätzlich Live-Tests gegen echte APIs (Zugangsdaten aus `app/.secrets/live_test.json`) |
| `./do test test/domain` | Nur einen Ordner/eine Datei testen (weitere Argumente gehen an `flutter test`) |
| `./do install` | Release-APK für die Architektur des Emulators bauen und installieren; App-Daten bleiben erhalten |
| `./do run` | App im Emulator starten (Debug, Hot Reload); `./do run --release` für einen Release-Lauf |
| `./do build` | Universelle Release-APK bauen → `app/build/app/outputs/flutter-apk/app-release.apk` |
| `./do bundle` | App Bundle für den Play Store bauen, signiert mit dem Upload-Schlüssel → `app/build/app/outputs/bundle/release/app-release.aab` (siehe „Play Store: Upload-Schlüssel“) |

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
  "RC_PROJECT_ID": ""
}
```

- Hier den RevenueCat-Secret-Key (API v2, nur Lesen) für Tests eintragen. `RC_PROJECT_ID` darf leer
  bleiben, wenn der Key nur ein Projekt sieht.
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
4. Vor jedem Upload den Build-Code in `app/pubspec.yaml` erhöhen (`version: 1.0.0+2`, Zahl nach
   dem `+`), dann `./do bundle`.
5. In der Play Console App anlegen, Play App Signing aktivieren (Standard) und das AAB in
   „Interner Test“ hochladen.
6. Danach unter „Testen und veröffentlichen → App-Integrität → App-Signatur“ den **SHA-1 des
   App-Signaturschlüssels** (und des Upload-Schlüssels) als weitere Android-OAuth-Clients
   eintragen (siehe unten, Punkt 4). Sonst schlägt die Google-Anmeldung in der Play-Version fehl.

## Google Cloud für die AdMob-Verbindung

Die App liest AdMob-Daten per OAuth mit dem Scope `https://www.googleapis.com/auth/admob.readonly`
(nur Lesen; nötig für die App-Liste und ausreichend für Konto und Berichte; keine Zahlungs- oder
Kampagnendaten).

1. **Projekt anlegen** unter <https://console.cloud.google.com/> (z. B. „RevenueWatch“).
2. **AdMob API aktivieren:** APIs & Dienste → Bibliothek → „AdMob API“ → Aktivieren.
3. **OAuth-Zustimmungsbildschirm** (Google Auth Platform → Branding/Zielgruppe):
   - Nutzertyp **Extern**, Status **Testing**.
   - App-Name „RevenueWatch“, Support-E-Mail, Entwicklerkontakt.
   - Unter **Data Access** den Scope `…/auth/admob.readonly` hinzufügen. Die Konsole zeigt dort, ob
     der Scope als „sensitive“ gilt; das ist für die spätere Veröffentlichung relevant.
   - Unter **Zielgruppe → Testnutzer** das Google-Konto eintragen, dem dein AdMob-Konto gehört.
4. **OAuth-Clients** (Google Auth Platform → Clients → Client erstellen):
   - **Android:** Paketname `org.smartdeer.revenuewatch`, SHA-1 der Signatur.
     Debug-Keystore dieses Rechners:
     `8C:F1:23:FA:0F:E3:29:84:2E:92:38:75:98:43:F5:03:BA:52:4C:99`
     (Release-Builds sind derzeit ebenfalls mit dem Debug-Schlüssel signiert. Sobald ein eigener
     Release-Schlüssel bzw. Play App Signing genutzt wird, dessen SHA-1 als weiteren Android-Client
     eintragen.)
   - **Webanwendung:** ohne Weiterleitungs-URIs. Die Client-ID als `GOOGLE_SERVER_CLIENT_ID` in
     `app/.secrets/app.json` eintragen (google_sign_in 7 verlangt sie unter Android als
     `serverClientId`; ein Client-Secret wird **nicht** verwendet).
   - **iOS** (erst für iOS-Builds nötig): Bundle-ID `org.smartdeer.revenuewatch`. Client-ID als
     `GOOGLE_IOS_CLIENT_ID`, umgekehrte Form als `GOOGLE_REVERSED_CLIENT_ID` (siehe oben).
5. SHA-1 eines Keystores selbst ermitteln:
   `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`

**Wichtig im Status „Testing“:** Google lässt Autorisierungen von Testnutzern nach **7 Tagen**
ablaufen. Die App meldet dann „AdMob-Zugriff abgelaufen – erneut verbinden“; das ist im Testbetrieb
normal. Höchstens 100 Testnutzer. Für den öffentlichen Store-Betrieb muss der
Zustimmungsbildschirm veröffentlicht und ggf. von Google geprüft werden (`app-store-release` 2.2).

## RevenueCat

Im RevenueCat-Dashboard unter Projekteinstellungen → API keys einen **Secret API key (v2)** mit
ausschließlich Lesezugriff auf *Charts & metrics*, *Customer information* und *Project
configuration* anlegen. Für Tests in `app/.secrets/live_test.json` eintragen, in der App über den
Verbinden-Dialog.
