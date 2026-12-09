# Spec Delta: local-cache

## Purpose

Beschreibt die lokale Datenhaltung von RevenueWatch in SQLite, die Offline-Nutzung mit gecachten Daten und die Transparenz über Aktualität und Herkunft der angezeigten Werte.

## ADDED Requirements

### Requirement: Lokale Persistenz aller Anbieterdaten
Die App MUST alle abgerufenen Anbieterdaten (RevenueCat-Kennzahlen und Zusammenfassungen, AdMob-Tageswerte, Transaktionsindex, Sync-Zustände) sowie Einstellungen und Präferenzen in einer lokalen SQLite-Datenbank speichern. Sensible Schlüssel sind davon ausgenommen (siehe secure-credentials).

#### Scenario: Daten nach Neustart
- **GIVEN** die App hat RevenueCat- und AdMob-Daten geladen
- **WHEN** die App beendet und ohne Netzwerk neu gestartet wird
- **THEN** zeigt sie die zuvor geladenen Daten an

### Requirement: Offline-Betrieb
Ohne Netzwerk MUST die App alle Bereiche mit den gecachten Daten anzeigen, einen Offline-Hinweis zeigen und Aktualisierungen ohne Fehlerdialog-Schleifen zurückstellen.

#### Scenario: Offline öffnen
- **WHEN** der Nutzer die App im Flugmodus öffnet
- **THEN** zeigt die App die gecachten Werte mit dem Hinweis „Offline – Stand: <Zeitpunkt>“

### Requirement: Datenstand sichtbar
Jede Ansicht mit Anbieterdaten MUST den Zeitpunkt des letzten erfolgreichen Abrufs der zugrunde liegenden Daten anzeigen. Für AdMob MUST zusätzlich der letzte vollständige Berichtstag erkennbar sein.

#### Scenario: Stand anzeigen
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** zeigt sie „Stand: <Datum, Uhrzeit>“ des letzten erfolgreichen Abrufs

### Requirement: Fehlende Werte sind unbekannt, nicht null
Nicht vorhandene, nicht abgerufene oder unvollständige Werte MUST als unbekannt gespeichert und angezeigt werden. Sie MUST NOT als 0 gespeichert, angezeigt, summiert oder interpoliert werden.

#### Scenario: Lücke in den Daten
- **GIVEN** für drei Tage liegen keine AdMob-Werte vor
- **WHEN** die Kurve angezeigt wird
- **THEN** zeigt sie an diesen Tagen eine Lücke, und Summen weisen die fehlende Abdeckung aus

### Requirement: Letzten gültigen Stand bei Fehlern erhalten
Schlägt eine Aktualisierung fehl, MUST die App den letzten gültigen Datenstand behalten und als veraltet kennzeichnen. Ein fehlgeschlagener oder abgebrochener Abruf MUST NOT bereits gespeicherte Werte löschen oder teilweise überschreiben.

#### Scenario: Abbruch während der Aktualisierung
- **WHEN** die Netzwerkverbindung während einer Aktualisierung abbricht
- **THEN** bleiben die zuvor gespeicherten Werte vollständig erhalten und werden als veraltet markiert

### Requirement: Schema-Migration ohne Datenverlust
App-Updates mit geändertem Datenbankschema MUST die vorhandenen Daten migrieren. Ist eine Migration für Cache-Daten nicht möglich, MAY die App den Cache verwerfen und neu laden, MUST aber Einstellungen und Präferenzen erhalten.

#### Scenario: Update mit neuem Schema
- **WHEN** der Nutzer auf eine Version mit neuem Datenbankschema aktualisiert
- **THEN** startet die App ohne Fehler, und Netto-Modell, Sprache und Präferenzen sind unverändert

### Requirement: Lokale Daten löschen
Die Einstellungen MUST eine Aktion „Alle lokalen Daten löschen“ anbieten, die nach Bestätigung Cache, Transaktionsindex, Sync-Zustände und Zugangsdaten entfernt und die App in den Erststart-Zustand zurückversetzt. Der Premium-Status bleibt davon unberührt, da er beim Store liegt.

#### Scenario: Zurücksetzen
- **WHEN** der Nutzer „Alle lokalen Daten löschen“ bestätigt
- **THEN** enthält die Datenbank keine Anbieterdaten mehr, der sichere Speicher keine Zugangsdaten, und die App zeigt das Onboarding

### Requirement: Daten bleiben auf dem Gerät
Anbieterdaten und Finanzwerte MUST NOT an andere Server als die der jeweiligen Anbieter übertragen werden, auch nicht an Analyse-, Crash- oder Werbedienste.

#### Scenario: Crash-Report
- **WHEN** ein Crash-Report erzeugt wird
- **THEN** enthält er keine Umsätze, Kunden- oder Transaktionskennungen
