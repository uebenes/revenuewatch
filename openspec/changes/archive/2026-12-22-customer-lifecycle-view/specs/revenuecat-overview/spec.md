# Spec Delta

## ADDED Requirements

### Requirement: Einstieg in die Kundensicht
Die RevenueCat-Übersicht MUST oberhalb der Kennzahlkarten einen kompakten Button „Kunden“ mit Symbol und Text zeigen, der die Kunden-Seite (siehe revenuecat-customers) innerhalb des Bereichs RevenueCat öffnet. Der Button MUST auch angezeigt werden, solange der Kundenbestand noch geladen wird.

#### Scenario: Kunden öffnen
- **WHEN** der Nutzer in der RevenueCat-Übersicht „Kunden“ antippt
- **THEN** öffnet sich die Kunden-Seite, und die Tab-Navigation bleibt sichtbar

#### Scenario: Umschalter unverändert
- **WHEN** der Nutzer den Bereich RevenueCat öffnet
- **THEN** bietet der Umschalter weiterhin nur Übersicht und Transaktionen an
