# Tasks

Pfade relativ zu `app/`, sofern nicht anders angegeben. Entscheidungen D1–D7: siehe design.md.

## 1. Karte „Letztes Jahr“

- [x] 1.1 `CardPeriod.lastYear` und die Karte in `lib/domain/period_cards.dart` ergänzen (D1), Doc-Kommentar anpassen. Prüfen mit `test/domain/period_cards_test.dart`: 9. Dezember, 1. Januar (Karte da, „Dieses Jahr“ nicht), 2. Januar, Schaltjahr 2028 aus Sicht von 2029
- [x] 1.2 Texte `cardLastYear` und `cmpPrevYear` in allen ARB-Dateien ergänzen (D7), Kopien und generierten Code erzeugen, `cardPeriodTitle` und `cardPeriodCompare` in `lib/features/admob/admob_overview.dart` erweitern. Prüfen: `dart run tool/check_arb.dart` meldet 12 vollständige Sprachen, `flutter test test/l10n` und `flutter analyze` sind fehlerfrei
- [x] 1.3 Ladeplan absichern (D2): `test/domain/load_plan_test.dart` erwartet am 9.12.2026 den Beginn 01.01.2024 und am 1.1.2027 den Beginn 01.01.2025; Kommentar und Testnamen („ohne Jahreskarte“) anpassen
- [x] 1.4 Karte in Übersicht und AdMob-Übersicht per Widget-Test prüfen: `period-lastYear` erscheint als letzte Karte, auch am 1. Januar, und öffnet das Sheet mit demselben Betrag (`overview_screen_test.dart`, `overview_sheet_test.dart`, `admob_screen_test.dart`, `layout_360_test.dart`)

## 2. Gleicher Kalenderzeitraum beider Quellen

- [x] 2.1 In `overviewCards` (`lib/domain/overview.dart`) den AdMob-Zeitraum für `lastMonth` und `lastYear` von der RevenueCat-Karte übernehmen, wenn beide Quellen verbunden sind (D3); Regel im Kopfkommentar der Datei ergänzen. Prüfen mit `test/domain/overview_test.dart`: alle vier Szenarien der Anforderung „Gleicher Kalenderzeitraum beider Quellen“, dazu die unveränderte Abgrenzung von „Gestern“ je Quelle

## 3. AdMob-Historie

- [x] 3.1 `oldestReportDay` auf den 1. Januar des vorletzten Jahres umstellen, `backfillMonths` entfernen, `backfillPercent` anpassen (D4), Kommentare aktualisieren. Prüfen: `test/sources/admob_sync_test.dart` (ältester Abruf bei Stand August 2026 ist Januar 2024; Lückenschluss bis zur neuen Grenze) und der Fortschrittstest in `test/features/admob_screen_test.dart` (Cursor sechs Monate zurück bei 31 Monaten → 19 %)
- [x] 3.2 Vollständigkeit der Historie als reine Funktion, verwendet in `backfillStep` und `RealAdMobRepository.snapshot` (D5). Prüfen mit Tests: nach alter Grenze beendet → wird bis zur neuen Grenze fortgesetzt und bleibt danach beendet; wegen zwölf leerer Monate beendet → keine Anfrage; ohne jede Daten beendet → keine Anfrage; Grenze erreicht → keine Anfrage; vorhandene Tage bleiben erhalten

## 4. Demo-Daten

- [x] 4.1 Reihen verlängern und Lücken in den Dezember des vorletzten Jahres legen (D6, `lib/sources/demo/demo_generator.dart`). Prüfen mit `test/sources/demo_generator_test.dart` für Stände im Januar, Juni und Dezember: „Letztes Jahr“ ist vollständig, „Dieses Jahr“ hat ein Delta, die Lücken liegen in den letzten 24 Monaten, Wiederholung liefert gleiche Werte
- [x] 4.2 Golden-Bilder, die Demo-Daten zeigen, neu erzeugen und die neuen Bilder ansehen; Tests mit festen Demo-Werten anpassen. Prüfen: `flutter test test/features test/sources` ist grün

## 5. Gesamtprüfung

- [x] 5.1 Live-Test in `test/live/rc_live_test.dart` ergänzen: Brutto-Tagesreihe über drei volle Kalenderjahre liefert jeden Tag. Zeile „Charts“ in `docs/TESTING.md` ergänzen. Prüfen mit `./do test --live test/live/rc_live_test.dart` im Repository-Stamm
- [x] 5.2 Gesamte Testsuite und `flutter analyze` ausführen (ein einziger Testprozess, `-j 16`); beides ohne Fehler
- [x] 5.3 In der App mit echten Daten prüfen: „Letztes Jahr“ erscheint in Übersicht und AdMob-Übersicht, das Sheet zeigt je Projekt den Umsatz, und der älteste geladene AdMob-Tag ist bekannt. Ergebnis samt RevenueCat-Messung aus design.md in `docs/VERIFICATION.md` festhalten (keine Umsätze, keine Keys). Ist keine AdMob-Anmeldung möglich, das dort als offen vermerken
