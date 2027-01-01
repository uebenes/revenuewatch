# Spec Delta

## ADDED Requirements

### Requirement: Kompakter Kopf der Hauptbereiche
Der Kopf jedes Hauptbereichs MUST Titel, Aktionen und DEMO-Kennzeichen in einer gemeinsamen Zeile zeigen: links den Titel, rechts die Aktionen, ganz rechts das DEMO-Kennzeichen. Der Kopf MUST NOT über dem Titel eine eigene Zeile für Aktionen freihalten. Der Titel MUST einzeilig und vollständig lesbar bleiben; reicht die Breite nicht, MUST er kleiner dargestellt werden, statt umzubrechen oder abgeschnitten zu werden.

#### Scenario: Konfigurations-Symbol in der Titelzeile
- **GIVEN** RevenueCat und AdMob sind verbunden
- **WHEN** der Nutzer den Bereich RevenueCat oder AdMob öffnet
- **THEN** steht das Konfigurations-Symbol rechts auf Höhe des Titels, und darunter folgen Meta-Zeile und Umschalter

#### Scenario: Bereich ohne Aktionen
- **WHEN** der Nutzer zwischen Übersicht, RevenueCat, AdMob und Einstellungen wechselt
- **THEN** steht der Titel in jedem Bereich auf derselben Höhe, und über ihm bleibt keine leere Zeile

#### Scenario: Demo-Modus
- **WHEN** der Nutzer im Demo-Modus den Bereich AdMob öffnet
- **THEN** stehen Titel, Konfigurations-Symbol und DEMO-Kennzeichen in dieser Reihenfolge in einer Zeile

#### Scenario: Schmales Gerät mit großer Schrift
- **GIVEN** der Demo-Modus ist aktiv, das Gerät ist 360 logische Pixel breit, und die Systemschrift steht auf 200 %
- **WHEN** der Nutzer den Bereich RevenueCat öffnet
- **THEN** steht „RevenueCat“ vollständig in einer Zeile neben Symbol und DEMO-Kennzeichen, ohne Überlauf
