# Spec Delta

## MODIFIED Requirements

### Requirement: Transaktionsdetails
Die Detailansicht MUST technische Kennungen, Kauf- und Ablaufzeitpunkt, Ereignistyp, die gelieferten Finanzkomponenten in Originalwährung (Brutto, Steuer, Provision, Proceeds), separat das Netto-Modell, den aktuellen Abo-Zustand und den Indexstand zeigen. Ist der Kunde im Kundenbestand, MUST sie einen Eintrag „Kunde“ zeigen, der das Kundendetail öffnet. E-Mail-Adressen und Subscriber-Attribute MUST NOT angezeigt werden.

#### Scenario: Details öffnen
- **WHEN** der Nutzer eine Transaktion antippt
- **THEN** zeigt die App die Originalkomponenten und getrennt davon das Netto-Modell

#### Scenario: Vom Kauf zum Kunden
- **GIVEN** der Kunde der Transaktion ist im Kundenbestand
- **WHEN** der Nutzer in den Transaktionsdetails „Kunde“ antippt
- **THEN** öffnet sich das Kundendetail dieses Kunden
