# Spec Delta: revenue-charts

## Purpose

Legt fest, wie RevenueWatch Kennzahlen als Kurven darstellt, wie Nutzer Werte per Geste ablesen und wie die angezeigten Daten exportiert werden, einheitlich für alle Bereiche.

## ADDED Requirements

### Requirement: Genau eine Kurve je Bereich
Jeder Datenbereich MUST genau eine Kurve für die gewählte Kennzahl zeigen. Die Kurve MUST exakt die erhaltenen bzw. berechneten Punkte darstellen, ohne Glättung oder Interpolation über Lücken.

#### Scenario: Lücke
- **WHEN** zwei Punkte durch fehlende Werte getrennt sind
- **THEN** zeigt die Kurve dazwischen eine Unterbrechung und keine Verbindungslinie

### Requirement: Einheiten und Achsen
Die Kurve MUST Einheit und Wertebereich passend zur Kennzahl beschriften (Währung, Anzahl, Prozent) und den tatsächlichen Zeitraum mit Start- und Enddatum zeigen.

#### Scenario: Prozentkennzahl
- **WHEN** die Kennzahl Match Rate angezeigt wird
- **THEN** sind Achse und abgelesene Werte in Prozent beschriftet

### Requirement: Werte per Long-Press ablesen
Ein langer Druck (etwa 450 ms) auf die Kurve MUST eine vertikale Markierungslinie und darüber schlicht Datum und Wert des nächstgelegenen echten Datenpunkts anzeigen. Horizontales Ziehen MUST die Markierung zum jeweils nächsten echten Punkt bewegen. Es wird kein Tooltip-Kasten angezeigt.

#### Scenario: Long-Press und Ziehen
- **WHEN** der Nutzer lange auf die Kurve drückt und dann nach rechts zieht
- **THEN** folgt die Markierung den echten Datenpunkten und zeigt jeweils Datum und Wert

#### Scenario: Lücke beim Ziehen
- **WHEN** der Finger über einer Lücke liegt
- **THEN** springt die Markierung zum nächstgelegenen vorhandenen Punkt und zeigt keinen erfundenen Wert

### Requirement: Kurzes Tippen und Scrollen lösen nichts aus
Kurzes Tippen und vertikales Scrollen über der Kurve MUST NOT die Markierung aktivieren. Loslassen, Abbruch der Geste oder Wechsel des Bereichs MUST die Markierung entfernen.

#### Scenario: Scrollen über der Kurve
- **WHEN** der Nutzer vertikal über die Kurve scrollt
- **THEN** scrollt die Ansicht, und es erscheint keine Markierung

#### Scenario: Loslassen
- **WHEN** der Nutzer den Finger nach dem Ablesen hebt
- **THEN** verschwindet die Markierung

### Requirement: Haptische Rückmeldung
Beim Aktivieren der Markierung MUST die App eine leichte haptische Rückmeldung geben, sofern das Gerät dies unterstützt und das System Haptik nicht deaktiviert hat.

#### Scenario: Aktivierung
- **WHEN** die Markierung per Long-Press aktiviert wird
- **THEN** gibt das Gerät eine leichte Vibration aus

### Requirement: Barrierefreie Werte
Für Screenreader MUST die Kurve eine Zusammenfassung (Kennzahl, Zeitraum, Minimum, Maximum, letzter Wert) bereitstellen und eine Navigation durch die einzelnen Punkte erlauben.

#### Scenario: Screenreader
- **WHEN** ein Screenreader die Kurve fokussiert
- **THEN** liest er Kennzahl, Zeitraum, Minimum, Maximum und letzten Wert vor

### Requirement: Vorläufige und unvollständige Punkte
Vorläufige oder unvollständige Punkte MUST visuell von endgültigen Punkten unterscheidbar sein (z. B. gestrichelt) und beim Ablesen als „vorläufig“ bzw. „unvollständig“ benannt werden.

#### Scenario: Vorläufiger Punkt
- **WHEN** der Nutzer einen vorläufigen AdMob-Tag abliest
- **THEN** steht neben dem Wert „vorläufig“

### Requirement: CSV-Export der gewählten Kurve
Jeder Datenbereich MUST einen Export der angezeigten Kurve als CSV über den Teilen-Dialog des Systems anbieten. Die CSV MUST die Spalten Datum, Kennzahl, Wert, Einheit, Auflösung und Berechnungsbasis enthalten; fehlende Werte sind leer, nicht 0. Exporte aus dem Demo-Modus MUST als Demo gekennzeichnet sein.

#### Scenario: Netto exportieren
- **WHEN** der Nutzer die Kennzahl Netto-Modell exportiert
- **THEN** enthält die Spalte Berechnungsbasis die verwendeten Prozentsätze für Umsatzsteuer und Store-Gebühr

#### Scenario: Export im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus exportiert
- **THEN** enthalten Dateiname und Inhalt den Hinweis „DEMO“
