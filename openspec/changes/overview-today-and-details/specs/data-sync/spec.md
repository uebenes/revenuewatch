# Spec Delta

## ADDED Requirements

### Requirement: Heute zuerst laden
Beim Aktualisieren der Übersicht MUST die App die Heute-Werte von RevenueCat und AdMob gleichzeitig und vor allen anderen Abrufen anfordern. Jeder Wert MUST erscheinen, sobald er vorliegt, ohne auf die andere Quelle, die Tagesreihe oder weitere Abrufe zu warten. Der Fehler eines Abrufs MUST NOT die Anzeige der übrigen verhindern.

#### Scenario: Tagesreihe ist langsam
- **GIVEN** Heute-Wert und Tagesreihe sind veraltet
- **WHEN** der Nutzer die Übersicht öffnet und die Tagesreihe erst nach 20 Sekunden eintrifft
- **THEN** zeigt die Heute-Karte den neuen RevenueCat-Wert, sobald dessen eigene Antwort da ist

#### Scenario: AdMob schlägt fehl
- **WHEN** der AdMob-Abruf mit einem Netzwerkfehler endet
- **THEN** zeigt die Heute-Karte den neuen RevenueCat-Wert und den letzten gespeicherten AdMob-Wert

#### Scenario: App-Start
- **WHEN** die App mit der Übersicht startet
- **THEN** ist je Projekt die Anfrage nach dem Heute-Wert die erste Chart-Anfrage an RevenueCat

### Requirement: Aktualisierung bei Rückkehr
Kehrt die App aus dem Hintergrund zurück, ist das Gerät wieder online oder wechselt der Nutzer zur Übersicht, während sie bereits geladen ist, MUST die sichtbare Übersicht nach denselben Regeln wie beim Öffnen aktualisieren. Hat inzwischen ein neuer Tag begonnen, MUST sie die Karten für den neuen Tag zeigen.

#### Scenario: App nach einer Stunde wieder öffnen
- **GIVEN** die App lag eine Stunde im Hintergrund, und die Übersicht ist sichtbar
- **WHEN** der Nutzer zur App zurückkehrt
- **THEN** zeigt sie sofort den letzten Stand und ruft den Heute-Wert neu ab

#### Scenario: Kurz gewechselt
- **GIVEN** die Heute-Werte sind eine Minute alt
- **WHEN** der Nutzer zur App zurückkehrt
- **THEN** stellt die Übersicht keine neue Anfrage

#### Scenario: Wieder online
- **GIVEN** die Übersicht wurde offline geöffnet und zeigt veraltete Heute-Werte
- **WHEN** das Gerät wieder eine Verbindung hat
- **THEN** ruft die Übersicht die Heute-Werte ab, ohne dass der Nutzer etwas tut

## MODIFIED Requirements

### Requirement: Stale-while-revalidate beim Öffnen
Beim Öffnen eines Bereichs MUST die App zuerst die gecachten Daten anzeigen und, wenn diese älter als die Frische-Grenze sind, im Hintergrund aktualisieren. Die Frische-Grenze beträgt 15 Minuten für RevenueCat-Kennzahlen und 60 Minuten für AdMob-Berichte. In der Übersicht MUST für den RevenueCat-Wert von heute eine Grenze von 2 Minuten und für AdMob eine von 15 Minuten gelten.

#### Scenario: Veraltete Daten beim Öffnen
- **GIVEN** die RevenueCat-Daten sind 30 Minuten alt
- **WHEN** der Nutzer den Bereich RevenueCat öffnet
- **THEN** zeigt die App sofort die gecachten Werte und aktualisiert sie anschließend ohne blockierende Ladeanzeige

#### Scenario: Frische Daten
- **GIVEN** die AdMob-Daten sind 10 Minuten alt
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** stellt die App keine neue Anfrage an AdMob

#### Scenario: Heute-Wert nach fünf Minuten
- **GIVEN** Heute-Wert und Tagesreihe von RevenueCat sind fünf Minuten alt
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** ruft die App den Heute-Wert neu ab, die Tagesreihe aber nicht

### Requirement: Nur benötigte Daten laden
Die App MUST nur die Daten der aktiven Ansicht abrufen: für die Übersicht die Tagesreihe des Bruttoumsatzes über den Zeitraum der Zeitraumkarten, den laufenden Tag und die AdMob-Tageswerte; für die RevenueCat-Übersicht die Reihen der Kennzahlkarten; für eine Detailseite die gewählte Kennzahl mit Zeitraum, Auflösung und Filtern samt Vorperiode. Andere Ansichten MUST NOT vorsorglich geladen werden; ausgenommen sind der geplante Hintergrund-Sync und das Nachladen der AdMob-Historie.

#### Scenario: Kennzahl wechseln
- **WHEN** der Nutzer von der Detailseite Umsatz zur Detailseite MRR wechselt
- **THEN** werden nur die MRR-Reihe für Zeitraum und Vorperiode abgerufen, und die Kennzahlkarten werden nicht erneut geladen

#### Scenario: Übersicht öffnen
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** ruft die App keine Reihen für Churn-Rate, Umsatz pro Nutzer oder gefilterte Detailseiten ab

#### Scenario: App-Start mit der Übersicht
- **WHEN** die App mit der Übersicht startet und der Nutzer den Bereich RevenueCat nicht öffnet
- **THEN** ruft die App keine Reihen der Kennzahlkarten ab
