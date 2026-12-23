## ADDED Requirements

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

## MODIFIED Requirements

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
