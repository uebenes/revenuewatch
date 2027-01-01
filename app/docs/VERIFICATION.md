# Verifikation

Ergebnisse von Live-Prüfungen und manuellen Abnahmen. Rohantworten werden nicht eingecheckt;
die Fixtures unter `test/fixtures/` sind anonymisiert und geben nur die Struktur wieder.

## redesign-v2

### 1.1 Echtzeit-Tag der Charts API (`charts/revenue`)

Geprüft am 2026-12-09 um 15:01 UTC gegen ein echtes Projekt mit
`test/live/rc_redesign_probe_test.dart` (`./do test --live test/live/rc_redesign_probe_test.dart`).
Zeitraum: 06.–09.12. (heute), Tagesauflösung, EUR.

| Abruf | Ergebnis |
|---|---|
| ohne `realtime` | identisch mit `realtime=true` (Standard der API ist `true`) |
| `realtime=true` | Objekte `{cohort, measure, value}`; heute (09.12.) mit `incomplete: true` je Measure; gestern (08.12.) **ohne** `incomplete` |
| `realtime=false` | anderes Format: `values` als Arrays `[cohort, revenue, transactions]`, ohne `incomplete`-Flag, `last_computed_at` gesetzt |
| `start_date = end_date = heute`, `realtime=true` | genau ein Punkt für heute, `incomplete: true` |

Folgerungen:

- Die App ruft Charts schon bisher implizit mit `realtime=true` ab, und der vorhandene Parser
  schließt den heutigen Punkt über `incomplete` aus. Der Client setzt `realtime=true` künftig
  ausdrücklich, damit ein Wechsel des API-Standards das Format nicht ändert. `realtime=false`
  wird nicht verwendet.
- Heute kommt als eigener, unvollständiger Punkt; der Heute-Abruf (`start = end = heute`) ist
  ein einzelner Charts-Aufruf (design.md Entscheidung 5 bestätigt).
- Gestern ist nicht als unvollständig markiert, Gestern-Karten haben also ein Delta.
- Offen: Am Prüfzeitpunkt lag der heutige Wert bei 0,00 (kleines Projekt, ca. ein Kauf pro Tag).
  Ob der Echtzeit-Wert neue Käufe innerhalb von Minuten zeigt, wird bei der Live-Abnahme
  (Task 10.5) mit dem Transaktions-Index abgeglichen.

### 1.2 Options-Endpunkt und Filter

`GET /charts/{name}/options` liefert `{object: "chart_options", resolutions, segments, filters,
user_selectors}`. Jeder Filter ist `{object: "chart_filter_option", id, display_name,
group_display_name, options: [{id, display_name}]}`. Die IDs der Werte sind
projektspezifisch (Produkte `prod…`, Apps `app…`), Länder sind ISO-Codes plus `unknown`, Stores
z. B. `app_store`, `play_store`, `mac_app_store`, `stripe`. Die Liste enthält auch Werte ohne
Daten im Projekt; eine Filter-ID kann doppelt vorkommen (`offering_identifier`).

Format des Parameters: `filters=[{"name":"<filter-id>","values":["<wert-id>"]}]` (JSON).

**Die Filter-ID für dieselbe Dimension hängt von der Chart ab:**

| Chart (Kennzahl) | Store | Land | Produkt |
|---|---|---|---|
| `revenue` (Umsatz, Netto) | `store` | `country` | `product_id` |
| `mrr` (MRR) | `store` | `first_country` | `product_id` |
| `actives` (Aktive Abos) | `store` | `first_country` | `product_id` |
| `churn` (Churn-Rate) | `store` | `first_country` | `product_id` |
| `ltv_per_customer` (Umsatz pro Nutzer) | `store` | `first_country` | `product_id` |
| `customers_new` (Neue Kunden) | – | `country` (auch `first_country`) | – |
| `customers_active` (Aktive Kunden) | – | `country` | – |

Alle Kombinationen der Tabelle lieferten Daten. Nicht unterstützte Kombinationen (z. B.
`customers_new` mit `store` oder `product_id`, `mrr` mit `country`) beantwortet die API mit
HTTP 400. Die Optionen nennen solche Filter für die betroffene Chart nicht.

Folgerungen für design.md Entscheidung 6:

