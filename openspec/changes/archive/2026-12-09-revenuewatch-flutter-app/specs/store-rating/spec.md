# Spec Delta: store-rating

## Purpose

Bewegt zufriedene Nutzer zu Bewertungen im App Store und in Google Play über die nativen In-App-Review-Dialoge, zu sinnvollen Zeitpunkten und gemäß den Richtlinien beider Stores.

## ADDED Requirements

### Requirement: Nativer Bewertungsdialog
Die App MUST zur Bewertung ausschließlich die nativen In-App-Review-Schnittstellen von iOS und Android verwenden. Eine vorgeschaltete Zufriedenheitsabfrage, die nur zufriedene Nutzer zum Store leitet (Review-Gating), und Belohnungen für Bewertungen MUST NOT verwendet werden.

#### Scenario: Auslösung
- **WHEN** die Bedingungen für den Bewertungsdialog erfüllt sind
- **THEN** ruft die App direkt die native Review-Schnittstelle auf, ohne eigene Vorab-Frage

### Requirement: Voraussetzungen
Die App MUST den Bewertungsdialog nur anfragen, wenn alle Bedingungen erfüllt sind: mindestens 7 Tage seit Erstinstallation, mindestens 5 Sitzungen an verschiedenen Tagen, mindestens ein erfolgreicher Abruf echter Daten, Demo-Modus nicht aktiv, kein Fehler oder Sync-Abbruch in der aktuellen Sitzung.

#### Scenario: Zu früh
- **WHEN** die App erst seit 3 Tagen installiert ist
- **THEN** fragt die App keinen Bewertungsdialog an

#### Scenario: Fehler in der Sitzung
- **WHEN** in der aktuellen Sitzung ein Abruf fehlgeschlagen ist
- **THEN** fragt die App in dieser Sitzung keinen Bewertungsdialog an

### Requirement: Positiver Moment
Die Anfrage MUST nach einem positiven Moment erfolgen (z. B. nach erfolgreicher Aktualisierung mit neuen Daten, nach der ersten vollständig geprüften Transaktionshistorie oder nach dem Premium-Kauf) und MUST NOT beim App-Start, während einer Eingabe oder über laufenden Gesten erfolgen.

#### Scenario: Nach vollständiger Historie
- **GIVEN** alle Voraussetzungen sind erfüllt
- **WHEN** die erste Vervollständigung der Transaktionshistorie fehlerfrei abgeschlossen ist und die Liste angezeigt wird
- **THEN** fragt die App den nativen Bewertungsdialog an

### Requirement: Begrenzte Häufigkeit
Nach einer Anfrage MUST die App mindestens 120 Tage bis zur nächsten Anfrage warten und höchstens drei Anfragen pro 365 Tage stellen. Nach einem App-Update mit neuer Hauptversion MAY die Wartezeit auf 60 Tage verkürzt werden. Die App MUST berücksichtigen, dass das System den Dialog unterdrücken kann, ohne dies zu melden.

#### Scenario: Erneute Anfrage
- **WHEN** die letzte Anfrage 30 Tage zurückliegt
- **THEN** fragt die App keinen Bewertungsdialog an

### Requirement: Manuelle Bewertung
Die Einstellungen MUST einen Eintrag „App bewerten“ anbieten, der die Store-Seite von RevenueWatch direkt öffnet. Dieser Eintrag unterliegt keinen Voraussetzungen.

#### Scenario: Manuell bewerten
- **WHEN** der Nutzer „App bewerten“ antippt
- **THEN** öffnet sich die Bewertungsseite von RevenueWatch im App Store bzw. in Google Play

### Requirement: Feedback-Kanal
Die Einstellungen MUST einen Eintrag „Feedback senden“ anbieten, der eine E-Mail an die Support-Adresse mit App-Version, Plattform und Sprache vorbereitet, ohne Finanzdaten, Keys oder Kennungen.

#### Scenario: Feedback
- **WHEN** der Nutzer „Feedback senden“ antippt
- **THEN** öffnet sich eine vorbereitete E-Mail mit App-Version, Plattform und Sprache, ohne Daten aus den verbundenen Quellen
