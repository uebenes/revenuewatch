## ADDED Requirements

### Requirement: Mehrere Demo-Projekte
Der Demo-Modus MUST mindestens zwei RevenueCat-Projekte mit plausiblen, unterschiedlichen Daten enthalten, eines davon ohne Icon, und den Projektfilter in Transaktionen, Kunden und Detailseiten abdecken. Die Werte von „Alle Projekte“ MUST die Summe der einzelnen Demo-Projekte sein.

#### Scenario: Mehrere Projekte im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus die Transaktionen öffnet
- **THEN** tragen die Zeilen die Icons mehrerer Projekte, eines davon als Platzhalter mit Initialen, und der Projektfilter ist verfügbar

#### Scenario: Summe der Demo-Projekte
- **WHEN** der Nutzer im Demo-Modus auf der Detailseite Umsatz zwischen „Alle Projekte“ und einzelnen Projekten wechselt
- **THEN** ergibt die Summe der einzelnen Projekte den Wert von „Alle Projekte“
