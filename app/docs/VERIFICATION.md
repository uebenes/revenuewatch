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
