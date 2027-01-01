# Tasks

## 1. CSV-Export der Übersicht entfernen

- [x] 1.1 In `app/lib/features/overview/overview_screen.dart` den `ShareButton` aus dem Kopf und `_exportCsv` entfernen, dazu die nur dafür nötigen Importe (`csv_export.dart`, `rcCsvBasis`, ggf. `rc_filters.dart`); im Widget-Test „Teilen-Button vorhanden, wenn Daten da sind“ (`overview_screen_test.dart`) stattdessen prüfen, dass mit Daten kein `share-button` erscheint; geprüft mit `./do test test/features/overview_screen_test.dart`
- [x] 1.2 In `app/lib/features/charts/csv_export.dart` `OverviewCsvRow` und `buildOverviewCsv` entfernen, dazu die Tests „CSV der Übersicht …“ (`overview_screen_test.dart`) und „Export der Übersicht mit Netto …“ (`csv_export_test.dart`); `buildCsv`, `csvFileName`, `shareCsv`, `rcCsvBasis` und `ShareButton` bleiben; geprüft mit `./do test test/features/csv_export_test.dart test/features/overview_screen_test.dart test/features/revenuecat_screen_test.dart test/features/admob_screen_test.dart` und einer Suche nach `OverviewCsv` ohne Treffer in `app/lib` und `app/test`
- [x] 1.3 Kommentare anpassen, die das Teilen in der Übersicht nennen (`ShareButton` und `LargeTitleHeader.actions` in `header.dart`, Kopf der Übersicht in `app/lib/app/tabs.dart`); geprüft durch Suche nach „Teilen“ in `app/lib`

## 2. Kompakter Kopf

- [x] 2.1 `LargeTitleHeader` in `app/lib/features/common/header.dart` umbauen: eine Zeile, mindestens 44 px hoch, mit Titel links, Aktionen rechts und DEMO-Kennzeichen ganz rechts; Titel einzeilig und bei Platzmangel herunterskaliert (design.md Entscheidungen 1 und 2); Schlüssel `large-title` und Überschrift-Semantik bleiben; geprüft mit `./do test test/app test/features/blocks_test.dart` (Golden-Abweichungen der Bausteine folgen in 2.4)
- [x] 2.2 Tests in `app/test/app/header_actions_test.dart` ergänzen: Symbol und Titel vertikal auf gleicher Höhe in RevenueCat und AdMob; Reihenfolge Titel, Symbol, DEMO; Titel in allen vier Bereichen auf derselben Höhe; geprüft mit `./do test test/app/header_actions_test.dart`
- [x] 2.3 Test für 360 px Breite, 200 % Schrift und Demo-Modus ergänzen: Titel „RevenueCat“ einzeilig, innerhalb des Kopfs und links vom Symbol, kein Überlauf; geprüft mit `./do test test/app/header_actions_test.dart test/app/shell_test.dart test/features/layout_360_test.dart`
- [x] 2.4 Goldens neu erzeugen mit `./do test --update-goldens test/features/blocks_test.dart test/features/overview_golden_test.dart`; geprüft durch Ansehen der geänderten Bilder: nur der Kopf und die dadurch verschobenen Inhalte weichen ab

## 3. Gesamtprüfung

- [x] 3.1 `flutter analyze` in `app/` ohne Befunde und `./do test` vollständig grün (nur ein Testlauf gleichzeitig)
- [x] 3.2 Sichtprüfung im Emulator mit `./do run`, im Demo-Modus und möglichst mit verbundenen Quellen: alle vier Bereiche hell und dunkel, Abstand zur Statusleiste, Symbol in RevenueCat und AdMob öffnet die Verbindungsseite, Übersicht ohne Teilen-Button, Export auf einer Detailseite weiterhin möglich
