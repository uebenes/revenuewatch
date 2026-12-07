# Spec Delta: revenuecat-transactions

## Purpose

Bietet eine Liste einzelner RevenueCat-Zahlungen auf Basis eines lokalen, deduplizierten Index, weil die öffentliche RevenueCat-API v2 keinen globalen Transaktionsfeed bereitstellt.

## ADDED Requirements

### Requirement: Lokaler deduplizierter Transaktionsindex
Die App MUST Transaktionen lesend über Kunden, Abos, Käufe und Events des verbundenen Projekts abrufen und in einem lokalen Index speichern. Dedupliziert wird nach Store und Transaktions-ID. Nur die Production-Umgebung MUST berücksichtigt werden; Familien- und Promotional-Zugänge MUST NOT als eigenständige Zahlung gelten.

#### Scenario: Doppelter Abruf
- **WHEN** dieselbe Transaktion bei zwei Sync-Läufen gefunden wird
- **THEN** enthält der Index sie genau einmal, mit dem neueren Stand

#### Scenario: Sandbox-Kauf
- **WHEN** ein Kauf aus der Sandbox-Umgebung stammt
- **THEN** wird er nicht in den Index aufgenommen

### Requirement: Quick-Sync
Die App MUST einen begrenzten Quick-Sync anbieten, der bekannte zahlende, aktive und neue Kunden prüft. Er MUST automatisch beim Öffnen des Bereichs Transaktionen laufen, wenn der Index älter als 15 Minuten ist, und darf im Hintergrund laufen. Seine Abdeckung MUST als möglicherweise unvollständig gekennzeichnet sein.

#### Scenario: Öffnen mit altem Index
- **GIVEN** der letzte Sync ist zwei Stunden her
- **WHEN** der Nutzer den Bereich Transaktionen öffnet
- **THEN** zeigt die App den vorhandenen Index und startet einen Quick-Sync

### Requirement: Full-Sync
Die App MUST einen Full-Sync anbieten, der alle Kunden des Projekts prüft. Er MUST nur auf ausdrückliche Nutzeraktion im Vordergrund starten, den Fortschritt anzeigen, abbrechbar sein und nach Unterbrechung von einem gespeicherten Checkpoint fortgesetzt werden können.

#### Scenario: Unterbrechung
- **WHEN** die App während eines Full-Syncs bei 40 % beendet wird
- **THEN** bietet sie beim nächsten Öffnen an, den Full-Sync ab dem Checkpoint fortzusetzen

#### Scenario: Index während Full-Sync
- **GIVEN** ein Full-Sync läuft
- **THEN** bleibt der zuletzt veröffentlichte Index lesbar, und erst ein vollständig abgeschlossener Full-Sync ersetzt die Abdeckungsangabe „vollständig geprüft“

### Requirement: Gegenseitiger Ausschluss
Zu jedem Zeitpunkt MUST höchstens ein Transaktions-Sync laufen.

#### Scenario: Quick-Sync während Full-Sync
- **GIVEN** ein Full-Sync läuft
- **WHEN** ein Quick-Sync ausgelöst würde
- **THEN** wird der Quick-Sync nicht gestartet

### Requirement: Liste nach Kauftag
Die Liste MUST Transaktionen nach UTC-Kauftag gruppiert und mit den neuesten zuerst zeigen. Der heutige Tag MUST eingeschlossen sein. Jeder Tag zeigt Anzahl und Summe der gefilterten Zahlungen.

#### Scenario: Gruppierung
- **WHEN** der Nutzer die Liste öffnet
- **THEN** sieht er Tagesgruppen, beginnend mit heute, mit Anzahl und Summe je Tag

### Requirement: Listenzeile
Jede Zeile MUST Produkt, Betrag in Originalwährung, Store mit Plattform-Symbol (Apple/iOS, Android; bei unbekanntem Store neutral), Land, Ereignistyp und Zahlungsstatus zeigen.

#### Scenario: Unbekannter Store
- **WHEN** der Store einer Transaktion nicht als Apple oder Google erkannt wird
- **THEN** zeigt die Zeile ein neutrales Symbol und den gelieferten Store-Namen, ohne eine Plattform zu vermuten

### Requirement: Ereignis-Kennzeichnung
Ereignistypen MUST farbig und mit Textlabel gekennzeichnet sein: Verlängerung grün, Erstkauf blau, Einmalkauf orange, Produktwechsel violett, Erstattung rot, unbekannt grau. Ein Typ MUST nur bei explizitem Event-Match zugeordnet werden.

#### Scenario: Kein passendes Event
- **WHEN** für eine Transaktion kein eindeutig zugeordnetes Event existiert
- **THEN** zeigt die Zeile „Unbekannt“ in Grau statt eines vermuteten Typs

### Requirement: Filter und Suche
Die Liste MUST filterbar sein nach Zeitraum (heute, 7 Tage, 30 Tage, laufender Monat, Analysezeiträume), Store, Ereignistyp, Land und einer Textsuche über Produkt-, Kunden- und Transaktionskennung. Summen MUST alle gefilterten Zeilen umfassen, nicht nur die geladenen.

#### Scenario: Filter Land
- **WHEN** der Nutzer Land = DE wählt
- **THEN** zeigt die Liste nur deutsche Transaktionen, und Tages- und Gesamtsummen beziehen sich auf alle deutschen Transaktionen des Zeitraums

### Requirement: Währungen nicht umrechnen
Beträge MUST in Originalwährung angezeigt werden. Summen in der Berichtswährung MUST nur Beträge enthalten, für die der Anbieter einen expliziten Betrag in der Berichtswährung geliefert hat; andere Währungen MUST separat ausgewiesen werden. Eine Umrechnung mit aktuellen Wechselkursen ist verboten.

#### Scenario: USD-Kauf
- **WHEN** eine Transaktion nur in USD ohne EUR-Betrag vorliegt
- **THEN** zählt sie nicht zur EUR-Summe, sondern erscheint als „+ 9,99 USD“

### Requirement: Transaktionsdetails
Die Detailansicht MUST technische Kennungen, Kauf- und Ablaufzeitpunkt, Ereignistyp, die gelieferten Finanzkomponenten in Originalwährung (Brutto, Steuer, Provision, Proceeds), separat das Netto-Modell, den aktuellen Abo-Zustand und den Indexstand zeigen. E-Mail-Adressen und Subscriber-Attribute MUST NOT angezeigt werden.

#### Scenario: Details öffnen
- **WHEN** der Nutzer eine Transaktion antippt
- **THEN** zeigt die App die Originalkomponenten und getrennt davon das Netto-Modell

### Requirement: Abdeckung offenlegen
Der Bereich MUST zeigen, wann der letzte Quick- und Full-Sync lief und ob der Index als vollständig geprüft oder möglicherweise unvollständig gilt.

#### Scenario: Nur Quick-Sync gelaufen
- **WHEN** noch nie ein Full-Sync abgeschlossen wurde
- **THEN** zeigt der Bereich „Möglicherweise unvollständig – Full-Sync empfohlen“
