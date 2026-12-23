# secure-credentials Specification

## Purpose

Regelt, wie RevenueWatch sensible Zugangsdaten (RevenueCat-Secret-Key, Google-OAuth-Tokens) ohne eigenes Backend sicher auf dem Gerät speichert, verwendet und löscht.

## Requirements

### Requirement: Ablage nur im plattformsicheren Speicher
Der RevenueCat-Secret-Key und alle von der App selbst gehaltenen Google-Tokens MUST ausschließlich im plattformsicheren Speicher abgelegt werden (iOS Keychain, Android Keystore-gestützte Verschlüsselung). Verwaltet der Google-Anmeldedienst des Systems die Tokens, gilt dessen Speicher. Sie MUST NOT in SQLite, Einstellungsdateien oder Logs liegen.

#### Scenario: Key speichern
- **WHEN** der Nutzer einen gültigen RevenueCat-Key speichert
- **THEN** liegt der Key im plattformsicheren Speicher und nicht in der Datenbank oder in Einstellungsdateien

### Requirement: Nur gerätegebundene Speicherung
Sensible Schlüssel MUST mit einer Zugriffsklasse gespeichert werden, die sie an dieses Gerät bindet und von Geräte- oder Cloud-Backups und Gerätemigrationen ausschließt.

#### Scenario: Wiederherstellung auf neuem Gerät
- **WHEN** der Nutzer ein Backup auf einem neuen Gerät wiederherstellt
- **THEN** sind keine Zugangsdaten vorhanden, und die App fordert zum erneuten Verbinden auf, während gecachte Daten als veraltet erkennbar bleiben

### Requirement: Keine Offenlegung in der Oberfläche
Die App MUST einen gespeicherten Key nie vollständig anzeigen; sie MAY höchstens Präfix und die letzten vier Zeichen zeigen. Tokens MUST NOT angezeigt werden.

#### Scenario: Verbindungsanzeige
- **WHEN** der Nutzer die RevenueCat-Verbindung in den Einstellungen ansieht
- **THEN** sieht er eine maskierte Form wie „sk_…a1b2“ und nicht den vollständigen Key

### Requirement: Keine Secrets in Logs, Fehlern und Exporten
Fehlermeldungen, Diagnose-Logs, Crash-Reports und CSV-Exporte MUST NOT Keys, Tokens, Authorization-Header oder ungefilterte Antworttexte der Anbieter enthalten.

#### Scenario: API-Fehler
- **WHEN** eine Anfrage an RevenueCat mit HTTP 401 fehlschlägt
- **THEN** nennt die Fehlermeldung Fehlerklasse und HTTP-Status, aber weder den Key noch den Antworttext

### Requirement: Übertragung nur an den zugehörigen Anbieter
Ein Zugangsdatum MUST ausschließlich per HTTPS an den Host seines Anbieters gesendet werden (RevenueCat-Key nur an api.revenuecat.com, Google-Tokens nur an Google-Endpunkte). Weiterleitungen und Paginierungslinks auf andere Hosts MUST abgelehnt werden.

#### Scenario: Paginierungslink auf fremden Host
- **WHEN** eine RevenueCat-Antwort einen next_page-Link auf einen anderen Host enthält
- **THEN** bricht die App die Paginierung ab und sendet den Key nicht an diesen Host

### Requirement: Löschen beim Trennen und Zurücksetzen
Beim Trennen einer Quelle MUST die App deren Zugangsdaten aus dem sicheren Speicher entfernen, bei RevenueCat die Keys aller Projekte. Beim Entfernen eines einzelnen RevenueCat-Projekts MUST sie nur dessen Key entfernen. „App zurücksetzen“ MUST alle Zugangsdaten entfernen. Nach einer Neuinstallation (z. B. iOS, wo Keychain-Einträge bestehen bleiben können) MUST die App verwaiste Zugangsdaten aus früheren Installationen beim ersten Start löschen.

#### Scenario: Neuinstallation unter iOS
- **GIVEN** eine frühere Installation hat Keys in der Keychain hinterlassen
- **WHEN** die App nach Neuinstallation zum ersten Mal startet
- **THEN** löscht sie die verwaisten Keys und zeigt das Onboarding

#### Scenario: Ein Projekt entfernen
- **GIVEN** zwei Projekte sind verbunden
- **WHEN** der Nutzer Projekt B entfernt
- **THEN** ist der Key von Projekt B gelöscht, und der Key von Projekt A bleibt gespeichert

### Requirement: Optionale App-Sperre
Die App MUST eine optionale App-Sperre per Gerätebiometrie oder Geräte-Code anbieten, die standardmäßig ausgeschaltet ist und beim Öffnen sowie nach einer Hintergrundzeit von mehr als fünf Minuten greift.

#### Scenario: Gesperrte App öffnen
- **GIVEN** die App-Sperre ist aktiviert
- **WHEN** der Nutzer die App nach zehn Minuten im Hintergrund öffnet
- **THEN** verlangt die App eine Geräteauthentifizierung, bevor Finanzdaten sichtbar werden

#### Scenario: Vorschau im App-Umschalter
- **GIVEN** die App-Sperre ist aktiviert
- **WHEN** die App in den Hintergrund wechselt
- **THEN** zeigt die Vorschau im App-Umschalter keine Finanzdaten

### Requirement: Eigener Speichereintrag je RevenueCat-Projekt
Die App MUST den Secret-Key jedes RevenueCat-Projekts in einem eigenen Eintrag des plattformsicheren Speichers ablegen und ihn nur für Abrufe dieses Projekts verwenden. Beim Update einer bestehenden Installation MUST der bisherige Key ohne erneute Eingabe seinem Projekt zugeordnet werden; der alte Eintrag MUST erst gelöscht werden, wenn der neue geschrieben ist.

#### Scenario: Zwei Projekte
- **GIVEN** die Projekte A und B sind mit eigenen Keys verbunden
- **WHEN** die App Kennzahlen von Projekt B abruft
- **THEN** sendet sie nur den Key von Projekt B

#### Scenario: Update einer bestehenden Installation
- **GIVEN** die vorherige App-Version hat einen Key gespeichert
- **WHEN** die App nach dem Update startet
- **THEN** ist das bisherige Projekt ohne neue Eingabe verbunden, und der sichere Speicher enthält den Key genau einmal

#### Scenario: Sicherer Speicher beim Update nicht lesbar
- **WHEN** der bisherige Key beim ersten Start nach dem Update nicht gelesen werden kann
- **THEN** bleibt der alte Eintrag erhalten, der Verbindungsstatus ändert sich nicht, und der nächste Start versucht die Zuordnung erneut
