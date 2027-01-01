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
