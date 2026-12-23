## ADDED Requirements

### Requirement: Teilsummen über Projekte in der Übersicht
Fehlt für einen Tag oder Zeitraum der RevenueCat-Wert einzelner einbezogener Projekte, MUST die Übersicht (Heute-Karte, Zeitraumkarten, 30-Tage-Verlauf) den RevenueCat-Anteil als Teilsumme der vorhandenen Projekte zeigen, als unvollständig gekennzeichnet und mit Nennung der fehlenden Projekte. Ein Delta MUST dabei trotzdem erscheinen; fehlende Projektwerte allein lösen nicht „Vergleich nicht verfügbar“ aus. Fehlen alle Projektwerte, gilt „Nur vollständige Zeiträume vergleichen“.

#### Scenario: Zeitraumkarte mit fehlendem Projekt
- **GIVEN** zwei Projekte sind einbezogen, und für Projekt B fehlen in den letzten 7 Tagen zwei Tage
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt die Karte „Letzte 7 Tage“ den RevenueCat-Anteil als unvollständige Teilsumme mit dem Hinweis „ohne Projekt B“ und ein Delta zum Vergleichszeitraum

#### Scenario: Tag im Verlauf ablesen
- **GIVEN** für einen Tag liegt nur der Wert von Projekt A vor
- **WHEN** der Nutzer diesen Balken im 30-Tage-Verlauf abliest
- **THEN** zeigt die App den Abo-Anteil von Projekt A als unvollständig mit „ohne Projekt B“

### Requirement: Heute-Wert ohne gültigen Key
Kann die App ein Projekt nicht abrufen, weil sein Key ungültig ist oder fehlt, und liegt für heute kein gespeicherter Wert vor, MUST sein Heute-Anteil als fehlend gelten. Der Transaktions-Index MUST NOT als Ersatz dienen, weil er nicht mehr aktuell ist.

#### Scenario: Key eines Projekts ungültig
- **GIVEN** RevenueCat liefert für Projekt A 30 €, und der Key von Projekt B ist seit gestern ungültig
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie 30 € als unvollständige Teilsumme mit „ohne Projekt B“

## MODIFIED Requirements

### Requirement: Quelle des RevenueCat-Werts für heute
Der RevenueCat-Anteil der Heute-Karte MUST die Summe des von RevenueCat gelieferten Bruttoumsatzes des laufenden UTC-Tages über alle einbezogenen Projekte sein. Liefert RevenueCat für ein Projekt keinen Wert für den laufenden Tag, MUST die App dessen Anteil aus bezahlten Transaktionen des Index mit Betrag in Berichtswährung bilden und die Anzahl ausgelassener Käufe in anderer Währung nennen.

#### Scenario: Wert von RevenueCat
- **WHEN** RevenueCat für den laufenden Tag einen als unvollständig markierten Wert liefert
- **THEN** zeigt die Heute-Karte diesen Wert als Stand bis jetzt

#### Scenario: Rückfall auf den Index
- **GIVEN** RevenueCat liefert keinen Wert für den laufenden Tag
- **WHEN** der Index heute zwei EUR-Käufe und einen USD-Kauf ohne EUR-Betrag enthält
- **THEN** zeigt die Heute-Karte die Summe der EUR-Käufe und den Hinweis „+ 1 Kauf in anderer Währung“

#### Scenario: Zwei Projekte
- **WHEN** RevenueCat für heute 30 € in Projekt A und 12 € in Projekt B liefert
- **THEN** zeigt die Heute-Karte einen RevenueCat-Anteil von 42 €

#### Scenario: Wert eines Projekts fehlt
- **GIVEN** RevenueCat liefert für Projekt A 30 €, für Projekt B aber keinen Heute-Wert, und der Index von Projekt B enthält heute EUR-Käufe über 9 €
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie einen RevenueCat-Anteil von 39 €

### Requirement: Heute-Delta aus Transaktionen
Für den RevenueCat-Anteil der Heute-Karte MUST die App die Veränderung in Prozent gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen UTC-Uhrzeit aus dem Transaktions-Index aller einbezogenen Projekte berechnen, nur aus bezahlten Transaktionen mit Betrag in Berichtswährung. Ist der Index eines einbezogenen Projekts älter als 15 Minuten oder nicht vollständig geprüft, MUST das Delta entfallen.

#### Scenario: Vergleich bis zur gleichen Uhrzeit
- **GIVEN** es ist 14:00 UTC und der Index ist aktuell
- **WHEN** heute bis 14:00 Käufe über 60 € und vor sieben Tagen bis 14:00 Käufe über 50 € vorliegen
- **THEN** zeigt der RevenueCat-Anteil „▲ 20 %“ ohne absoluten Betrag

#### Scenario: Index nicht vollständig geprüft
- **WHEN** der Transaktions-Index noch nicht vollständig geprüft ist
- **THEN** zeigt der RevenueCat-Anteil kein Delta

#### Scenario: Ein Projekt noch nicht geprüft
- **GIVEN** zwei Projekte sind einbezogen, und Projekt B ist noch nicht vollständig geprüft
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie den RevenueCat-Anteil ohne Delta
