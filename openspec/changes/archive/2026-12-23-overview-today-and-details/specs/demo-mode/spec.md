# Spec Delta

## MODIFIED Requirements

### Requirement: Vollständige Funktionsabdeckung
Der Demo-Modus MUST alle Kennzahlen, Zeiträume, Auflösungen, die Übersicht mit Heute, Zeitraumvergleichen, Detail-Sheets und beiden Umsatzbasen, Kennzahlkarten, Detailseiten mit Filtern Store/Land/Produkt, die AdMob-Analyse mit App- und Plattformfilter, Transaktionen mit Filtern und Details, die Kundensicht mit allen Zuständen und Kundendetails, Netto-Modell und Export mit plausiblen Daten abdecken, einschließlich Lücken, vorläufiger Tage, Erstattungen und mehrerer Währungen.

#### Scenario: Reviewer prüft Transaktionen
- **WHEN** ein Store-Reviewer im Demo-Modus Transaktionen öffnet und filtert
- **THEN** sieht er Transaktionen mit verschiedenen Ereignistypen, Stores, Ländern, Produkten und Währungen

#### Scenario: Heute im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus die Übersicht zu verschiedenen Uhrzeiten öffnet
- **THEN** zeigt die Heute-Karte einen mit der Tageszeit wachsenden RevenueCat-Wert mit Delta, einen vorläufigen AdMob-Wert und für die Summe den angenäherten Vergleich mit der Vorwoche

#### Scenario: Filter im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus auf der Detailseite Umsatz Land = DE wählt
- **THEN** zeigt die Kurve einen plausiblen, kleineren Teil des ungefilterten Umsatzes

#### Scenario: Kundensicht im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus die Kunden-Seite öffnet
- **THEN** sieht er Kunden in allen Zuständen, darunter Testphase, Zahlungsproblem, Pause, Ablauf aus beiden Gründen und nur Einmalkauf, und ihre Transaktionen passen zu den Demo-Transaktionen

#### Scenario: Detail-Sheet im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus die Karte „Letzte 7 Tage“ der Übersicht antippt
- **THEN** zeigt das Sheet für RevenueCat Käufe, Produkte und Projekte und für AdMob Kennzahlen und Apps mit plausiblen Werten
