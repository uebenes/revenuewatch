# Spec Delta

## ADDED Requirements

### Requirement: Wechsel der Berichtswährung
Ändert der Nutzer die Berichtswährung, MUST die App die AdMob-Daten bei der nächsten möglichen Aktualisierung in der neuen Währung abrufen, ohne die Frische-Grenze abzuwarten, und danach die Historie in der neuen Währung nachladen. Beträge in der alten Währung MUST NOT mit der neuen beschriftet oder zu ihr addiert werden; noch nicht neu geladene Tage gelten als fehlend. Bis der erste Abruf in der neuen Währung gelingt, MUST der bisherige Stand erhalten bleiben.

#### Scenario: Von EUR auf USD
- **GIVEN** die AdMob-Historie ist vollständig in EUR geladen
- **WHEN** der Nutzer die Berichtswährung auf USD ändert und online ist
- **THEN** ruft die App die letzten Tage und danach die Historie in USD ab, und kein EUR-Betrag erscheint als USD

#### Scenario: Abruf scheitert
- **WHEN** der erste Abruf nach dem Wechsel scheitert
- **THEN** bleiben die bisherigen Beträge in ihrer alten Währung gespeichert und so beschriftet

#### Scenario: Währungen bereits vermischt
- **GIVEN** eine frühere App-Version hat nach einem Wechsel nur die letzten Tage in der neuen Währung gespeichert
- **WHEN** die App die AdMob-Daten das nächste Mal aktualisiert
- **THEN** lädt sie die Tage mit alter Währung neu

#### Scenario: AdMob liefert eine andere Währung als angefordert
- **WHEN** AdMob auf die Anfrage in der neuen Währung dauerhaft mit einer anderen antwortet
- **THEN** aktualisiert die App danach wieder nur nach der üblichen Frische-Grenze
