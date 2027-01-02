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
   { "RC_API_KEY": "sk_…", "RC_API_KEY_2": "sk_…", "RC_PROJECT_ID": "" }
   ```
   `RC_PROJECT_ID` leer → erstes Projekt, das der Key sieht. `RC_API_KEY_2` gehört zu einem zweiten
   Projekt; ohne ihn entfallen die Prüfungen mit zwei Projekten.
2. Ausführen:
   ```bash
   ./do test --live test/live
   ```

Umfang (`test/live/rc_live_test.dart`):

| Prüfung | Inhalt |
|---|---|
| Übersicht | `/metrics/overview` liefert MRR, aktive Abos, aktive Kunden (28 Tage) |
| Charts | alle Kennzahlen × Tag/Woche/Monat über 24 Monate (Aktive Kunden: 28 Tage, nur Tag); Punktanzahl ≤ Perioden, Punkte im Zeitraum, Prozentwerte nicht × 100; Brutto-Tagesreihe über drei volle Kalenderjahre (Karte „Letztes Jahr“ samt Vergleich) liefert jeden Tag |
| Projektsperre | Pfade auf fremde Projekte werden nicht angefragt |
| Transaktionsquellen | eine Seite der Kundenliste |
| Zwei Projekte (`RC_API_KEY_2`) | Umsatz, Übersicht und Heute-Wert mit je einem Key; Summe entspricht den einzelnen Projekten |

Transaktions-Sync (`test/live/tx_sync_live_test.dart`, nur lesend, In-Memory-DB): misst eine
Vervollständigungs-Etappe (Standard 60 s, `--dart-define=TX_LIVE_SECONDS=…`), das Fortsetzen ab
Checkpoint und die Zahler-Aktualisierung. Messung vom 2026-12-09 (Projekt mit > 20.000 Kunden,
Abos und Einmalkäufe je Kunde parallel abgefragt): erster Zahler nach 1,6 s, etwa 930 geprüfte
Kunden pro Minute, 18 Zahler in 1,6 s aktualisiert. Ohne Einmalkauf-Abfrage waren es etwa 1.100
Kunden pro Minute.

Ein weiterer Test in derselben Datei synchronisiert zwei Projekte mit je einem Key in eine Datenbank
(`RC_API_KEY_2`). Projektliste und Icons prüft `test/live/rc_projects_probe_test.dart`.

Audience-Abfrage (`test/live/audience_probe_test.dart`, nur lesend, Kunden-IDs gekürzt, keine
E-Mail-Adressen in der Ausgabe):

```bash
./do test --live test/live/audience_probe_test.dart
```

Zählt die Zahler über `firstPurchaseAt`-Fenster, halbiert jedes Fenster mit mehr Treffern als
gelieferten Kunden und gibt je Fenster `total_customers`, `is_approximate` und die Zahl im
`customer_sample` aus. Prüft, dass die Summe der Blätter ohne Duplikate der Zahl von
`firstPurchaseAt isNotEmpty` entspricht. Legt `total_spent` und Status je gekürzter Kunden-ID in
`app/.secrets/audience_snapshot.json` ab und vergleicht beim nächsten Lauf damit (Änderungen ohne
Kauf entstehen durch den Wechselkurs, siehe Change `audience-based-payer-sync`, design.md).
Messung vom 2026-12-22 (20.587 Kunden, 242 Zahler): 20 Preview-Anfragen, 10 Blätter, rund 35 s.

Anfragen und Tempo des Syncs (`test/live/tx_parallel_probe_test.dart`, nur lesend, gibt nur Zählwerte und
Zeiten aus, rund 4,5 Minuten): Anfragen je Endpunkt, Antwortzeiten, Verbrauch laut Header und
HTTP 429 für Erstaufbau, Zahler-Aktualisierung mit und ohne Änderungen und Vervollständigung.

Heutige Käufe (`test/live/audience_today_probe_test.dart`, nur lesend, Kunden-IDs gekürzt, keine
Beträge):

```bash
./do test --live test/live/audience_today_probe_test.dart
```

Vergleicht, welche Kunden `mostRecentPurchaseAt` und `mostRecentRenewalAt` für heute, gestern und
die letzten 30 Tage liefern, mit den Abo-Perioden und Einmalkäufen aller Zahler, und gibt das Alter
der Ereignisse seit gestern aus. Dauer bei 243 Zahlern rund 40 s; Ergebnis in `VERIFICATION.md`.

Vergleich Audience-Abfrage gegen Rückfall-Scan (zweiter Test in `tx_sync_live_test.dart`; der
Rückfall läuft standardmäßig `TX_LIVE_SECONDS` lang, vollständig mit
`--dart-define=TX_LIVE_FULL=true`). Messung vom 2026-12-22, vollständig: Audience-Abfrage 237
Zahler in 68 s (19 Preview-, 984 Customer-Anfragen, keine Kundenliste); Rückfall-Scan dieselben
237 Zahler in 1.145 s (41.674 Customer-Anfragen, 206 Seiten der Kundenliste).

Die Live-Testdateien setzen `HttpOverrides.global = null`, weil das Test-Binding aus
`test/flutter_test_config.dart` echte HTTP-Anfragen sonst mit Status 400 beantwortet.

Bekannte Eigenheit: RevenueCat liefert die Churn-Rate netto und damit an einzelnen Tagen auch
**negativ** (Reaktivierungen > Kündigungen). Die App zeigt den Wert unverändert.

Die Läufe benötigen knapp eine Minute, weil der Client das RevenueCat-Limit für Charts
(25 Anfragen/Minute) einhält. Ausgaben enthalten keine Keys.

AdMob-Live-Prüfungen erfolgen manuell in der App (OAuth benötigt eine interaktive Anmeldung), siehe
`app-store-release` 5.3 bzw. `VERIFICATION.md`.

## Hintergrund-Aktualisierung manuell prüfen

Die Hintergrund-Aktualisierung läuft als `workmanager`-Task `org.smartdeer.revenuewatch.refresh` (etwa stündlich, nur mit Netzwerk). Wann sie wirklich läuft, entscheidet das Betriebssystem.

- **Android (Debug-Build):** In den Einstellungen „Debug: run background refresh now“ antippen. Der Task wird einmalig über WorkManager eingeplant. Im Log erscheint dann kein Fehler, und beim nächsten Öffnen ist der „Stand“ aktualisiert. Alternativ: `adb shell cmd jobscheduler run -f org.smartdeer.revenuewatch <job-id>`.
- **iOS (nur echtes Gerät oder Simulator mit Xcode):** App in Xcode starten, in den Hintergrund schicken, pausieren und in der LLDB-Konsole ausführen:
  `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"org.smartdeer.revenuewatch.refresh"]`
- **Abgeschaltet:** Schalter „Background refresh“ aus. Der periodische Task wird entfernt, ein Lauf bricht sofort mit „disabled“ ab.

Ein Hintergrundlauf aktualisiert die Zahler (höchstens die halbe Restzeit) und setzt danach die Vervollständigung der Transaktionshistorie bis kurz vor Budgetende fort (iOS etwa 25 s, Android 4 min). Bei Autorisierungsfehlern verändert er den Verbindungsstatus nicht; das entscheidet der nächste Vordergrundstart.

Fortschritt der Vervollständigung prüfen: Im Bereich Transaktionen zeigt die Abdeckungskarte „Completing history in the background · N customers checked“. Nach einem Hintergrundlauf ist N beim nächsten Öffnen gestiegen.

## Liquid Glass auf echten Geräten

Die Testumgebung zeichnet Glas immer ohne Brechung (Lite Glass), auch in den Goldens. Linse, Bildrate und
das Zusammenspiel mit dem Werbebanner sind nur auf Geräten zu sehen. Vor einem Release und nach jedem
Update von `liquid_glass_easy` durchgehen.

Geräte:

- **Schwaches Android-Gerät** (echtes Gerät): Bildrate. Im Profile-Modus messen
  (`flutter run --profile -d <Gerät> --dart-define-from-file=.secrets/app.json`, danach `P` für die
  Rasterzeiten) und mit dem letzten Stand vergleichen.
- **Android-Emulator** (OpenGL ES): Brechung nicht gespiegelt oder versetzt.
- **iPhone** (echtes Gerät): Glas neben dem Werbebanner.

Auf jedem Gerät, jeweils in Hell **und** Dunkel sowie mit **und** ohne Werbebanner:

- [ ] **Erster Start:** Nach dem Kaltstart springt das Glas der Navigation nicht sichtbar um.
- [ ] **Scrollen:** Eine Liste mit Diagramm und großen Beträgen unter der Navigation durchscrollen. Der
      Inhalt erscheint am Rand gebrochen und in der Fläche weichgezeichnet, ohne zusätzliches Ruckeln.
- [ ] **Lesbarkeit:** Alle vier Beschriftungen und Symbole bleiben dabei lesbar (Kontrast mindestens 4,5 : 1).
- [ ] **Flächen:** Kein Glas ist schwarz, leer, gespiegelt oder doppelt getönt, auch nicht direkt am Banner.
- [ ] **Tabwechsel:** Die Markierung wechselt wie bisher, keine Glaspille gleitet über die Navigation.
- [ ] **Seitenwechsel:** Kennzahl öffnen und zurück, auf Android auch mit langsam gezogener Zurück-Geste
      (Vorschau), auf iOS mit Wischen vom Rand. Glas flackert und versetzt sich nicht.
- [ ] **Kopf-Schaltflächen:** Konfiguration, Zurück, Info und Teilen zeigen Glas mit Lichtkante an der
      gewohnten Stelle und reagieren auf Tipp.
- [ ] **Liste überziehen:** Detailseite am Anfang weiter nach unten ziehen. Zurück, Info und Teilen bleiben
      sichtbar und werden nicht schwarz.
- [ ] **Schalter:** Alle fünf (Demo-Modus, Hintergrund-Aktualisierung, App-Sperre, Vergleich in der
      RevenueCat-Detailseite und in der AdMob-Analyse) antippen und ziehen. Der Griff wird beim Berühren zu
      Glas und folgt dem Finger, die Farbe wechselt, das Gerät vibriert leicht.
- [ ] **Scrollen ab einem Schalter:** Finger auf einen Schalter setzen und senkrecht wischen. Die Liste
      scrollt, der Schalter behält seinen Zustand.
- [ ] **App-Sperre abbrechen:** Einschalten und die Authentifizierung abbrechen. Der Schalter steht auf Aus.

Einmal je Plattform:

- [ ] **TalkBack bzw. VoiceOver:** Schalter werden mit Beschriftung und Zustand genau einmal angesagt, ein
      Doppeltipp schaltet um.
- [ ] **„Bewegung reduzieren“** (Android: „Animationen entfernen“): Navigation und Kopf-Schaltflächen sind
      deckend, Schalter schlicht und ohne Glas.

Ruckelt die Navigation oder sieht sie falsch aus, `navLiteGlass` in `app/lib/app/shell.dart` auf `true`
setzen: Sie zeigt dann Glas ohne Brechung.

## Integrationstest (Demo-Modus)

`flutter test integration_test -d <Gerät>` führt `integration_test/demo_flow_test.dart` aus: Onboarding → Demo, alle Bereiche, Kennzahlwechsel, Long-Press-Ablesewert, CSV-Export (Teilen-Dialog abgefangen) und Sprachwechsel. Er benötigt keine Zugangsdaten.

**Achtung:** Flutter deinstalliert die App nach dem Lauf. Eingerichtete Verbindungen auf dem Gerät gehen verloren; danach `./do install` und neu verbinden.

Stand: grün auf dem Android-Emulator (Pixel 9 Pro Fold, API 36). iOS-Simulator steht aus (benötigt macOS).
