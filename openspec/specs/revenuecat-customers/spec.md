# revenuecat-customers Specification

## Purpose

Zeigt die zahlenden Kunden des verbundenen RevenueCat-Projekts mit ihrem Abo-Zustand, ihrer aktiven Zeit und ihrer kompletten Historie, damit der Nutzer sieht, von wem der Umsatz kommt und wer verloren zu gehen droht.

## Requirements

### Requirement: Lokaler Kundenbestand
Die App MUST für jeden zahlenden Kunden der einbezogenen Projekte lokal einen Kundeneintrag mit seinen Production-Abos und den Lebenszyklus-Ereignissen (Kündigung, Aufhebung der Kündigung, Ablauf, Zahlungsproblem, Produktwechsel, Pause) führen. Ein Kunde MUST durch Projekt und Kennung bestimmt sein; dieselbe Kennung in zwei Projekten MUST als zwei Kunden gelten. Bei jeder Detailprüfung eines Kunden MUST sein Eintrag vollständig ersetzt werden. Kunden ohne Kauf MUST NOT erscheinen.

#### Scenario: Abo nach Prüfung entfernt
- **GIVEN** ein Kunde hatte bei der letzten Prüfung zwei Abos, RevenueCat liefert jetzt nur noch eines
- **WHEN** der Kunde erneut geprüft wird
- **THEN** führt der Kundenbestand für ihn nur noch dieses eine Abo

#### Scenario: Sandbox-Abo
- **WHEN** ein Kunde nur ein Abo aus der Sandbox-Umgebung hat
- **THEN** erscheint er nicht in der Kundensicht

#### Scenario: Gleiche Kennung in zwei Projekten
- **GIVEN** in Projekt A und Projekt B gibt es je einen zahlenden Kunden mit derselben Kennung
- **WHEN** der Nutzer die Kunden-Seite öffnet
- **THEN** zeigt die Liste zwei Kunden, jeweils mit eigenem Projekt, eigenen Abos und eigenem Umsatz

### Requirement: Nachladen nach dem Update
Fehlt für bekannte Zahler der Kundenbestand (z. B. nach dem Update), MUST die App diese Zahler beim nächsten Durchlauf der Vervollständigung einmal neu prüfen und die Kunden-Seite bis dahin den Ladefortschritt (geprüfte von bekannten Zahlern) statt Teilzahlen zeigen.

#### Scenario: Erster Start nach dem Update
- **GIVEN** der Index enthält Transaktionen von 1.000 Zahlern, aber noch keinen Kundenbestand
- **WHEN** der Nutzer die Kunden-Seite öffnet
- **THEN** zeigt sie „Kunden werden geladen“ mit der Zahl der bereits geprüften Zahler, und keine Kachel zeigt eine unvollständige Zahl als Endwert

### Requirement: Zustand eines Abos
Die App MUST jedem Abo einen Zustand zuordnen, wobei die erste passende Regel gilt: Grace Period → Zahlungsproblem mit Zugang; Billing Retry → Zahlungsproblem ohne Zugang; pausiert → pausiert; aktiv oder Testphase ohne Verlängerung (auch fehlende Zustimmung zur Preiserhöhung) → gekündigt, läuft noch; aktiv oder Testphase sonst → aktiv; abgelaufen → abgelaufen; jeder andere Status → nach Zugang aktiv bzw. abgelaufen.

#### Scenario: Gekündigt in der laufenden Periode
- **WHEN** ein Abo den Status `active` und den Verlängerungsstatus `will_not_renew` hat
- **THEN** ist sein Zustand „gekündigt, läuft noch“ mit dem Ende der laufenden Periode als Ablaufdatum

#### Scenario: Billing Retry
- **WHEN** ein Abo den Status `in_billing_retry` hat
- **THEN** ist sein Zustand „Zahlungsproblem“ mit dem Hinweis „ohne Zugang“

#### Scenario: Unbekannter Status
- **WHEN** RevenueCat einen bisher unbekannten Status liefert und das Abo Zugang gewährt
- **THEN** ist sein Zustand „aktiv“, und die App zeigt keinen Fehler

#### Scenario: Testphase
- **WHEN** ein Abo den Status `trialing` und den Verlängerungsstatus `will_renew` hat
- **THEN** ist sein Zustand „aktiv“ mit dem Merkmal „Testphase“

