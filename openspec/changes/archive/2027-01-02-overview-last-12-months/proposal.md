# Proposal

## Why

Die Übersicht zeigt den Verlauf nur für die letzten 30 Tage. Wie sich der Umsatz über das Jahr entwickelt hat und wie sich Abo-Umsatz und Werbeeinnahmen dabei verschoben haben, ist nirgends gemeinsam zu sehen. Die dafür nötigen Tageswerte lädt die Übersicht bereits.

## What Changes

- Neuer Verlauf **„Letzte 12 Monate“** in der Übersicht, direkt unter „Letzte 30 Tage“: ein gestapelter Balken je Monat aus RevenueCat- und AdMob-Anteil, mit Legende und Ablesen per Long-Press wie beim 30-Tage-Verlauf.
- Gezeigt werden die letzten 12 **abgeschlossenen** Kalendermonate. Der laufende Monat ist nicht enthalten; ihn zeigt die Karte „Dieser Monat“.
- Monate mit fehlenden Tagen, fehlender Quelle oder fehlendem Projekt erscheinen als unvollständig, mit dem vorhandenen Anteil.
- Die Achse des neuen Verlaufs beschriftet ganze Beträge ohne Nachkommastellen, weil Monatsbeträge sonst nicht in den Achsenrand passen.
- **Fehlerbehebung Währung:** Beide Anteile eines Balkens haben immer dieselbe Währung. Bisher lud die App nach einem Wechsel der Berichtswährung nur die letzten Tage der AdMob-Daten neu; ältere Beträge blieben in der alten Währung, wurden mit der neuen beschriftet und mitsummiert. Jetzt lädt sie die AdMob-Historie in der neuen Währung nach. Liegt AdMob (noch) in einer anderen Währung vor, stapeln beide Verläufe die Beträge nicht und weisen darauf hin.

Nicht enthalten: Umrechnung mit Wechselkursen, Auswahl von Zeitraum oder Auflösung, Vergleich mit dem Vorjahr im Diagramm, Antippen eines Monats, CSV-Export, ein 12-Monats-Verlauf in der AdMob-Übersicht, sonstige Änderungen am 30-Tage-Verlauf.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `combined-overview`: Aufbau der Übersicht um den 12-Monats-Verlauf erweitert; neue Anforderungen an dessen Zeitraum, Monatswerte und Achse sowie an die Währung gestapelter Balken.
- `admob-reporting`: Ein Wechsel der Berichtswährung lädt die AdMob-Historie neu.
- `period-comparison`: Die Regel für Teilsummen über Projekte gilt auch für den 12-Monats-Verlauf.

## Impact

- **Domain:** `app/lib/domain/overview.dart` (Monatsbalken), `load_plan.dart` (Zeitraum)
- **Oberfläche:** `app/lib/features/overview/overview_screen.dart`, Achsenformat in `app/lib/core/format.dart`
- **AdMob-Sync:** `app/lib/sources/admob/admob_sync.dart`, `app/lib/repositories/real_repositories.dart`, Auslöser in `app/lib/features/admob/admob_screen.dart` und `overview_screen.dart`
- **Diagramm:** `app/lib/features/charts/stacked_bars.dart`
- **Texte:** keine neuen; „Letzte {count} Monate“ ist in allen Sprachen vorhanden
- **Tests:** Tests der Übersicht, die genau ein Balkendiagramm erwarten
- **Dokumentation:** Funktionsliste in `README.md`
- Kein zusätzlicher Abruf für den Verlauf; nach einem Währungswechsel einmalig bis zu 36 AdMob-Monatsabrufe wie beim ersten Verbinden
- Keine Änderung am Datenbankschema, keine neue Abhängigkeit
