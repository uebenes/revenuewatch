# Spec Delta

## MODIFIED Requirements

### Requirement: Zahler-Aktualisierung für die Heute-Karte
Beim Öffnen der Übersicht oder der RevenueCat-Übersicht MUST die App die bekannten zahlenden Kunden wie beim Öffnen der Transaktionen aktualisieren, wenn die letzte Aktualisierung älter als 15 Minuten ist, damit die heutigen Käufe im Detail-Sheet (siehe combined-overview) aktuell sind. Neue Transaktionen MUST in der geöffneten Übersicht ohne erneutes Öffnen wirken. Es gilt „Gegenseitiger Ausschluss“.

#### Scenario: Übersicht mit altem Index
- **GIVEN** die letzte Aktualisierung der Zahler ist eine Stunde her
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** aktualisiert die App die Zahler im Hintergrund, und das danach geöffnete Heute-Sheet enthält die neuen Käufe

#### Scenario: Historie wird vollständig
- **GIVEN** die Übersicht ist geöffnet und zeigt mangels vollständig geprüfter Historie keinen Vergleich für heute
- **WHEN** die Vervollständigung abschließt
- **THEN** erscheint der Vergleich, ohne dass der Nutzer die Übersicht neu öffnet