### Requirement: Zustand eines Kunden
Der Zustand eines Kunden MUST der Zustand seines Abos mit Zugang sein; hat er keines, der Zustand seines zuletzt beendeten Abos. Hat er keine Abos, aber Einmalkäufe, MUST sein Zustand „nur Einmalkauf“ sein.

#### Scenario: Wiederaufnahme nach Ablauf
- **GIVEN** ein Kunde hat ein abgelaufenes Abo und ein neues aktives Abo
- **THEN** ist sein Zustand „aktiv“

#### Scenario: Nur Einmalkauf
- **WHEN** ein Kunde nur „Werbung entfernen“ gekauft hat
- **THEN** ist sein Zustand „nur Einmalkauf“

### Requirement: Kündigung und Ablaufgrund
Zeitpunkt und Grund einer Kündigung MUST aus dem letzten Kündigungsereignis des Abos vor dem Ablauf stammen; ein späteres Aufheben der Kündigung hebt sie auf. Der Ablaufgrund MUST aus dem Grund des Ablaufereignisses des Abos stammen und, wenn kein Ablaufereignis vorliegt, aus dem Grund der Kündigung. Er MUST Zahlungsfehler (`BILLING_ERROR`), freiwillig (`UNSUBSCRIBE`, `PRICE_INCREASE`) oder bei jedem anderen Wert „unbekannt“ sein. Ohne passendes Ereignis MUST der Grund „unbekannt“ sein.

#### Scenario: Abgelaufen nach Zahlungsfehler
- **GIVEN** das letzte Kündigungsereignis vor dem Ablauf hat den Grund `BILLING_ERROR`
- **WHEN** das Abo abgelaufen ist
- **THEN** zeigt die App „abgelaufen – Zahlungsfehler“

#### Scenario: Ablaufereignis ohne Kündigung
- **GIVEN** zu einem abgelaufenen Abo gibt es kein Kündigungsereignis, aber ein Ablaufereignis mit dem Grund `UNSUBSCRIBE`
- **THEN** zeigt die App „abgelaufen – freiwillig“

#### Scenario: Kündigung zurückgenommen
- **GIVEN** ein Kunde hat gekündigt und die Kündigung danach aufgehoben
- **THEN** zeigt die App für dieses Abo keine Kündigung

#### Scenario: Kein Ereignis
- **WHEN** zu einem abgelaufenen Abo kein Kündigungsereignis vorliegt
- **THEN** zeigt die App „abgelaufen – Grund unbekannt“

### Requirement: Zuordnung der Ereignisse zu Abos
Ein Lebenszyklus-Ereignis MUST dem Abo zugeordnet werden, dessen Store-Kennung es nennt. Passt keine Store-Kennung, MUST es dem Abo zugeordnet werden, in dessen Zeitraum (Beginn bis Ende plus zwei Tage) es fällt, bei mehreren dem zuletzt begonnenen.

#### Scenario: Erneutes Abo im App Store
- **GIVEN** ein Kunde hat zwei aufeinanderfolgende Abos, und die Ereignisse beider nennen dieselbe ursprüngliche Transaktion, die keinem Abo entspricht
- **THEN** ordnet die App jede Kündigung dem Abo zu, in dessen Zeitraum sie fällt

### Requirement: Aktive Zeit
Die aktive Zeit eines Kunden MUST die Gesamtdauer seiner Abos von Beginn bis Ende bzw. heute sein, wobei überlappende oder direkt aneinander anschließende Zeiträume zusammengelegt werden. Ein Produktwechsel MUST die aktive Zeit nicht unterbrechen.

#### Scenario: Produktwechsel
- **GIVEN** ein Kunde hatte 4 Monate ein Monatsabo und wechselte direkt in ein Jahresabo, das seit 2 Monaten läuft
- **THEN** zeigt die App eine aktive Zeit von 6 Monaten

#### Scenario: Pause zwischen zwei Abos
- **GIVEN** ein Kunde war 3 Monate aktiv, dann 5 Monate ohne Abo und ist seit 1 Monat wieder aktiv
- **THEN** zeigt die App eine aktive Zeit von 4 Monaten

### Requirement: Zustand zwischen zwei Abrufen
Beim Öffnen der Kunden-Seite MUST die App Kunden, deren gespeichertes Periodenende in der Vergangenheit liegt, ohne Netzwerkzugriff neu einordnen, damit ein gekündigtes Abo nach seinem Ende als abgelaufen erscheint.

