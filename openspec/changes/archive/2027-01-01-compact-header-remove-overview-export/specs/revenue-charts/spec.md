# Spec Delta

## ADDED Requirements

### Requirement: CSV-Export auf Detail- und Analyseseiten
Jede Detail- und Analyseseite MUST einen Export der angezeigten Werte als CSV über einen Teilen-Button im Kopf anbieten. Die Übersicht MUST NOT einen Export anbieten. Die CSV MUST die Spalten Datum, Kennzahl, Wert, Einheit, Auflösung und Berechnungsbasis enthalten; aktive Filter MUST in der Berechnungsbasis stehen; fehlende Werte sind leer, nicht 0. Exporte aus dem Demo-Modus MUST als Demo gekennzeichnet sein.

#### Scenario: Netto exportieren
- **WHEN** der Nutzer die Detailseite Umsatz mit Basis Netto exportiert
- **THEN** enthält die Spalte Berechnungsbasis die verwendeten Prozentsätze für Umsatzsteuer und Store-Gebühr

#### Scenario: Export im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus exportiert
- **THEN** enthalten Dateiname und Inhalt den Hinweis „DEMO“

#### Scenario: Übersicht ohne Export
- **WHEN** der Nutzer die Übersicht mit vorhandenen Daten öffnet
- **THEN** zeigt sie keinen Teilen-Button

## REMOVED Requirements

### Requirement: CSV-Export der gewählten Kurve
**Reason**: Der Export der Übersicht wird nicht gebraucht und entfällt. Die übrigen Regeln gelten unverändert weiter.
**Migration**: Ersetzt durch „CSV-Export auf Detail- und Analyseseiten“. Tageswerte von RevenueCat und AdMob lassen sich dort je Quelle exportieren; für die Gesamtsumme gibt es keinen Export mehr.
