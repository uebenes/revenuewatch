# revenuecat-transactions Specification

## Purpose

Bietet eine Liste einzelner RevenueCat-Zahlungen auf Basis eines lokalen, deduplizierten Index, weil die öffentliche RevenueCat-API v2 keinen globalen Transaktionsfeed bereitstellt. Online ist der Abruf die maßgebliche Quelle; der Index dient als Zwischenspeicher und für den Offline-Betrieb.

## Requirements

### Requirement: Lokaler deduplizierter Transaktionsindex
Die App MUST Transaktionen lesend über Kunden, Abos, Käufe und Events des verbundenen Projekts abrufen und in einem lokalen Index speichern. Dedupliziert wird nach Store und Transaktions-ID. Nur die Production-Umgebung MUST berücksichtigt werden; Familien- und Promotional-Zugänge MUST NOT als eigenständige Zahlung gelten.

#### Scenario: Doppelter Abruf
- **WHEN** dieselbe Transaktion bei zwei Sync-Läufen gefunden wird
- **THEN** enthält der Index sie genau einmal, mit dem neueren Stand

#### Scenario: Sandbox-Kauf
- **WHEN** ein Kauf aus der Sandbox-Umgebung stammt
- **THEN** wird er nicht in den Index aufgenommen

### Requirement: Einmalkäufe erfassen
Die App MUST neben Abo-Transaktionen auch Einmalkäufe (nicht verbrauchbare und verbrauchbare In-App-Käufe) jedes Kunden abrufen und als Typ „Einmalkauf“ in den Index aufnehmen, auch bei Kunden ohne Abo. Ein Kunde mit Einmalkauf MUST als zahlender Kunde gelten.

#### Scenario: Nur Einmalkauf
- **GIVEN** ein Kunde hat nur „Werbung entfernen“ gekauft und kein Abo
- **WHEN** die Vervollständigung diesen Kunden prüft
- **THEN** erscheint der Kauf als Einmalkauf in der Liste, und der Kunde wird bei späteren Aktualisierungen der Zahler berücksichtigt

#### Scenario: Details eines Einmalkaufs
- **WHEN** der Nutzer einen Einmalkauf öffnet
- **THEN** zeigt die Detailansicht keine Abo-ID, keinen Ablauf und keinen Abo-Zustand

### Requirement: Schnelle Aktualisierung der Zahler
Beim Öffnen der Unteransicht Transaktionen MUST die App sofort den vorhandenen Index zeigen und, wenn die letzte Aktualisierung älter als 15 Minuten ist, die bekannten zahlenden Kunden aktualisieren, neueste Käufe zuerst, ohne vorher die vollständige Kundenliste abzurufen. Neue Transaktionen MUST bereits während des Laufs in der Liste erscheinen. Pull-to-Refresh MUST diese Aktualisierung unabhängig vom Alter auslösen. Zahler ohne Kauf seit mehr als 400 Tagen MAY übersprungen werden.

#### Scenario: Öffnen mit altem Index
- **GIVEN** die letzte Aktualisierung ist zwei Stunden her
- **WHEN** der Nutzer im Bereich RevenueCat die Unteransicht Transaktionen öffnet
- **THEN** zeigt die App den vorhandenen Index, aktualisiert die bekannten Zahler mit Fortschrittsanzeige und ergänzt die Liste laufend

#### Scenario: Großes Projekt
- **GIVEN** ein Projekt mit 20.000 Kunden, von denen 1 % gekauft hat
- **WHEN** der Nutzer die Unteransicht öffnet
- **THEN** sind die ersten aktuellen Transaktionen nach wenigen Sekunden sichtbar, ohne dass alle Kunden geprüft werden müssen

