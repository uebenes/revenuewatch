# Spec Delta: localization

## Purpose

Stellt sicher, dass RevenueWatch in zwölf Sprachen nutzbar ist und Zahlen, Währungen und Datumsangaben gemäß der gewählten Sprache und Region korrekt formatiert.

## ADDED Requirements

### Requirement: Zwölf unterstützte Sprachen
Die App MUST alle Oberflächentexte in genau diesen zwölf Sprachen bereitstellen: Deutsch (de), Englisch (en), Französisch (fr), Spanisch (es), Portugiesisch Brasilien (pt-BR), Italienisch (it), Niederländisch (nl), Polnisch (pl), Türkisch (tr), Japanisch (ja), Koreanisch (ko) und Chinesisch vereinfacht (zh-Hans).

#### Scenario: Vollständige Übersetzung
- **WHEN** der Build die Lokalisierungsdateien prüft
- **THEN** existiert jeder Textschlüssel der Referenzsprache Englisch in allen zwölf Sprachen, sonst schlägt die Prüfung fehl

### Requirement: Automatische Sprachwahl
Die App MUST beim ersten Start die Systemsprache verwenden, wenn sie unterstützt wird, und andernfalls Englisch.

#### Scenario: Unterstützte Systemsprache
- **WHEN** das Gerät auf Japanisch eingestellt ist
- **THEN** startet die App auf Japanisch

#### Scenario: Nicht unterstützte Systemsprache
- **WHEN** das Gerät auf Schwedisch eingestellt ist
- **THEN** startet die App auf Englisch

#### Scenario: Portugiesische Variante
- **WHEN** das Gerät auf Portugiesisch (Portugal) eingestellt ist
- **THEN** verwendet die App Portugiesisch (Brasilien)

### Requirement: Manuelle Sprachwahl
Die App MUST in den Einstellungen eine Sprachauswahl mit allen zwölf Sprachen und der Option „Systemsprache“ anbieten. Die Wahl MUST sofort wirken und dauerhaft gespeichert werden.

#### Scenario: Sprache wechseln
- **WHEN** der Nutzer in den Einstellungen Polnisch wählt
- **THEN** wechselt die Oberfläche sofort auf Polnisch und bleibt nach einem Neustart auf Polnisch

### Requirement: Lokalisierte Formate
Zahlen, Prozentwerte, Geldbeträge und Datumsangaben MUST gemäß dem Gebietsschema der aktiven Sprache formatiert werden. Der Währungscode eines Betrags MUST dabei unverändert bleiben; die Sprache ändert nur die Darstellung, nie die Währung.

#### Scenario: Betrag auf Deutsch und Englisch
- **GIVEN** ein Betrag von 1234,5 EUR
- **WHEN** die Sprache Deutsch aktiv ist
- **THEN** wird er als „1.234,50 €“ dargestellt
- **AND WHEN** die Sprache Englisch aktiv ist
- **THEN** wird er als „€1,234.50“ dargestellt

### Requirement: Keine nicht übersetzten Anbieter-Begriffe ohne Erklärung
Fachbegriffe der Anbieter (z. B. MRR, eCPM, Match Rate) MAY als feststehende Begriffe unübersetzt bleiben, MUST aber in jeder Sprache eine übersetzte Kurzbeschreibung haben.

#### Scenario: Kennzahlbeschreibung
- **WHEN** der Nutzer in koreanischer Sprache die Beschreibung der Kennzahl eCPM öffnet
- **THEN** ist die Beschreibung auf Koreanisch

### Requirement: Texte ohne Abschneiden
Die Oberfläche MUST auch mit den längsten Übersetzungen ohne abgeschnittene oder überlappende Texte in Navigation, Kacheln und Buttons darstellbar sein.

#### Scenario: Lange Übersetzungen
- **WHEN** die App auf Deutsch oder Niederländisch bei 360 logischen Pixeln Breite läuft
- **THEN** sind Tab-Beschriftungen und Buttons lesbar und nicht überlappend
