# app-shell Specification

## Purpose

Legt die Grundstruktur der RevenueWatch-App fest: Navigation, visuelle Gestaltung, Logo und App-Icon sowie die Mindestanforderungen an Bedienbarkeit und Layout auf iOS und Android.

## Requirements

### Requirement: Startbereich und gespeicherte Auswahl
Die App MUST beim ersten Start den Bereich Übersicht öffnen und danach den zuletzt gewählten Bereich und dessen Unteransicht wiederherstellen. Zeitraum, Auflösung, Vorperioden-Anzeige und Basis der RevenueCat-Detailseiten sowie Kennzahl, Zeitraum, Auflösung, App- und Plattformfilter der AdMob-Analyse MUST gespeichert und wiederhergestellt werden. Gespeicherte Werte, die es nicht mehr gibt, MUST auf den Standard zurückfallen.

#### Scenario: Erster Start
- **WHEN** keine gespeicherte Bereichsauswahl existiert
- **THEN** öffnet die App den Bereich Übersicht

#### Scenario: Wiederherstellung
- **GIVEN** der Nutzer hat zuletzt die AdMob-Analyse mit der Kennzahl eCPM und dem Zeitraum 90 Tage verwendet
- **WHEN** die App neu gestartet wird
- **THEN** öffnet sie den Bereich AdMob in der Unteransicht Analyse mit Kennzahl eCPM und Zeitraum 90 Tage

#### Scenario: Alte Auswahl nach dem Update
- **GIVEN** vor dem Update waren der Bereich Transaktionen und der Zeitraum 6 Monate gespeichert
- **WHEN** die App nach dem Update startet
- **THEN** öffnet sie RevenueCat in der Unteransicht Transaktionen, und der Zeitraum fällt auf den Standard zurück

### Requirement: Nicht verbundene Quelle
Ein Bereich, dessen Datenquelle weder verbunden noch im Demo-Modus aktiv ist, MUST statt leerer Diagramme einen Hinweis mit einer Aktion zum Verbinden der Quelle zeigen.

#### Scenario: AdMob nicht verbunden
- **GIVEN** AdMob ist nicht verbunden und der Demo-Modus ist aus
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** zeigt die App einen Hinweis „AdMob nicht verbunden“ mit der Aktion „Verbinden“ und keine Kurve aus Nullwerten

### Requirement: Logo und App-Icon 04A
Die App MUST das freigegebene Logo 04A „Observer Pure“ als Launcher-Icon und im Onboarding verwenden: auf iOS als opakes Icon ohne vorgerundete Ecken, auf Android als Adaptive Icon mit getrenntem Vorder- und Hintergrund. Proportionen, Farben und die drei Balken MUST unverändert bleiben. Im Kopf der Hauptbereiche steht der Bereichstitel statt des Logos.

#### Scenario: Launcher-Icon
- **WHEN** die App auf einem iOS- oder Android-Gerät installiert ist
- **THEN** zeigt der Launcher das 04A-Icon in der plattformgerechten Form

#### Scenario: Kopf eines Bereichs
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** zeigt der Kopf den großen Titel „AdMob“ und kein Logo

### Requirement: Mobile Bedienbarkeit
Interaktive Elemente MUST eine Trefferfläche von mindestens 44×44 logischen Pixeln haben. Inhalte MUST bei 360 logischen Pixeln Breite ohne horizontalen Überlauf darstellbar sein, und der letzte Inhalt MUST oberhalb von Navigation und Werbebanner erreichbar sein.

#### Scenario: Schmales Gerät
- **WHEN** die App auf einem Gerät mit 360 logischen Pixeln Breite läuft
- **THEN** gibt es keinen horizontalen Überlauf, und alle Inhalte sind durch vertikales Scrollen erreichbar

### Requirement: Systemeinstellungen zur Barrierefreiheit
Die App MUST die Systemeinstellungen für Schriftgröße, reduzierte Bewegung und Screenreader berücksichtigen. Das Logo neben der lesbaren Wortmarke MUST für Screenreader als dekorativ markiert sein.

#### Scenario: Reduzierte Bewegung
- **WHEN** das System „Bewegung reduzieren“ aktiviert hat
- **THEN** verzichtet die App auf nicht notwendige Animationen, auch beim Öffnen von Sheets und Detailseiten

#### Scenario: Screenreader
- **WHEN** ein Screenreader den Kopf des Onboardings vorliest
- **THEN** wird der Name „RevenueWatch“ genau einmal vorgelesen

#### Scenario: Große Schrift in Karten
- **WHEN** die Systemschrift auf die größte Stufe gestellt ist
- **THEN** bleiben Beträge und Deltas der Zeitraumkarten vollständig lesbar und brechen um statt abgeschnitten zu werden

### Requirement: Nur lesender Zugriff auf Anbieter
Die App MUST gegenüber RevenueCat und AdMob ausschließlich lesend arbeiten und MUST keine Erstattungen, Kündigungen, Käufe, Werbe- oder Kontoeinstellungen beim Anbieter auslösen.

#### Scenario: Transaktionsdetail
- **WHEN** der Nutzer eine Transaktion im Detail ansieht
- **THEN** bietet die App keine Aktion an, die beim Anbieter etwas ändert

