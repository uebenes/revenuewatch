# Spec Delta

## ADDED Requirements

### Requirement: Hinweis auf fehlende Audiences-Berechtigung
Beim Speichern eines Keys MUST die App lesend prüfen, ob er die Audience-Abfrage erlaubt. Fehlt die Berechtigung, MUST sie den Key trotzdem speichern und einen Hinweis zeigen, dass die Vervollständigung der Transaktionen mit Audiences-Leserechten deutlich schneller ist. Die Einstellungen MUST denselben Hinweis zeigen, solange die Berechtigung fehlt.

#### Scenario: Key ohne Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key speichert, dessen Audience-Abfrage mit HTTP 403 beantwortet wird
- **THEN** speichert die App den Key, zeigt den Projektnamen und den Hinweis auf die fehlende Audiences-Berechtigung

#### Scenario: Key mit Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key mit Audiences-Leserechten speichert
- **THEN** zeigt die App keinen Hinweis

## MODIFIED Requirements

### Requirement: Key eingeben mit Anleitung
Die App MUST die Eingabe eines RevenueCat-Secret-API-Keys (v2) per Texteingabe oder Einfügen anbieten und dazu eine lokalisierte Anleitung zeigen, die empfiehlt, einen eigenen Key nur mit Leserechten (Charts/Metrics, Kundeninformationen, Audiences, Projektkonfiguration) anzulegen.

#### Scenario: Anleitung anzeigen
- **WHEN** der Nutzer „RevenueCat verbinden“ öffnet
- **THEN** sieht er das Eingabefeld und die Anleitung zum Anlegen eines Read-only-Keys, die auch die Leseberechtigung für Audiences nennt
