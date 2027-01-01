# Proposal

## Why

Am 1. Januar entfällt die Karte „Dieses Jahr“, weil noch kein Tag des neuen Jahres abgeschlossen ist, und ab dem 2. Januar zeigt sie nur das neue Jahr. Das abgeschlossene Vorjahr ist damit in der Übersicht nicht mehr zu sehen. Der Nutzer möchte es dauerhaft sehen und nimmt dafür mehr geladene und gespeicherte Daten in Kauf.

## What Changes

- Neue Zeitraumkarte **„Letztes Jahr“** (1. Januar bis 31. Dezember des Vorjahres) direkt nach „Dieses Jahr“, mit Vergleich zum vorletzten Jahr. Sie erscheint an jedem Tag des Jahres, in der Übersicht und in der AdMob-Übersicht.
- „Dieses Jahr“ entfällt am 1. Januar weiterhin.
- Die Tagesreihe der Übersicht reicht bis zum 1. Januar des vorletzten Jahres zurück (2 bis 3 statt 1 bis 2 Jahre). Es bleibt bei einer Anfrage je RevenueCat-Projekt.
- Die AdMob-Historie wird bis zum 1. Januar des vorletzten Jahres geladen (24 bis 35 Monate) statt genau 24 Monate. Eine nach der alten Grenze beendete Historie wird bei Bedarf fortgesetzt.
- **Fehlerbehebung:** „Letzter Monat“ und „Letztes Jahr“ verwenden für beide Quellen denselben Kalenderzeitraum. Bisher kann „Letzter Monat“ rund um einen Monatswechsel RevenueCat-Umsatz des einen Monats mit AdMob-Einnahmen eines anderen Monats addieren, wenn die AdMob-Zeitzone von UTC abweicht.
- Die Demo-Daten decken die neue Karte und ihren Vergleichszeitraum ab.

Nicht enthalten: ein frei wählbares Jahr, neue Zeiträume auf den Detail- und Analyseseiten, eine Änderung an „Dieses Jahr“ oder „Dieser Monat“.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `period-comparison`: Karte „Letztes Jahr“ mit Vergleichszeitraum; gleicher Kalenderzeitraum beider Quellen bei „Letzter Monat“ und „Letztes Jahr“.
- `admob-reporting`: Historie und Lückenschluss reichen bis zum 1. Januar des vorletzten Jahres statt 24 Monate.

## Impact

- **Domain:** `app/lib/domain/period_cards.dart`, `overview.dart`, `load_plan.dart` (folgt aus den Karten)
- **AdMob-Sync:** `app/lib/sources/admob/admob_sync.dart`, `app/lib/repositories/real_repositories.dart`, Fortschritt in `app/lib/features/admob/admob_screen.dart`
- **Oberfläche:** Titel und Vergleichstext in `app/lib/features/admob/admob_overview.dart`, zwei neue Texte in allen Sprachen
- **Demo:** `app/lib/sources/demo/demo_generator.dart`
- **Datenmenge:** höchstens 1.096 Tageswerte je RevenueCat-Projekt und Aktualisierung (gemessen rund 140 KB, 1,1 s); bis zu 11 zusätzliche AdMob-Monatsabrufe, einmalig beim Nachladen
- Keine Änderung am Datenbankschema, keine neue Abhängigkeit, keine neue Berechtigung
