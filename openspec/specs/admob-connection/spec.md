# admob-connection Specification

## Purpose

Ermöglicht dem Nutzer, genau ein AdMob-Konto ohne eigenes Backend per Google OAuth lesend zu verbinden, die Verbindung dauerhaft gültig zu halten und sie kontrolliert zu trennen oder zu widerrufen.

## Requirements

### Requirement: Verbinden per Google OAuth
Die App MUST AdMob über die native Google-Anmeldung bzw. -Autorisierung der Plattform (OAuth 2.0) verbinden, ohne eigenes Backend und ohne Client-Secret in der App. Sie MUST NOT Google-Passwörter erfassen und MUST NOT eine eingebettete WebView für die Anmeldung verwenden.

#### Scenario: Erfolgreiche Anmeldung
- **WHEN** der Nutzer „AdMob verbinden“ antippt und die Zustimmung bei Google erteilt
- **THEN** erhält die App eine dauerhafte Autorisierung für AdMob-Berichte, deren Tokens ausschließlich im plattformsicheren Speicher bzw. vom Google-Anmeldedienst des Systems verwaltet werden

#### Scenario: Abbruch
- **WHEN** der Nutzer den Google-Dialog abbricht
- **THEN** bleibt AdMob unverbunden, und die App zeigt keinen Fehlerzustand, sondern wieder „Verbinden“

### Requirement: Minimaler Scope
Die App MUST nur den lesenden Scope `https://www.googleapis.com/auth/admob.readonly` anfordern. Er ist für den Abruf der App-Liste des Kontos (`accounts.apps.list`) erforderlich und deckt zugleich Konto und Berichte ab; Zahlungs- und Kampagnendaten umfasst er nicht. Weitere Scopes MUST NOT angefordert werden, solange keine konkrete Funktion sie benötigt.

#### Scenario: Zustimmungsdialog
- **WHEN** Google den Zustimmungsdialog zeigt
- **THEN** wird nur der lesende Zugriff auf AdMob-Daten angefragt

#### Scenario: Teilweise Zustimmung
- **WHEN** der Nutzer den AdMob-Scope im Dialog abwählt
- **THEN** speichert die App keine Verbindung und erklärt, dass der Berichtszugriff erforderlich ist

### Requirement: Genau ein Publisher-Konto
Nach der Anmeldung MUST die App die zugänglichen AdMob-Publisher-Konten abrufen. Bei genau einem Konto MUST sie es bestätigen lassen, bei mehreren eines auswählen lassen. Gespeichert werden Publisher-ID, Kontowährung und Reporting-Zeitzone.

#### Scenario: Kein Konto
- **WHEN** das Google-Konto keinen Zugriff auf ein AdMob-Konto hat
- **THEN** zeigt die App „Kein AdMob-Konto für dieses Google-Konto gefunden“ und speichert keine Verbindung

#### Scenario: Konto bestätigen
- **WHEN** genau ein Publisher-Konto gefunden wird
- **THEN** zeigt die App Publisher-ID, Währung und Zeitzone zur Bestätigung

### Requirement: Auswahl der einbezogenen Apps
Nach der Kontobestätigung MUST die App alle AdMob-Apps des Publisher-Kontos mit Name, Plattform und App-ID auflisten und den Nutzer die einzubeziehenden Apps wählen lassen, standardmäßig alle. Die Zuordnung MUST über die App-ID erfolgen, nicht über Namen. Die Auswahl MUST in den Einstellungen jederzeit änderbar sein.

#### Scenario: Mehrere Apps im Konto
- **GIVEN** das AdMob-Konto enthält vier Apps, das RevenueCat-Projekt betrifft nur zwei davon
- **WHEN** der Nutzer beim Verbinden nur diese zwei Apps auswählt
- **THEN** berücksichtigen der Bereich AdMob und die Gesamtsicht ausschließlich die Werte dieser zwei Apps

#### Scenario: Auswahl später ändern
- **WHEN** der Nutzer in den Einstellungen eine weitere App hinzunimmt
- **THEN** zeigen AdMob-Bereich und Gesamtsicht die Werte inklusive dieser App, ohne dass bereits gespeicherte Tageswerte erneut abgerufen werden müssen

#### Scenario: Neue App im Konto
- **WHEN** im AdMob-Konto eine App hinzukommt, die bei der Auswahl noch nicht existierte
- **THEN** wird sie nicht automatisch einbezogen, und die Einstellungen weisen auf die neue, nicht ausgewählte App hin

