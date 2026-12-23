# Spec Delta

## MODIFIED Requirements

### Requirement: CSV-Export der gewählten Kurve
Jede Detail- und Analyseseite sowie der 30-Tage-Verlauf der Übersicht MUST einen Export der angezeigten Werte als CSV über einen Teilen-Button im Kopf anbieten. Die CSV MUST die Spalten Datum, Kennzahl, Wert, Einheit, Auflösung und Berechnungsbasis enthalten; aktive Filter MUST in der Berechnungsbasis stehen; fehlende Werte sind leer, nicht 0. Exporte aus dem Demo-Modus MUST als Demo gekennzeichnet sein.

#### Scenario: Netto exportieren
- **WHEN** der Nutzer die Detailseite Umsatz mit Basis Netto exportiert
- **THEN** enthält die Spalte Berechnungsbasis die verwendeten Prozentsätze für Umsatzsteuer und Store-Gebühr

#### Scenario: Export der Übersicht
- **WHEN** der Nutzer in der Übersicht den Teilen-Button antippt
- **THEN** enthält die CSV je Tag der letzten 30 Tage je eine Zeile für RevenueCat, AdMob und Gesamt

#### Scenario: Export der Übersicht mit Netto
- **GIVEN** die Umsatzbasis der Übersicht ist Netto
- **WHEN** der Nutzer in der Übersicht den Teilen-Button antippt
- **THEN** enthalten die Zeilen RevenueCat und Gesamt Netto-Werte und nennen in der Berechnungsbasis das Netto-Modell mit beiden Prozentsätzen

#### Scenario: Export im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus exportiert
- **THEN** enthalten Dateiname und Inhalt den Hinweis „DEMO“
