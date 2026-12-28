# net-revenue-model Specification

## Purpose

Ermöglicht eine einstellbare, klar als Modell gekennzeichnete Netto-Schätzung des RevenueCat-Abo-Umsatzes aus Umsatzsteuer- und Store-Gebühr-Annahmen, ohne Originalwerte der Anbieter zu verändern.

## Requirements

### Requirement: Einstellbare Annahmen
Die Einstellungen MUST zwei Eingaben anbieten: Umsatzsteuer in Prozent und Store-Gebühr in Prozent, jeweils endliche Dezimalzahlen von 0 bis 100. Standardwerte sind 19 und 15.

#### Scenario: Ungültige Eingabe
- **WHEN** der Nutzer 120 als Store-Gebühr eingibt
- **THEN** speichert die App den Wert nicht und zeigt „Wert zwischen 0 und 100 eingeben“

#### Scenario: Dezimalwert
- **WHEN** der Nutzer 7,7 als Umsatzsteuer eingibt
- **THEN** speichert die App 7,7 % und wendet den Wert an

### Requirement: Formel
Das Netto-Modell MUST berechnet werden als: netto = brutto / (1 + USt / 100) × (1 − Store-Gebühr / 100).

#### Scenario: Standardwerte
- **GIVEN** USt 19 % und Store-Gebühr 15 %
- **WHEN** der Bruttoumsatz 119,00 EUR beträgt
- **THEN** ist das Netto-Modell 85,00 EUR

### Requirement: Einheitliche Anwendung
Das Netto-Modell MUST einheitlich auf die Detailseite Umsatz mit Basis Netto (Kopfwert, Kurve, Statistik, Vorperiode), die Kennzahlkarte Netto (Modell), die Übersicht mit Umsatzbasis Netto samt Detail-Sheets, CSV-Exporte und Transaktionsdetails angewendet werden. Eine Änderung MUST sofort in allen diesen Ansichten wirken, ohne erneuten Anbieterabruf. Alle übrigen Kennzahlkarten des Bereichs RevenueCat zeigen Bruttowerte.

#### Scenario: Änderung wirkt überall
- **WHEN** der Nutzer die Store-Gebühr von 15 auf 30 ändert
- **THEN** zeigen die Detailseite Umsatz (Netto), die Karte Netto (Modell), die Übersicht mit Umsatzbasis Netto und die Transaktionsdetails sofort die neu berechneten Werte

#### Scenario: Übersicht bleibt brutto
- **GIVEN** die Umsatzbasis der Übersicht ist Brutto
- **WHEN** der Nutzer das Netto-Modell ändert
- **THEN** bleiben die Karten der Übersicht und alle Kennzahlkarten außer Netto (Modell) unverändert

### Requirement: Originalwerte unverändert
Bruttoumsatz, Original-Steuer, Original-Provision, Provider-Proceeds und AdMob-Einnahmen MUST durch das Netto-Modell unverändert bleiben.

#### Scenario: Transaktionsdetail
- **WHEN** der Nutzer das Netto-Modell ändert und danach eine Transaktion öffnet
- **THEN** sind die Originalkomponenten unverändert, und nur der separate Abschnitt Netto-Modell zeigt neue Werte

### Requirement: Kennzeichnung als Modell
Netto-Werte MUST überall als „Netto-Modell“ bzw. Schätzung gekennzeichnet sein und die verwendeten Prozentsätze erreichbar machen. Die App MUST darauf hinweisen, dass dies keine Auszahlung und keine Steuerberatung ist.

#### Scenario: Netto-Kachel
- **WHEN** der Nutzer auf der Detailseite Umsatz mit Basis Netto den Kopfwert ansieht
- **THEN** ist der Kopfwert als „Netto (Modell)“ gekennzeichnet und nennt die verwendeten Prozentsätze

#### Scenario: Übersicht mit Umsatzbasis Netto
- **WHEN** der Nutzer die Übersicht mit Umsatzbasis Netto öffnet
- **THEN** ist die Heute-Karte mit „Netto (Modell)“ gekennzeichnet, und ihr Info-Sheet nennt die verwendeten Prozentsätze