- Die App bildet die Dimension auf die erste in den Options vorhandene Filter-ID ab
  (Store: `store`; Land: `country`, sonst `first_country`; Produkt: `product_id`).
  Fehlt sie, wird der Filter ausgeblendet.
- Angezeigt wird `display_name`, gesendet die `id`.

Fixture: `test/fixtures/rc_options.dart` (anonymisiert, gekürzt).

## app-store-release

### 1.3 Google-Cloud-Projekt und OAuth-Clients

Stand 2026-12-17: Google-Cloud-Projekt mit AdMob API, Consent-Screen (Scope `admob.readonly`,
Status „Testing“) und OAuth-Clients nach `app/docs/SETUP.md` angelegt. Die Anmeldung und der
AdMob-Abruf funktionieren in der App im Android-Emulator (Debug-Build).

Noch nachzutragen, sobald vorhanden: SHA-1 von Play App Signing als weiterer Android-Client
(vor dem Upload in Play Internal Testing, Task 6.2). Unter iOS ist die Anmeldung erst mit dem
TestFlight-Build prüfbar (Task 1.1 und 1.4).

Nachtrag 2026-12-20: Android-Clients für alle Schlüssel von Play App Signing angelegt (aktueller
Schlüssel klassisch und Post-Quanten, früherer Schlüssel); Anmeldung in der Play-Version und unter
iOS aus TestFlight funktioniert (siehe `codemagic-release-pipeline` 5.1/5.2).

Nachtrag 2026-12-30: Am 2026-12-29 ließ sich AdMob auf dem iPhone nicht mehr aktualisieren, auch nach
mehreren Neustarts nicht; ein neuer Google-Login half.

- Wahrscheinliche Ursache: Der Consent-Screen stand noch auf „Testing“, dort laufen Autorisierungen
  nach 7 Tagen ab. Seit 2026-12-30 steht er auf **„In Produktion“** (Google Auth Platform →
  Zielgruppe, Nutzertyp Extern, 2 von 100 Nutzern).
- Fehler in der App: Das iOS-Plugin meldet `invalid_grant` als `PlatformException`, die
  `silentToken()` nicht abfing. Der Status blieb „verbunden“, ohne Hinweis im AdMob-Bereich; im
  Hintergrundlauf entfielen dadurch auch die RevenueCat-Transaktionen. Behoben; Tests mit
  nachgebildeten Plugin-Fehlern in `test/sources/admob_auth_test.dart`, `admob_screen_test.dart` und
  `background_sync_test.dart`.

Offen:

- Stand der Google-Überprüfung im Überprüfungscenter (Teil von Task 2.2, hier bisher nicht belegt).
- AdMob nach dem Statuswechsel neu verbinden; mehr als 7 Tage später muss die Aktualisierung ohne
  Login gelingen.
- Abgelaufenes Token auf dem iPhone mit einem Build ab diesem Stand: App schließen, Zugriff unter
  <https://myaccount.google.com/connections> entfernen, über eine Stunde warten, App öffnen. Erwartet:
  „AdMob-Zugriff abgelaufen – erneut verbinden“. Ohne die Wartezeit prüft man nur den 401-Fall.

### 2.1 Rechtstexte

Stand 2026-12-17: Datenschutzerklärung und Nutzungsbedingungen sind auf der Projekt-Website
veröffentlicht (`website/src/content/legal/`). `https://revenuewatch.smartdeer.org/privacy/` und
`/terms/` antworten mit HTTP 200. `PRIVACY_URL` und `TERMS_URL` sind in `app/.secrets/app.json`
gesetzt. Offen: Die Links in Onboarding und Einstellungen im neu gebauten App-Build antippen.

### 3.1 App-Icons

Stand 2026-12-17: Icons aus `openspec/design/icons/RevenueWatch.svg` mit
`flutter test tool/icons/generate_icons_test.dart` erzeugt (Logo-Geometrie aus `lib/core/logo.dart`).

- iOS: alle Größen opak, als RGB-PNG **ohne** Alphakanal (App Store Connect lehnt das 1024er-Icon
  mit Alphakanal ab), Vollfläche ohne vorgerundete Ecken.
- Android: Adaptive Icon mit Vorder-, Hinter- und Monochrom-Ebene sowie Legacy-PNG.

