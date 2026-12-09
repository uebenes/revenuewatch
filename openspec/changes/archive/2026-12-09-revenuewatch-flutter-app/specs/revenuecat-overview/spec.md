# Spec Delta: revenuecat-overview

## Purpose

Definiert die RevenueCat-Übersicht: welche Abo-Kennzahlen mit welcher Semantik, über welche Zeiträume und Auflösungen angezeigt werden, damit Umsätze, Bestände und Raten fachlich korrekt bleiben.

## ADDED Requirements

### Requirement: Auswählbare Kennzahlen
Der Bereich RevenueCat MUST genau eine dieser Kennzahlen gleichzeitig als Kurve zeigen: Bruttoumsatz nach Erstattungen, Netto-Modell, Neue Kunden, Aktive Kunden, MRR, Aktive zahlende Abos, Churn-Rate und Umsatz pro Nutzer.

#### Scenario: Kennzahl wählen
- **WHEN** der Nutzer die Kennzahl Churn-Rate wählt
- **THEN** zeigt der Bereich genau eine Kurve für die Churn-Rate

### Requirement: Kennzahl-Semantik
Jede Kennzahl MUST ihre Quelle und Einheit bewahren: Bruttoumsatz ist der Umsatz nach Erstattungen in der Berichtswährung; Neue Kunden zählt nach Kohortendatum, nicht Installationen; MRR und Aktive zahlende Abos sind Periodenendbestände; Churn-Rate ist die native Rate je Periode; Umsatz pro Nutzer ist der 30-Tage-ARPU nach Neukundenkohorten.

#### Scenario: Bestand über Monate
- **WHEN** MRR mit monatlicher Auflösung für 12 Monate angezeigt wird
- **THEN** ist jeder Punkt der MRR-Wert am Periodenende, und die Zusammenfassung zeigt den letzten Wert statt einer Summe

#### Scenario: Prozentwert
- **WHEN** RevenueCat eine Churn-Rate von 4,2 liefert
- **THEN** zeigt die App 4,2 % und multipliziert den Wert nicht erneut mit 100

### Requirement: Bestände und Raten nicht summieren
Die App MUST Bestandskennzahlen (MRR, Aktive Abos, Aktive Kunden) über Zeiträume nicht summieren und Raten nicht aus Einzelraten mitteln. Bei gröberer Auflösung MUST die native Auflösung des Anbieters verwendet werden.

#### Scenario: Wochenauflösung Churn
- **WHEN** der Nutzer Churn-Rate mit Wochenauflösung wählt
- **THEN** zeigt die App die von RevenueCat für Wochen gelieferten Raten und keinen Mittelwert täglicher Raten

### Requirement: Zeiträume
Die App MUST folgende Zeiträume anbieten: laufender Monat bis gestern, letzter Monat, letzte 30 und 90 abgeschlossenen Tage sowie 3, 6, 12 und 24 abgeschlossene Kalendermonate. Tagesgrenzen MUST in UTC gelten. Der tatsächliche Zeitraum (Start- und Enddatum) MUST sichtbar sein.

#### Scenario: Laufender Monat am Monatsersten
- **WHEN** heute der erste Tag eines Monats ist
- **THEN** ist der Zeitraum „laufender Monat“ nicht auswählbar, weil noch kein Tag abgeschlossen ist

#### Scenario: Tatsächlicher Zeitraum
- **WHEN** der Nutzer 3 Monate wählt
- **THEN** zeigt die App Start- und Enddatum der drei abgeschlossenen Kalendermonate

### Requirement: Auflösungen
Die App MUST die Auflösungen Tag, Woche und Monat anbieten und die native Auflösung von RevenueCat anfordern.

#### Scenario: Monatsauflösung
- **WHEN** der Nutzer 12 Monate mit Monatsauflösung wählt
- **THEN** besteht die Kurve aus höchstens 12 Punkten aus der nativen Monatsauflösung

### Requirement: Aktive Kunden mit 28-Tage-Fenster
Die Kachel Aktive Kunden MUST die eindeutigen Kunden der letzten 28 Tage aus der RevenueCat-Übersicht zeigen. Die Kurve Aktive Kunden MUST unabhängig vom gewählten Zeitraum auf die letzten 28 abgeschlossenen Tage in Tagesauflösung begrenzt sein; Woche und Monat sind dann deaktiviert. Das 28-Tage-Fenster MUST sichtbar sein.

#### Scenario: Aktive Kunden bei 12 Monaten
- **GIVEN** der Zeitraum ist 12 Monate mit Monatsauflösung
- **WHEN** der Nutzer die Kennzahl Aktive Kunden wählt
- **THEN** zeigt die Kurve die letzten 28 Tage in Tagesauflösung mit dem Hinweis „28-Tage-Fenster“, und nach dem Zurückwechseln gilt wieder Monatsauflösung

### Requirement: Unvollständige Werte ausschließen
Von RevenueCat als unvollständig markierte Punkte und unreife Kohorten MUST die App ausschließen und als Lücke darstellen, nicht als 0.

#### Scenario: Unvollständiger letzter Tag
- **WHEN** RevenueCat den letzten Tag als unvollständig markiert
- **THEN** fehlt dieser Punkt in Kurve und Summe, und die App weist auf die ausgeschlossenen Tage hin

### Requirement: Zusammenfassungskacheln
Der Bereich MUST oberhalb der Kurve Kacheln für Bruttoumsatz und Netto-Modell im Zeitraum, aktuellen MRR, aktive zahlende Abos und aktive Kunden (28 Tage) zeigen. Zusammenfassung und Kurve MUST unabhängig voneinander geladen und gecacht werden; der Ausfall einer Kurve MUST die Zusammenfassung nicht entfernen.

#### Scenario: Kurve schlägt fehl
- **WHEN** der Abruf der Kurve fehlschlägt, die Zusammenfassung aber vorliegt
- **THEN** zeigt der Bereich die Kacheln weiter an und für die Kurve eine Fehlermeldung mit Wiederholen-Aktion

### Requirement: Kennzahlbeschreibung
Jede Kennzahl MUST eine abrufbare Kurzbeschreibung mit Berechnungsbasis, Einheit und Einschränkungen haben.

#### Scenario: Beschreibung öffnen
- **WHEN** der Nutzer das Info-Symbol der Kennzahl Umsatz pro Nutzer antippt
- **THEN** erklärt die App, dass es sich um den 30-Tage-ARPU nach Neukundenkohorten handelt
