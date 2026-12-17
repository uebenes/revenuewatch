# website-deployment Specification

## Purpose

Bauen, Testen und Ausliefern der RevenueWatch-Website über das gemeinsame Entwicklerskript `./do`, mit lokaler Vorschau und Prüfungen vor jeder Übertragung auf den Webspace.

## Requirements

### Requirement: Befehle im gemeinsamen Entwicklerskript
Das bestehende Skript `./do` MUST die Website über den Befehl `web` mit den Unterbefehlen `dev`, `test`, `build`, `deploy local` und `deploy prod [--dry-run]` steuern. Die bestehenden App-Befehle (`test`, `install`, `run`, `build`) MUST unverändert funktionieren, und `./do --help` MUST die Web-Befehle auflisten.

#### Scenario: Hilfe
- **WHEN** der Entwickler `./do --help` ausführt
- **THEN** listet die Ausgabe die App-Befehle und die Befehle unter `./do web`

#### Scenario: App-Befehle unverändert
- **WHEN** der Entwickler `./do test` ausführt
- **THEN** laufen wie bisher die Flutter-Tests der App, nicht die Website-Tests

#### Scenario: Unbekannter Unterbefehl
- **WHEN** der Entwickler `./do web foo` ausführt
- **THEN** zeigt das Skript die Hilfe und endet mit einem Fehlercode ungleich 0

### Requirement: Abhängigkeiten
`./do web` MUST fehlende npm-Abhängigkeiten selbst installieren, wenn sie fehlen oder die Lock-Datei neuer ist, und MUST mit einer verständlichen Meldung abbrechen, wenn Node.js fehlt oder älter als die vorausgesetzte Version ist.

#### Scenario: Frischer Checkout
- **WHEN** der Entwickler auf einem frischen Checkout `./do web build` ausführt
- **THEN** installiert das Skript die Abhängigkeiten und baut danach die Website

#### Scenario: Node.js fehlt
- **WHEN** kein Node.js verfügbar ist
- **THEN** bricht das Skript mit einem Hinweis auf die benötigte Node.js-Version ab

### Requirement: Entwicklungsserver
`./do web dev` MUST einen lokalen Entwicklungsserver mit automatischem Neuladen starten und dessen Adresse ausgeben.

#### Scenario: Start
- **WHEN** der Entwickler `./do web dev` ausführt
- **THEN** ist die Website lokal erreichbar und Änderungen an Inhalten werden ohne Neustart sichtbar

### Requirement: Build
`./do web build` MUST eine vollständige, statische Ausgabe in einem eigenen Ausgabeverzeichnis erzeugen, die ohne weitere Schritte auf einen Apache-Webspace kopiert werden kann (alle Seiten, Assets, Sitemaps, `robots.txt`, `app-ads.txt`, Server-Konfiguration für Weiterleitungen, Fehlerseiten und Cache-Header). Store-Links MUST aus Konfigurationswerten kommen, die nicht im Quelltext verstreut sind.

#### Scenario: Ausgabe
- **WHEN** `./do web build` erfolgreich endet
- **THEN** enthält das Ausgabeverzeichnis alle Seiten in allen Sprachen und die Server-Konfiguration für den Webspace

### Requirement: Tests
`./do web test` MUST die Website bauen und die gebaute Ausgabe prüfen: jede Seite in allen Sprachen vorhanden, gültiges HTML, keine toten internen Links, korrekte `canonical`- und gegenseitige `hreflang`-Verweise, Sitemaps und `robots.txt` je Domain, `app-ads.txt`, keine Verweise auf Ressourcen von Drittanbietern, Pflichtinhalte der Datenschutzerklärung. Bei einem Fehler MUST der Befehl mit einem Fehlercode ungleich 0 enden.

#### Scenario: Toter Link
- **WHEN** eine Seite auf eine nicht existierende interne Adresse verlinkt
- **THEN** schlägt `./do web test` fehl und nennt Seite und Link

#### Scenario: Erfolgreicher Lauf
- **WHEN** alle Prüfungen bestehen
- **THEN** endet `./do web test` mit Exit-Code 0 und einer Zusammenfassung

### Requirement: Lokale Auslieferung
`./do web deploy local` MUST testen, bauen und die Ausgabe in einem lokalen Docker-Container mit Apache und aktivierter Server-Konfiguration ausliefern, die Adresse ausgeben und die Weiterleitungen und Statuscodes beider Domains über den `Host`-Header automatisch prüfen.

#### Scenario: Weiterleitungen geprüft
- **WHEN** `./do web deploy local` läuft
- **THEN** prüft das Skript im Container u. a., dass `/fr/` mit Host `revenuewatch.smartdeer.de` per 301 auf die `.org`-Domain umleitet, und bricht bei Abweichung mit Fehler ab

### Requirement: Produktive Auslieferung
`./do web deploy prod` MUST vor der Übertragung testen und bauen und die Ausgabe dann per rsync über SSH in den eigenen Website-Ordner auf dem Webspace übertragen; Dateien im Zielordner, die nicht mehr zur Ausgabe gehören, MUST entfernt werden. Zugangsdaten MUST aus einer nicht eingecheckten Datei kommen. Mit `--dry-run` MUST nur angezeigt werden, was sich ändern würde.

#### Scenario: Fehlende Zugangsdaten
- **WHEN** die Zugangsdatei fehlt oder einen Pflichtwert nicht enthält
- **THEN** bricht das Skript vor jeder Übertragung mit einem Hinweis auf die Vorlage ab

#### Scenario: Fehlgeschlagene Tests
- **WHEN** `./do web deploy prod` läuft und ein Test fehlschlägt
- **THEN** wird nichts auf den Webspace übertragen

#### Scenario: Probelauf
- **WHEN** der Entwickler `./do web deploy prod --dry-run` ausführt
- **THEN** zeigt das Skript die Änderungen an und überträgt nichts

#### Scenario: Prüfung nach der Auslieferung
- **WHEN** die Übertragung abgeschlossen ist
- **THEN** ruft das Skript die Startseiten beider Domains ab und meldet, ob sie mit Status 200 antworten

### Requirement: Kontinuierliche Prüfung
Jede Änderung unter `website/` MUST in der CI dieselben Prüfungen wie `./do web test` durchlaufen.

#### Scenario: Pull Request
- **WHEN** ein Push oder Pull Request Dateien unter `website/` ändert
- **THEN** führt die CI Build und Website-Tests aus und meldet das Ergebnis
