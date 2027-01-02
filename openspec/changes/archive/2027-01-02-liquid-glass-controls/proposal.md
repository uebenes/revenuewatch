# Proposal

## Why

Navigation, Kopf-Schaltflächen und Schalter wirken heute wie einfache Milchglasflächen bzw. Material-Standard. Sie sollen das Liquid-Glass-Aussehen aktueller iOS-Versionen bekommen, mit Lichtkante und Lichtbrechung, ohne dass Bedienung, Barrierefreiheit oder Lesbarkeit leiden.

## What Changes

- Die schwebende Navigation bekommt statt der reinen Weichzeichnung eine Glasfläche, die den darunter scrollenden Inhalt am Rand bricht. Breite, Markierung und Bedienung bleiben unverändert.
- Die runden Kopf-Schaltflächen (Konfiguration, Zurück, Info, Teilen) bekommen dasselbe Glas an ihrer heutigen Position.
- Alle fünf An/Aus-Schalter (Demo-Modus, Hintergrund-Aktualisierung, App-Sperre, Vergleich in RevenueCat-Detail und AdMob-Analyse) bekommen einen Glas-Griff, der beim Berühren erscheint, und lösen dabei eine leichte haptische Rückmeldung aus.
- Kann ein Gerät die Lichtbrechung nicht darstellen, erscheint Glas ohne Brechung. Bei „Bewegung reduzieren“ bleiben die Flächen deckend und die Schalter schlicht.
- Neue Abhängigkeit `liquid_glass_easy`.

Nicht enthalten: gleitende Glaspille in der Navigation, schwebender Kopf über dem Inhalt, Karten, Segment-Umschalter, Sheets, Dialoge sowie neue Screenshots für Stores und Website.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `app-shell`: neue Anforderungen an Glasflächen von Navigation und Kopf-Schaltflächen, deren Lesbarkeit und Rückfall sowie an Aussehen, Zustand und Barrierefreiheit der An/Aus-Schalter.

## Impact

- Code: `app/lib/features/common/glass.dart`, `app/lib/app/shell.dart` (`FloatingNav`), `app/lib/features/settings/settings_screen.dart`, `app/lib/features/revenuecat/rc_detail_page.dart`, `app/lib/features/admob/admob_analysis.dart`, neues Widget für den Schalter unter `app/lib/features/common/`.
- Tests: `shell_test.dart`, `blocks_test.dart`, `settings_screen_test.dart`, `revenuecat_screen_test.dart`; neue Tests für den Schalter; neu erzeugte Goldens, soweit Kopf-Schaltflächen, Navigation oder Schalter zu sehen sind.
- Abhängigkeiten: `liquid_glass_easy` 5.2.0 (MIT, benötigt selbst nur `meta`). Keine Änderung an nativen Projektdateien.
- Dokumentation: `app/docs/TESTING.md` bekommt eine Prüfliste für echte Geräte.
- Daten, Einstellungen und Übersetzungen bleiben unverändert.
