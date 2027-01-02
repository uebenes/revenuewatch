# Spec Delta

## MODIFIED Requirements

### Requirement: Teilsummen über Projekte in der Übersicht
Fehlt für einen Tag oder Zeitraum der RevenueCat-Wert einzelner einbezogener Projekte, MUST die Übersicht (Heute-Karte, Zeitraumkarten, 30-Tage- und 12-Monats-Verlauf) den RevenueCat-Anteil als Teilsumme der vorhandenen Projekte zeigen, als unvollständig gekennzeichnet und mit Nennung der fehlenden Projekte. Ein Delta MUST dabei trotzdem erscheinen; fehlende Projektwerte allein lösen nicht „Vergleich nicht verfügbar“ aus. Fehlen alle Projektwerte, gilt „Nur vollständige Zeiträume vergleichen“.

#### Scenario: Zeitraumkarte mit fehlendem Projekt
- **GIVEN** zwei Projekte sind einbezogen, und für Projekt B fehlen in den letzten 7 Tagen zwei Tage
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt die Karte „Letzte 7 Tage“ den RevenueCat-Anteil als unvollständige Teilsumme mit dem Hinweis „ohne Projekt B“ und ein Delta zum Vergleichszeitraum

#### Scenario: Tag im Verlauf ablesen
- **GIVEN** für einen Tag liegt nur der Wert von Projekt A vor
- **WHEN** der Nutzer diesen Balken im 30-Tage-Verlauf abliest
- **THEN** zeigt die App den Abo-Anteil von Projekt A als unvollständig mit „ohne Projekt B“

#### Scenario: Monat im Verlauf ablesen
- **GIVEN** für zwei Tage im Juli liegt nur der Wert von Projekt A vor
- **WHEN** der Nutzer den Juli im 12-Monats-Verlauf abliest
- **THEN** zeigt die App den Abo-Anteil als unvollständige Teilsumme mit „ohne Projekt B“