Offen: Sichtprüfung auf dem Android-Launcher (auch mit Themed Icons) und auf dem iPhone über den
TestFlight-Build (Task 1.1).

## codemagic-release-pipeline

### 5.1 Android-Release (`./do release android`)

Stand 2026-12-20. Drei Läufe am 2026-12-18:

1. Abbruch beim Gradle-Build: Codemagic-`stable` verlangte AGP ≥ 9.1.1 (Projekt: 9.1.0). AGP auf
   9.1.1 angehoben, Flutter in `codemagic.yaml` danach fest auf 3.47.8 (lokal genutzte Version).
2. Build erfolgreich, aber keine Artefakte gefunden und daher nichts hochgeladen, trotzdem Status
   `finished`: `artifacts`-Pfade gelten ab `working_directory`. Pfade absolut über
   `$CM_BUILD_DIR`; `./do release` wertet einen Build ohne Artefakte seither als Fehler.
3. Erfolgreich: Version **1.0.0 (2)** (Build-Nummer = Play 1 + 1) im Track „Interner Test“
   veröffentlicht (`completed`), Artefakte AAB und `mapping.txt`, ca. 13 macOS-Minuten.

Auf dem Gerät aus dem Play-Test installiert; der Datenabruf von RevenueCat funktioniert, der
Werbebanner erscheint. Nach Anlage von `revenuewatch_premium` (Einmalkauf) in Play Console und
RevenueCat (Entitlement `premium`) zeigt die Kaufseite das Produkt mit Preis (2026-12-21). Die Google-Anmeldung
scheiterte zunächst still nach der Kontoauswahl: Es fehlte ein Android-OAuth-Client für den
**früheren** App-Signaturschlüssel (Play hatte den Schlüssel gewechselt, „Quantenbereit“). Mit
Clients für alle Schlüssel der Seite „App-Signatur“ funktioniert die Anmeldung (SETUP.md,
Google Cloud Punkt 4).

### 5.2 iOS-Release (`./do release ios`)

Stand 2026-12-20. Lauf am 2026-12-18 erfolgreich: Version **1.0.0 (1)** (erster TestFlight-Build,
Rückfall auf 1 mit Warnung wie vorgesehen) per `altool` hochgeladen, Signierung mit
Distributionszertifikat und App-Store-Profil aus Codemagic, ca. 8 macOS-Minuten. In TestFlight
ohne Rückfrage zur Verschlüsselung verfügbar; auf dem iPhone laufen Start, Google-Anmeldung und
der Datenabruf von RevenueCat und AdMob. Die Kaufseite zeigt
`revenuewatch_premium` mit Preis (2026-12-21; zunächst leer wegen eines falschen Identifiers in
RevenueCat). Der UMP-Einwilligungsdialog erscheint, nachdem die DSGVO-Mitteilung in AdMob auch der
iOS-App zugeordnet wurde. Bekannte Einschränkung: Der Banner bleibt leer, die AdMob-App steht auf
„Überprüfung nötig“ – AdMob prüft und beliefert sie erst nach der Veröffentlichung im App Store
und der Verknüpfung (`app-store-release`). Konfiguration der IDs ist durch die Prüfung im Build
abgesichert.

Vorher (Probeläufe ohne vollständige Konfiguration): Integration `SmartDeer GmbH` gefunden,
Zertifikat und Profil installiert, Abbruch in der Konfigurationsprüfung mit nur den
Schlüsselnamen im Log, `./do release` mit Exit 1 und `failure_message`.

### 5.3 Fehlerfall

Stand 2026-12-21: `APP_CONFIG_JSON` in Codemagic vorübergehend mit der Google-Test-App-ID als
`ADMOB_APP_ID_ANDROID`. `./do release android` → Abbruch nach ca. 2,5 Minuten im Schritt
„Release-Konfiguration prüfen und schreiben“, vor `pub get` und Kompilieren. Das Log nennt nur
`ADMOB_APP_ID_ANDROID: ist eine Google-Test-ID …`, keine Werte (keine `ca-app-pub-…`- oder
`goog_…`-Zeichenfolge im Schritt-Log). `./do release` zeigt die `failure_message` und endet mit
Exit ≠ 0. Danach echter Wert wiederhergestellt. Der Fall „Schlüssel fehlt“ zeigte sich zuvor in
den Probeläufen (Android: drei fehlende Schlüssel, iOS: vier, jeweils nur die Namen im Log).

