# period-comparison Specification

## Purpose

Legt die festen Zeitraumkarten fest, mit denen Übersicht und AdMob den aktuellen Stand gegen einen gleichwertigen Vergleichszeitraum stellen, und regelt, wann ein Vergleich belastbar ist und wie er dargestellt wird.

## Requirements

### Requirement: Feste Zeitraumkarten
Übersicht und AdMob-Übersicht MUST in dieser Reihenfolge eine Heute-Karte und Karten für Gestern, Letzte 7 Tage, Dieser Monat, Letzter Monat und Dieses Jahr zeigen. „Dieser Monat“ und „Dieses Jahr“ reichen bis einschließlich gestern; „Letzte 7 Tage“ umfasst die sieben abgeschlossenen Tage bis gestern.

#### Scenario: Normaler Tag
- **GIVEN** heute ist der 9. Dezember
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt sie Heute, Gestern (8. Dez.), Letzte 7 Tage (2.–8. Dez.), Dieser Monat (1.–8. Dez.), Letzter Monat (November) und Dieses Jahr (1. Jan.–8. Dez.)

#### Scenario: Monatserster
- **WHEN** heute der erste Tag eines Monats ist
- **THEN** entfällt die Karte „Dieser Monat“, weil noch kein Tag des Monats abgeschlossen ist

#### Scenario: Jahresbeginn
- **WHEN** heute der 1. Januar ist
- **THEN** entfällt die Karte „Dieses Jahr“

### Requirement: Vergleichszeiträume
Jede Zeitraumkarte MUST einen gleichwertigen Vergleichszeitraum verwenden und ihn als Text nennen: Gestern ggü. gleichem Wochentag der Vorwoche, Letzte 7 Tage ggü. den 7 Tagen davor, Dieser Monat ggü. gleich vielen Tagen des Vormonats (höchstens bis Monatsende), Letzter Monat ggü. vorletztem Monat, Dieses Jahr ggü. gleichem Zeitraum des Vorjahres.

#### Scenario: Kürzerer Vormonat
- **GIVEN** heute ist der 31. März
- **WHEN** die Karte „Dieser Monat“ (1.–30. März) verglichen wird
- **THEN** ist der Vergleichszeitraum der 1.–28. bzw. 29. Februar

#### Scenario: Schaltjahr
- **GIVEN** gestern war der 29. Februar
- **WHEN** die Karte „Dieses Jahr“ verglichen wird
- **THEN** endet der Vergleichszeitraum im Vorjahr am 28. Februar

### Requirement: Tagesgrenzen je Quelle
Zeitraumkarten MUST RevenueCat-Tage in UTC und AdMob-Tage in der Reporting-Zeitzone des AdMob-Kontos abgrenzen. „Heute“ und „Gestern“ gelten je Quelle in deren Zeitzone.

#### Scenario: Pazifische AdMob-Zeitzone
- **GIVEN** die AdMob-Reporting-Zeitzone ist America/Los_Angeles und es ist 02:00 UTC
- **WHEN** die Heute-Karte berechnet wird
- **THEN** ist der AdMob-Anteil der Tag nach Los-Angeles-Zeit (dort noch der Vortag) und der RevenueCat-Anteil der UTC-Tag

### Requirement: Delta-Darstellung
Ein Vergleich MUST als absolute Veränderung und Prozentveränderung gezeigt werden, mit Richtungssymbol und Farbe; die Richtung MUST auch ohne Farbe erkennbar sein. Veränderungen unter 0,5 % gelten als unverändert.

#### Scenario: Anstieg
- **WHEN** der Wert 120 € und der Vergleichswert 100 € beträgt
- **THEN** zeigt die Karte „▲ 20,00 € (20 %)“ in der Farbe für Anstieg

#### Scenario: Vergleichswert null
- **WHEN** der Vergleichswert 0 ist
- **THEN** zeigt die Karte statt einer Prozentangabe „–“

### Requirement: Nur vollständige Zeiträume vergleichen
Ein Delta MUST nur angezeigt werden, wenn aktueller und Vergleichszeitraum für jede einbezogene Quelle vollständig abgedeckt sind. Andernfalls MUST die Karte „Vergleich nicht verfügbar“ zeigen. Fehlen im aktuellen Zeitraum Tage, MUST der Wert als unvollständig gekennzeichnet sein.

#### Scenario: AdMob-Historie zu kurz
- **GIVEN** AdMob-Daten liegen erst seit 8 Monaten vor
- **WHEN** die Karte „Dieses Jahr“ im Dezember verglichen wird
- **THEN** zeigt sie den Wert, aber „Vergleich nicht verfügbar“ statt eines Deltas

#### Scenario: Lücke im aktuellen Zeitraum
- **WHEN** für einen Tag der letzten 7 Tage kein AdMob-Wert vorliegt
- **THEN** ist die Karte „Letzte 7 Tage“ als unvollständig gekennzeichnet und zeigt kein Delta

### Requirement: Heute-Karte
Die Heute-Karte MUST den RevenueCat-Umsatz des laufenden UTC-Tages bis jetzt und die vorläufigen AdMob-Einnahmen des laufenden AdMob-Tages zeigen, jeweils mit Stand-Uhrzeit. Der AdMob-Anteil MUST als vorläufig gekennzeichnet sein und hat kein Delta. Die Summe beider Anteile hat kein Delta. In der AdMob-Übersicht zeigt die Heute-Karte nur den AdMob-Anteil.

#### Scenario: Heute am Nachmittag
- **WHEN** der Nutzer um 14:00 die Übersicht öffnet
- **THEN** zeigt die Heute-Karte den Gesamtwert, den RevenueCat-Anteil mit „Stand 14:00“ und den AdMob-Anteil mit „vorläufig“, ohne Delta für AdMob und Summe

