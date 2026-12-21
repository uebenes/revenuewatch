# Spec Delta

## ADDED Requirements

### Requirement: Vorperiode als Vergleichslinie
Auf Detail- und Analyseseiten MUST die Kurve die gleich lange Vorperiode als gestrichelte, neutrale Vergleichslinie zeigen, Punkt für Punkt nach Position ausgerichtet. Die Linie MUST über einen Schalter abschaltbar sein und in der Legende benannt werden. Beim Ablesen MUST zusätzlich der Wert der Vorperiode erscheinen.

#### Scenario: Ablesen mit Vorperiode
- **WHEN** der Nutzer auf einer Kurve mit eingeschalteter Vorperiode einen Punkt abliest
- **THEN** zeigt die App Datum und Wert des Punktes und darunter „Vorperiode“ mit dem Wert des entsprechenden Punktes der Vorperiode

#### Scenario: Vorperiode ausschalten
- **WHEN** der Nutzer den Schalter Vorperiode ausschaltet
- **THEN** verschwindet die Vergleichslinie, und die Legende nennt nur den Zeitraum

### Requirement: Sparklines ohne Interaktion
Sparklines in Kennzahlkarten MUST ohne Achsen und ohne Ablesegeste dargestellt werden; Lücken MUST als Unterbrechung erscheinen. Ein Antippen der Karte öffnet die Detailseite.

#### Scenario: Long-Press auf Sparkline
- **WHEN** der Nutzer lange auf eine Sparkline drückt
- **THEN** erscheint keine Markierung

## MODIFIED Requirements

### Requirement: Genau eine Kurve je Bereich
Jede Detail- bzw. Analyseseite MUST genau eine Kurve für die gewählte Kennzahl zeigen, optional ergänzt um die Vergleichslinie der Vorperiode. Die Kurve MUST exakt die erhaltenen bzw. berechneten Punkte darstellen, ohne Glättung oder Interpolation über Lücken.

#### Scenario: Lücke
- **WHEN** zwei Punkte durch fehlende Werte getrennt sind
- **THEN** zeigt die Kurve dazwischen eine Unterbrechung und keine Verbindungslinie

### Requirement: CSV-Export der gewählten Kurve
Jede Detail- und Analyseseite sowie der 30-Tage-Verlauf der Übersicht MUST einen Export der angezeigten Werte als CSV über einen Teilen-Button im Kopf anbieten. Die CSV MUST die Spalten Datum, Kennzahl, Wert, Einheit, Auflösung und Berechnungsbasis enthalten; aktive Filter MUST in der Berechnungsbasis stehen; fehlende Werte sind leer, nicht 0. Exporte aus dem Demo-Modus MUST als Demo gekennzeichnet sein.

#### Scenario: Netto exportieren
- **WHEN** der Nutzer die Detailseite Umsatz mit Basis Netto exportiert
- **THEN** enthält die Spalte Berechnungsbasis die verwendeten Prozentsätze für Umsatzsteuer und Store-Gebühr

#### Scenario: Export der Übersicht
- **WHEN** der Nutzer in der Übersicht den Teilen-Button antippt
- **THEN** enthält die CSV je Tag der letzten 30 Tage je eine Zeile für RevenueCat, AdMob und Gesamt

#### Scenario: Export im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus exportiert
- **THEN** enthalten Dateiname und Inhalt den Hinweis „DEMO“
