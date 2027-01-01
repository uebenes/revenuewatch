# Spec Delta

## ADDED Requirements

### Requirement: Nutzungsdaten eines Kunden
Das Kundendetail MUST zeigen, wann der Kunde die App zuletzt geöffnet hat (Datum und Uhrzeit), in welchem Land er dabei war, mit welcher App-Version und auf welcher Plattform samt Systemversion. Fehlt ein einzelner Wert, MUST seine Zeile entfallen. Die Systemversion MUST ohne Build-Nummer erscheinen.

#### Scenario: iOS-Kunde
- **WHEN** RevenueCat für einen Kunden Plattform `iOS`, Systemversion `Version 27.2.1 (Build 24B156)`, App-Version `2.2.8` und Land `DE` liefert
- **THEN** zeigt das Kundendetail „iOS 27.2.1“, „2.2.8“ und das Land DE

#### Scenario: Android-Kunde
- **WHEN** RevenueCat Plattform `android` und Systemversion `37` liefert
- **THEN** zeigt das Kundendetail „Android (API 37)“

#### Scenario: App-Version fehlt
- **WHEN** RevenueCat für einen Kunden keine App-Version liefert
- **THEN** fehlt diese Zeile, und die übrigen Nutzungsdaten sind sichtbar

### Requirement: Nutzungsdaten beim Öffnen aktualisieren
Beim Öffnen des Kundendetails MUST die App sofort den lokalen Stand zeigen und die Nutzungsdaten dieses Kunden mit einer Anfrage aktualisieren und speichern. Scheitert der Abruf, MUST der letzte Stand mit seinem Zeitpunkt sichtbar bleiben; ohne früheren Stand MUST ein Hinweis statt der Werte erscheinen. Der Sync MUST NOT Nutzungsdaten abrufen.

#### Scenario: Erstes Öffnen
- **GIVEN** zu einem Kunden liegen noch keine Nutzungsdaten vor
- **WHEN** der Nutzer ihn öffnet
- **THEN** sind Abo-Daten und Zeitleiste sofort sichtbar, und die Nutzungsdaten erscheinen nach dem Abruf ohne weitere Aktion

#### Scenario: Offline mit früherem Stand
- **GIVEN** die Nutzungsdaten eines Kunden wurden gestern geladen
- **WHEN** der Nutzer ihn ohne Netzwerk öffnet
- **THEN** zeigt das Kundendetail die Werte von gestern mit ihrem Stand und keinen Fehlerdialog

#### Scenario: Offline ohne früheren Stand
- **WHEN** der Nutzer ohne Netzwerk einen Kunden öffnet, dessen Nutzungsdaten nie geladen wurden
- **THEN** zeigt das Kundendetail einen Hinweis, dass die Nutzungsdaten nicht geladen werden konnten, und alle übrigen Daten

#### Scenario: Erneute Detailprüfung
- **GIVEN** zu einem Kunden sind Nutzungsdaten gespeichert
- **WHEN** der Sync seine Abos und Ereignisse neu schreibt
- **THEN** bleiben die Nutzungsdaten erhalten

#### Scenario: Projekt entfernen
- **WHEN** der Nutzer ein Projekt entfernt oder alle lokalen Daten löscht
- **THEN** sind auch die Nutzungsdaten der betroffenen Kunden gelöscht

### Requirement: Land der letzten Transaktion
Das Kundendetail MUST das Land der neuesten Transaktion des Kunden mit bekanntem Land zeigen, getrennt vom Land der letzten Nutzung und mit eindeutiger Beschriftung. Ist kein Transaktionsland bekannt, MUST die Zeile entfallen. Einen genaueren Standort als das Land MUST NOT die App abrufen, speichern oder anzeigen.

#### Scenario: Kunde auf Reisen
- **GIVEN** die letzte Transaktion eines Kunden stammt aus DE, zuletzt gesehen wurde er in ES
- **THEN** zeigt das Kundendetail beide Länder mit unterschiedlicher Beschriftung

#### Scenario: Neueste Transaktion ohne Land
- **GIVEN** die neueste Transaktion hat kein Land, die davor stammt aus AT
- **THEN** zeigt das Kundendetail AT

### Requirement: Gemeinsame Zeitleiste
Das Kundendetail MUST Abo-Ereignisse, alle Transaktionen und das letzte Öffnen der App in einer einzigen Zeitleiste zeigen, neueste zuerst, jeder Eintrag mit Datum und Uhrzeit. Transaktionen MUST Ereignistyp, Produkt und Betrag zeigen, erstattete als solche erkennbar. Eine getrennte Transaktionsliste MUST NOT erscheinen.

#### Scenario: Gemischter Verlauf
- **GIVEN** ein Kunde hat am 12.10. gekauft, am 12.11. verlängert, am 20.11. gekündigt, und sein Abo lief am 12.12. ab
- **WHEN** der Nutzer ihn öffnet
- **THEN** zeigt die Zeitleiste von oben nach unten Ablauf, Kündigung, Verlängerung mit Betrag und Erstkauf mit Betrag

#### Scenario: Transaktion antippen
- **WHEN** der Nutzer eine Zahlung in der Zeitleiste antippt
- **THEN** öffnen sich deren Transaktionsdetails

#### Scenario: Nur Einmalkauf
- **WHEN** ein Kunde nur einen Einmalkauf hat
- **THEN** zeigt die Zeitleiste diesen Kauf mit Betrag