#### Scenario: Keine App ausgewählt
- **WHEN** der Nutzer die Auswahl aller Apps aufhebt
- **THEN** lässt die App das Speichern nicht zu und verlangt mindestens eine App

### Requirement: Erste echte Datenantwort prüfen
Die App MUST eine Verbindung erst als „verbunden“ kennzeichnen, wenn ein erster echter Berichtsabruf erfolgreich war.

#### Scenario: Bericht fehlgeschlagen
- **WHEN** die OAuth-Anmeldung gelingt, der erste Berichtsabruf aber mit 403 fehlschlägt
- **THEN** zeigt die App „Berechtigung fehlt“ und nicht „verbunden“

### Requirement: Automatische Token-Erneuerung
Die App MUST abgelaufene Access-Tokens automatisch und ohne erneute Nutzerinteraktion erneuern, solange die Autorisierung gültig ist. Bei `invalid_grant`, Widerruf oder fehlender stiller Autorisierung MUST sie keine weiteren Versuche unternehmen und „Erneut verbinden“ verlangen. Scheitert die Erneuerung nur vorübergehend, MUST die Verbindung bestehen bleiben.

#### Scenario: Access-Token abgelaufen
- **WHEN** das Access-Token abgelaufen ist und ein Bericht benötigt wird
- **THEN** erneuert die App das Token still und ruft den Bericht ab

#### Scenario: Zugriff widerrufen
- **WHEN** der Nutzer den Zugriff in seinem Google-Konto widerrufen hat
- **THEN** zeigt die App „AdMob-Zugriff abgelaufen – erneut verbinden“, behält die gecachten Daten als veraltet und stoppt automatische Abrufe

#### Scenario: Erneuerung vorübergehend gescheitert
- **GIVEN** AdMob ist verbunden, und das Access-Token ist abgelaufen
- **WHEN** die stille Erneuerung an einem vorübergehenden Fehler scheitert, z. B. einem Netzwerkfehler
- **THEN** bleibt AdMob verbunden, die App zeigt die gecachten Daten mit dem Hinweis auf die fehlgeschlagene Aktualisierung, verlangt kein „Erneut verbinden“ und versucht es beim nächsten Abruf erneut

### Requirement: Kontowechsel verhindern Vermischung
Meldet sich der Nutzer beim erneuten Verbinden mit einem Google-Konto an, das ein anderes Publisher-Konto liefert, MUST die App vor dem Speichern warnen und bei Bestätigung alle AdMob-Daten des bisherigen Kontos verwerfen.

#### Scenario: Anderes Konto beim Neuverbinden
- **WHEN** beim Neuverbinden eine andere Publisher-ID erscheint
- **THEN** fragt die App, ob die bisherigen AdMob-Daten ersetzt werden sollen, und mischt die Daten beider Konten nie

### Requirement: Trennen und Widerruf
Die App MUST „AdMob trennen“ anbieten. Dabei MUST sie die Autorisierung bei Google widerrufen, lokal gehaltene Tokens und Anmeldezustände löschen, künftige Abrufe stoppen und den Nutzer über Behalten oder Löschen der gecachten AdMob-Daten entscheiden lassen. Scheitert der Widerruf bei Google, MUST die App das ehrlich anzeigen.

#### Scenario: Widerruf ohne Netzwerk
- **WHEN** der Nutzer offline trennt
- **THEN** löscht die App die lokalen Tokens und meldet „Lokal getrennt – Widerruf bei Google nicht bestätigt“ mit einem Link zur Google-Kontoverwaltung

### Requirement: Verbindungsstatus
Die Einstellungen MUST für AdMob Verbindungsstatus, Publisher-ID, ausgewählte Apps, Kontowährung, Reporting-Zeitzone, letzten erfolgreichen Abruf und letzten vollständigen Berichtstag zeigen.

#### Scenario: Status ansehen
- **WHEN** der Nutzer die AdMob-Einstellungen öffnet
- **THEN** sieht er alle genannten Angaben und die Aktionen „Erneut verbinden“ und „Trennen“

### Requirement: Öffentlicher Betrieb der OAuth-App
Für die Veröffentlichung MUST der Google-OAuth-Client im Status „In Produktion“ mit abgeschlossener Google-Verifizierung betrieben werden. Ein Release mit OAuth-Client im Testing-Status (Refresh-Token nach sieben Tagen ungültig) ist nicht zulässig.

#### Scenario: Release-Prüfung
- **WHEN** ein Store-Release vorbereitet wird
- **THEN** ist der OAuth-Consent-Screen verifiziert und im Produktionsstatus
