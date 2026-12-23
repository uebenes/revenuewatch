# Tasks

Alle Pfade relativ zu `app/`; Tests laufen aus dem Repo-Stamm mit `./do test <Pfad>`. Szenarionamen beziehen sich auf die Delta-Specs dieses Changes.

## 1. Heute zuerst laden

- [x] 1.1 `RevenueCatScreen` ruft erst ab, wenn Bereich und Unteransicht sichtbar sind (Muster `TransactionsScreen`), liest den Cache aber sofort. Verifikation: Widget-Test „App-Start mit der Übersicht“ zeigt keine Kennzahl-Anfragen, ein zweiter den Abruf beim Öffnen des Bereichs; `test/features/revenuecat_screen_test.dart` ist grün.
- [x] 1.2 Frische-Grenzen für Heute in `lib/app/sync_policy.dart` (RevenueCat 2 Minuten, AdMob 15 Minuten) ergänzen; `refreshStaleProjects` nimmt die Grenze als Parameter. Verifikation: `test/app/sync_policy_test.dart` und ein Test für „Heute-Wert nach fünf Minuten“ sind grün.
- [x] 1.3 AdMob: App-Liste und Bericht in `refreshRecent` parallel abrufen, Apps zuerst speichern; Bericht ab `heute-7` statt `heute-6`, Korrekturfrist unverändert; `RealAdMobRepository.refresh()` als Single-Flight; `AdMobSnapshot.recentAt` (design.md Entscheidung 3). Verifikation: `test/sources/admob_sync_test.dart` deckt „AdMob gerade verbunden“, parallele Abrufe, unveränderte Auswahlregel für neue Apps, einen gemeinsamen Abruf bei zwei gleichzeitigen Aufrufen und `recentAt` nach einem Backfill-Schritt ab.
- [x] 1.4 `OverviewScreen._load` auf drei unabhängige Jobs umbauen: Heute bucht den Limiter vor der Tagesreihe, nach jedem Job neu lesen und dessen Ladezustand entfernen, Platzhalter statt flackernder Teilsumme (design.md Entscheidung 1). Verifikation: `test/features/overview_screen_test.dart` deckt „Tagesreihe ist langsam“, „AdMob schlägt fehl“, „App-Start“ und zwei Projekte mit verschieden schnellen Antworten ab.
- [x] 1.5 Übersicht bei Rückkehr in die App und beim Wechsel in den Bereich aktualisieren; auf `TxSyncState.revision` gebündelt sowie auf `dataVersionProvider` und `backfillProgressProvider` den Cache neu lesen; bei „wieder online“ laden (design.md Entscheidung 8). Verifikation: Widget-Tests für „App nach einer Stunde wieder öffnen“, „Kurz gewechselt“, „Wieder online“, Tageswechsel im Hintergrund und Neulesen nach Sync, App-Auswahl und Backfill-Schritt sind grün.

- [x] 1.6 Zuerst einen fehlschlagenden Test schreiben, der die AdMob-Lücke nach 14 Tagen Pause zeigt; dann `backfillStep` um das Schließen von Lücken erweitern (design.md Entscheidung 10). Verifikation: `test/sources/admob_sync_test.dart` deckt „App zwei Wochen nicht geöffnet“, „Letzter Tag vor der Pause“, „Bereits vorhandene Lücke“, „Unterbrochen“, „Keine Lücke“, eine Lücke über mehrere Monate und eine Lücke bei unfertiger Historie ab.
- [x] 1.7 `AdMobSnapshot.hasGaps` und Auslösen in `AdMobScreen` nach jeder erfolgreichen Aktualisierung, ohne Fortschrittsbalken und ohne parallelen zweiten Lauf. Verifikation: Tests in `test/features/admob_screen_test.dart` zeigen das Nachladen nach einer von der Übersicht ausgelösten Aktualisierung und dass die Heute-Werte vorher erscheinen.

## 2. Vergleich für Heute

- [x] 2.1 Reine Funktionen in `lib/domain/rc_today.dart` und `lib/domain/overview.dart`: Vergleichswert RevenueCat über den Index-Anteil, AdMob anteilig nach Kontozeit, Vergleich der Summe (design.md Entscheidung 4). Verifikation: Unit-Tests decken „Vergleich bis zur gleichen Uhrzeit“, „Mittags“, „Älterer Stand“, „Grundlage fehlt“, Umsatz 0, „Nur Käufe in anderer Währung“, Tage mit 23 und 25 Stunden, Teilsumme über Projekte und abweichende Währungen ab.
- [x] 2.2 Repositories (echt, mehrere Projekte, Demo) liefern je Projekt Tagesumsatz der Vorwoche, Index-Summen und Index-Stand; Tageswert direkt aus `RcChartPoints`; `todayDelta`, `todayDeltaOf` und `RcTodayIndex` entfernen. Verifikation: Repository-Tests decken „Index einige Stunden alt“, „Index nicht vollständig geprüft“, „Ein Projekt noch nicht geprüft“ und den ersten Start eines Tages ohne neue Tagesreihe ab; `grep -rn "todayDeltaOf\|RcTodayIndex" lib` findet nichts.
- [x] 2.3 Demo-Daten: AdMob-Heute wächst mit der Tageszeit, `recentAt` ist die aktuelle Uhrzeit (design.md Entscheidung 9). Verifikation: `test/sources/demo_generator_test.dart` prüft Wachstum, Determinismus je Tag und zu mehreren Uhrzeiten einen plausiblen Vergleich der Summe.
- [x] 2.4 Heute-Karte: Vergleich unter der Summe mit „ca.“, Vergleichstext, Fall Vergleichswert 0, Stand-Uhrzeit für AdMob, Screenreader-Text; Erklärung im Info-Sheet. Texte in allen Sprachdateien unter `lib/l10n`. Verifikation: Widget-Tests für „Vergleich am Mittag“, „Vorwoche ohne Umsatz“, „Beide Werte null“, „Heute am Nachmittag“ und „Näherung erklären“ sowie `test/tool/check_arb_test.dart` und `test/l10n` sind grün.