### 5.4 Beide Plattformen (`./do release all`)

Stand 2026-12-21, Commit `63252af`: Beide Builds gestartet und Links ausgegeben. Auf dem
Codemagic-Gratis-Plan (ein gleichzeitiger Build) lief iOS zuerst, Android wartete in `queued` und
startete danach; `./do release` verfolgte beide bis zum Ende, gesamt ca. 27 Minuten.

- iOS: TestFlight hatte 1 → Version **1.0.0 (2)**, Upload erfolgreich.
- Android: Play hatte 3 → Version **1.0.0 (4)**, im Track „Interner Test“ veröffentlicht.
- Exit-Code 0.


## overview-today-and-details

### 5.3 Ladezeit der Heute-Werte mit echten Konten

Gemessen am 23.12.2026 auf dem Android-Emulator (x86_64, Profile-Build), echte RevenueCat- und
AdMob-Konten. Zeit vom Start (`am start`) bis zum ersten Bild mit dem neu abgerufenen Wert, aus
Zeitstempel-Logs in zwei Messkopien (Stand vor dem Change: `3d4d043`). In beiden Kopien galten alle
Frische-Grenzen als 20 s, damit jeder Lauf dem Fall „alle Daten veraltet“ entspricht. Der erste Start
nach jeder Installation zählt nicht.

| Fall | Stand | RevenueCat heute | AdMob heute | Tagesreihe |
| --- | --- | --- | --- | --- |
| Kaltstart | vorher (4 Läufe) | 15,0 / 15,7 / 18,1 / 18,3 s | gleichzeitig | gleichzeitig |
| Kaltstart | nachher (3 Läufe) | 3,8 / 2,8 / 3,9 s | 3,8 / 2,7 / 3,9 s | 10,7 / 10,8 / 12,6 s |
| Rückkehr aus dem Hintergrund | vorher (2 Läufe) | kein Abruf in 30 s | kein Abruf in 30 s | kein Abruf in 30 s |
| Rückkehr aus dem Hintergrund | nachher (3 Läufe) | 2,7 / 3,1 / 2,9 s | 2,7 / 1,6 / 2,9 s | 9,1 / > 30 / 9,7 s |

Ergebnis: Beide Heute-Werte erscheinen in jedem Lauf vor der Tagesreihe.

Einschränkungen:

- Die Läufe „vorher“ stammen aus Starts im Abstand von rund 95 s. In drei weiteren Kaltstarts mit
  dichterem Abstand (rund 60 s) zeigte der alte Stand innerhalb von 40 s keinen neuen Wert, obwohl der
  Abruf gespeichert war. Die Ursache ist nicht geklärt; diese Läufe sind nicht in der Tabelle.
- In einem Lauf „Rückkehr, nachher“ erschien die Tagesreihe nicht innerhalb des Messfensters von 30 s.
  Auch hier ist die Ursache nicht geklärt; die Heute-Werte waren nicht betroffen.
- Gemessen ist der Zeitpunkt, zu dem die App das Bild mit dem neuen Wert aufgebaut hat. Optisch ließ
  sich das nicht prüfen: Bildschirmfotos des Emulators zeigten die App-Fläche mit altem wie neuem Stand
  schwarz. Der Bedienungshilfen-Baum enthielt die Heute-Karte mit Werten und Vergleich.

## revenuecat-fast-load-net-arr

### 1.1 Gleichzeitige Chart-Anfragen

Live gemessen am 2026-12-28 (ein Projekt, nur lesend, je Runde ein anderes Zeitfenster gegen
Cache-Effekte, 65 s Pause zwischen den Runden):

| Runde | Anfragen | gleichzeitig | Status | alle fertig nach |
|---|---|---|---|---|
| nacheinander, ohne Abstand (2 Läufe) | 8 | 1 | 8 × 200 | 8,1 / 7,2 s |
| begrenzt | 8 | 4 | 8 × 200 | 5,7 s |
| parallel (2 Läufe) | 8 | 8 | 8 × 200 | 3,6 / 3,5 s |
| ganzes Kontingent | 25 | 25 | 25 × 200 | 3,5 s |