### Requirement: Letztes Öffnen in der Zeitleiste
Ist der Zeitpunkt des letzten Öffnens bekannt, MUST die Zeitleiste genau einen Eintrag „Zuletzt geöffnet“ an der zeitlich richtigen Stelle zeigen, ergänzt um Plattform, App-Version und Land, soweit bekannt. Ist er unbekannt, MUST der Eintrag fehlen.

#### Scenario: Verlängerung nach dem letzten Öffnen
- **GIVEN** ein Kunde hat die App am 05.12. zuletzt geöffnet, und sein Abo verlängerte sich am 12.12.
- **THEN** steht die Verlängerung über dem Eintrag „Zuletzt geöffnet“

#### Scenario: Zeitpunkt unbekannt
- **WHEN** zu einem Kunden kein Zeitpunkt des letzten Öffnens vorliegt
- **THEN** zeigt die Zeitleiste keinen Eintrag „Zuletzt geöffnet“

### Requirement: Doppelte Einträge zusammenfassen
Beschreiben ein Ereignis und eine Transaktion denselben Vorgang, MUST die Zeitleiste nur einen Eintrag mit Betrag zeigen. Das gilt für den Abo-Beginn und die erste Zahlung dieses Abos sowie für einen Produktwechsel und die Zahlung des neuen Produkts, wenn beide höchstens eine Stunde auseinanderliegen. Der Eintrag eines Produktwechsels MUST altes und neues Produkt nennen. Alle anderen Ereignisse MUST eigene Einträge bleiben.

#### Scenario: Abo mit sofortiger Zahlung
- **WHEN** ein Abo beginnt und seine erste Zahlung zum selben Zeitpunkt vorliegt
- **THEN** zeigt die Zeitleiste dafür einen Eintrag mit Betrag

#### Scenario: Testphase vor der ersten Zahlung
- **GIVEN** ein Abo begann mit 7 Tagen Testphase, danach folgte die erste Zahlung
- **THEN** zeigt die Zeitleiste den Beginn und 7 Tage später die Zahlung als zwei Einträge

#### Scenario: Produktwechsel mit Zahlung
- **WHEN** ein Kunde vom Monats- ins Jahresabo wechselt und sofort zahlt
- **THEN** zeigt die Zeitleiste einen Eintrag mit altem Produkt, neuem Produkt und Betrag

#### Scenario: Wechsel zur nächsten Verlängerung
- **GIVEN** ein Kunde wählt am 01.11. ein anderes Produkt, das erst am 12.11. bezahlt wird
- **THEN** zeigt die Zeitleiste den Wechsel am 01.11. und die Zahlung am 12.11. getrennt

### Requirement: Gliederung der Eigenschaften
Das Kundendetail MUST Angaben zum Abo und Angaben zur Nutzung in zwei getrennten, beschrifteten Blöcken zeigen.

#### Scenario: Getrennte Blöcke
- **WHEN** der Nutzer einen Kunden mit Abo und Nutzungsdaten öffnet
- **THEN** stehen Umsatz und Verlängerungen im Block „Abo“, letztes Öffnen und App-Version im Block „Nutzung“

### Requirement: Datenminimierung der Nutzungsdaten
Vom Kundenobjekt MUST die App nur Zeitpunkt, Land, App-Version, Plattform und Systemversion des letzten Öffnens speichern. Alle anderen Felder MUST NOT gespeichert, protokolliert oder angezeigt werden. Subscriber-Attribute MUST NOT angefragt werden.

#### Scenario: Kundenobjekt mit Zusatzfeldern
- **WHEN** das Kundenobjekt von RevenueCat weitere Felder wie Attribute oder Experimente enthält
- **THEN** speichert die App davon nur Zeitpunkt, Land, App-Version, Plattform und Systemversion des letzten Öffnens

## MODIFIED Requirements

### Requirement: Kundendetail
Ein Tipp auf einen Kunden MUST eine Unterseite mit seiner kompletten Historie öffnen: Kennung (kopierbar), Projekt mit Name und Icon, Zustand, aktive Zeit, Umsatz, Anzahl Verlängerungen, Nutzungsdaten sowie eine gemeinsame Zeitleiste aller Abos mit Produktwechseln, Kündigungen, Aufhebungen, Zahlungsproblemen und Pausen und aller Transaktionen des Kunden in diesem Projekt. Ein Tipp auf eine Transaktion MUST deren Transaktionsdetails öffnen.

#### Scenario: Kunde mit Produktwechsel
- **WHEN** der Nutzer einen Kunden öffnet, der von einem Monats- zu einem Jahresabo gewechselt hat
- **THEN** zeigt die Zeitleiste beide Abos und den Produktwechsel mit Datum

#### Scenario: Projekt im Kundendetail
- **WHEN** der Nutzer einen Kunden von Projekt B öffnet
- **THEN** nennt das Detail Projekt B und zeigt nur Abos und Transaktionen aus Projekt B

### Requirement: Kundenkennung und Datenminimierung
Die App MUST die `app_user_id` als Kennung lokal speichern und anzeigen. Sie MUST das Gerät nur in Abrufen bei RevenueCat für das eigene Projekt des Nutzers und in dem Dashboard-Link verlassen, den der Nutzer selbst öffnet. E-Mail-Adressen, Subscriber-Attribute und nicht benötigte Felder der Ereignisse MUST NOT gespeichert, protokolliert oder angezeigt werden.

#### Scenario: Ereignis mit Zusatzfeldern
- **WHEN** ein Kündigungsereignis weitere Felder wie Subscriber-Attribute enthält
- **THEN** speichert die App davon nur Typ, Zeitpunkt, Abo- bzw. Produktbezug und Grund
