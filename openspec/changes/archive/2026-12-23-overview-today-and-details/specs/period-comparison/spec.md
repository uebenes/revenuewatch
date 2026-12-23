# Spec Delta

## ADDED Requirements

### Requirement: Vergleich der Heute-Summe
Die Summe der Heute-Karte in der Übersicht MUST die Veränderung gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen Uhrzeit als Betrag und Prozentwert zeigen, gekennzeichnet als Näherung („ca.“). Maßgeblich ist je Quelle die Stand-Uhrzeit des angezeigten Werts. Der Vergleich MUST entfallen, wenn einer verbundenen Quelle der heutige Wert oder der Vergleichswert fehlt oder die Währungen abweichen.

#### Scenario: Vergleich am Mittag
- **GIVEN** heute sind bis 12:20 60,00 € angefallen, am gleichen Wochentag der Vorwoche bis 12:20 näherungsweise 50,00 €
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt die Heute-Karte rechts neben der Summe „ca. ▲ 10,00 € (20 %)“ und nennt den Vergleich mit der Vorwoche zur gleichen Uhrzeit

#### Scenario: Älterer Stand
- **GIVEN** das Gerät ist offline, und der gespeicherte Heute-Wert hat den Stand 10:00
- **WHEN** der Nutzer die Übersicht um 12:00 öffnet
- **THEN** vergleicht die App mit der Vorwoche bis 10:00

#### Scenario: Vorwoche ohne Umsatz
- **GIVEN** der Vergleichswert ist 0 € und der heutige Wert 12,00 €
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie „ca. ▲ 12,00 €“ ohne Prozentangabe

#### Scenario: Beide Werte null
- **WHEN** der heutige Wert und der Vergleichswert 0 € betragen
- **THEN** zeigt die Heute-Karte „unverändert“

#### Scenario: AdMob gerade verbunden
- **GIVEN** das AdMob-Konto wurde eben verbunden, und die Historie lädt noch nach
- **WHEN** der erste Abruf abgeschlossen ist
- **THEN** liegt der AdMob-Wert des gleichen Tages der Vorwoche für den Vergleich vor

#### Scenario: Grundlage fehlt
- **GIVEN** für den gleichen Tag der Vorwoche liegt kein AdMob-Wert vor
- **WHEN** beide Quellen verbunden sind und die Heute-Karte angezeigt wird
- **THEN** zeigt die Summe keinen Vergleich

### Requirement: Anordnung des Heute-Vergleichs
Auf den Heute-Karten der Übersicht und der AdMob-Übersicht MUST der Vergleich wie auf den Zeitraumkarten rechts neben dem Wert stehen. Bei stark vergrößerter Schrift MUST er unter dem Wert stehen.

#### Scenario: Normale Schrift
- **WHEN** eine Heute-Karte mit Vergleich bei normaler Schriftgröße angezeigt wird
- **THEN** steht der Vergleich rechtsbündig neben dem Wert

#### Scenario: Große Schrift
- **WHEN** der Nutzer die Übersicht mit 200 % Schriftgröße auf einem 360 Pixel breiten Gerät öffnet
- **THEN** steht der Vergleich unter der Summe, und kein Text ist abgeschnitten

### Requirement: Heute-Vergleich in der AdMob-Übersicht
Die Heute-Karte der AdMob-Übersicht MUST die Veränderung gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen Uhrzeit als Betrag und Prozentwert zeigen, gekennzeichnet als Näherung („ca.“). Vergleichswert ist der „AdMob-Vergleichswert für heute“ der ausgewählten Apps; das Verhalten beim Vergleichswert 0 entspricht „Vergleich der Heute-Summe“. Fehlt der heutige Wert oder der Vergleichswert, MUST der Vergleich entfallen.

#### Scenario: AdMob-Heute mit Vergleich
- **GIVEN** die ausgewählten Apps haben heute bis 12:00 Kontozeit 0,60 € eingenommen, am gleichen Wochentag der Vorwoche insgesamt 1,00 €
- **WHEN** der Nutzer die AdMob-Übersicht öffnet
- **THEN** zeigt die Heute-Karte rechts neben dem Wert „ca. ▲ 0,10 € (20 %)“ und nennt den Vergleich mit der Vorwoche zur gleichen Uhrzeit

#### Scenario: AdMob-Vorwochentag fehlt
- **GIVEN** für den gleichen Tag der Vorwoche liegt kein AdMob-Wert vor
- **WHEN** der Nutzer die AdMob-Übersicht öffnet
- **THEN** zeigt die Heute-Karte den Wert ohne Vergleich

### Requirement: AdMob-Vergleichswert für heute
Der AdMob-Vergleichswert für heute MUST die Tageseinnahmen des gleichen Wochentags der Vorwoche sein, multipliziert mit dem Anteil des laufenden AdMob-Tages, der bis zum Stand des heutigen Werts vergangen ist. Der Anteil MUST in der Reporting-Zeitzone des Kontos berechnet werden.

