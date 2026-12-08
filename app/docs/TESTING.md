# Tests

## Unit- und Widget-Tests

```bash
./do test                 # alle Tests mit Coverage (app/coverage/lcov.info)
./do test test/features   # nur einen Ordner/eine Datei
```

- Netzwerkzugriffe laufen über skriptbare dio-Adapter (`test/helpers/fake_http.dart`), nie gegen
  echte Dienste.
- Goldens (`test/**/goldens/`) nutzen die Testschrift Ahem; neu erzeugen mit
  `flutter test --update-goldens <Datei>` und das Ergebnis visuell prüfen.
- Die Launcher-Icons werden über `flutter test tool/icons/generate_icons_test.dart` erzeugt (kein
  Teil des normalen Testlaufs).

## Live-Tests (optional)

Prüfen die Annahmen über die echten APIs (Measure-Namen, native Auflösungen, Wertebereiche,
Projektsperre). Sie laufen **nur** mit `--dart-define=LIVE_TESTS=true` und werden sonst
übersprungen.

1. `app/.secrets/live_test.json` anlegen (siehe `SETUP.md`):
   ```json
   { "RC_API_KEY": "sk_…", "RC_PROJECT_ID": "" }
   ```
   `RC_PROJECT_ID` leer → erstes Projekt, das der Key sieht.
2. Ausführen:
   ```bash
   ./do test --live test/live
   ```

Umfang (`test/live/rc_live_test.dart`):

| Prüfung | Inhalt |
|---|---|
| Übersicht | `/metrics/overview` liefert MRR, aktive Abos, aktive Kunden (28 Tage) |
| Charts | alle Kennzahlen × Tag/Woche/Monat über 24 Monate (Aktive Kunden: 28 Tage, nur Tag); Punktanzahl ≤ Perioden, Punkte im Zeitraum, Prozentwerte nicht × 100 |
| Projektsperre | Pfade auf fremde Projekte werden nicht angefragt |
| Transaktionsquellen | eine Seite der Kundenliste |

Bekannte Eigenheit: RevenueCat liefert die Churn-Rate netto und damit an einzelnen Tagen auch
**negativ** (Reaktivierungen > Kündigungen). Die App zeigt den Wert unverändert.

Die Läufe benötigen knapp eine Minute, weil der Client das RevenueCat-Limit für Charts
(25 Anfragen/Minute) einhält. Ausgaben enthalten keine Keys.

AdMob-Live-Prüfungen erfolgen manuell in der App (OAuth benötigt eine interaktive Anmeldung), siehe
Task 17.3 bzw. `VERIFICATION.md`.

## Hintergrund-Aktualisierung manuell prüfen

Die Hintergrund-Aktualisierung läuft als `workmanager`-Task `dev.revenuewatch.revenuewatch.refresh` (etwa stündlich, nur mit Netzwerk). Wann sie wirklich läuft, entscheidet das Betriebssystem.

- **Android (Debug-Build):** In den Einstellungen „Debug: run background refresh now“ antippen. Der Task wird einmalig über WorkManager eingeplant. Im Log erscheint dann kein Fehler, und beim nächsten Öffnen ist der „Stand“ aktualisiert. Alternativ: `adb shell cmd jobscheduler run -f dev.revenuewatch.revenuewatch <job-id>`.
- **iOS (nur echtes Gerät oder Simulator mit Xcode):** App in Xcode starten, in den Hintergrund schicken, pausieren und in der LLDB-Konsole ausführen:
  `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"dev.revenuewatch.revenuewatch.refresh"]`
- **Abgeschaltet:** Schalter „Background refresh“ aus. Der periodische Task wird entfernt, ein Lauf bricht sofort mit „disabled“ ab.

Ein Hintergrundlauf startet nie einen Transaktions-Full-Sync und verändert bei Autorisierungsfehlern den Verbindungsstatus nicht; das entscheidet der nächste Vordergrundstart.

## Integrationstest (Demo-Modus)

`flutter test integration_test -d <Gerät>` führt `integration_test/demo_flow_test.dart` aus: Onboarding → Demo, alle Bereiche, Kennzahlwechsel, Long-Press-Ablesewert, CSV-Export (Teilen-Dialog abgefangen) und Sprachwechsel. Er benötigt keine Zugangsdaten.

**Achtung:** Flutter deinstalliert die App nach dem Lauf. Eingerichtete Verbindungen auf dem Gerät gehen verloren; danach `./do install` und neu verbinden.

Stand: grün auf dem Android-Emulator (Pixel 9 Pro Fold, API 36). iOS-Simulator steht aus (benötigt macOS).