- Kein 429, und die Antwortzeiten steigen bei 25 gleichzeitigen Anfragen nicht. Die Header melden
  ein Limit von 25 pro Minute. Mehr als 25 pro Minute wurden bewusst nicht getestet.
- `ltv_per_customer` (Umsatz pro Nutzer) braucht allein rund 3,5 s, die übrigen Antworten lagen
  parallel bei 0,2 bis 1,2 s.
- Folge: Der Limiter für Charts und Metrics hat keinen Mindestabstand mehr, nur das gleitende
  Fenster von 25 Anfragen je 60 s. Der Audience-Limiter bleibt unverändert.

### 3.1 Heutige Käufe in der Audience-Abfrage

Geprüft am 2026-12-28 um 11:34 UTC gegen ein echtes Projekt (243 Zahler) mit
`test/live/audience_today_probe_test.dart`, nur lesend. Vergleichswert sind die Abo-Perioden und
Einmalkäufe aller Zahler aus den Customer-Information-Endpunkten.

| Bedingung | heute | gestern | letzte 30 Tage |
|---|---|---|---|
| `mostRecentPurchaseAt` | 1 | 0 | 32 |
| `mostRecentRenewalAt` | 1 | 0 | 29 |
| Kunden mit Kauf oder Verlängerung (Vergleichswert) | 1 | 0 | 32 |

- `mostRecentPurchaseAt` enthält alle 29 Kunden, deren letztes Ereignis eine Verlängerung war, und
  zusätzlich die 3 mit einem neuen Abo. `mostRecentRenewalAt` liefert keinen weiteren Kunden. Der
  Schritt „Heute“ fragt deshalb nur `mostRecentPurchaseAt` ab.
- Kein Treffer ohne passendes Ereignis, kein Ereignis ohne Treffer.
- Verzögerung: Die einzige heutige Verlängerung war 4 Stunden und 15 Minuten alt und enthalten.
  Genauer ließ sie sich an diesem Tag nicht messen; die Obergrenze von rund einer Stunde für einen
  Erstkauf stammt aus dem Spike in `audience-based-payer-sync`. Einmalkäufe kamen im Zeitraum nicht
  vor.

### 4.2 Ladezeit mit echtem Konto

Gemessen am 2026-12-28 auf dem Android-Emulator (x86_64, Profile-Build) mit zwei echten Projekten
(eines mit 243 Zahlern, eines ohne Käufe). Zeit ab `am start` (Kaltstart, Bereich RevenueCat) aus
Zeitstempel-Logs in zwei Messkopien (vorher: `da51b32`). In beiden Kopien galten alle RevenueCat-
Daten nach 20 s als veraltet. Zwischen den Starts lagen mindestens 62 s; der erste Start nach jeder
Installation zählt nicht.

| Messpunkt | vorher (3 Läufe) | nachher (8 Läufe) |
|---|---|---|
| erste neue Karte | 13,4 / 14,1 / 13,4 s | 1,4 bis 1,7 s |
| alle Karten | 13,4 / 14,1 / 13,4 s | 2,2 bis 2,5 s |
| heutiger Kauf im Index | 7,3 / 7,6 / 6,4 s | 4,1 bis 5,1 s, einmal 11,5 s |
| alle Zahler beider Projekte | 24,5 / 26,8 / 25,8 s | 26,9 bis 30,8 s, einmal 36,9 s |

- „Karte“ ist der Zeitpunkt, zu dem das Bild mit dem neu abgerufenen Wert aufgebaut war. Bei zwei
  Projekten zeigen Churn-Rate und Umsatz pro Nutzer „je Projekt“; die langsamste Reihe
  `ltv_per_customer` (rund 3,5 s, siehe 1.1) wird dort nicht abgerufen. Mit einem Projekt bestimmt
  sie die Zeit für die letzte Karte.
- Der heutige Kauf war eine Verlängerung. In beiden Kopien wurde der Kunde in der Zahlerliste dort
  einsortiert, wo er vor der Verlängerung stand (letzter Kauf 30 Tage früher). Vorher hängt die Zeit
  von dieser Position ab: Ein Jahresabo wäre erst gegen Ende der Zahler-Phase erschienen. Nachher
  hängt sie nur von der Zahl der Projekte und der heutigen Käufe ab.