### Requirement: Quelle des RevenueCat-Werts für heute
Der RevenueCat-Anteil der Heute-Karte MUST die Summe des von RevenueCat gelieferten Bruttoumsatzes des laufenden UTC-Tages über alle einbezogenen Projekte sein. Liefert RevenueCat für ein Projekt keinen Wert für den laufenden Tag, MUST die App dessen Anteil aus bezahlten Transaktionen des Index mit Betrag in Berichtswährung bilden und die Anzahl ausgelassener Käufe in anderer Währung nennen.

#### Scenario: Wert von RevenueCat
- **WHEN** RevenueCat für den laufenden Tag einen als unvollständig markierten Wert liefert
- **THEN** zeigt die Heute-Karte diesen Wert als Stand bis jetzt

#### Scenario: Rückfall auf den Index
- **GIVEN** RevenueCat liefert keinen Wert für den laufenden Tag
- **WHEN** der Index heute zwei EUR-Käufe und einen USD-Kauf ohne EUR-Betrag enthält
- **THEN** zeigt die Heute-Karte die Summe der EUR-Käufe und den Hinweis „+ 1 Kauf in anderer Währung“

#### Scenario: Zwei Projekte
- **WHEN** RevenueCat für heute 30 € in Projekt A und 12 € in Projekt B liefert
- **THEN** zeigt die Heute-Karte einen RevenueCat-Anteil von 42 €

#### Scenario: Wert eines Projekts fehlt
- **GIVEN** RevenueCat liefert für Projekt A 30 €, für Projekt B aber keinen Heute-Wert, und der Index von Projekt B enthält heute EUR-Käufe über 9 €
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie einen RevenueCat-Anteil von 39 €

### Requirement: Heute-Delta aus Transaktionen
Für den RevenueCat-Anteil der Heute-Karte MUST die App die Veränderung in Prozent gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen UTC-Uhrzeit aus dem Transaktions-Index aller einbezogenen Projekte berechnen, nur aus bezahlten Transaktionen mit Betrag in Berichtswährung. Ist der Index eines einbezogenen Projekts älter als 15 Minuten oder nicht vollständig geprüft, MUST das Delta entfallen.

#### Scenario: Vergleich bis zur gleichen Uhrzeit
- **GIVEN** es ist 14:00 UTC und der Index ist aktuell
- **WHEN** heute bis 14:00 Käufe über 60 € und vor sieben Tagen bis 14:00 Käufe über 50 € vorliegen
- **THEN** zeigt der RevenueCat-Anteil „▲ 20 %“ ohne absoluten Betrag

#### Scenario: Index nicht vollständig geprüft
- **WHEN** der Transaktions-Index noch nicht vollständig geprüft ist
- **THEN** zeigt der RevenueCat-Anteil kein Delta

#### Scenario: Ein Projekt noch nicht geprüft
- **GIVEN** zwei Projekte sind einbezogen, und Projekt B ist noch nicht vollständig geprüft
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie den RevenueCat-Anteil ohne Delta

### Requirement: Detail zu einer AdMob-Karte
In der AdMob-Übersicht MUST das Antippen einer Zeitraumkarte ein Detail-Sheet öffnen, das für deren Zeitraum alle AdMob-Kennzahlen und die Aufteilung der Einnahmen nach App zeigt (siehe admob-reporting).

#### Scenario: Karte Gestern antippen
- **WHEN** der Nutzer in der AdMob-Übersicht die Karte „Gestern“ antippt
- **THEN** öffnet sich ein Sheet mit den Kennzahlen und der App-Aufteilung für gestern

### Requirement: Teilsummen über Projekte in der Übersicht
Fehlt für einen Tag oder Zeitraum der RevenueCat-Wert einzelner einbezogener Projekte, MUST die Übersicht (Heute-Karte, Zeitraumkarten, 30-Tage-Verlauf) den RevenueCat-Anteil als Teilsumme der vorhandenen Projekte zeigen, als unvollständig gekennzeichnet und mit Nennung der fehlenden Projekte. Ein Delta MUST dabei trotzdem erscheinen; fehlende Projektwerte allein lösen nicht „Vergleich nicht verfügbar“ aus. Fehlen alle Projektwerte, gilt „Nur vollständige Zeiträume vergleichen“.

#### Scenario: Zeitraumkarte mit fehlendem Projekt
- **GIVEN** zwei Projekte sind einbezogen, und für Projekt B fehlen in den letzten 7 Tagen zwei Tage
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt die Karte „Letzte 7 Tage“ den RevenueCat-Anteil als unvollständige Teilsumme mit dem Hinweis „ohne Projekt B“ und ein Delta zum Vergleichszeitraum

#### Scenario: Tag im Verlauf ablesen
- **GIVEN** für einen Tag liegt nur der Wert von Projekt A vor
- **WHEN** der Nutzer diesen Balken im 30-Tage-Verlauf abliest
- **THEN** zeigt die App den Abo-Anteil von Projekt A als unvollständig mit „ohne Projekt B“

### Requirement: Heute-Wert ohne gültigen Key
Kann die App ein Projekt nicht abrufen, weil sein Key ungültig ist oder fehlt, und liegt für heute kein gespeicherter Wert vor, MUST sein Heute-Anteil als fehlend gelten. Der Transaktions-Index MUST NOT als Ersatz dienen, weil er nicht mehr aktuell ist.

#### Scenario: Key eines Projekts ungültig
- **GIVEN** RevenueCat liefert für Projekt A 30 €, und der Key von Projekt B ist seit gestern ungültig
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie 30 € als unvollständige Teilsumme mit „ohne Projekt B“
