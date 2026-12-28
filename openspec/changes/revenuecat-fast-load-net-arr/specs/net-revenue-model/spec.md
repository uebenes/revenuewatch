# Spec Delta

## MODIFIED Requirements

### Requirement: Einheitliche Anwendung
Das Netto-Modell MUST einheitlich auf die Detailseite Umsatz mit Basis Netto (Kopfwert, Kurve, Statistik, Vorperiode), die Kennzahlkarte Netto (Modell), die Übersicht mit Umsatzbasis Netto samt Detail-Sheets, CSV-Exporte und Transaktionsdetails angewendet werden. Eine Änderung MUST sofort in allen diesen Ansichten wirken, ohne erneuten Anbieterabruf. Alle übrigen Kennzahlkarten des Bereichs RevenueCat zeigen Bruttowerte.

#### Scenario: Änderung wirkt überall
- **WHEN** der Nutzer die Store-Gebühr von 15 auf 30 ändert
- **THEN** zeigen die Detailseite Umsatz (Netto), die Karte Netto (Modell), die Übersicht mit Umsatzbasis Netto und die Transaktionsdetails sofort die neu berechneten Werte

#### Scenario: Übersicht bleibt brutto
- **GIVEN** die Umsatzbasis der Übersicht ist Brutto
- **WHEN** der Nutzer das Netto-Modell ändert
- **THEN** bleiben die Karten der Übersicht und alle Kennzahlkarten außer Netto (Modell) unverändert