### Requirement: Vervollständigung im Hintergrund
Die App MUST neue zahlende Kunden über eine Vervollständigung finden, die die Kundenliste seitenweise abruft und die Kunden jeder Seite sofort prüft. Sie MUST ohne Nutzeraktion laufen: im Vordergrund nach der Aktualisierung der Zahler, ohne die Bedienung zu blockieren, und im Hintergrund-Task innerhalb dessen Zeitbudget. Sie MUST nach jedem Block einen Checkpoint speichern und nach Unterbrechung (App im Hintergrund, Frist, Netzwerkfehler) dort fortsetzen.

#### Scenario: Unterbrechung
- **WHEN** die App während einer Vervollständigung in den Hintergrund wechselt
- **THEN** pausiert die Vervollständigung am nächsten Checkpoint und wird vom Hintergrund-Task bzw. beim nächsten Öffnen ab dort fortgesetzt

#### Scenario: Index während der Vervollständigung
- **GIVEN** eine Vervollständigung läuft
- **THEN** bleibt der Index lesbar und wächst laufend, und erst ein fehlerfrei abgeschlossener Durchlauf setzt die Abdeckungsangabe „vollständig geprüft“

### Requirement: Neue Käufer auf Anforderung finden
Pull-to-Refresh in den Transaktionen MUST zusätzlich zu den Zahlern einen Durchlauf der Vervollständigung auslösen, unabhängig vom Intervall der automatischen Durchläufe. Ist ein vor der Anforderung begonnener Durchlauf offen, MUST die App ihn zu Ende führen und, wenn er fehlerfrei war, sofort einen inkrementellen Durchlauf anschließen. Wird der angeforderte Durchlauf unterbrochen, MUST die Anforderung für den nächsten Lauf bestehen bleiben.

#### Scenario: Erstkauf eines bisher nicht zahlenden Kunden
- **GIVEN** ein vollständiger Durchlauf ist vor zehn Minuten abgeschlossen, und ein Kunde ohne bisherigen Kauf kauft jetzt
- **WHEN** der Nutzer in den Transaktionen Pull-to-Refresh auslöst
- **THEN** aktualisiert die App die Zahler, durchläuft die Vervollständigung und zeigt den Kauf danach in der Liste

#### Scenario: Angefangener Durchlauf hat den Käufer schon passiert
- **GIVEN** ein Durchlauf ist unterbrochen und hat die Seite des neuen Käufers bereits abgearbeitet
- **WHEN** der Nutzer Pull-to-Refresh auslöst
- **THEN** führt die App den Durchlauf zu Ende und schließt einen inkrementellen Durchlauf an, der den Käufer findet

### Requirement: Abgleich mit der Echtzeit-Chart
Beim Abruf des Heute-Werts MUST die App die Zahl der heutigen Transaktionen laut Echtzeit-Chart (Measure „Transactions“ der Umsatz-Chart, UTC-Tag) mit der Zahl der Transaktionen des Index für denselben Tag (jeder Status) vergleichen. Meldet die Chart mehr, MUST die App die Zahler aktualisieren und einen Durchlauf der Vervollständigung auslösen, ohne die Übersicht zu blockieren. Für denselben UTC-Tag MUST ein weiterer Abgleich nur auslösen, wenn die Chart einen höheren Wert meldet als beim letzten Auslösen. Liefert die Chart keine Transaktionszahl, MUST kein Abgleich stattfinden.

#### Scenario: Fehlender Kauf von heute
- **GIVEN** die Echtzeit-Chart meldet heute 3 Transaktionen, der Index führt 2
- **WHEN** die Übersicht den Heute-Wert abruft
- **THEN** startet die App im Hintergrund Zahler-Aktualisierung und Vervollständigung

#### Scenario: Dauerhafte Differenz
- **GIVEN** der Abgleich hat für heute bei 3 Transaktionen ausgelöst, und der Index bleibt bei 2 (z. B. Käufe aus Stores, die der Index nicht führt)
- **WHEN** die Chart erneut 3 meldet
- **THEN** löst die App keinen weiteren Durchlauf aus; erst bei 4 wieder