#### Scenario: Mittags
- **GIVEN** der AdMob-Tag der Vorwoche hatte 1,00 € und der heutige Wert hat den Stand 12:00 Kontozeit
- **WHEN** der Vergleichswert berechnet wird
- **THEN** beträgt er 0,50 €

### Requirement: Vorwochentag ohne Käufe im Index
Liegt für den Vorwochentag Bruttoumsatz vor, aber laut Transaktions-Index kein bezahlter Kauf in Berichtswährung, MUST der RevenueCat-Vergleichswert für heute der Tagesumsatz multipliziert mit dem vergangenen Anteil des UTC-Tages sein.

#### Scenario: Nur Käufe in anderer Währung
- **GIVEN** der Vorwochentag hatte 40 € Umsatz ausschließlich aus USD-Käufen ohne EUR-Betrag
- **WHEN** der Heute-Wert den Stand 12:00 UTC hat
- **THEN** beträgt der Vergleichswert 20 €

## MODIFIED Requirements

### Requirement: Delta-Darstellung
Ein Vergleich MUST als absolute Veränderung und Prozentveränderung gezeigt werden, mit Richtungssymbol und Farbe; die Richtung MUST auch ohne Farbe erkennbar sein. Veränderungen unter 0,5 % gelten als unverändert. Für die Summe der Heute-Karte und die Heute-Karte der AdMob-Übersicht gilt beim Vergleichswert 0 abweichend „Vergleich der Heute-Summe“.

#### Scenario: Anstieg
- **WHEN** der Wert 120 € und der Vergleichswert 100 € beträgt
- **THEN** zeigt die Karte „▲ 20,00 € (20 %)“ in der Farbe für Anstieg

#### Scenario: Vergleichswert null
- **WHEN** der Vergleichswert einer Zeitraumkarte 0 ist
- **THEN** zeigt die Karte statt einer Prozentangabe „–“

### Requirement: Heute-Karte
Die Heute-Karte MUST den RevenueCat-Umsatz des laufenden UTC-Tages bis jetzt und die vorläufigen AdMob-Einnahmen des laufenden AdMob-Tages zeigen, jeweils mit Stand-Uhrzeit. Der AdMob-Anteil MUST als vorläufig gekennzeichnet sein und hat auf der Karte der Übersicht kein eigenes Delta. Die Summe zeigt den Vergleich nach „Vergleich der Heute-Summe“. In der AdMob-Übersicht zeigt die Heute-Karte nur den AdMob-Anteil mit dem Vergleich nach „Heute-Vergleich in der AdMob-Übersicht“.

#### Scenario: Heute am Nachmittag
- **WHEN** der Nutzer um 14:00 die Übersicht öffnet
- **THEN** zeigt die Heute-Karte den Gesamtwert mit angenähertem Vergleich, den RevenueCat-Anteil mit „Stand 14:00“ und den AdMob-Anteil mit „vorläufig“ und Stand-Uhrzeit, ohne eigenes Delta für AdMob

### Requirement: Heute-Delta aus Transaktionen
Der RevenueCat-Anteil der Heute-Karte MUST die Veränderung in Prozent zum gleichen Wochentag der Vorwoche bis zur gleichen UTC-Uhrzeit zeigen. Vergleichswert je Projekt ist der Bruttoumsatz des Vorwochentags mal dem Anteil bezahlter Käufe in Berichtswährung, der laut Transaktions-Index bis dahin angefallen war. Ist der Index eines einbezogenen Projekts nicht vollständig geprüft oder seit Ende des Vorwochentags nicht aktualisiert, MUST das Delta entfallen.

#### Scenario: Vergleich bis zur gleichen Uhrzeit
- **GIVEN** der Vorwochentag hatte 100 € Umsatz, und laut Index fiel die Hälfte davon bis 14:00 UTC an
- **WHEN** der heutige RevenueCat-Wert mit Stand 14:00 UTC 60 € beträgt
- **THEN** zeigt der RevenueCat-Anteil „▲ 20 %“ ohne absoluten Betrag

#### Scenario: Index einige Stunden alt
- **GIVEN** der Index ist vollständig geprüft und wurde zuletzt vor drei Stunden aktualisiert
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt der RevenueCat-Anteil das Delta sofort

#### Scenario: Index nicht vollständig geprüft
- **WHEN** der Transaktions-Index noch nicht vollständig geprüft ist
- **THEN** zeigt der RevenueCat-Anteil kein Delta

#### Scenario: Ein Projekt noch nicht geprüft
- **GIVEN** zwei Projekte sind einbezogen, und Projekt B ist noch nicht vollständig geprüft
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie den RevenueCat-Anteil ohne Delta
