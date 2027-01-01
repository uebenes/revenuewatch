# Proposal

## Why

Der Kopf der Hauptbereiche reserviert über dem Titel eine eigene Zeile für Aktionen und DEMO-Kennzeichen. In RevenueCat und AdMob steht dort nur das Konfigurations-Symbol, und weil der Kopf nicht mitscrollt, fehlt dieser Platz dauerhaft für den Inhalt. Der CSV-Export auf der Übersicht wird nicht gebraucht; ohne ihn bliebe die Zeile dort ganz leer.

## What Changes

- Aktionen und DEMO-Kennzeichen stehen in der Titelzeile statt in einer eigenen Zeile darüber. Das gilt für alle vier Hauptbereiche und gibt dem Inhalt rund 50 logische Pixel mehr Höhe.
- Der Bereichstitel bleibt einzeilig und wird bei Platzmangel (schmales Gerät, große Systemschrift) kleiner dargestellt, statt umzubrechen.
- Der CSV-Export auf der Übersicht entfällt samt Teilen-Button. Detailseiten von RevenueCat und die AdMob-Analyse behalten ihren Export.

Nicht enthalten: Website-Texte, Store-Texte und neue Screenshots für Stores, README und Website.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `app-shell`: neue Anforderung an den kompakten Kopf der Hauptbereiche.
- `revenue-charts`: „CSV-Export der gewählten Kurve“ wird durch „CSV-Export auf Detail- und Analyseseiten“ ersetzt; der Export des 30-Tage-Verlaufs der Übersicht entfällt.
- `combined-overview`: „Umsatzbasis der Übersicht“ nennt den Export nicht mehr.

## Impact

- Code: `app/lib/features/common/header.dart`, `app/lib/features/overview/overview_screen.dart`, `app/lib/features/charts/csv_export.dart`, Kommentar in `app/lib/app/tabs.dart`.
- Tests: `header_actions_test.dart`, `shell_test.dart`, `blocks_test.dart`, `overview_screen_test.dart`, `csv_export_test.dart`; neu erzeugte Goldens `blocks_*`, `overview_*` und `overview_sheet_*`.
- Abhängigkeiten, Daten und Übersetzungen bleiben unverändert; `share_plus` und der Text „CSV exportieren“ werden weiter gebraucht.
- Die Website wirbt damit, jedes Diagramm als CSV teilen zu können. Für das 30-Tage-Diagramm der Übersicht stimmt das danach nicht mehr.
