# Spec Delta

## ADDED Requirements

### Requirement: Heutige Käufe zuerst prüfen
Jede Aktualisierung der Zahler MUST zuerst die Kunden prüfen, die laut Audience-Abfrage am heutigen UTC-Tag gekauft oder verlängert haben, danach Kunden, deren Abo-Periode seit ihrer letzten Prüfung endete oder innerhalb von 24 Stunden endet, und erst dann die übrigen Zahler, neueste Käufe zuerst. Ein Kunde MUST NOT im selben Lauf doppelt geprüft werden.

#### Scenario: Verlängerung eines Jahresabos
- **GIVEN** 1.000 bekannte Zahler, und ein Jahresabo mit letztem Kauf vor einem Jahr wurde heute verlängert
- **WHEN** der Nutzer die Transaktionen öffnet und die Aktualisierung startet
- **THEN** erscheint die Verlängerung unter heute, bevor die übrigen Zahler geprüft sind

#### Scenario: Neuer Käufer
- **GIVEN** ein Kunde hat heute zum ersten Mal gekauft und wird von der Audience-Abfrage bereits geführt
- **WHEN** die Aktualisierung der Zahler startet
- **THEN** erscheint sein Kauf, bevor die übrigen Zahler geprüft sind und bevor die Vervollständigung beginnt

#### Scenario: Fortschritt
- **WHEN** die heutigen Käufe geprüft werden
- **THEN** nennt die Fortschrittsanzeige, dass heutige Käufe geladen werden, und gefundene Käufe erscheinen laufend in der Liste

### Requirement: Heutige Käufe ohne Audience-Abfrage
Ist die Audience-Abfrage nicht verfügbar, MUST die App heutige Käufe allein über die lokal bekannten Abo-Perioden vorziehen und die Aktualisierung fortsetzen. Eine fehlende Audiences-Berechtigung MUST NOT als ungültiger Key gelten.

#### Scenario: Key ohne Audiences-Berechtigung
- **GIVEN** der Key hat keine Audiences-Berechtigung, und ein Abo wurde heute verlängert
- **WHEN** die Aktualisierung der Zahler startet
- **THEN** prüft die App diesen Kunden vor den übrigen Zahlern und zeigt keinen Zustand „Erneut verbinden erforderlich“

### Requirement: Details nur bei geänderten Käufen laden
Bei der Aktualisierung der Zahler MUST die App für jeden Zahler Abos und Käufe abrufen, Events und Abo-Transaktionen aber nur, wenn sich Abos oder Käufe seit dem letzten Laden dieser Details geändert haben. Verlängerung, Kündigung, Erstattung und Produktwechsel MUST als Änderung gelten.

#### Scenario: Unveränderter Zahler
- **GIVEN** Abos und Käufe eines Zahlers sind unverändert, und seine Details wurden danach nach mehr als einer Stunde noch einmal geladen
- **WHEN** die nächste Aktualisierung der Zahler läuft
- **THEN** ruft die App für ihn nur Abos und Käufe ab, und seine Transaktionen bleiben im Index

#### Scenario: Erstattung
- **GIVEN** ein Kauf eines Zahlers wurde seit der letzten Prüfung erstattet
- **WHEN** die Aktualisierung der Zahler läuft
- **THEN** lädt die App seine Events und Transaktionen neu und zeigt den Kauf als erstattet

### Requirement: Übersprungene Details absichern
Nach einer Änderung MUST die App die Details nach frühestens einer Stunde ein weiteres Mal laden, bevor sie sie überspringt. Spätestens nach sieben Tagen und bei geänderter Berichtswährung MUST sie die Details in jedem Fall neu laden. Zeitabhängige Angaben der Kundensicht MUST auch für übersprungene Kunden aktuell bleiben.

#### Scenario: Sieben Tage ohne Änderung
- **GIVEN** die Details eines unveränderten Zahlers wurden zuletzt vor sieben Tagen geladen
- **WHEN** die Aktualisierung der Zahler läuft
- **THEN** lädt die App seine Events und Transaktionen neu

#### Scenario: Aktive Tage
- **GIVEN** ein Zahler mit aktivem Abo wurde drei Tage lang nur ohne Details geprüft
- **WHEN** der Nutzer ihn in der Kundensicht öffnet
- **THEN** sind seine aktiven Tage um drei gewachsen

## MODIFIED Requirements

### Requirement: Schnelle Aktualisierung der Zahler
Beim Öffnen der Unteransicht Transaktionen MUST die App sofort den vorhandenen Index zeigen und, wenn die letzte Aktualisierung älter als 15 Minuten ist, die bekannten zahlenden Kunden aktualisieren, heutige Käufe zuerst, ohne vorher die vollständige Kundenliste abzurufen. Neue Transaktionen MUST bereits während des Laufs in der Liste erscheinen. Pull-to-Refresh MUST diese Aktualisierung unabhängig vom Alter auslösen. Zahler ohne Kauf seit mehr als 400 Tagen MAY übersprungen werden.

#### Scenario: Öffnen mit altem Index
- **GIVEN** die letzte Aktualisierung ist zwei Stunden her
- **WHEN** der Nutzer im Bereich RevenueCat die Unteransicht Transaktionen öffnet
- **THEN** zeigt die App den vorhandenen Index, aktualisiert die bekannten Zahler mit Fortschrittsanzeige und ergänzt die Liste laufend

#### Scenario: Großes Projekt
- **GIVEN** ein Projekt mit 20.000 Kunden, von denen 1 % gekauft hat
- **WHEN** der Nutzer die Unteransicht öffnet
- **THEN** sind die ersten aktuellen Transaktionen nach wenigen Sekunden sichtbar, ohne dass alle Kunden geprüft werden müssen

### Requirement: Mehrere Projekte nacheinander synchronisieren
Die App MUST zuerst die heutigen Käufe aller einbezogenen Projekte mit gültigem Key prüfen und danach die Aktualisierung der Zahler für alle diese Projekte abschließen, bevor sie eine Vervollständigung beginnt. Die Vervollständigung MUST die Projekte nacheinander bearbeiten, beginnend mit dem Projekt, dessen letzter fehlerfreier Durchlauf am längsten zurückliegt bzw. nie stattfand. Checkpoints, Abdeckung und Audiences-Rückfall MUST je Projekt geführt werden.

#### Scenario: Pull-to-Refresh mit zwei Projekten
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer in den Transaktionen Pull-to-Refresh auslöst
- **THEN** prüft die App zuerst die heutigen Käufe beider Projekte, aktualisiert dann die Zahler beider Projekte und durchläuft danach die Vervollständigung je Projekt

#### Scenario: Neu hinzugefügtes Projekt
- **GIVEN** Projekt A ist vollständig geprüft, Projekt B wurde gerade hinzugefügt
- **WHEN** die nächste Vervollständigung startet
- **THEN** beginnt sie mit Projekt B

#### Scenario: Unterbrechung im zweiten Projekt
- **WHEN** die Vervollständigung während Projekt B unterbrochen wird
- **THEN** setzt der nächste Lauf am Checkpoint von Projekt B fort, und der Stand von Projekt A bleibt unverändert