#### Scenario: Ablaufdatum überschritten
- **GIVEN** ein Abo ist „gekündigt, läuft noch“ bis gestern, und seitdem gab es keinen Abruf
- **WHEN** der Nutzer die Kunden-Seite öffnet
- **THEN** erscheint der Kunde als „abgelaufen“

### Requirement: Kacheln je Zustand
Die Kunden-Seite MUST oben Kacheln mit der Zahl der Kunden je Zustand (aktiv, gekündigt – läuft noch, Zahlungsproblem, pausiert, abgelaufen, nur Einmalkauf) und eine Kachel für Abos zeigen, die in den nächsten 7 Tagen enden. Die Zahlen MUST aus demselben Bestand stammen wie die Liste und den gewählten Projektfilter berücksichtigen. Ein Tipp auf eine Kachel MUST die Liste nach diesem Zustand filtern.

#### Scenario: Kachel antippen
- **WHEN** der Nutzer die Kachel „Gekündigt – läuft noch: 41“ antippt
- **THEN** zeigt die Liste genau diese 41 Kunden

#### Scenario: Kacheln mit Projektfilter
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt = A wählt
- **THEN** zählen die Kacheln nur Kunden von Projekt A

### Requirement: Kundenliste
Die Kunden-Seite MUST eine Liste der Kunden mit Kennung, Zustand, Produkt, Store mit Plattform-Symbol, aktiver Zeit und Umsatz zeigen. Sie MUST nach Zustand, Produkt, Store und Testphase filterbar und über die Kennung durchsuchbar sein und nach Umsatz, aktiver Zeit oder letztem Kauf sortiert werden können. Ist nur „gekündigt, läuft noch“ gefiltert, MUST die Sortierung standardmäßig nach dem nächsten Ablaufdatum erfolgen.

#### Scenario: Bald endende Abos
- **WHEN** der Nutzer nach „gekündigt, läuft noch“ filtert
- **THEN** stehen die Kunden mit dem nächsten Ablaufdatum oben

#### Scenario: Suche nach Kennung
- **WHEN** der Nutzer einen Teil einer Kunden-ID eingibt
- **THEN** zeigt die Liste nur Kunden, deren Kennung ihn enthält

### Requirement: Umsatz je Kunde ohne Umrechnung
Der Umsatz eines Kunden MUST aus seinen Transaktionen im Index gebildet werden: in der Berichtswährung nur aus explizit gelieferten Beträgen, andere Währungen separat ausgewiesen. Erstattete Transaktionen MUST NOT zählen. Eine Umrechnung mit Wechselkursen ist verboten.

#### Scenario: Kunde mit USD-Kauf ohne EUR-Betrag
- **GIVEN** Berichtswährung EUR, und ein Kunde hat einen Kauf nur in USD
- **THEN** zeigt die Liste den EUR-Umsatz und zusätzlich „+ 9,99 USD“

### Requirement: Auswertungen der Kundensicht
Die Kunden-Seite MUST unter der Liste zwei Auswertungen zeigen: abgelaufene Kunden nach Grund (freiwillig, Zahlungsfehler, unbekannt) für 30 Tage, 90 Tage und 12 Monate nach Ablaufzeitpunkt sowie die Verteilung der aktiven Zeit (unter 1 Monat, 1–3, 3–12, über 12 Monate). Beide Auswertungen MUST den gewählten Projektfilter berücksichtigen. Ein Tipp auf einen Wert MUST die Liste entsprechend filtern.

#### Scenario: Kündigungsgründe
- **WHEN** im Zeitraum 90 Tage 20 Kunden freiwillig und 5 wegen Zahlungsfehlern abgelaufen sind
- **THEN** zeigt die Auswertung 20 freiwillig und 5 Zahlungsfehler, und ein Tipp auf „Zahlungsfehler“ zeigt genau diese 5 Kunden

### Requirement: Kundendetail
Ein Tipp auf einen Kunden MUST eine Unterseite mit seiner kompletten Historie öffnen: Kennung (kopierbar), Projekt mit Name und Icon, Zustand, aktive Zeit, Umsatz, Anzahl Verlängerungen, Nutzungsdaten sowie eine gemeinsame Zeitleiste aller Abos mit Produktwechseln, Kündigungen, Aufhebungen, Zahlungsproblemen und Pausen und aller Transaktionen des Kunden in diesem Projekt. Ein Tipp auf eine Transaktion MUST deren Transaktionsdetails öffnen.

