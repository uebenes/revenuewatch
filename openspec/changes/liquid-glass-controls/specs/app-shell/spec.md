# Spec Delta

## ADDED Requirements

### Requirement: Liquid Glass für Navigation und Kopf-Schaltflächen
Die schwebende Navigation und die runden Schaltflächen im Kopf MUST als Glas mit heller Lichtkante erscheinen. Liegt Inhalt hinter der Navigation, MUST ihr Rand ihn sichtbar brechen, sofern das Gerät es unterstützt. Anordnung, Größe und Bedienung der Elemente MUST unverändert bleiben.

#### Scenario: Inhalt unter der Navigation
- **GIVEN** das Gerät unterstützt Lichtbrechung, und „Bewegung reduzieren“ ist aus
- **WHEN** der Nutzer eine Liste unter der Navigation durchscrollt
- **THEN** erscheint der Inhalt am Rand der Navigation gebrochen und in der Fläche weichgezeichnet

#### Scenario: Konfigurations-Schaltfläche
- **WHEN** der Nutzer den verbundenen Bereich RevenueCat oder AdMob öffnet
- **THEN** zeigt die Konfigurations-Schaltfläche eine Glasfläche mit Lichtkante an derselben Stelle und in derselben Größe wie bisher

#### Scenario: Tab wechseln
- **WHEN** der Nutzer einen anderen Tab antippt
- **THEN** wechselt die Markierung wie bisher, ohne dass eine Glaspille über die Navigation gleitet

### Requirement: Rückfall ohne Lichtbrechung
Kann das Gerät die Lichtbrechung nicht darstellen, MUST die Navigation als Glas ohne Brechung erscheinen. Dasselbe MUST für Kopf-Schaltflächen gelten, auch wenn sie in einer Liste mitscrollen. Glasflächen MUST NOT schwarz, leer oder gespiegelt dargestellt werden. Bei „Bewegung reduzieren“ MUST Navigation und Kopf-Schaltflächen deckend und ohne Weichzeichnung erscheinen.

#### Scenario: Gerät ohne Unterstützung
- **WHEN** die App auf einem Gerät ohne Unterstützung für Lichtbrechung läuft
- **THEN** zeigen Navigation und Kopf-Schaltflächen getöntes Glas mit Lichtkante und bleiben voll bedienbar

#### Scenario: Liste über das Ende hinaus ziehen
- **GIVEN** eine RevenueCat-Detailseite ist auf Android geöffnet
- **WHEN** der Nutzer die Liste am Anfang weiter nach unten zieht
- **THEN** bleiben Zurück-, Info- und Teilen-Schaltfläche sichtbar und werden nicht schwarz

#### Scenario: Bewegung reduzieren
- **WHEN** das System „Bewegung reduzieren“ aktiviert hat
- **THEN** sind Navigation und Kopf-Schaltflächen deckend, ohne Weichzeichnung und ohne Brechung

### Requirement: Lesbarkeit auf Glas
Beschriftungen und Symbole auf Glasflächen MUST im hellen und dunklen Erscheinungsbild über jedem Inhalt der App mindestens den Kontrast nach WCAG AA erreichen.

#### Scenario: Kontrastreicher Inhalt unter der Navigation
- **WHEN** der Nutzer ein Diagramm oder eine Liste mit großen Beträgen unter die Navigation scrollt
- **THEN** bleiben alle vier Beschriftungen und Symbole in Hell und Dunkel lesbar

### Requirement: An/Aus-Schalter im Glas-Design
An/Aus-Schalter MUST in der gesamten App gleich aussehen und beim Berühren einen Glas-Griff zeigen, der dem Finger folgt. In Ruhe MUST der Zustand an Griffposition und Farbe erkennbar sein. Bei „Bewegung reduzieren“ MUST der Schalter ohne Glaseffekt und ohne Federbewegung auskommen.

#### Scenario: Schalter antippen
- **WHEN** der Nutzer den Schalter „Vergleich“ auf einer Detailseite antippt
- **THEN** gleitet der Griff zur anderen Seite, die Farbe wechselt, und der Vergleich wird ein- oder ausgeblendet

#### Scenario: Zeile in den Einstellungen antippen
- **WHEN** der Nutzer in den Einstellungen die Beschriftung einer Schalterzeile antippt
- **THEN** schaltet der zugehörige Schalter um

#### Scenario: Bewegung reduzieren
- **GIVEN** das System hat „Bewegung reduzieren“ aktiviert
- **WHEN** der Nutzer einen Schalter antippt
- **THEN** wechselt der Zustand ohne Glaseffekt und ohne Federbewegung

### Requirement: Schalter zeigt den gespeicherten Zustand
Ein An/Aus-Schalter MUST nach jeder Bedienung den tatsächlich geltenden Zustand der Einstellung zeigen. Eine Geste MUST höchstens eine Änderung auslösen, und zwar erst beim Loslassen. Scrollen über einen Schalter hinweg MUST NOT eine Änderung auslösen.

#### Scenario: App-Sperre abgelehnt
- **GIVEN** die App-Sperre ist aus
- **WHEN** der Nutzer sie einschaltet und die Authentifizierung abbricht
- **THEN** steht der Schalter wieder auf Aus, und die App-Sperre bleibt aus

#### Scenario: Hin- und zurückziehen
- **WHEN** der Nutzer den Griff zur anderen Seite und ohne loszulassen wieder zurück zieht
- **THEN** bleibt die Einstellung nach dem Loslassen unverändert, und es wurde keine Änderung ausgelöst

#### Scenario: Scrollen beginnt auf einem Schalter
- **WHEN** der Nutzer in den Einstellungen den Finger auf einen Schalter setzt und senkrecht wischt
- **THEN** scrollt die Liste, und der Schalter behält seinen Zustand

### Requirement: Barrierefreie Schalter
Jeder An/Aus-Schalter MUST für Screenreader als Schalter mit Beschriftung und Zustand erkennbar und darüber bedienbar sein. Seine Trefferfläche MUST mindestens 44×44 logische Pixel groß sein.

#### Scenario: Screenreader
- **WHEN** ein Screenreader den Schalter der App-Sperre fokussiert
- **THEN** nennt er Beschriftung und Zustand genau einmal, und ein Doppeltipp schaltet um

#### Scenario: Trefferfläche
- **WHEN** der Nutzer knapp ober- oder unterhalb des sichtbaren Schalters innerhalb der 44 Pixel hohen Fläche tippt
- **THEN** schaltet der Schalter um