- Der Schritt „Heute“ besteht je Projekt aus einer Audience-Anfrage (1,0 bis 1,8 s) und den
  Kundenabfragen (rund 0,5 s). Dadurch dauert die ganze Zahler-Phase rund 3 s länger.
- Der Ausreißer trat in einem Lauf auf und ließ sich in fünf weiteren Läufen mit Einzelschritten im
  Log nicht wiederholen; die Ursache ist nicht geklärt. Die Karten waren nicht betroffen.

### 5.4 Transaktionen: weniger Anfragen, mehr gleichzeitig

Gemessen am 2026-12-28 mit `test/live/tx_parallel_probe_test.dart` (nur lesend, In-Memory-DB, ein
Projekt mit 243 Zahlern, davon 132 mit Kauf in den letzten 400 Tagen; je ein Lauf). Die Messung läuft
auf dem Rechner, nicht in der App.

| Schritt | vorher | nachher |
|---|---|---|
| Zahler-Aktualisierung, nichts geändert | 22,1 s, 544 Anfragen | 1,8 s, 264 Anfragen |
| Zahler-Aktualisierung mit allen Details | 22,1 s, 544 Anfragen | 8,5 s, 544 Anfragen |
| Erstaufbau aller Zahler | 74,5 s | 50,9 s |
| Vervollständigung ohne neue Zahler | nicht gemessen | 16,6 s, 19 Audience-Anfragen |

- Kein HTTP 429 in allen Läufen. Der Erstaufbau überschreitet die dokumentierten 480 Anfragen pro
  Minute wie schon bisher (Header vorher bis 784/480, nachher bis 982/480); die normale
  Aktualisierung bleibt darunter.
- Nach dem Update laden die ersten beiden Aktualisierungen (Abstand mindestens eine Stunde) noch alle
  Details, danach nur noch bei Änderungen und spätestens alle sieben Tage.
- Erkennung von Änderungen: Alle 10 erstatteten Transaktionen des Projekts stecken im
  `total_revenue_in_usd` ihres Abos. Zwei Abrufe von Abos und Käufen im Abstand von rund einer Minute
  waren für alle 243 Zahler identisch. Einmalkäufe gab es im Projekt keine; sie sind nur mit
  simulierten Antworten geprüft.

## customer-detail-unified-timeline

### 1.1 Nutzungsdaten des Kundenobjekts

Live-Prüfung am 2027-01-01, nur lesend mit dem vorhandenen Read-only-Key: 39 Zahler eines Projekts,
Erstkäufe von diesem Monat bis vor mehr als 540 Tagen, je Kunde `GET /projects/{id}/customers/{id}`.

| Feld | Ergebnis |
|---|---|
| `last_seen_at` | Millisekunden, bei allen 39 gefüllt; entspricht „Last Opened“ der RevenueCat-App (vom Nutzer bestätigt) |
| `last_seen_country` | zweistelliger Code; bei einem Kunden anders als das Land der letzten Transaktion |
| `last_seen_app_version` | Versionsnummer der App |
| `last_seen_platform` | `iOS` (26) und `android` (13) |
| `last_seen_platform_version` | iOS `Version 27.2.1 (Build 24B156)`, Android eine ganze Zahl wie `37` |

