# Spec Delta: combined-overview

## Purpose

Bietet eine gemeinsame Umsatzsicht aus RevenueCat-Abo-Umsatz und AdMob-Werbeeinnahmen. Die unterschiedliche fachliche Basis beider Quellen bleibt dabei transparent.

## ADDED Requirements

### Requirement: Gesamtumsatz als gestapelte Kurve
Der Bereich Gesamt MUST für den gewählten Zeitraum eine gestapelte Kurve aus Abo-Umsatz (RevenueCat) und Werbeeinnahmen (AdMob, nur ausgewählte Apps) sowie deren Summe zeigen. Die Auflösungen Tag, Woche und Monat MUST verfügbar sein.

#### Scenario: Beide Quellen verbunden
- **WHEN** RevenueCat und AdMob verbunden sind und der Nutzer 6 Monate mit Monatsauflösung wählt
- **THEN** zeigt der Bereich je Monat den Abo-Anteil, den Werbe-Anteil und die Gesamtsumme

### Requirement: Umsatzbasis wählbar
Der Abo-Anteil MUST zwischen Bruttoumsatz nach Erstattungen und Netto-Modell umschaltbar sein. Der Werbe-Anteil sind immer die geschätzten AdMob-Einnahmen, auf die das Netto-Modell nicht angewendet wird.

#### Scenario: Netto-Ansicht
- **WHEN** der Nutzer auf Netto umschaltet
- **THEN** ändert sich nur der Abo-Anteil gemäß Netto-Modell, der Werbe-Anteil bleibt unverändert

### Requirement: Gemischte Basis offenlegen
Der Bereich MUST sichtbar kennzeichnen, dass die Summe eine gemischte Basis ist (gebuchter Abo-Umsatz plus geschätzte Werbeeinnahmen) und keine Auszahlung darstellt.

#### Scenario: Hinweis
- **WHEN** der Nutzer den Bereich Gesamt öffnet
- **THEN** ist ein Hinweis auf die gemischte Basis sichtbar oder über ein Info-Symbol erreichbar

### Requirement: Zeitzonenunterschied offenlegen
Weicht die AdMob-Reporting-Zeitzone von UTC ab, MUST der Bereich bei Tages- und Wochenauflösung darauf hinweisen, dass die Tagesgrenzen beider Quellen unterschiedlich sind.

#### Scenario: Pazifische Zeitzone
- **GIVEN** die AdMob-Reporting-Zeitzone ist America/Los_Angeles
- **WHEN** der Nutzer die Tagesauflösung wählt
- **THEN** zeigt der Bereich den Hinweis „AdMob-Tage in America/Los_Angeles, RevenueCat-Tage in UTC“

### Requirement: Nur vergleichbare Perioden summieren
Eine Gesamtsumme für einen Punkt oder Zeitraum MUST nur gebildet werden, wenn beide Quellen für diesen Punkt Werte in derselben Währung liefern. Fehlt eine Quelle für einen Punkt, MUST die Summe für diesen Punkt als unvollständig gekennzeichnet werden und nur den vorhandenen Anteil zeigen.

#### Scenario: AdMob-Tag fehlt
- **WHEN** für einen Tag RevenueCat-Umsatz, aber kein AdMob-Wert vorliegt
- **THEN** zeigt der Punkt den Abo-Anteil mit dem Hinweis „unvollständig“ und behandelt den Werbe-Anteil nicht als 0

#### Scenario: Unterschiedliche Währungen
- **WHEN** AdMob-Beträge in einer anderen Währung als die RevenueCat-Berichtswährung vorliegen
- **THEN** bildet der Bereich keine Gesamtsumme und weist auf die Währungsabweichung hin

### Requirement: Nur eine Quelle verbunden
Ist nur eine Quelle verbunden, MUST der Bereich Gesamt deren Anteil zeigen und für die fehlende Quelle eine Aktion zum Verbinden anbieten.

#### Scenario: Nur RevenueCat
- **WHEN** nur RevenueCat verbunden ist
- **THEN** zeigt der Bereich den Abo-Umsatz und den Hinweis „AdMob verbinden, um Werbeeinnahmen einzubeziehen“

### Requirement: Kacheln der Gesamtsicht
Der Bereich MUST Kacheln für Gesamtumsatz im Zeitraum, Abo-Anteil, Werbe-Anteil, Anteil Werbung in Prozent und die Veränderung gegenüber der gleich langen Vorperiode zeigen. Die Vorperiodenveränderung MUST nur angezeigt werden, wenn die Vorperiode vollständig abgedeckt ist.

#### Scenario: Vorperiode unvollständig
- **WHEN** für die Vorperiode keine vollständigen AdMob-Daten vorliegen
- **THEN** zeigt die Kachel Veränderung „nicht verfügbar“ statt eines Prozentwerts
