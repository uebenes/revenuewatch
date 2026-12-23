# Spec Delta

## ADDED Requirements

### Requirement: Umsatzbasis der Übersicht
Die Einstellungen MUST für die Übersicht die Umsatzbasis Brutto oder Netto (Modell) anbieten; Standard ist Brutto. Der RevenueCat-Anteil ist bei Brutto der Umsatz nach Erstattungen, bei Netto dieser Wert nach dem Netto-Modell. Der Werbe-Anteil sind in beiden Fällen unverändert die geschätzten AdMob-Einnahmen der ausgewählten Apps. Die Wahl MUST für die gesamte Übersicht samt Vergleichen, Detail-Sheets und Export gelten, sofort ohne Abruf wirken und gespeichert bleiben.

#### Scenario: Standard
- **WHEN** der Nutzer die Einstellung nie geändert hat
- **THEN** zeigt die Übersicht den RevenueCat-Anteil brutto

#### Scenario: Auf Netto umstellen
- **GIVEN** USt 19 %, Store-Gebühr 15 %, und gestern fielen 119,00 € RevenueCat-Umsatz und 5,00 € Werbeeinnahmen an
- **WHEN** der Nutzer die Umsatzbasis auf Netto stellt
- **THEN** zeigt die Karte „Gestern“ 90,00 € mit den Anteilen 85,00 € und 5,00 €, ohne Anfrage an RevenueCat oder AdMob

#### Scenario: Netto-Modell ändern
- **GIVEN** die Umsatzbasis ist Netto
- **WHEN** der Nutzer die Store-Gebühr im Netto-Modell ändert
- **THEN** zeigt die Übersicht sofort die neu berechneten Beträge

#### Scenario: Netto-Modell bei Brutto ändern
- **GIVEN** die Umsatzbasis ist Brutto
- **WHEN** der Nutzer die Store-Gebühr im Netto-Modell ändert
- **THEN** bleiben die Beträge auf den Karten der Übersicht unverändert

### Requirement: Detail-Sheet der Übersicht
Das Antippen der Heute-Karte oder einer Zeitraumkarte der Übersicht MUST ein Sheet öffnen, das Zeitraum, Gesamtsumme und Vergleich sowie je verbundener Quelle einen Abschnitt mit Betrag, Vergleichswert und Veränderung zeigt. Die Beträge MUST denen der Karte entsprechen. Das Sheet MUST aus lokal gespeicherten Daten entstehen und auch offline öffnen.

#### Scenario: Karte Gestern antippen
- **WHEN** beide Quellen verbunden sind und der Nutzer die Karte „Gestern“ antippt
- **THEN** öffnet sich ein Sheet mit der Summe, dem Vergleich und je einem Abschnitt für RevenueCat und AdMob

#### Scenario: Nur eine Quelle
- **WHEN** nur AdMob verbunden ist und der Nutzer eine Zeitraumkarte antippt
- **THEN** zeigt das Sheet nur den Abschnitt AdMob

#### Scenario: Info-Symbol
- **WHEN** der Nutzer das Info-Symbol der Heute-Karte antippt
- **THEN** öffnet sich das Info-Sheet und nicht das Detail-Sheet

### Requirement: RevenueCat-Details im Sheet
Der Abschnitt RevenueCat MUST den Umsatz auch in der jeweils anderen Basis zeigen, die Anzahl neuer Käufe, Verlängerungen, Einmalkäufe und Erstattungen sowie bis zu fünf Produkte mit dem höchsten Umsatz. Anzahlen und Produkte stammen aus dem Transaktions-Index und MUST so benannt sein. Ist der Index eines einbezogenen Projekts nicht vollständig geprüft, MUST das Sheet sie als unvollständig kennzeichnen. Bei mehreren Projekten MUST es den Umsatz je Projekt zeigen.

#### Scenario: Zusammensetzung
- **WHEN** gestern 3 neue Käufe, 5 Verlängerungen und 1 Erstattung anfielen
- **THEN** nennt das Sheet „Gestern“ diese Anzahlen und die umsatzstärksten Produkte

#### Scenario: Index unvollständig
- **GIVEN** die Transaktionshistorie ist noch nicht vollständig geprüft
- **WHEN** der Nutzer das Sheet „Dieses Jahr“ öffnet
- **THEN** sind Anzahlen und Produkte als unvollständig gekennzeichnet, und der Umsatz bleibt der Wert der Karte

#### Scenario: Zwei Projekte
- **WHEN** zwei Projekte einbezogen sind
- **THEN** zeigt das Sheet den Umsatz jedes Projekts, zusammen den RevenueCat-Anteil

### Requirement: AdMob-Details im Sheet
Der Abschnitt AdMob MUST für den Zeitraum der Karte eCPM, Impressionen, Klicks und CTR sowie die Einnahmen je ausgewählter App mit Anteil zeigen. Quoten MUST nach „Gewichtete Quoten“ (admob-reporting) berechnet werden. Vorläufige Werte MUST als solche gekennzeichnet sein.

#### Scenario: Letzte 7 Tage
- **WHEN** der Nutzer die Karte „Letzte 7 Tage“ antippt und zwei Apps ausgewählt sind
- **THEN** zeigt der Abschnitt AdMob die vier Kennzahlen des Zeitraums und beide Apps mit Betrag und Anteil

### Requirement: Heute-Details im Sheet
Das Sheet der Heute-Karte MUST zusätzlich die Summe der Vorwoche bis zur gleichen Uhrzeit und die des ganzen Vorwochentags zeigen sowie bis zu fünf der letzten heutigen Käufe mit Uhrzeit, Produkt und Betrag. Fehlt die Grundlage für einen Vergleichswert, MUST er als nicht verfügbar erscheinen, nicht als 0.

#### Scenario: Heute antippen
- **GIVEN** es ist Mittwoch, 12:21
- **WHEN** der Nutzer die Heute-Karte antippt
- **THEN** zeigt das Sheet den Wert von heute, den angenäherten Wert vom letzten Mittwoch bis 12:21, den Wert des ganzen letzten Mittwochs und die letzten Käufe

#### Scenario: Noch kein Kauf
- **WHEN** heute noch kein Kauf im Index liegt
- **THEN** zeigt das Sheet anstelle der Liste „Heute noch keine Käufe“

## MODIFIED Requirements

### Requirement: Gemischte Basis offenlegen
Der Bereich MUST über ein Info-Symbol an der Heute-Karte erreichbar kennzeichnen, dass die Summe eine gemischte Basis ist (gebuchter Abo-Umsatz plus geschätzte Werbeeinnahmen) und keine Auszahlung darstellt. Das Info-Sheet MUST außerdem die gewählte Umsatzbasis nennen und erklären, dass der Vergleich für heute eine Näherung ist.

#### Scenario: Hinweis
- **WHEN** der Nutzer das Info-Symbol an der Heute-Karte antippt
- **THEN** öffnet sich ein Sheet mit dem Hinweis auf die gemischte Basis und darauf, dass keine Auszahlung dargestellt wird

#### Scenario: Näherung erklären
- **WHEN** der Nutzer das Info-Sheet bei verbundenem AdMob öffnet
- **THEN** erklärt es, dass der AdMob-Vergleichswert anteilig nach Uhrzeit berechnet ist, weil AdMob keine Stundenwerte liefert

## REMOVED Requirements

### Requirement: Abo-Anteil immer brutto
**Reason**: Der Nutzer wählt die Umsatzbasis der Übersicht selbst.
**Migration**: Ersetzt durch „Umsatzbasis der Übersicht“; der Standard Brutto behält die bisherige Anzeige bei.