Laut Dokumentation (https://www.revenuecat.com/docs/api-v2/customer) dürfen die Felder null sein. Stadt,
Region oder IP-Adresse gibt es nicht.

**Android-Systemversion ist das API-Level.** Die API-Dokumentation nennt nur den Beispielwert `35` und
erklärt ihn nicht. Der Quelltext des SDK ist eindeutig: `HTTPClient.kt` sendet
`"X-Platform-Version" to Build.VERSION.SDK_INT.toString()`, in Version 11.5.0
(https://github.com/RevenueCat/purchases-android/blob/11.5.0/purchases/src/main/kotlin/com/revenuecat/purchases/common/HTTPClient.kt,
Zeile 725) und ebenso in 10.30.0. Die Anzeige „Android (API 37)“ stimmt damit; design.md D6 bleibt
unverändert. `X-Platform` ist der Name des Stores, bei Amazon-Builds also nicht `android`; die App
zeigt dann den Rohwert.

### 6.2 Abgleich mit echtem Konto

Automatischer Teil am 2027-01-01 (Wegwerfskript, nur lesend, In-Memory-DB, nur Häufigkeiten): Sync eines
Projekts mit 237 Kunden, danach Kundendetail und Zeitleiste mit dem Code der App.

- Nutzungsdaten von 12 App-Store- und 12 Play-Store-Kunden: bei allen 24 alle fünf Felder gefüllt, 12-mal
  „iOS …“ ohne Build-Nummer, 12-mal „Android (API …)“, genau ein Eintrag „Zuletzt geöffnet“. Land der
  letzten Nutzung und der letzten Transaktion stimmten bei allen 24 überein.
- Jede Transaktion der 237 Kunden steht genau einmal in der Zeitleiste.
- Alle 263 Abos (187 App Store, 76 Play Store) beginnen exakt mit ihrer ersten Zahlung; „begonnen“
  entfällt dort also immer.
- 8 Produktwechsel, alle im App Store: 2 mit Zahlung des neuen Produkts zum selben Zeitpunkt
  (zusammengefasst), 3 mit naher Zahlung des alten Produkts und 3 ohne nahe Zahlung (getrennt). Einer der
  beiden zusammengefassten nennt dasselbe Produkt als altes und neues; so liefert RevenueCat das Ereignis.

Vergleich mit der RevenueCat-App am 2027-01-01 durch den Nutzer, je ein iOS- und ein Android-Kunde:
Nutzungsdaten, beide Länder und Zeitleiste stimmen überein.

## add-last-year-card

### RevenueCat: Tagesreihe über mehrere Kalenderjahre

Live gemessen am 2027-01-01 (zwei Projekte, nur lesend): `GET /projects/{id}/charts/revenue` mit
`resolution=0`, `realtime=true`, `expand_periods=false`, Ende 31.12.2026.

| Beginn | Tage in der Antwort | Größe | Dauer |
|---|---|---|---|
| 01.01.2025 | 730 von 730 | 95 KB | 1,0 s |
| 01.01.2024 | 1.096 von 1.096 | 141 KB | 1,1 s |
| 01.01.2023 | 1.461 von 1.461 | 187 KB | 1,2 s |

- Keine Kürzung. Tage ohne Umsatz kommen als 0, nie als null, auch bei einem Projekt ohne Umsatz.
- Dauerhaft geprüft in `test/live/rc_live_test.dart` (drei volle Kalenderjahre, jeder Tag vorhanden);
  am 2027-01-01 erfolgreich.

### 5.3 Abgleich mit echten Konten

Geprüft am 2027-01-01 auf dem Android-Emulator (Release-Build als Update über die vorhandene
Installation, zwei RevenueCat-Projekte, AdMob-Konto mit Zeitzone Europe/Berlin), abgelesen aus dem
Bedienungshilfen-Baum:

- „Letztes Jahr“ ist in der Übersicht und in der AdMob-Übersicht die letzte Karte, jeweils mit Delta
  „ggü. vorletztem Jahr“. „Dieses Jahr“ und „Dieser Monat“ entfallen am 1. Januar.
- Das Sheet nennt 1. Jan. 2026 – 31. Dez. 2026 und den Vergleich 1. Jan. 2025 – 31. Dez. 2025, die Anteile
  von RevenueCat und AdMob und den Umsatz je Projekt.
- Ältester AdMob-Tag: spätestens der 1. Januar 2025, also die an diesem Tag geltende Grenze. Das folgt aus
  dem Delta der AdMob-Karte, das nur bei lückenlosem Jahr 2025 erscheint; Tage vor dem ersten Datentag
  gelten nicht als abgedeckt. Der genaue Tag ist im Release-Build nicht ablesbar.

Offen:

- Ob AdMob mehr als 24 Monate zurück liefert, ist live noch nicht belegt. Am 1. Januar sind genau 24
  Monate nötig; mehr verlangt die App erst ab Februar 2027 bei einer neuen Verbindung.
- Das Fortsetzen einer nach alter Grenze beendeten Historie ist nur mit simulierten Antworten geprüft.