### Requirement: Inkrementelle Folgedurchläufe
Nach einem fehlerfreien Durchlauf MUST weitere Durchläufe nur Kunden prüfen, die seit dessen Start aktiv waren (`last_seen_at` bzw. `first_seen_at`, mit einem Tag Sicherheitsabstand). Spätestens nach 30 Tagen MUST wieder ein Durchlauf über alle Kunden erfolgen.

#### Scenario: Folgedurchlauf
- **GIVEN** ein vollständiger Durchlauf ist abgeschlossen
- **WHEN** eine Stunde später der nächste Durchlauf startet
- **THEN** prüft er nur Kunden, die seit dem Start des vorigen Durchlaufs aktiv waren

### Requirement: Gegenseitiger Ausschluss
Zu jedem Zeitpunkt MUST höchstens ein Transaktions-Sync laufen (Vordergrund und Hintergrund-Task eingeschlossen).

#### Scenario: Pull-to-Refresh während der Vervollständigung
- **GIVEN** eine Vervollständigung läuft im Vordergrund
- **WHEN** der Nutzer Pull-to-Refresh auslöst
- **THEN** pausiert die Vervollständigung am nächsten Checkpoint, die Zahler werden aktualisiert, danach läuft die Vervollständigung weiter (siehe „Neue Käufer auf Anforderung finden“)

### Requirement: Liste nach Kauftag
Die Liste MUST Transaktionen nach UTC-Kauftag gruppiert und mit den neuesten zuerst zeigen. Der heutige Tag MUST eingeschlossen sein. Jeder Tag zeigt Anzahl und Summe der gefilterten Zahlungen.

#### Scenario: Gruppierung
- **WHEN** der Nutzer die Liste öffnet
- **THEN** sieht er Tagesgruppen, beginnend mit heute, mit Anzahl und Summe je Tag

### Requirement: Listenzeile
Jede Zeile MUST Produkt, Betrag in Originalwährung, Store mit Plattform-Symbol (Apple/iOS, Android; bei unbekanntem Store neutral), Land als Flagge, Ereignistyp, Zahlungsstatus und den Kaufzeitpunkt relativ zur aktuellen Zeit (z. B. „vor 5 Min“, „vor 3 Std“, „vor 2 Tagen“) zeigen. Erstattete Beträge MUST durchgestrichen sein. Screenreader MUST Land und Status als Text erhalten.

#### Scenario: Unbekannter Store
- **WHEN** der Store einer Transaktion nicht als Apple oder Google erkannt wird
- **THEN** zeigt die Zeile ein neutrales Symbol und den gelieferten Store-Namen, ohne eine Plattform zu vermuten

#### Scenario: Erstattung
- **WHEN** eine Transaktion erstattet wurde
- **THEN** ist ihr Betrag durchgestrichen, und ein Screenreader liest „Erstattet“ vor

#### Scenario: Relativer Zeitpunkt
- **WHEN** ein Kauf vor 40 Minuten stattfand
- **THEN** zeigt die Zeile „vor 40 Min“, und die Detailansicht zeigt Datum und Uhrzeit

### Requirement: Ereignis-Kennzeichnung
Ereignistypen MUST farbig, mit Symbol und mit Textlabel gekennzeichnet sein: Verlängerung grün, Erstkauf blau, Einmalkauf türkis, Produktwechsel pink, Erstattung rot, unbekannt grau. Ereignisfarben MUST sich von den Quellfarben Violett und Amber unterscheiden. Ein Typ MUST nur bei explizitem Event-Match zugeordnet werden; Ausnahme sind Einmalkäufe aus dem Kauf-Endpunkt, deren Typ durch die Quelle eindeutig ist.

#### Scenario: Kein passendes Event
- **WHEN** für eine Transaktion kein eindeutig zugeordnetes Event existiert
- **THEN** zeigt die Zeile „Unbekannt“ in Grau mit Fragezeichen-Symbol statt eines vermuteten Typs

