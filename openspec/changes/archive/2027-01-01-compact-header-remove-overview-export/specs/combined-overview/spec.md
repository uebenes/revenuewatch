# Spec Delta

## MODIFIED Requirements

### Requirement: Umsatzbasis der Übersicht
Die Einstellungen MUST für die Übersicht die Umsatzbasis Brutto oder Netto (Modell) anbieten; Standard ist Brutto. Der RevenueCat-Anteil ist bei Brutto der Umsatz nach Erstattungen, bei Netto dieser Wert nach dem Netto-Modell. Der Werbe-Anteil sind in beiden Fällen unverändert die geschätzten AdMob-Einnahmen der ausgewählten Apps. Die Wahl MUST für die gesamte Übersicht samt Vergleichen und Detail-Sheets gelten, sofort ohne Abruf wirken und gespeichert bleiben.

#### Scenario: Standard
- **WHEN** der Nutzer die Einstellung nie geändert hat
- **THEN** zeigt die Übersicht den RevenueCat-Anteil brutto

#### Scenario: Auf Netto umstellen
- **GIVEN** USt 19 %, Store-Gebühr 15 %, und gestern fielen 119,00 € RevenueCat-Umsatz und 5,00 € Werbeeinnahmen an
- **WHEN** der Nutzer die Umsatzbasis auf Netto stellt
- **THEN** zeigt die Karte „Gestern“ 90,00 € mit den Anteilen 85,00 € und 5,00 €, ohne Anfrage an RevenueCat oder AdMob

#### Scenario: Netto-Modell ändern
- **GIVEN** die Umsatzbasis ist Netto
- **WHEN** der Nutzer die Store-Gebühr im Netto-Modell ändert
- **THEN** zeigt die Übersicht sofort die neu berechneten Beträge

#### Scenario: Netto-Modell bei Brutto ändern
- **GIVEN** die Umsatzbasis ist Brutto
- **WHEN** der Nutzer die Store-Gebühr im Netto-Modell ändert
- **THEN** bleiben die Beträge auf den Karten der Übersicht unverändert
