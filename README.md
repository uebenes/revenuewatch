<p align="center">
  <img src="openspec/design/icons/RevenueWatch.svg" alt="" width="96">
</p>

# RevenueWatch

RevenueWatch ist eine App für iOS und Android, die Abo-Umsätze aus **RevenueCat** und
Werbeeinnahmen aus **AdMob** zusammen anzeigt. Sie richtet sich an App-Entwickler, die ihre Zahlen
unterwegs prüfen wollen. Die App greift nur lesend zu und ruft beide Dienste direkt vom Gerät ab;
ein eigenes Backend gibt es nicht.

<p align="center">
  <img src="store-screenshots/android-demo/de/01-overview.png" alt="Übersicht mit Heute-Karte und Zeitraumkarten" width="260">
  &nbsp;
  <img src="store-screenshots/android-demo/de/02-admob-chart.png" alt="AdMob-Analyse mit Kurve der Werbeeinnahmen" width="260">
</p>

Website: [revenuewatch.smartdeer.de](https://revenuewatch.smartdeer.de/) (Deutsch),
[revenuewatch.smartdeer.org](https://revenuewatch.smartdeer.org/) (Englisch und weitere Sprachen)

## Funktionen

- **Übersicht:** Umsatz von heute, feste Zeiträume mit Vergleich und der Verlauf der letzten
  30 Tage und der letzten 12 Monate, jeweils aufgeteilt nach RevenueCat und AdMob
- **RevenueCat:** Bruttoumsatz, Netto (Modell), aktive Abos, MRR, ARR, neue und aktive Kunden,
  Churn-Rate und Umsatz pro Nutzer; dazu Transaktionen und Kundenlebenszyklus. Mehrere Projekte
  sind möglich, je Projekt mit eigenem Key.
- **AdMob:** Einnahmen, eCPM, Impressionen, Anfragen, Match Rate, Show Rate und CTR, filterbar nach
  App und Plattform
- **Netto-Modell:** Schätzung nach Umsatzsteuer und Store-Gebühr, beide Sätze einstellbar
- **CSV-Export** der angezeigten Kurven
- **Offline nutzbar** mit den zuletzt geladenen Daten
- **Demo-Modus** mit synthetischen Daten, ohne Zugangsdaten
- **Zwölf Sprachen**, helles und dunkles Design, optionale App-Sperre

Alle Funktionen sind kostenlos. Die Gratisversion zeigt ein Werbebanner, das ein einmaliger Kauf
dauerhaft entfernt.

## Schnellstart

Voraussetzungen:

- Flutter 3.47.8 (die Version, mit der auch die Release-Builds laufen)
- Android SDK mit einem eingerichteten Emulator
- Bash und Python 3; unter WSL nutzt das Skript automatisch das Windows-Flutter

```bash
git clone https://github.com/uebenes/revenuewatch.git
cd revenuewatch
./do run
```

`./do run` startet bei Bedarf einen Emulator und öffnet die App mit Hot Reload. Im Onboarding den
**Demo-Modus** wählen, dann ist keine weitere Konfiguration nötig.

### Echte Daten verbinden

| Quelle | Voraussetzung |
|---|---|
| RevenueCat | Secret API Key (v2) mit Leserechten, je Projekt einer. Er wird in der App eingegeben. |
| AdMob | Google-Cloud-Projekt mit aktivierter AdMob API und OAuth-Clients. Die Client-IDs stehen in `app/.secrets/app.json`. |

Die einzelnen Schritte und alle Konfigurationswerte beschreibt [SETUP.md](app/docs/SETUP.md).

## Befehle

Alle Befehle laufen über das Skript `./do` im Wurzelverzeichnis. `./do help` zeigt die vollständige Liste.

| Befehl | Wirkung |
|---|---|
| `./do run` | App im Emulator starten (Debug) |
| `./do install` | Release-APK bauen und im Emulator installieren |
| `./do test` | Unit- und Widget-Tests mit Coverage |
| `./do test --live` | zusätzlich Tests gegen die echten APIs |
| `./do build` | Release-APK bauen |
| `./do bundle` | signiertes App Bundle für Google Play bauen |
| `./do emulator reset` | Emulator kalt neu starten, App-Daten bleiben erhalten |
| `./do release ios\|android\|all` | signierte Builds in Codemagic starten |
| `./do check-credits` | verbleibende Codemagic-Freiminuten schätzen |
| `./do web dev` | Entwicklungsserver der Website |
| `./do web test` | Website bauen und prüfen |
| `./do web deploy local\|prod` | Website lokal in Docker starten oder veröffentlichen |

Die Website-Befehle benötigen Node.js ab 22.23.4.

## Aufbau

```
app/                 Flutter-App (iOS und Android)
  lib/
    app/             App-Start, Navigation, Provider, Einstellungen
    background/      Hintergrund-Aktualisierung
    core/            Formatierung, Design, Logging, sicherer Speicher
    data/            SQLite-Datenbank
    domain/          Kennzahlen, Zeiträume, Vergleiche, Netto-Modell
    features/        Oberfläche, nach Bereichen gegliedert
    l10n/            Übersetzungen
    repositories/    Datenzugriff für echte Daten und Demo-Modus
    sources/         Anbindung an RevenueCat und AdMob, Demodaten
  docs/              Entwicklerdokumentation
website/             Projekt-Website und Rechtstexte (Astro)
openspec/            Spezifikationen und archivierte Änderungen
store-screenshots/   Bilder und Texte für die Stores
codemagic.yaml       Release-Pipeline
do                   Entwicklerbefehle
```

Die App nutzt Riverpod für den Zustand, Drift für SQLite und Dio für HTTP.

## Entwicklung

**Spezifikationen:** Das erwartete Verhalten steht in [`openspec/specs/`](openspec/specs).
Größere Änderungen werden mit [OpenSpec](https://github.com/Fission-AI/OpenSpec) geplant und nach der
Umsetzung unter `openspec/changes/archive/` abgelegt.

**Generierter Code:** Nach Änderungen am Datenbankschema in `app/` ausführen:

```bash
dart run build_runner build --delete-conflicting-outputs
```

**CI:** GitHub Actions prüft App und Website bei Pushes und Pull Requests, die den jeweiligen Ordner
betreffen. Für die App gehören dazu Übersetzungen, Analyse, Tests und Debug-Builds für beide Plattformen.

**Integrationstest:** `flutter test integration_test` deinstalliert die App nach dem Lauf. Auf dem
Gerät eingerichtete Verbindungen gehen dabei verloren.

**Release:** `./do release` baut immer den gepushten Stand von `main` und lädt ihn zu TestFlight bzw.
in den Google-Play-Track „Interner Test“ hoch. Ein Mac ist dafür nicht nötig.

## Datenschutz und Sicherheit

- Umsatz- und Kundendaten liegen nur lokal auf dem Gerät. Abgerufen werden sie direkt bei RevenueCat
  und Google.
- RevenueCat-Keys liegen in der iOS Keychain bzw. geschützt durch den Android Keystore und sind von
  Backups ausgeschlossen.
- In der Gratisversion verarbeitet das Google-Werbe-SDK eigene Daten, etwa Gerätekennungen. Umsatz-
  und Kundendaten erhält es nicht.
- Lokale Zugangsdaten gehören nach `app/.secrets/` und `website/deploy.env`. Beide sind von Git
  ausgeschlossen und dürfen nicht eingecheckt werden.

Alle Datenflüsse im Einzelnen: [PRIVACY.md](app/docs/PRIVACY.md)

## Dokumentation

| Dokument | Inhalt |
|---|---|
| [SETUP.md](app/docs/SETUP.md) | Konfiguration, Google Cloud, Signierung, Release |
| [TESTING.md](app/docs/TESTING.md) | Unit-, Live- und Integrationstests |
| [LOCALIZATION.md](app/docs/LOCALIZATION.md) | Texte ergänzen und übersetzen |
| [PRIVACY.md](app/docs/PRIVACY.md) | Datenflüsse und Store-Angaben |
| [RELEASE_PLAYBOOK.md](app/docs/RELEASE_PLAYBOOK.md) | Release-Pipeline, auch für andere Projekte |
| [VERIFICATION.md](app/docs/VERIFICATION.md) | Ergebnisse von Live-Prüfungen und Abnahmen |
| [website/README.md](website/README.md) | Website, Rechtstexte, Deployment |