### Requirement: Filter und Suche
Die Liste MUST in einer horizontal scrollbaren Zeile filterbar sein nach Zeitraum (heute, die Zeiträume aus revenuecat-overview), Status, Ereignistyp, Store, Land, Produkt und einer Textsuche über Produkt-, Kunden- und Transaktionskennung. Aktive Filter MUST hervorgehoben sein. Summen MUST alle gefilterten Zeilen umfassen, nicht nur die geladenen.

#### Scenario: Filter Land
- **WHEN** der Nutzer Land = DE wählt
- **THEN** zeigt die Liste nur deutsche Transaktionen, und Tages- und Gesamtsummen beziehen sich auf alle deutschen Transaktionen des Zeitraums

#### Scenario: Filter Status
- **WHEN** der Nutzer Status = Erstattet wählt
- **THEN** zeigt die Liste nur erstattete Transaktionen

#### Scenario: Filter Produkt
- **WHEN** der Nutzer das Produkt „demo.annual“ wählt
- **THEN** zeigt die Liste nur Transaktionen dieses Produkts, und die Auswahl bietet nur Produkte an, die im Index vorkommen

### Requirement: Währungen nicht umrechnen
Beträge MUST in Originalwährung angezeigt werden. Summen in der Berichtswährung MUST nur Beträge enthalten, für die der Anbieter einen expliziten Betrag in der Berichtswährung geliefert hat; andere Währungen MUST separat ausgewiesen werden. Eine Umrechnung mit aktuellen Wechselkursen ist verboten.

#### Scenario: Einmalkauf ohne Event
- **GIVEN** zu einem Einmalkauf liefert RevenueCat kein Event mit Kaufwährung, nur `revenue_in_usd`
- **THEN** zeigt die App den USD-Betrag als USD an, und er zählt nur bei Berichtswährung USD zur Summe

#### Scenario: USD-Kauf
- **WHEN** eine Transaktion nur in USD ohne EUR-Betrag vorliegt
- **THEN** zählt sie nicht zur EUR-Summe, sondern erscheint als „+ 9,99 USD“

### Requirement: Transaktionsdetails
Die Detailansicht MUST technische Kennungen, Kauf- und Ablaufzeitpunkt, Ereignistyp, die gelieferten Finanzkomponenten in Originalwährung (Brutto, Steuer, Provision, Proceeds), separat das Netto-Modell, den aktuellen Abo-Zustand und den Indexstand zeigen. E-Mail-Adressen und Subscriber-Attribute MUST NOT angezeigt werden.

#### Scenario: Details öffnen
- **WHEN** der Nutzer eine Transaktion antippt
- **THEN** zeigt die App die Originalkomponenten und getrennt davon das Netto-Modell

### Requirement: Abdeckung offenlegen
Der Bereich MUST den Stand der letzten Aktualisierung zeigen, den Fortschritt einer laufenden oder pausierten Vervollständigung (geprüfte Kunden) und ob der Index als vollständig geprüft gilt.

#### Scenario: Noch kein vollständiger Durchlauf
- **WHEN** noch nie eine Vervollständigung abgeschlossen wurde
- **THEN** zeigt der Bereich „Historie noch nicht vollständig geprüft – wird im Hintergrund ergänzt“ bzw. während des Laufs die Zahl der geprüften Kunden

### Requirement: Zahler-Aktualisierung für die Heute-Karte
Beim Öffnen der Übersicht oder der RevenueCat-Übersicht MUST die App die bekannten zahlenden Kunden wie beim Öffnen der Transaktionen aktualisieren, wenn die letzte Aktualisierung älter als 15 Minuten ist, damit das Heute-Delta (siehe period-comparison) aktuell ist. Es gilt „Gegenseitiger Ausschluss“.

#### Scenario: Übersicht mit altem Index
- **GIVEN** die letzte Aktualisierung der Zahler ist eine Stunde her
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** aktualisiert die App die Zahler im Hintergrund und zeigt danach das Heute-Delta
