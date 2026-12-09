# Spec Delta

## MODIFIED Requirements

### Requirement: Demo-Modus starten und beenden
Die App MUST im Onboarding und in den Einstellungen den Demo-Modus anbieten, ohne dass Zugangsdaten nötig sind. Der Demo-Modus MUST jederzeit beendet werden können.

#### Scenario: Demo aus dem Onboarding
- **WHEN** der Nutzer im Onboarding „Demo ansehen“ wählt
- **THEN** zeigt die App alle Bereiche und Unteransichten mit Demodaten, ohne Netzwerkzugriff auf RevenueCat oder AdMob

#### Scenario: Demo beenden
- **WHEN** der Nutzer im Demo-Modus „Echte Daten verbinden“ wählt
- **THEN** verlässt die App den Demo-Modus und führt zur Verbindung der Quellen

### Requirement: Vollständige Funktionsabdeckung
Der Demo-Modus MUST alle Kennzahlen, Zeiträume, Auflösungen, die Übersicht mit Heute und Zeitraumvergleichen, Kennzahlkarten, Detailseiten mit Filtern Store/Land/Produkt, die AdMob-Analyse mit App- und Plattformfilter, Transaktionen mit Filtern und Details, Netto-Modell und Export mit plausiblen Daten abdecken, einschließlich Lücken, vorläufiger Tage, Erstattungen und mehrerer Währungen.

#### Scenario: Reviewer prüft Transaktionen
- **WHEN** ein Store-Reviewer im Demo-Modus Transaktionen öffnet und filtert
- **THEN** sieht er Transaktionen mit verschiedenen Ereignistypen, Stores, Ländern, Produkten und Währungen

#### Scenario: Heute im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus die Übersicht zu verschiedenen Uhrzeiten öffnet
- **THEN** zeigt die Heute-Karte einen mit der Tageszeit wachsenden RevenueCat-Wert mit Delta und einen vorläufigen AdMob-Wert

#### Scenario: Filter im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus auf der Detailseite Umsatz Land = DE wählt
- **THEN** zeigt die Kurve einen plausiblen, kleineren Teil des ungefilterten Umsatzes
