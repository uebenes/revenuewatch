# Tasks

Alle Pfade relativ zu `app/`; Tests laufen aus dem Repo-Stamm mit `./do test <Pfad>`. Szenarionamen beziehen sich auf die Delta-Specs dieses Changes.

## 1. RevenueCat-Übersicht schneller laden

- [x] 1.1 Chart-Limiter ohne Mindestabstand (design.md Entscheidung 1), Audience-Limiter unverändert. Messwerte aus design.md in `docs/VERIFICATION.md` übernehmen. Verifikation: `test/sources/rc_client_test.dart` zeigt 25 Anfragen ohne Wartezeit, die 26. erst nach Ablauf der Minute und das Anhalten nach 429; der bisherige Test „25 pro Minute und Mindestabstand“ ist angepasst.
- [x] 1.2 `runRcPlan` startet die Reihen eines Projekts gleichzeitig in Planreihenfolge und meldet jede fertige Reihe über `onResult`, bei mehreren Projekten erst nach allen; `loadRcPlan` reicht das durch (Entscheidung 2). Verifikation: Tests für „RevenueCat-Übersicht mit leerem Cache“, Fehler einer einzelnen Reihe und „Zwei Projekte unterschiedlich schnell“ sind grün; bei Detailseiten geht der Zeitraum vor der Vorperiode raus.
- [x] 1.3 `RevenueCatScreen`: aktuelle Werte zuerst einreihen (`fetchOverview` mit `onQueued` in allen Repositories samt Fakes), jede Karte einzeln aktualisieren, `LatestOnly` je Lauf. Verifikation: Widget-Tests in `test/features/revenuecat_screen_test.dart` für „Langsame Kennzahl“, „Aktuelle Werte zuerst“ und eine Aktualisierung während eines laufenden Abrufs sind grün.
- [x] 1.4 Letzter Stand nach Tageswechsel: `latestSeries` in den Repositories (echt, mehrere Projekte, Demo), Berechnung mit dem Zeitraum des Snapshots, Enddatum auf der Karte in allen Sprachdateien (Entscheidung 3). Verifikation: Repository-Test über einen Tageswechsel sowie Widget-Tests für „Erstes Öffnen am Morgen“ und „Offline am nächsten Tag“ sind grün, auch mit zwei Projekten; „Ein Projekt fällt aus“ ist nach einem Tageswechsel und das 12-Monats-Fenster über ein Schaltjahr geprüft.

## 2. Kennzahlen Netto, MRR und ARR

- [x] 2.1 `RcMetric.arr` als abgeleitete Kennzahl über `chartMetricFor`, gemeinsame Umrechnung für ARR und Netto in `domain/`, Demo-Daten anpassen (Entscheidung 4). Verifikation: `test/domain/rc_metrics_test.dart`, `test/domain/rc_kpis_test.dart` und `test/sources/demo_generator_test.dart` decken „ARR-Karte“, Summe über zwei Projekte und Lücken ab.
- [x] 2.2 `RcKpi.arr` und `RcKpi.net` mit Karten in der Reihenfolge aus Entscheidung 5; der Ladeplan bleibt bei sieben Reihen. Verifikation: Widget-Tests für „Netto der letzten 28 Tage“, sofortige Wirkung eines geänderten Netto-Modells, „Abruf für Bruttoumsatz schlägt fehl“ und „Kein zusätzlicher Abruf“ sind grün.
- [x] 2.3 Detailseiten: ARR mit Vorperiode, Statistik, Filtern und CSV-Basis; Bruttoumsatz- und Netto-Karte setzen die Basis der Seite Umsatz, Sonderfall `RcDetailPage(metric: net)` entfernen. Verifikation: Tests für „Netto-Karte öffnen“ samt Umschalten auf Brutto und „ARR exportieren“ sind grün.
- [x] 2.4 Ausgeschriebene Namen und Beschreibungen für MRR und ARR sowie „Aktuell · brutto“ in allen 14 Sprachdateien; Kennzahlliste in `../README.md` um ARR und Netto ergänzen (Entscheidung 6). Verifikation: `test/tool/check_arb_test.dart` und neue Fälle in `test/features/layout_360_test.dart` (360 Pixel, größte Schrift) sind grün; Goldens aktualisiert und visuell geprüft.

