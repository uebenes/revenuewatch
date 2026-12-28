# Spec Delta

## ADDED Requirements

### Requirement: Parallele Kennzahl-Abrufe
Die App MUST die für eine Ansicht nötigen RevenueCat-Kennzahlen eines Projekts gleichzeitig abrufen und MUST NOT zwischen Anfragen warten, solange das Rate-Limit nicht ausgeschöpft ist und keine Wartezeit nach HTTP 429 gilt. Der Fehler eines Abrufs MUST die übrigen nicht abbrechen.

#### Scenario: RevenueCat-Übersicht mit leerem Cache
- **GIVEN** in der letzten Minute wurde keine Kennzahl abgerufen
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** sendet die App alle nötigen Anfragen sofort, ohne auf vorherige Antworten zu warten

#### Scenario: Kontingent ausgeschöpft
- **GIVEN** für ein Projekt wurden in den letzten 60 Sekunden bereits 25 Kennzahl-Anfragen gesendet
- **WHEN** der Nutzer erneut aktualisiert
- **THEN** wartet die App, bis das Limit weitere Anfragen erlaubt, und die Karten zeigen solange ihre bisherigen Werte
