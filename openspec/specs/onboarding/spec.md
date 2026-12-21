# onboarding Specification

## Purpose

Führt neue Nutzer beim ersten Start entweder in den Demo-Modus oder durch das Verbinden von RevenueCat und AdMob, damit sie schnell zu echten oder beispielhaften Daten kommen.

## Requirements

### Requirement: Willkommensbildschirm
Beim ersten Start MUST die App einen Willkommensbildschirm mit kurzer Nutzenbeschreibung, dem Hinweis „Kein eigenes Backend – deine Daten bleiben auf deinem Gerät“ und den Aktionen „Demo ansehen“ und „Verbinden“ zeigen.

#### Scenario: Erster Start
- **WHEN** die App zum ersten Mal gestartet wird
- **THEN** erscheint der Willkommensbildschirm mit beiden Aktionen

### Requirement: Quellen verbinden
Der Pfad „Verbinden“ MUST nacheinander die Verbindung von RevenueCat und AdMob anbieten. Jeder Schritt MUST überspringbar sein, solange am Ende mindestens eine Quelle verbunden ist oder der Nutzer den Demo-Modus wählt.

#### Scenario: Nur AdMob
- **WHEN** der Nutzer RevenueCat überspringt und AdMob verbindet
- **THEN** schließt das Onboarding ab, und der Bereich RevenueCat zeigt später „Nicht verbunden“

#### Scenario: Beide überspringen
- **WHEN** der Nutzer beide Schritte überspringt
- **THEN** bietet die App den Demo-Modus an oder führt zurück zum ersten Verbindungsschritt

### Requirement: Einwilligung nach dem Verbinden
Die Werbe-Einwilligung (UMP, ggf. ATT) MUST für Free-Nutzer erst nach dem Verbinden bzw. nach der Demo-Wahl und vor der ersten Werbeanfrage erfolgen, nicht als erster Bildschirm.

#### Scenario: Reihenfolge
- **WHEN** ein Free-Nutzer im EWR das Onboarding abschließt
- **THEN** erscheint der UMP-Dialog nach dem Onboarding und vor der ersten Banneranzeige

### Requirement: Erster Datenabruf sichtbar
Nach Abschluss des Onboardings MUST die App den Bereich Übersicht öffnen und den Fortschritt des ersten Abrufs und des AdMob-Backfills sichtbar machen.

#### Scenario: Nach dem Verbinden
- **WHEN** der Nutzer das Onboarding mit beiden Quellen abschließt
- **THEN** öffnet sich der Bereich Übersicht und zeigt den Ladefortschritt statt leerer Karten

### Requirement: Onboarding nur einmal
Das Onboarding MUST nach Abschluss nicht erneut erscheinen, außer nach „Alle lokalen Daten löschen“ oder einer Neuinstallation.

#### Scenario: Zweiter Start
- **WHEN** die App nach abgeschlossenem Onboarding erneut startet
- **THEN** öffnet sie direkt den zuletzt gewählten Bereich

### Requirement: Datenschutzhinweise erreichbar
Onboarding und Einstellungen MUST Links zur Datenschutzerklärung und zu den Nutzungsbedingungen enthalten.

#### Scenario: Datenschutzerklärung
- **WHEN** der Nutzer im Willkommensbildschirm „Datenschutz“ antippt
- **THEN** öffnet sich die Datenschutzerklärung in der aktiven Sprache, ersatzweise auf Englisch
