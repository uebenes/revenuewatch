# revenuecat-connection Specification

## Purpose

Ermöglicht dem Nutzer, genau ein RevenueCat-Projekt per Secret-API-Key (v2) zu verbinden, die Verbindung zu prüfen und wieder zu trennen.

## Requirements

### Requirement: Key eingeben mit Anleitung
Die App MUST die Eingabe eines RevenueCat-Secret-API-Keys (v2) per Texteingabe oder Einfügen anbieten und dazu eine lokalisierte Anleitung zeigen, die empfiehlt, einen eigenen Key nur mit Leserechten (Charts/Metrics, Kundeninformationen, Audiences, Projektkonfiguration) anzulegen.

#### Scenario: Anleitung anzeigen
- **WHEN** der Nutzer „RevenueCat verbinden“ öffnet
- **THEN** sieht er das Eingabefeld und die Anleitung zum Anlegen eines Read-only-Keys, die auch die Leseberechtigung für Audiences nennt

### Requirement: Key prüfen vor dem Speichern
Die App MUST einen eingegebenen Key vor dem Speichern durch einen lesenden Abruf der zugänglichen Projekte prüfen und ihn nur bei Erfolg speichern. Offensichtlich falsche Formate (z. B. öffentliche SDK-Keys) MUST mit einer erklärenden Meldung abgelehnt werden.

#### Scenario: Gültiger Key
- **WHEN** der Nutzer einen gültigen Secret-Key eingibt
- **THEN** ruft die App die Projekte ab, speichert den Key sicher und zeigt den Projektnamen an

#### Scenario: Ungültiger Key
- **WHEN** RevenueCat den Key mit HTTP 401 ablehnt
- **THEN** speichert die App nichts und zeigt „Key ungültig oder ohne Berechtigung“

#### Scenario: Öffentlicher SDK-Key
- **WHEN** der Nutzer einen öffentlichen SDK-Key (z. B. mit Präfix „appl_“ oder „goog_“) eingibt
- **THEN** weist die App ihn ab und erklärt, dass ein Secret-Key (v2) benötigt wird

### Requirement: Genau ein Projekt
Die App MUST genau ein RevenueCat-Projekt pro Installation verwenden. Hat der Key Zugriff auf mehrere Projekte, MUST der Nutzer genau eines auswählen; alle späteren Abrufe MUST auf dieses Projekt beschränkt sein.

#### Scenario: Mehrere Projekte
- **WHEN** der Key Zugriff auf zwei Projekte hat
- **THEN** zeigt die App eine Auswahl und speichert nur das gewählte Projekt

#### Scenario: Abruf außerhalb des Projekts
- **WHEN** eine Anfrage oder ein Paginierungslink auf ein anderes Projekt zeigt
- **THEN** wird die Anfrage nicht ausgeführt

### Requirement: Berichtswährung
Die App MUST RevenueCat-Kennzahlen in einer vom Nutzer gewählten Berichtswährung anfordern, Standard EUR, und die tatsächlich gelieferte Währung anzeigen. Ein Wechsel der Berichtswährung MUST die gecachten RevenueCat-Kennzahlen verwerfen und neu laden.

#### Scenario: Währung ändern
- **WHEN** der Nutzer die Berichtswährung von EUR auf USD ändert
- **THEN** lädt die App die Kennzahlen in USD neu und zeigt keine EUR-Werte mehr als USD an

### Requirement: Verbindung trennen
Die App MUST in den Einstellungen „RevenueCat trennen“ anbieten. Nach Bestätigung MUST sie den Key löschen, keine weiteren RevenueCat-Abrufe ausführen und den Nutzer entscheiden lassen, ob gecachte RevenueCat-Daten und der Transaktionsindex gelöscht oder als historischer Stand behalten werden.

#### Scenario: Trennen mit Löschen
- **WHEN** der Nutzer trennt und „Daten löschen“ wählt
- **THEN** sind Key, RevenueCat-Cache und Transaktionsindex entfernt

#### Scenario: Trennen mit Behalten
- **WHEN** der Nutzer trennt und „Daten behalten“ wählt
- **THEN** ist der Key entfernt, die Daten bleiben sichtbar und sind als „getrennt – historischer Stand“ gekennzeichnet

### Requirement: Projektwechsel
Ein Wechsel auf ein anderes Projekt oder einen Key eines anderen Projekts MUST alle Daten des bisherigen Projekts verwerfen, damit Daten verschiedener Projekte nie vermischt werden.

#### Scenario: Neuer Key für anderes Projekt
- **WHEN** der Nutzer einen Key eines anderen Projekts speichert
- **THEN** löscht die App Cache und Transaktionsindex des alten Projekts vor dem ersten Abruf

### Requirement: Hinweis auf fehlende Audiences-Berechtigung
Beim Speichern eines Keys MUST die App lesend prüfen, ob er die Audience-Abfrage erlaubt. Fehlt die Berechtigung, MUST sie den Key trotzdem speichern und einen Hinweis zeigen, dass die Vervollständigung der Transaktionen mit Audiences-Leserechten deutlich schneller ist. Die Einstellungen MUST denselben Hinweis zeigen, solange die Berechtigung fehlt.

#### Scenario: Key ohne Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key speichert, dessen Audience-Abfrage mit HTTP 403 beantwortet wird
- **THEN** speichert die App den Key, zeigt den Projektnamen und den Hinweis auf die fehlende Audiences-Berechtigung

#### Scenario: Key mit Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key mit Audiences-Leserechten speichert
- **THEN** zeigt die App keinen Hinweis
