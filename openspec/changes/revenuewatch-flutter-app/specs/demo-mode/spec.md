# Spec Delta: demo-mode

## Purpose

Erlaubt es Store-Reviewern, Interessenten ohne Zugänge und der Entwicklung, die App mit synthetischen, klar gekennzeichneten Daten vollständig zu erleben, ohne dass Demodaten je mit echten Daten vermischt werden.

## ADDED Requirements

### Requirement: Demo-Modus starten und beenden
Die App MUST im Onboarding und in den Einstellungen den Demo-Modus anbieten, ohne dass Zugangsdaten nötig sind. Der Demo-Modus MUST jederzeit beendet werden können.

#### Scenario: Demo aus dem Onboarding
- **WHEN** der Nutzer im Onboarding „Demo ansehen“ wählt
- **THEN** zeigt die App alle fünf Bereiche mit Demodaten, ohne Netzwerkzugriff auf RevenueCat oder AdMob

#### Scenario: Demo beenden
- **WHEN** der Nutzer im Demo-Modus „Echte Daten verbinden“ wählt
- **THEN** verlässt die App den Demo-Modus und führt zur Verbindung der Quellen

### Requirement: Vollständige Funktionsabdeckung
Der Demo-Modus MUST alle Kennzahlen, Zeiträume, Auflösungen, die Gesamtsicht, Transaktionen mit Filtern und Details, Netto-Modell und Export mit plausiblen Daten abdecken, einschließlich Lücken, vorläufiger Tage, Erstattungen und mehrerer Währungen.

#### Scenario: Reviewer prüft Transaktionen
- **WHEN** ein Store-Reviewer im Demo-Modus Transaktionen öffnet und filtert
- **THEN** sieht er Transaktionen mit verschiedenen Ereignistypen, Stores, Ländern und Währungen

### Requirement: Deterministische Demodaten
Demodaten MUST deterministisch relativ zum aktuellen Datum erzeugt werden, sodass dieselbe App-Version am selben Tag dieselben Werte zeigt und immer aktuelle Zeiträume abgedeckt sind.

#### Scenario: Wiederholbarkeit
- **WHEN** der Demo-Modus am selben Tag zweimal gestartet wird
- **THEN** sind alle angezeigten Werte identisch

### Requirement: Dauerhafte Kennzeichnung
Im Demo-Modus MUST jede Ansicht dauerhaft sichtbar als „DEMO“ gekennzeichnet sein, einschließlich Exporten.

#### Scenario: Kennzeichnung
- **WHEN** der Demo-Modus aktiv ist
- **THEN** zeigt jede Ansicht ein sichtbares „DEMO“-Kennzeichen

### Requirement: Strikte Trennung von echten Daten
Demodaten MUST getrennt von echten Daten gehalten werden. Sie MUST NOT in den Cache echter Quellen geschrieben, mit echten Werten summiert oder nach Beenden des Demo-Modus angezeigt werden. Das Starten des Demo-Modus MUST NOT echte Zugangsdaten oder Daten löschen.

#### Scenario: Demo bei verbundenen Quellen
- **GIVEN** RevenueCat ist verbunden
- **WHEN** der Nutzer den Demo-Modus startet und wieder beendet
- **THEN** sind die echten RevenueCat-Daten und der Key unverändert, und keine Demodaten sind sichtbar

### Requirement: Kein Einfluss auf Bewertungen und Kennzahlen der App
Nutzung im Demo-Modus MUST NOT als Voraussetzung für den Bewertungsdialog zählen (siehe store-rating).

#### Scenario: Nur Demo genutzt
- **WHEN** ein Nutzer die App nur im Demo-Modus verwendet
- **THEN** erscheint kein Bewertungsdialog
