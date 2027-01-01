# demo-mode Specification

## Purpose

Erlaubt es Store-Reviewern, Interessenten ohne Zugänge und der Entwicklung, die App mit synthetischen, klar gekennzeichneten Daten vollständig zu erleben, ohne dass Demodaten je mit echten Daten vermischt werden.

## Requirements

### Requirement: Demo-Modus starten und beenden
Die App MUST im Onboarding und in den Einstellungen den Demo-Modus anbieten, ohne dass Zugangsdaten nötig sind. Der Demo-Modus MUST jederzeit beendet werden können.

#### Scenario: Demo aus dem Onboarding
- **WHEN** der Nutzer im Onboarding „Demo ansehen“ wählt
- **THEN** zeigt die App alle Bereiche und Unteransichten mit Demodaten, ohne Netzwerkzugriff auf RevenueCat oder AdMob

#### Scenario: Demo beenden
- **WHEN** der Nutzer im Demo-Modus „Echte Daten verbinden“ wählt
- **THEN** verlässt die App den Demo-Modus und führt zur Verbindung der Quellen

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

### Requirement: Mehrere Demo-Projekte
Der Demo-Modus MUST mindestens zwei RevenueCat-Projekte mit plausiblen, unterschiedlichen Daten enthalten, eines davon ohne Icon, und den Projektfilter in Transaktionen, Kunden und Detailseiten abdecken. Die Werte von „Alle Projekte“ MUST die Summe der einzelnen Demo-Projekte sein.

#### Scenario: Mehrere Projekte im Demo-Modus
- **WHEN** der Nutzer im Demo-Modus die Transaktionen öffnet
- **THEN** tragen die Zeilen die Icons mehrerer Projekte, eines davon als Platzhalter mit Initialen, und der Projektfilter ist verfügbar

#### Scenario: Summe der Demo-Projekte
- **WHEN** der Nutzer im Demo-Modus auf der Detailseite Umsatz zwischen „Alle Projekte“ und einzelnen Projekten wechselt
- **THEN** ergibt die Summe der einzelnen Projekte den Wert von „Alle Projekte“

### Requirement: Nutzungsdaten der Demo-Kunden
Im Demo-Modus MUST das Kundendetail plausible Nutzungsdaten und den Eintrag „Zuletzt geöffnet“ in der Zeitleiste zeigen, ohne Netzwerkzugriff. Die Plattform MUST zum Store des Kunden passen. Die Demodaten MUST auch Kunden enthalten, deren Land der letzten Nutzung vom Land der letzten Transaktion abweicht, und Kunden ohne Nutzungsdaten.

#### Scenario: Demo-Kunde öffnen
- **WHEN** der Nutzer im Demo-Modus einen Kunden mit Käufen im App Store öffnet
- **THEN** zeigt das Detail eine iOS-Version, eine App-Version, ein Land und den Zeitpunkt des letzten Öffnens, ohne Anfrage an RevenueCat

#### Scenario: Wiederholtes Öffnen
- **WHEN** der Nutzer denselben Demo-Kunden am selben Tag erneut öffnet
- **THEN** sind die Nutzungsdaten identisch