#### Scenario: Kunde mit Produktwechsel
- **WHEN** der Nutzer einen Kunden öffnet, der von einem Monats- zu einem Jahresabo gewechselt hat
- **THEN** zeigt die Zeitleiste beide Abos und den Produktwechsel mit Datum

#### Scenario: Projekt im Kundendetail
- **WHEN** der Nutzer einen Kunden von Projekt B öffnet
- **THEN** nennt das Detail Projekt B und zeigt nur Abos und Transaktionen aus Projekt B

### Requirement: Kunde in RevenueCat öffnen
Das Kundendetail MUST eine Aktion „In RevenueCat öffnen“ anbieten, die den Kunden im RevenueCat-Dashboard des Projekts, zu dem er gehört, im externen Browser öffnet. Im Demo-Modus MUST die Aktion deaktiviert sein.

#### Scenario: Dashboard öffnen
- **WHEN** der Nutzer im Kundendetail „In RevenueCat öffnen“ wählt
- **THEN** öffnet sich der Browser mit der Kundenseite dieses Kunden im RevenueCat-Dashboard

#### Scenario: Kunde aus dem zweiten Projekt
- **WHEN** der Nutzer bei einem Kunden von Projekt B „In RevenueCat öffnen“ wählt
- **THEN** führt der Link zur Kundenseite in Projekt B

### Requirement: Kundenkennung und Datenminimierung
Die App MUST die `app_user_id` als Kennung lokal speichern und anzeigen. Sie MUST das Gerät nur in Abrufen bei RevenueCat für das eigene Projekt des Nutzers und in dem Dashboard-Link verlassen, den der Nutzer selbst öffnet. E-Mail-Adressen, Subscriber-Attribute und nicht benötigte Felder der Ereignisse MUST NOT gespeichert, protokolliert oder angezeigt werden.

#### Scenario: Ereignis mit Zusatzfeldern
- **WHEN** ein Kündigungsereignis weitere Felder wie Subscriber-Attribute enthält
- **THEN** speichert die App davon nur Typ, Zeitpunkt, Abo- bzw. Produktbezug und Grund

### Requirement: Kundenbestand beim Trennen und Projektwechsel
Der Kundenbestand MUST denselben Regeln folgen wie der Transaktionsindex: Trennen mit „Daten löschen“ und „Alle lokalen Daten löschen“ entfernen ihn vollständig; das Entfernen eines Projekts entfernt nur dessen Kunden, das Hinzufügen eines Projekts lässt die übrigen unverändert; Trennen mit „Daten behalten“ behält ihn als historischen Stand.

#### Scenario: Projektwechsel
- **GIVEN** Projekt A ist verbunden
- **WHEN** der Nutzer Projekt B hinzufügt und danach Projekt A entfernt
- **THEN** zeigt die Kunden-Seite nur noch Kunden von Projekt B

#### Scenario: Projekt entfernen
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt B entfernt
- **THEN** zeigt die Kunden-Seite nur noch Kunden von Projekt A

### Requirement: Aktualisierung der Kundensicht
Die Kunden-Seite MUST den Stand der letzten Aktualisierung zeigen. Pull-to-Refresh MUST dieselbe Aktualisierung auslösen wie in den Transaktionen (Zahler und Vervollständigung), und neu geprüfte Kunden MUST während des Laufs in Liste und Kacheln erscheinen.

#### Scenario: Pull-to-Refresh
- **WHEN** der Nutzer auf der Kunden-Seite nach unten zieht
- **THEN** aktualisiert die App Zahler und Vervollständigung, und Kacheln und Liste aktualisieren sich laufend

### Requirement: Projekt in der Kundenliste
Sind mehrere Projekte einbezogen, MUST jede Zeile der Kundenliste das Icon des Projekts zeigen (siehe revenuecat-connection), und die Liste MUST nach Projekt filterbar sein. Kacheln und Auswertungen MUST denselben Projektfilter berücksichtigen wie die Liste. Screenreader MUST den Projektnamen erhalten.

#### Scenario: Filter Projekt
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt = B wählt
- **THEN** zeigt die Liste nur Kunden von Projekt B, und Kacheln und Auswertungen beziehen sich nur auf Projekt B

#### Scenario: Projekt-Icon in der Kundenliste
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer die Kundenliste ansieht
- **THEN** zeigt jede Zeile das Icon ihres Projekts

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
