# Spec Delta

## MODIFIED Requirements

### Requirement: Einheitliche Anwendung
Das Netto-Modell MUST einheitlich auf die Detailseite Umsatz mit Basis Netto (Kopfwert, Kurve, Statistik, Vorperiode), die Übersicht mit Umsatzbasis Netto samt Detail-Sheets, CSV-Exporte und Transaktionsdetails angewendet werden. Eine Änderung MUST sofort in allen diesen Ansichten wirken, ohne erneuten Anbieterabruf. Kennzahlkarten des Bereichs RevenueCat zeigen immer Bruttowerte.

#### Scenario: Änderung wirkt überall
- **WHEN** der Nutzer die Store-Gebühr von 15 auf 30 ändert
- **THEN** zeigen die Detailseite Umsatz (Netto), die Übersicht mit Umsatzbasis Netto und die Transaktionsdetails sofort die neu berechneten Werte

#### Scenario: Übersicht bleibt brutto
- **GIVEN** die Umsatzbasis der Übersicht ist Brutto
- **WHEN** der Nutzer das Netto-Modell ändert
- **THEN** bleiben die Karten der Übersicht und die Kennzahlkarten unverändert

### Requirement: Kennzeichnung als Modell
Netto-Werte MUST überall als „Netto-Modell“ bzw. Schätzung gekennzeichnet sein und die verwendeten Prozentsätze erreichbar machen. Die App MUST darauf hinweisen, dass dies keine Auszahlung und keine Steuerberatung ist.

#### Scenario: Netto-Kachel
- **WHEN** der Nutzer auf der Detailseite Umsatz mit Basis Netto den Kopfwert ansieht
- **THEN** ist der Kopfwert als „Netto (Modell)“ gekennzeichnet und nennt die verwendeten Prozentsätze

#### Scenario: Übersicht mit Umsatzbasis Netto
- **WHEN** der Nutzer die Übersicht mit Umsatzbasis Netto öffnet
- **THEN** ist die Heute-Karte mit „Netto (Modell)“ gekennzeichnet, und ihr Info-Sheet nennt die verwendeten Prozentsätze