### Requirement: Hauptnavigation mit vier Bereichen
Die App MUST genau vier Hauptbereiche über eine dauerhaft sichtbare Tab-Navigation anbieten: Übersicht, RevenueCat, AdMob und Einstellungen.

#### Scenario: Navigation nach dem Start
- **WHEN** der Nutzer die App nach abgeschlossenem Onboarding öffnet
- **THEN** zeigt die App die Tab-Navigation mit den Bereichen Übersicht, RevenueCat, AdMob und Einstellungen

#### Scenario: Bereich wechseln
- **WHEN** der Nutzer einen anderen Tab antippt
- **THEN** zeigt die App den gewählten Bereich, und die Navigation bleibt sichtbar

### Requirement: Unteransichten
Der Bereich RevenueCat MUST die Unteransichten Übersicht und Transaktionen, der Bereich AdMob die Unteransichten Übersicht und Analyse über einen Umschalter unterhalb des Titels anbieten. Detailseiten einer Kennzahl sowie die Kunden-Seite und das Kundendetail MUST innerhalb ihres Bereichs geöffnet werden, ohne die Tab-Navigation zu verdecken.

#### Scenario: Transaktionen öffnen
- **WHEN** der Nutzer im Bereich RevenueCat auf „Transaktionen“ umschaltet
- **THEN** zeigt die App die Transaktionsliste, und der Tab RevenueCat bleibt markiert

#### Scenario: Zurück aus der Detailseite
- **WHEN** der Nutzer in einer RevenueCat-Detailseite „Zurück“ wählt
- **THEN** kehrt die App zur RevenueCat-Übersicht an die vorherige Scrollposition zurück

#### Scenario: Zurück aus dem Kundendetail
- **WHEN** der Nutzer im Kundendetail „Zurück“ wählt
- **THEN** kehrt die App zur Kunden-Seite mit unveränderten Filtern und Scrollposition zurück, und der Tab RevenueCat bleibt markiert

### Requirement: Neutrale Gestaltung mit Quellfarben
Die App MUST eine neutrale Gestaltung aus Anthrazit- bzw. Grautönen mit halbtransparenten Glasflächen verwenden. RevenueCat-Inhalte MUST durchgängig in Violett (#A394FF), AdMob-Inhalte in Amber (#FBBF24) gekennzeichnet sein. Semantische Farben MUST immer zusätzlich durch Text oder Symbol erkennbar sein.

#### Scenario: Quellfarbe
- **WHEN** eine Karte oder Kurve Werte von RevenueCat zeigt
- **THEN** ist sie in Violett gekennzeichnet und trägt zusätzlich den Namen der Quelle oder ihr Symbol

#### Scenario: Statusfarbe mit Text
- **WHEN** die App einen Zustand farbig hervorhebt (z. B. veraltet, Fehler, Erstattung, Anstieg)
- **THEN** ist derselbe Zustand zusätzlich als Text oder Symbol erkennbar

### Requirement: Wählbares Erscheinungsbild
Die App MUST in den Einstellungen das Erscheinungsbild System, Hell und Dunkel anbieten; Standard ist System. Die Wahl MUST sofort wirken und dauerhaft gespeichert werden. Texte und Bedienelemente MUST in beiden Modi mindestens den Kontrast nach WCAG AA erreichen.

#### Scenario: Systemmodus
- **GIVEN** das Erscheinungsbild steht auf System
- **WHEN** das Gerät in den Hellmodus wechselt
- **THEN** wechselt die App ohne Neustart in die helle Darstellung

#### Scenario: Feste Wahl
- **WHEN** der Nutzer „Dunkel“ wählt und die App neu startet
- **THEN** bleibt die App dunkel, unabhängig vom Systemmodus

### Requirement: Kompakte schwebende Navigation
Die Tab-Navigation MUST als halbtransparente Glaspille mittig über dem unteren Rand schweben. Ihre Breite MUST sich nach den Beschriftungen richten statt die volle Bildschirmbreite einzunehmen. Bei „Bewegung reduzieren“ MAY sie deckend und ohne Weichzeichnung erscheinen.

#### Scenario: Kompakte Breite
- **WHEN** die App auf einem breiten Gerät läuft
- **THEN** ist die Navigation nur so breit wie ihre vier Ziele mit Beschriftung und steht mittig

### Requirement: Inhalt unter der Navigation
Der Inhalt MUST bis zum unteren Bildschirmrand reichen und beim Scrollen unter der Navigation sichtbar weiterlaufen. Der Werbebanner sitzt deckend direkt über der Navigation. Der letzte Inhalt MUST oberhalb von Navigation und Werbebanner erreichbar bleiben.

#### Scenario: Scrollen unter der Navigation
- **WHEN** der Nutzer eine Liste nach oben scrollt
- **THEN** läuft der Inhalt unter der halbtransparenten Navigation weiter und bleibt dort verschwommen sichtbar

#### Scenario: Ende der Liste
- **WHEN** der Nutzer bis zum Ende einer Liste scrollt
- **THEN** endet der letzte Eintrag oberhalb von Banner und Navigation und ist vollständig bedienbar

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
