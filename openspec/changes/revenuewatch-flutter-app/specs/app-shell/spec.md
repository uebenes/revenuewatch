# Spec Delta: app-shell

## Purpose

Legt die Grundstruktur der RevenueWatch-App fest: Navigation, visuelle Gestaltung, Logo und App-Icon sowie die Mindestanforderungen an Bedienbarkeit und Layout auf iOS und Android.

## ADDED Requirements

### Requirement: Hauptnavigation mit fünf Bereichen
Die App MUST (MUSS) genau fünf Hauptbereiche über eine dauerhaft sichtbare Tab-Navigation anbieten: Gesamt, RevenueCat, AdMob, Transaktionen und Einstellungen.

#### Scenario: Navigation nach dem Start
- **WHEN** der Nutzer die App nach abgeschlossenem Onboarding öffnet
- **THEN** zeigt die App die Tab-Navigation mit den Bereichen Gesamt, RevenueCat, AdMob, Transaktionen und Einstellungen

#### Scenario: Bereich wechseln
- **WHEN** der Nutzer einen anderen Tab antippt
- **THEN** zeigt die App den gewählten Bereich, und die Navigation bleibt sichtbar

### Requirement: Startbereich und gespeicherte Auswahl
Die App MUST beim ersten Start den Bereich Gesamt öffnen und danach den zuletzt gewählten Bereich, die gewählte Kennzahl und den gewählten Zeitraum je Bereich wiederherstellen.

#### Scenario: Erster Start
- **WHEN** keine gespeicherte Bereichsauswahl existiert
- **THEN** öffnet die App den Bereich Gesamt

#### Scenario: Wiederherstellung
- **GIVEN** der Nutzer hat zuletzt den Bereich AdMob mit der Kennzahl eCPM und dem Zeitraum 90 Tage verwendet
- **WHEN** die App neu gestartet wird
- **THEN** öffnet sie den Bereich AdMob mit Kennzahl eCPM und Zeitraum 90 Tage

### Requirement: Nicht verbundene Quelle
Ein Bereich, dessen Datenquelle weder verbunden noch im Demo-Modus aktiv ist, MUST statt leerer Diagramme einen Hinweis mit einer Aktion zum Verbinden der Quelle zeigen.

#### Scenario: AdMob nicht verbunden
- **GIVEN** AdMob ist nicht verbunden und der Demo-Modus ist aus
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** zeigt die App einen Hinweis „AdMob nicht verbunden“ mit der Aktion „Verbinden“ und keine Kurve aus Nullwerten

### Requirement: Midnight-Glass-Gestaltung
Die App MUST das dunkle Midnight-Glass-Farbschema des PoC verwenden: Hintergrund #080d16, Primärfarbe Mint #84e7cf, Akzentfarben Violett, Blau und Pfirsich. Semantische Farben MUST immer zusätzlich durch Text oder Symbol erkennbar sein.

#### Scenario: Statusfarbe mit Text
- **WHEN** die App einen Zustand farbig hervorhebt (z. B. veraltet, Fehler, Erstattung)
- **THEN** ist derselbe Zustand zusätzlich als Text oder Symbol erkennbar

### Requirement: Logo und App-Icon 04A
Die App MUST das freigegebene Logo 04A „Observer Pure“ als Launcher-Icon und im App-Kopf verwenden: auf iOS als opakes Icon ohne vorgerundete Ecken, auf Android als Adaptive Icon mit getrenntem Vorder- und Hintergrund. Proportionen, Farben und die drei Balken MUST unverändert bleiben.

#### Scenario: Launcher-Icon
- **WHEN** die App auf einem iOS- oder Android-Gerät installiert ist
- **THEN** zeigt der Launcher das 04A-Icon in der plattformgerechten Form

### Requirement: Mobile Bedienbarkeit
Interaktive Elemente MUST eine Trefferfläche von mindestens 44×44 logischen Pixeln haben. Inhalte MUST bei 360 logischen Pixeln Breite ohne horizontalen Überlauf darstellbar sein, und der letzte Inhalt MUST oberhalb von Navigation und Werbebanner erreichbar sein.

#### Scenario: Schmales Gerät
- **WHEN** die App auf einem Gerät mit 360 logischen Pixeln Breite läuft
- **THEN** gibt es keinen horizontalen Überlauf, und alle Inhalte sind durch vertikales Scrollen erreichbar

### Requirement: Systemeinstellungen zur Barrierefreiheit
Die App MUST die Systemeinstellungen für Schriftgröße, reduzierte Bewegung und Screenreader berücksichtigen. Das Logo neben der lesbaren Wortmarke MUST für Screenreader als dekorativ markiert sein.

#### Scenario: Reduzierte Bewegung
- **WHEN** das System „Bewegung reduzieren“ aktiviert hat
- **THEN** verzichtet die App auf nicht notwendige Animationen

#### Scenario: Screenreader
- **WHEN** ein Screenreader den App-Kopf vorliest
- **THEN** wird der Name „RevenueWatch“ genau einmal vorgelesen

### Requirement: Nur lesender Zugriff auf Anbieter
Die App MUST gegenüber RevenueCat und AdMob ausschließlich lesend arbeiten und MUST keine Erstattungen, Kündigungen, Käufe, Werbe- oder Kontoeinstellungen beim Anbieter auslösen.

#### Scenario: Transaktionsdetail
- **WHEN** der Nutzer eine Transaktion im Detail ansieht
- **THEN** bietet die App keine Aktion an, die beim Anbieter etwas ändert
