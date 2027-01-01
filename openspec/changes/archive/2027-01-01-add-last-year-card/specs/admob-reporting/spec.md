# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Historie bis 24 Monate`
- TO: `### Requirement: Historie bis zum Beginn des vorletzten Jahres`

## MODIFIED Requirements

### Requirement: Historie bis zum Beginn des vorletzten Jahres
Nach dem Verbinden MUST die App die Historie bis zum 1. Januar des vorletzten Kalenderjahres in Abschnitten nachladen, mit dem neuesten Zeitraum zuerst, und den Fortschritt anzeigen. Ein unterbrochener Backfill MUST fortgesetzt werden. Nicht verfügbare Zeiträume MUST als fehlend ausgewiesen werden.

#### Scenario: Verbinden mitten im Jahr
- **GIVEN** heute ist der 15. Juni 2027, und das AdMob-Konto hat seit 2023 Daten
- **WHEN** der Nutzer AdMob verbindet und das Nachladen abgeschlossen ist
- **THEN** liegen die Tageswerte ab dem 1. Januar 2025 vor, und die Karte „Letztes Jahr“ zeigt ein Delta

#### Scenario: Backfill unterbrochen
- **WHEN** die App während des Backfills geschlossen wird
- **THEN** setzt sie beim nächsten Start den Backfill dort fort, wo er unterbrochen wurde

#### Scenario: Konto jünger als 24 Monate
- **WHEN** das AdMob-Konto erst seit 8 Monaten Daten hat
- **THEN** zeigt die App für ältere Zeiträume „keine Daten verfügbar“ statt Nullwerten

#### Scenario: Historie nach alter Grenze beendet
- **GIVEN** eine frühere App-Version hat die Historie nach 24 Monaten beendet, obwohl sie den 1. Januar des vorletzten Jahres nicht erreicht hat und dort noch Daten vorlagen
- **WHEN** der Nutzer nach dem Update den Bereich AdMob öffnet
- **THEN** lädt die App die fehlenden älteren Monate nach, ohne vorhandene Tage zu verlieren

#### Scenario: Keine älteren Daten
- **GIVEN** die Historie wurde beendet, weil das Konto davor keine Daten hat
- **WHEN** der Nutzer den Bereich AdMob erneut öffnet
- **THEN** fordert die App die Historie nicht noch einmal an

### Requirement: Lücken nach längerer Pause schließen
Fehlen zwischen dem ältesten abgedeckten Berichtstag und heute Tage, MUST die App sie nach der nächsten Aktualisierung selbsttätig nachladen, höchstens bis zum 1. Januar des vorletzten Kalenderjahres zurück. Dabei MUST sie auch die sieben Tage vor der Lücke erneut abrufen, weil deren Werte noch vorläufig waren. Das Nachladen MUST NOT die Anzeige der heutigen Werte verzögern und MUST nach einer Unterbrechung fortgesetzt werden.

#### Scenario: App zwei Wochen nicht geöffnet
- **GIVEN** der letzte AdMob-Abruf war vor 14 Tagen um 10:00
- **WHEN** der Nutzer die App öffnet
- **THEN** erscheinen zuerst die Werte für heute, danach lädt die App die fehlenden Tage nach, und „Dieser Monat“ ist nicht mehr unvollständig

#### Scenario: Letzter Tag vor der Pause
- **GIVEN** für den Tag des letzten Abrufs ist nur der Teilwert bis 10:00 gespeichert
- **WHEN** die Lücke geschlossen ist
- **THEN** steht für diesen Tag der von AdMob gelieferte Wert des ganzen Tages

#### Scenario: Bereits vorhandene Lücke
- **GIVEN** vor dem Update der App ist eine Lücke entstanden, und die Historie gilt als vollständig geladen
- **WHEN** die App nach dem Update AdMob zum ersten Mal aktualisiert
- **THEN** schließt sie auch diese Lücke

#### Scenario: Unterbrochen
- **WHEN** die App während des Nachladens geschlossen wird
- **THEN** lädt sie die übrigen Tage nach der nächsten Aktualisierung nach

#### Scenario: Keine Lücke
- **WHEN** alle Tage seit dem ältesten abgedeckten Tag vorliegen und die Historie vollständig geladen ist
- **THEN** stellt die App nach der Aktualisierung keine weitere Berichtsanfrage
