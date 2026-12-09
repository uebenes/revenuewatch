# Spec Delta

## ADDED Requirements

### Requirement: AdMob-Übersicht mit Zeiträumen
Die Unteransicht Übersicht des Bereichs AdMob MUST die Heute-Karte und die Zeitraumkarten (siehe period-comparison) mit den Einnahmen der ausgewählten Apps zeigen. Die Heute-Karte MUST „vorläufig“ und die Reporting-Zeitzone nennen.

#### Scenario: AdMob-Übersicht öffnen
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** sieht er Heute mit „Vorläufig · Kontozeit America/Los_Angeles“ und darunter die Zeitraumkarten mit Delta

### Requirement: Detail-Sheet einer Zeitraumkarte
Das Detail-Sheet MUST für den Zeitraum der Karte geschätzte Einnahmen, eCPM, Anfragen, Impressionen, passende Anfragen, Klicks, CTR, Match Rate, Show Rate und CPC sowie je ausgewählter App deren Einnahmen und Anteil zeigen. CPC MUST als Einnahmen / Klicks berechnet werden; bei 0 Klicks ist CPC unbekannt.

#### Scenario: Sheet für heute
- **WHEN** der Nutzer die Heute-Karte antippt
- **THEN** zeigt das Sheet alle Kennzahlen des heutigen vorläufigen Tages und je App Einnahmen mit Anteilsbalken

#### Scenario: Keine Klicks
- **WHEN** im Zeitraum 0 Klicks vorliegen
- **THEN** zeigt das Sheet für CPC „unbekannt“

### Requirement: Filter App und Plattform in der Analyse
Die Analyse MUST einen Filter nach App (alle ausgewählten Apps oder eine einzelne) und nach Plattform (alle, Android, iOS) anbieten. Die Filter wirken innerhalb der Auswahl aus admob-connection, gelten für Kopfwert, Kurve und Vorperiode und werden lokal ohne Abruf berechnet.

#### Scenario: Nur iOS
- **WHEN** der Nutzer in der Analyse die Plattform iOS wählt
- **THEN** zeigen Kopfwert, Kurve und Vorperiode nur iOS-Werte der ausgewählten Apps, ohne Anfrage an AdMob

#### Scenario: Nicht ausgewählte App
- **WHEN** eine App in den Einstellungen nicht ausgewählt ist
- **THEN** erscheint sie nicht im App-Filter der Analyse

### Requirement: Kopfwert der Analyse
Die Analyse MUST oberhalb der Kurve den Wert der gewählten Kennzahl für den gesamten Zeitraum mit Zeitraumangabe zeigen. Für Beträge und Anzahlen MUST ein Delta zur Vorperiode erscheinen, für Quoten nicht. Quoten im Kopfwert MUST gemäß „Gewichtete Quoten“ aus den Summen berechnet werden.

#### Scenario: eCPM im Kopf
- **WHEN** der Nutzer eCPM für 30 Tage wählt
- **THEN** zeigt der Kopf Summe der Einnahmen / Summe der Impressionen × 1000 für die 30 Tage mit Delta zur Vorperiode

#### Scenario: Quote im Kopf
- **WHEN** der Nutzer Match Rate wählt
- **THEN** zeigt der Kopf die gewichtete Match Rate des Zeitraums ohne Delta

### Requirement: Aufteilung nach App in der Analyse
Die Analyse MUST unterhalb der Einstellungen die Einnahmen des gewählten Zeitraums je ausgewählter App mit Plattform, Betrag und Anteil in Prozent zeigen.

#### Scenario: Drei Apps
- **WHEN** drei Apps ausgewählt sind
- **THEN** zeigt die Liste drei Einträge, deren Anteile zusammen 100 % ergeben

## MODIFIED Requirements

### Requirement: Kennzahlen
Die Analyse des Bereichs AdMob MUST genau eine dieser Kennzahlen gleichzeitig als Kurve zeigen: Werbeeinnahmen, eCPM, Impressionen, Anfragen, Match Rate, Show Rate, CTR. Einnahmen je Plattform ergeben sich über den Plattformfilter.

#### Scenario: Kennzahl wählen
- **WHEN** der Nutzer Show Rate wählt
- **THEN** zeigt die Analyse genau eine Kurve für die Show Rate

#### Scenario: Einnahmen Android
- **WHEN** der Nutzer Werbeeinnahmen und Plattform Android wählt
- **THEN** zeigt die Kurve die Android-Einnahmen der ausgewählten Apps

### Requirement: Nur ausgewählte Apps auswerten
Alle Kennzahlen, Karten, Sheets, Kurven und Exporte des Bereichs AdMob sowie der AdMob-Anteil der Übersicht MUST ausschließlich die vom Nutzer ausgewählten Apps (siehe admob-connection) enthalten. Die App MUST die Tageswerte aller Apps des Kontos speichern, damit eine geänderte Auswahl ohne erneuten Abruf wirkt. Die Anzahl der einbezogenen Apps MUST im Bereich sichtbar sein.

#### Scenario: App abgewählt
- **WHEN** der Nutzer eine App aus der Auswahl entfernt
- **THEN** sinken Einnahmen und Impressionen sofort um die Werte dieser App, ohne API-Aufruf

#### Scenario: Anzeige des Umfangs
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** sieht er, wie viele Apps einbezogen sind, z. B. „2 von 4 Apps“

## REMOVED Requirements

### Requirement: Zusammenfassung
**Reason**: Die Kacheln oberhalb der Kurve entfallen; Zeitraumwerte stehen in der AdMob-Übersicht, die Plattformaufteilung ergibt sich über Filter und Detail-Sheet.
**Migration**: Siehe „AdMob-Übersicht mit Zeiträumen“, „Detail-Sheet einer Zeitraumkarte“, „Kopfwert der Analyse“ und „Filter App und Plattform in der Analyse“.
