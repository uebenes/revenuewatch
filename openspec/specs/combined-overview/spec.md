# combined-overview Specification

## Purpose

Bietet eine gemeinsame Umsatzsicht aus RevenueCat-Abo-Umsatz und AdMob-Werbeeinnahmen. Die unterschiedliche fachliche Basis beider Quellen bleibt dabei transparent.

## Requirements

### Requirement: Gemischte Basis offenlegen
Der Bereich MUST über ein Info-Symbol an der Heute-Karte erreichbar kennzeichnen, dass die Summe eine gemischte Basis ist (gebuchter Abo-Umsatz plus geschätzte Werbeeinnahmen) und keine Auszahlung darstellt.

#### Scenario: Hinweis
- **WHEN** der Nutzer das Info-Symbol an der Heute-Karte antippt
- **THEN** öffnet sich ein Sheet mit dem Hinweis auf die gemischte Basis und darauf, dass keine Auszahlung dargestellt wird

### Requirement: Zeitzonenunterschied offenlegen
Weicht die AdMob-Reporting-Zeitzone von UTC ab, MUST die Übersicht im Info-Sheet der Heute-Karte darauf hinweisen, dass die Tagesgrenzen beider Quellen unterschiedlich sind, und die Heute-Karte MUST einen kurzen Hinweis darauf tragen.

#### Scenario: Pazifische Zeitzone
- **GIVEN** die AdMob-Reporting-Zeitzone ist America/Los_Angeles
- **WHEN** der Nutzer das Info-Sheet der Heute-Karte öffnet
- **THEN** zeigt es den Hinweis „AdMob-Tage in America/Los_Angeles, RevenueCat-Tage in UTC“

### Requirement: Nur vergleichbare Perioden summieren
Eine Gesamtsumme für einen Punkt oder Zeitraum MUST nur gebildet werden, wenn beide Quellen für diesen Punkt Werte in derselben Währung liefern. Fehlt eine Quelle für einen Punkt, MUST die Summe für diesen Punkt als unvollständig gekennzeichnet werden und nur den vorhandenen Anteil zeigen.

#### Scenario: AdMob-Tag fehlt
- **WHEN** für einen Tag RevenueCat-Umsatz, aber kein AdMob-Wert vorliegt
- **THEN** zeigt der Punkt den Abo-Anteil mit dem Hinweis „unvollständig“ und behandelt den Werbe-Anteil nicht als 0

#### Scenario: Unterschiedliche Währungen
- **WHEN** AdMob-Beträge in einer anderen Währung als die RevenueCat-Berichtswährung vorliegen
- **THEN** bildet der Bereich keine Gesamtsumme und weist auf die Währungsabweichung hin

### Requirement: Nur eine Quelle verbunden
Ist nur eine Quelle verbunden, MUST der Bereich Übersicht deren Anteil zeigen und für die fehlende Quelle eine Aktion zum Verbinden anbieten.

#### Scenario: Nur RevenueCat
- **WHEN** nur RevenueCat verbunden ist
- **THEN** zeigen Karten und Verlauf nur den Abo-Umsatz, und der Bereich zeigt den Hinweis „AdMob verbinden, um Werbeeinnahmen einzubeziehen“

### Requirement: Aufbau der Übersicht
Der Bereich Übersicht MUST von oben nach unten die Heute-Karte, die Zeitraumkarten (siehe period-comparison) und den Verlauf der letzten 30 abgeschlossenen Tage zeigen. Er MUST keine Auswahl von Zeitraum, Auflösung oder Kennzahl anbieten.

#### Scenario: Übersicht öffnen
- **WHEN** RevenueCat und AdMob verbunden sind und der Nutzer die Übersicht öffnet
- **THEN** sieht er Heute, die Zeitraumkarten und den 30-Tage-Verlauf ohne vorherige Auswahl

### Requirement: Aufteilung nach Quelle
Heute-Karte und jede Zeitraumkarte der Übersicht MUST die Gesamtsumme, die Anteile von RevenueCat und AdMob als Beträge und deren Verhältnis als zweifarbigen Balken zeigen.

#### Scenario: Karte Letzter Monat
- **WHEN** im letzten Monat 800 € Abo-Umsatz und 200 € Werbeeinnahmen anfielen
- **THEN** zeigt die Karte 1.000 €, die Beträge 800 € und 200 € und einen Balken im Verhältnis 80 zu 20

### Requirement: Abo-Anteil immer brutto
Der RevenueCat-Anteil in der Übersicht MUST der Bruttoumsatz nach Erstattungen sein. Der Werbe-Anteil sind die geschätzten AdMob-Einnahmen der ausgewählten Apps. Das Netto-Modell wird in der Übersicht nicht angewendet.

#### Scenario: Netto-Modell geändert
- **WHEN** der Nutzer die Store-Gebühr im Netto-Modell ändert
- **THEN** bleiben alle Beträge der Übersicht unverändert

### Requirement: 30-Tage-Verlauf
Die Übersicht MUST die letzten 30 abgeschlossenen Tage als gestapelte Tagesbalken aus RevenueCat- und AdMob-Anteil mit Legende zeigen. Beim Ablesen MUST der Tag mit Gesamtsumme und beiden Anteilen erscheinen; fehlt eine Quelle für einen Tag, gilt „Nur vergleichbare Perioden summieren“.

#### Scenario: Tag ablesen
- **WHEN** der Nutzer einen Balken per Long-Press abliest
- **THEN** zeigt die App Datum, Gesamtsumme und die Beträge von RevenueCat und AdMob
