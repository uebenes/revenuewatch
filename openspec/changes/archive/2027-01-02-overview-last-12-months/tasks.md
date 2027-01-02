# Tasks

Pfade relativ zu `app/`, sofern nicht anders angegeben. Entscheidungen D1–D6: siehe design.md.

## 1. Monatswerte

- [x] 1.1 `overviewMonthsRange` in `lib/domain/load_plan.dart` ergänzen und in `overviewPlan` einbeziehen (D1). Prüfen mit `test/domain/load_plan_test.dart`: 9.12.2026 → 01.12.2025 bis 30.11.2026, 1.1.2027 → Jahr 2026, der Zeitraum liegt an jedem Monatsersten und -letzten eines Jahres in der geladenen Reihe; die vorhandenen Erwartungen an `overviewPlan` bleiben unverändert
- [x] 1.2 `overviewMonthBars` in `lib/domain/overview.dart` ergänzen, Kopfkommentar der Datei anpassen (D2). Prüfen mit `test/domain/overview_test.dart`: zwölf Monate in Reihenfolge, letzter Balken gleich der Karte „Letzter Monat“, AdMob-Beginn mitten im Monat, ganz fehlender Anteil ist null und nicht 0, nur eine Quelle, abweichende Währung, fehlendes Projekt, Monatswechsel mit America/Los_Angeles

## 2. Anzeige

- [x] 2.1 Achsenformat in `lib/core/format.dart` ergänzen (D4). Prüfen mit `test/core/locale_format_test.dart`: 5.000, 2,50, 0 und 20.000 auf Deutsch und Englisch, dazu JPY
- [x] 2.2 Diagramm und Legende in ein gemeinsames Widget auslagern und den Verlauf „Letzte 12 Monate“ unter „Letzte 30 Tage“ einfügen (D3); Kommentar in `lib/features/charts/stacked_bars.dart` anpassen. Vorhandene Tests in `test/features/overview_screen_test.dart` auf den jeweiligen Verlauf eingrenzen. Prüfen mit neuen Widget-Tests: Reihenfolge der Abschnitte, Ablesen eines Monats mit Jahr, Summe und Anteilen, unvollständiger Monat, „ohne Projekt B“, Wechsel auf Netto ohne Abruf, nur eine Quelle
- [x] 2.3 Layout bei 360 dp und 200 % Schrift prüfen: `test/features/layout_360_test.dart` ist grün und baut den neuen Verlauf mit auf
- [x] 2.4 Funktionsliste in `README.md` (Repository-Stamm) um den 12-Monats-Verlauf ergänzen. Prüfen: Der Text nennt beide Verläufe

## 3. Gleiche Währung

- [x] 3.1 Währungswechsel in `lib/sources/admob/admob_sync.dart` und `RealAdMobRepository.snapshot` umsetzen (D5). Prüfen mit `test/sources/admob_sync_test.dart`: EUR → USD lädt Tage und Historie neu und hinterlässt nur USD-Zeilen; Fehler beim ersten Abruf behält EUR; vermischter Altbestand wird ohne Abruf nicht addiert und beim nächsten Abruf repariert; Wechsel während des Nachladens; dauerhaft abweichende Antwortwährung gilt nicht als veraltet
- [x] 3.2 Übersicht und AdMob-Bereich rufen nach einem Wechsel sofort ab; die Nachlade-Schleife verwendet das aktuelle Repository (D5). Prüfen mit Widget-Test in `test/features/admob_screen_test.dart`: Wechsel auf USD bei frischem Stand löst Abruf und Historie in USD aus
- [x] 3.3 Balken nur in gleicher Währung stapeln, AdMob-Betrag in eigener Währung ablesen, Hinweis unter beiden Verläufen (D6, `lib/features/charts/stacked_bars.dart`, `overview_screen.dart`). Prüfen mit Widget-Test in `test/features/overview_screen_test.dart`

## 4. Gesamtprüfung

- [x] 4.1 Gesamte Testsuite und `flutter analyze` ausführen (ein einziger Testprozess, `-j 16`); beides ohne Fehler. Weichen Golden-Bilder ab, neu erzeugen und ansehen
- [x] 4.2 Verlauf in der App ansehen (erfolgt mit den echten Daten im Emulator statt im Demo-Modus), hell und dunkel, auf Deutsch: zwölf Balken, Achse nicht gekürzt, Ablesen funktioniert, Scrollen über dem Diagramm löst nichts aus
