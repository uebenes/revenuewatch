# Spec Delta

## ADDED Requirements

### Requirement: Lücken nach längerer Pause schließen
Fehlen zwischen dem ältesten abgedeckten Berichtstag und heute Tage, MUST die App sie nach der nächsten Aktualisierung selbsttätig nachladen, höchstens 24 Monate zurück. Dabei MUST sie auch die sieben Tage vor der Lücke erneut abrufen, weil deren Werte noch vorläufig waren. Das Nachladen MUST NOT die Anzeige der heutigen Werte verzögern und MUST nach einer Unterbrechung fortgesetzt werden.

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