## 3. Umsatzbasis Brutto oder Netto

- [x] 3.1 `AppSettings.overviewBasis` speichern und laden (`overview_basis`, Standard brutto, unbekannter Wert → brutto). Verifikation: Test für Speichern, Laden, Standard und unbekannten Wert ist grün.
- [x] 3.2 Umrechnung beim Aufbau von `OverviewInput` für Tageswerte, Heute-Wert und Vergleichswert; Kennzeichnung „Netto (Modell)“ an der Heute-Karte, Prozentsätze im Info-Sheet. Verifikation: Tests für „Auf Netto umstellen“ (90,00 € aus 85,00 € und 5,00 €, ohne Anfrage), „Netto-Modell ändern“, „Netto-Modell bei Brutto ändern“ und „Übersicht mit Umsatzbasis Netto“ sind grün.
- [x] 3.3 Auswahl „Umsatz in der Übersicht“ in den Einstellungen über dem Netto-Modell, Texte in allen Sprachdateien. Verifikation: `test/features/settings_screen_test.dart` prüft Standard und Umschalten; ARB-Prüfung ist grün.
- [x] 3.4 CSV der Übersicht nennt die Basis mit Prozentsätzen. Verifikation: `test/features/csv_export_test.dart` deckt „Export der Übersicht mit Netto“ und den unveränderten Brutto-Export ab.

## 4. Detail-Sheets

- [x] 4.1 `TxDao`: Aggregat je Zeitraum (Anzahl neu, Verlängerung, einmalig, erstattet; Top-5-Produkte nach Umsatz in Berichtswährung) und letzte Käufe eines Tages, über `TransactionsRepository` auch im Demo-Modus. Verifikation: Tests mit mehreren Projekten, Erstattungen und anderer Währung sind grün.
- [x] 4.2 Sheet für Zeitraumkarten (`lib/features/overview/overview_sheet.dart`) nach design.md Entscheidung 7, `PeriodCard.onTap` anbinden, `AppShareList` wiederverwenden. Verifikation: Widget-Tests für „Karte Gestern antippen“, „Nur eine Quelle“, „Zusammensetzung“, „Index unvollständig“, „Zwei Projekte“ und „Letzte 7 Tage“ sind grün; die Beträge im Sheet entsprechen der Karte in beiden Umsatzbasen.
- [x] 4.3 Sheet für die Heute-Karte mit Vorwochenwerten und letzten Käufen; Info-Symbol bleibt eigenes Ziel. Verifikation: Widget-Tests für „Heute antippen“, „Noch kein Kauf“, fehlenden Vergleichswert und „Info-Symbol“ sind grün.
- [x] 4.4 Texte in allen Sprachdateien, Schaltflächen-Semantik der Karten, Layout bei 360 Pixeln und größter Schrift. Verifikation: neue Fälle in `test/features/layout_360_test.dart` und die ARB-Prüfung sind grün.

## 5. Integration

- [x] 5.1 Demo-Modus durchgängig prüfen: Heute-Vergleich, Sheets, beide Umsatzbasen. Verifikation: Tests für „Heute im Demo-Modus“ und „Detail-Sheet im Demo-Modus“ sind grün.
- [x] 5.2 Gesamtlauf: `flutter analyze` ohne Befund, alle Tests grün, Goldens der Übersicht aktualisiert und visuell geprüft.
- [x] 5.3 Ladezeit mit echten Konten auf Gerät oder Emulator messen (Kaltstart und Rückkehr aus dem Hintergrund): Zeit bis zum neuen RevenueCat- und AdMob-Wert vor und nach dem Change in `docs/VERIFICATION.md` eintragen. Nicht per `flutter test integration_test` messen: Das deinstalliert die App samt Verbindungen. Verifikation: Beide Heute-Werte erscheinen, bevor die Tagesreihe geladen ist.

## 6. Nachtrag: Vergleich rechts und im Bereich AdMob

- [x] 6.1 Übersicht: Vergleich der Heute-Summe rechts neben der Summe, bei großer Schrift darunter. Verifikation: Widget-Test für „Vergleich am Mittag“ prüft die Lage, `test/features/layout_360_test.dart` ist grün, Goldens aktualisiert und visuell geprüft.
- [x] 6.2 AdMob-Übersicht: angenäherter Vergleich rechts auf der Heute-Karte. Verifikation: Widget-Tests für „AdMob-Heute mit Vergleich“ und „AdMob-Vorwochentag fehlt“ sind grün.
