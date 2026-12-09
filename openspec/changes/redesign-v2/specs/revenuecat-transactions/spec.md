# Spec Delta

## ADDED Requirements

### Requirement: Zahler-Aktualisierung für die Heute-Karte
Beim Öffnen der Übersicht oder der RevenueCat-Übersicht MUST die App die bekannten zahlenden Kunden wie beim Öffnen der Transaktionen aktualisieren, wenn die letzte Aktualisierung älter als 15 Minuten ist, damit das Heute-Delta (siehe period-comparison) aktuell ist. Es gilt „Gegenseitiger Ausschluss“.

#### Scenario: Übersicht mit altem Index
- **GIVEN** die letzte Aktualisierung der Zahler ist eine Stunde her
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** aktualisiert die App die Zahler im Hintergrund und zeigt danach das Heute-Delta

## MODIFIED Requirements

### Requirement: Schnelle Aktualisierung der Zahler
Beim Öffnen der Unteransicht Transaktionen MUST die App sofort den vorhandenen Index zeigen und, wenn die letzte Aktualisierung älter als 15 Minuten ist, die bekannten zahlenden Kunden aktualisieren, neueste Käufe zuerst, ohne vorher die vollständige Kundenliste abzurufen. Neue Transaktionen MUST bereits während des Laufs in der Liste erscheinen. Pull-to-Refresh MUST diese Aktualisierung unabhängig vom Alter auslösen. Zahler ohne Kauf seit mehr als 400 Tagen MAY übersprungen werden.

#### Scenario: Öffnen mit altem Index
- **GIVEN** die letzte Aktualisierung ist zwei Stunden her
- **WHEN** der Nutzer im Bereich RevenueCat die Unteransicht Transaktionen öffnet
- **THEN** zeigt die App den vorhandenen Index, aktualisiert die bekannten Zahler mit Fortschrittsanzeige und ergänzt die Liste laufend

#### Scenario: Großes Projekt
- **GIVEN** ein Projekt mit 20.000 Kunden, von denen 1 % gekauft hat
- **WHEN** der Nutzer die Unteransicht öffnet
- **THEN** sind die ersten aktuellen Transaktionen nach wenigen Sekunden sichtbar, ohne dass alle Kunden geprüft werden müssen

### Requirement: Listenzeile
Jede Zeile MUST Produkt, Betrag in Originalwährung, Store mit Plattform-Symbol (Apple/iOS, Android; bei unbekanntem Store neutral), Land als Flagge, Ereignistyp, Zahlungsstatus und den Kaufzeitpunkt relativ zur aktuellen Zeit (z. B. „vor 5 Min“, „vor 3 Std“, „vor 2 Tagen“) zeigen. Erstattete Beträge MUST durchgestrichen sein. Screenreader MUST Land und Status als Text erhalten.

#### Scenario: Unbekannter Store
- **WHEN** der Store einer Transaktion nicht als Apple oder Google erkannt wird
- **THEN** zeigt die Zeile ein neutrales Symbol und den gelieferten Store-Namen, ohne eine Plattform zu vermuten

#### Scenario: Erstattung
- **WHEN** eine Transaktion erstattet wurde
- **THEN** ist ihr Betrag durchgestrichen, und ein Screenreader liest „Erstattet“ vor

#### Scenario: Relativer Zeitpunkt
- **WHEN** ein Kauf vor 40 Minuten stattfand
- **THEN** zeigt die Zeile „vor 40 Min“, und die Detailansicht zeigt Datum und Uhrzeit

### Requirement: Ereignis-Kennzeichnung
Ereignistypen MUST farbig, mit Symbol und mit Textlabel gekennzeichnet sein: Verlängerung grün, Erstkauf blau, Einmalkauf türkis, Produktwechsel pink, Erstattung rot, unbekannt grau. Ereignisfarben MUST sich von den Quellfarben Violett und Amber unterscheiden. Ein Typ MUST nur bei explizitem Event-Match zugeordnet werden; Ausnahme sind Einmalkäufe aus dem Kauf-Endpunkt, deren Typ durch die Quelle eindeutig ist.

#### Scenario: Kein passendes Event
- **WHEN** für eine Transaktion kein eindeutig zugeordnetes Event existiert
- **THEN** zeigt die Zeile „Unbekannt“ in Grau mit Fragezeichen-Symbol statt eines vermuteten Typs

### Requirement: Filter und Suche
Die Liste MUST in einer horizontal scrollbaren Zeile filterbar sein nach Zeitraum (heute, die Zeiträume aus revenuecat-overview), Status, Ereignistyp, Store, Land, Produkt und einer Textsuche über Produkt-, Kunden- und Transaktionskennung. Aktive Filter MUST hervorgehoben sein. Summen MUST alle gefilterten Zeilen umfassen, nicht nur die geladenen.

#### Scenario: Filter Land
- **WHEN** der Nutzer Land = DE wählt
- **THEN** zeigt die Liste nur deutsche Transaktionen, und Tages- und Gesamtsummen beziehen sich auf alle deutschen Transaktionen des Zeitraums

#### Scenario: Filter Status
- **WHEN** der Nutzer Status = Erstattet wählt
- **THEN** zeigt die Liste nur erstattete Transaktionen

#### Scenario: Filter Produkt
- **WHEN** der Nutzer das Produkt „demo.annual“ wählt
- **THEN** zeigt die Liste nur Transaktionen dieses Produkts, und die Auswahl bietet nur Produkte an, die im Index vorkommen
