# revenue-charts Specification

## Purpose

Legt fest, wie RevenueWatch Kennzahlen als Kurven darstellt, wie Nutzer Werte per Geste ablesen und wie die angezeigten Daten exportiert werden, einheitlich für alle Bereiche.

## Requirements

### Requirement: Genau eine Kurve je Bereich
Jede Detail- bzw. Analyseseite MUST genau eine Kurve für die gewählte Kennzahl zeigen, optional ergänzt um die Vergleichslinie der Vorperiode. Die Kurve MUST exakt die erhaltenen bzw. berechneten Punkte darstellen, ohne Glättung oder Interpolation über Lücken.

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