## 3. Transaktionen: heute zuerst

- [x] 3.1 Lesende Live-Probe unter `test/live/`: Welche Kunden liefern `mostRecentPurchaseAt` und `mostRecentRenewalAt` für heute und gestern, enthält eine Bedingung die andere, und wie groß ist die Verzögerung? Kunden-IDs gekürzt, keine Keys. Vorlage: `test/live/audience_probe_test.dart`; in `docs/TESTING.md` aufführen. Verifikation: Ergebnis steht in `docs/VERIFICATION.md`; design.md Entscheidung 7 nennt die verwendeten Bedingungen.
- [x] 3.2 Audience-Fenster für einen Tag nach letztem Kauf bzw. letzter Verlängerung in `lib/sources/revenuecat/audience.dart`, samt Teilung nach Store und Land. Verifikation: Unit-Tests für Bedingungen, Teilung und mehr als 50 Treffer sind grün.
- [x] 3.3 Lokal fällige Abos aus `rc_subscriptions` abfragen. Verifikation: Tests für Periodenende seit dem letzten Snapshot, innerhalb von 24 Stunden, weiter in der Zukunft und für schon geprüfte Abos sind grün.
- [x] 3.4 Schritt „Heute“ in `TxSync` vor der Zahler-Phase, ohne doppelte Prüfung im selben Lauf (über `rc_payers.checked_at`), mit Rückfall ohne Audience-Abfrage (Entscheidung 7). Verifikation: `test/sources/tx_sync_test.dart` und `test/sources/tx_sync_audience_test.dart` decken „Verlängerung eines Jahresabos“, „Neuer Käufer“, „Key ohne Audiences-Berechtigung“ eine fehlgeschlagene Prüfung und eine Unterbrechung ab.
- [x] 3.5 Mehrere Projekte: Schritt „Heute“ zuerst für alle Projekte, auch im Hintergrund-Task innerhalb des bestehenden Budgets. Verifikation: Tests für „Pull-to-Refresh mit zwei Projekten“ und `test/background/background_sync_test.dart` sind grün; die Phasenfolge in `test/repositories/multi_project_sync_test.dart` ist angepasst.
- [x] 3.6 Fortschrittstext „Heutige Käufe werden geladen“ in allen Sprachdateien. Verifikation: Widget-Test für „Fortschritt“ in `test/features/transactions_screen_test.dart` und die ARB-Prüfung sind grün.

## 4. Integration

- [x] 4.1 Gesamtlauf: `flutter analyze` ohne Befund, alle Tests grün.
- [x] 4.2 Ladezeit mit echtem Konto auf Gerät oder Emulator vor und nach dem Change messen: erste neue Karte, alle Karten, erster heutiger Kauf. Nicht per `flutter test integration_test`: Das deinstalliert die App samt Verbindungen. Verifikation: Messwerte stehen in `docs/VERIFICATION.md`.

## 5. Nachbesserung nach dem ersten Test

- [x] 5.1 Kartenreihenfolge: MRR und ARR nach „Aktive zahlende Abos“ (Entscheidung 5). Verifikation: „Kartenreihenfolge“ in `test/domain/rc_kpis_test.dart` und die Reihenfolge in `test/features/revenuecat_screen_test.dart` sind grün.
- [x] 5.2 Zahler-Phase lädt Events und Transaktionen nur bei geänderten Abos oder Käufen, Schema v6 mit `rc_payer_details` (Entscheidung 8). Verifikation: `test/sources/tx_sync_test.dart` deckt „Unveränderter Zahler“, Verlängerung, „Erstattung“, sieben Tage, Berichtswährung und die Kundensicht ab; Migrationstests und `test/data/concurrent_open_test.dart` sind grün.
- [x] 5.3 Mehrere Kundenblöcke gleichzeitig, solange das Kontingent reicht, und vorausgeladene Audience-Fenster (Entscheidungen 8 und 9). Verifikation: Tests für „Freies Kontingent“, „Kontingent fast verbraucht“, einen Fehler in einem Block und das Zeitbudget im Hintergrund sind grün.
- [x] 5.4 Live-Messung vorher und nachher mit `test/live/tx_parallel_probe_test.dart` (nur lesend). Verifikation: Messwerte stehen in `docs/VERIFICATION.md`, kein HTTP 429.
