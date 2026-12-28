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

### Requirement: Kunden-Abrufe nach freiem Kontingent
Die App MUST bei der Aktualisierung der Zahler und bei der Vervollständigung über die Audience-Abfrage mehrere Blöcke von Kunden gleichzeitig abfragen, solange das Kontingent der Kunden-Endpunkte (480 Anfragen pro Minute je Projekt) dafür Platz hat und keine Wartezeit nach HTTP 429 gilt. Sonst MUST sie höchstens einen Block mit vier Kunden gleichzeitig abfragen.

#### Scenario: Freies Kontingent
- **GIVEN** in der letzten Minute wurden keine Kunden abgefragt
- **WHEN** die Aktualisierung der Zahler startet
- **THEN** fragt die App mehr als vier Kunden gleichzeitig ab

#### Scenario: Kontingent fast verbraucht
- **GIVEN** die Anfragen der letzten Minute lassen keinen Platz für weitere gleichzeitige Blöcke
- **WHEN** die Aktualisierung der Zahler weiterläuft
- **THEN** fragt die App höchstens vier Kunden gleichzeitig ab, und kein Kunde wird ausgelassen

### Requirement: Audience-Fenster vorausladen
Die Vervollständigung MUST die nächsten offenen Audience-Fenster abrufen, während sie das aktuelle bearbeitet, höchstens vier gleichzeitig und ohne Wartezeit unterhalb von 60 Anfragen pro Minute. Sie MUST die Fenster weiter der Reihe nach verarbeiten und speichern. Kurz vor einer Frist MUST NOT sie weitere Fenster vorausladen.

#### Scenario: Unterbrechung mit vorausgeladenen Fenstern
- **WHEN** ein Lauf endet, während Antworten für spätere Fenster noch nicht verarbeitet sind
- **THEN** bleiben diese Fenster im Checkpoint offen, und der nächste Lauf fragt sie erneut ab
