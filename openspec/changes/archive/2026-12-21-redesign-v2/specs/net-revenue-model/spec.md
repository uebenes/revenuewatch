# Spec Delta

## MODIFIED Requirements

### Requirement: Einheitliche Anwendung
Das Netto-Modell MUST einheitlich auf die Detailseite Umsatz mit Basis Netto (Kopfwert, Kurve, Statistik, Vorperiode), CSV-Exporte und Transaktionsdetails angewendet werden. Eine Änderung MUST sofort in allen diesen Ansichten wirken, ohne erneuten Anbieterabruf. Übersicht und Kennzahlkarten zeigen immer Bruttowerte.

#### Scenario: Änderung wirkt überall
- **WHEN** der Nutzer die Store-Gebühr von 15 auf 30 ändert
- **THEN** zeigen die Detailseite Umsatz (Netto) und die Transaktionsdetails sofort die neu berechneten Werte

#### Scenario: Übersicht bleibt brutto
- **WHEN** der Nutzer das Netto-Modell ändert
- **THEN** bleiben Übersicht und Kennzahlkarten unverändert

### Requirement: Kennzeichnung als Modell
Netto-Werte MUST überall als „Netto-Modell“ bzw. Schätzung gekennzeichnet sein und die verwendeten Prozentsätze erreichbar machen. Die App MUST darauf hinweisen, dass dies keine Auszahlung und keine Steuerberatung ist.

#### Scenario: Netto-Kachel
- **WHEN** der Nutzer auf der Detailseite Umsatz mit Basis Netto den Kopfwert ansieht
- **THEN** ist der Kopfwert als „Netto (Modell)“ gekennzeichnet und nennt die verwendeten Prozentsätze
