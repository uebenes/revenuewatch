## ADDED Requirements

### Requirement: Projekt-Icon in der Listenzeile
Sind mehrere Projekte einbezogen, MUST jede Zeile der Transaktionsliste zusätzlich das Icon ihres Projekts zeigen (siehe revenuecat-connection). Screenreader MUST den Projektnamen als Text erhalten.

#### Scenario: Projekt-Icon
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer die Liste ansieht
- **THEN** zeigt jede Zeile das Icon ihres Projekts, und ein Screenreader liest den Projektnamen vor

### Requirement: Abdeckung über mehrere Projekte
Sind mehrere Projekte einbezogen, MUST der Index nur dann als vollständig geprüft gelten, wenn jedes einbezogene Projekt vollständig geprüft ist. Die Fortschrittsanzeige MUST den Namen des gerade bearbeiteten Projekts nennen, und der Hinweis auf fehlende Audiences-Berechtigung MUST erscheinen, sobald er für ein einbezogenes Projekt gilt. Projekte ohne gültigen Key MUST als „Key ungültig“ bzw. historischer Stand genannt werden, nicht als in Prüfung.

#### Scenario: Ein Projekt noch nicht geprüft
- **GIVEN** Projekt A ist vollständig geprüft, Projekt B noch nicht
- **WHEN** der Nutzer die Transaktionen öffnet
- **THEN** gilt der Index nicht als vollständig geprüft, und der Bereich nennt Projekt B als noch in Prüfung

#### Scenario: Key eines Projekts ungültig
- **GIVEN** Projekt A ist vollständig geprüft, und der Key von Projekt B ist ungültig
- **WHEN** der Nutzer die Transaktionen öffnet
- **THEN** bleiben die gespeicherten Transaktionen von Projekt B sichtbar, und der Bereich nennt für Projekt B „Key ungültig – erneut verbinden“

### Requirement: Mehrere Projekte nacheinander synchronisieren
Die App MUST die Aktualisierung der Zahler für alle einbezogenen Projekte mit gültigem Key abschließen, bevor sie eine Vervollständigung beginnt. Die Vervollständigung MUST die Projekte nacheinander bearbeiten, beginnend mit dem Projekt, dessen letzter fehlerfreier Durchlauf am längsten zurückliegt bzw. nie stattfand. Checkpoints, Abdeckung und Audiences-Rückfall MUST je Projekt geführt werden.

#### Scenario: Pull-to-Refresh mit zwei Projekten
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer in den Transaktionen Pull-to-Refresh auslöst
- **THEN** aktualisiert die App zuerst die Zahler beider Projekte und durchläuft danach die Vervollständigung je Projekt

#### Scenario: Neu hinzugefügtes Projekt
- **GIVEN** Projekt A ist vollständig geprüft, Projekt B wurde gerade hinzugefügt
- **WHEN** die nächste Vervollständigung startet
- **THEN** beginnt sie mit Projekt B

#### Scenario: Unterbrechung im zweiten Projekt
- **WHEN** die Vervollständigung während Projekt B unterbrochen wird
- **THEN** setzt der nächste Lauf am Checkpoint von Projekt B fort, und der Stand von Projekt A bleibt unverändert

## MODIFIED Requirements

### Requirement: Lokaler deduplizierter Transaktionsindex
Die App MUST Transaktionen lesend über Kunden, Abos, Käufe und Events der einbezogenen Projekte abrufen und in einem lokalen Index speichern. Jede Transaktion MUST ihrem Projekt zugeordnet sein. Dedupliziert wird je Projekt nach Store und Transaktions-ID. Nur die Production-Umgebung MUST berücksichtigt werden; Familien- und Promotional-Zugänge MUST NOT als eigenständige Zahlung gelten.

#### Scenario: Doppelter Abruf
- **WHEN** dieselbe Transaktion bei zwei Sync-Läufen gefunden wird
- **THEN** enthält der Index sie genau einmal, mit dem neueren Stand

#### Scenario: Sandbox-Kauf
- **WHEN** ein Kauf aus der Sandbox-Umgebung stammt
- **THEN** wird er nicht in den Index aufgenommen

#### Scenario: Mehrere Projekte
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer die Transaktionen öffnet
- **THEN** zeigt die Liste die Transaktionen beider Projekte gemeinsam nach Kauftag, und jede ist ihrem Projekt zugeordnet

### Requirement: Abgleich mit der Echtzeit-Chart
Beim Abruf des Heute-Werts MUST die App für jedes einbezogene Projekt die Zahl der heutigen Transaktionen laut Echtzeit-Chart (Measure „Transactions“ der Umsatz-Chart, UTC-Tag) mit der Zahl der Transaktionen des Index für dasselbe Projekt und denselben Tag (jeder Status) vergleichen. Meldet die Chart mehr, MUST die App die Zahler dieses Projekts aktualisieren und für dieses Projekt einen Durchlauf der Vervollständigung auslösen, ohne die Übersicht zu blockieren. Für dasselbe Projekt und denselben UTC-Tag MUST ein weiterer Abgleich nur auslösen, wenn die Chart einen höheren Wert meldet als beim letzten Auslösen. Liefert die Chart keine Transaktionszahl, MUST für dieses Projekt kein Abgleich stattfinden.

#### Scenario: Fehlender Kauf von heute
- **GIVEN** die Echtzeit-Chart meldet heute 3 Transaktionen, der Index führt 2
- **WHEN** die Übersicht den Heute-Wert abruft
- **THEN** startet die App im Hintergrund Zahler-Aktualisierung und Vervollständigung

#### Scenario: Dauerhafte Differenz
- **GIVEN** der Abgleich hat für heute bei 3 Transaktionen ausgelöst, und der Index bleibt bei 2 (z. B. Käufe aus Stores, die der Index nicht führt)
- **WHEN** die Chart erneut 3 meldet
- **THEN** löst die App keinen weiteren Durchlauf aus; erst bei 4 wieder

#### Scenario: Differenz nur in einem Projekt
- **GIVEN** für Projekt A stimmen Chart und Index überein, für Projekt B meldet die Chart einen Kauf mehr
- **WHEN** die Übersicht den Heute-Wert abruft
- **THEN** löst die App Zahler-Aktualisierung und Vervollständigung nur für Projekt B aus

### Requirement: Gegenseitiger Ausschluss
Zu jedem Zeitpunkt MUST höchstens ein Transaktions-Sync laufen (Vordergrund und Hintergrund-Task eingeschlossen), auch wenn mehrere Projekte einbezogen sind.

#### Scenario: Pull-to-Refresh während der Vervollständigung
- **GIVEN** eine Vervollständigung läuft im Vordergrund
- **WHEN** der Nutzer Pull-to-Refresh auslöst
- **THEN** pausiert die Vervollständigung am nächsten Checkpoint, die Zahler werden aktualisiert, danach läuft die Vervollständigung weiter (siehe „Neue Käufer auf Anforderung finden“)

#### Scenario: Zwei Projekte
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Hintergrund-Task startet, während im Vordergrund die Vervollständigung von Projekt A läuft
- **THEN** startet der Hintergrund-Task keinen Sync für Projekt B

### Requirement: Filter und Suche
Die Liste MUST in einer horizontal scrollbaren Zeile filterbar sein nach Zeitraum (heute, die Zeiträume aus revenuecat-overview), Projekt (nur bei mehreren einbezogenen Projekten), Status, Ereignistyp, Store, Land, Produkt und einer Textsuche über Produkt-, Kunden- und Transaktionskennung. Aktive Filter MUST hervorgehoben sein. Summen MUST alle gefilterten Zeilen umfassen, nicht nur die geladenen.

#### Scenario: Filter Land
- **WHEN** der Nutzer Land = DE wählt
- **THEN** zeigt die Liste nur deutsche Transaktionen, und Tages- und Gesamtsummen beziehen sich auf alle deutschen Transaktionen des Zeitraums

#### Scenario: Filter Status
- **WHEN** der Nutzer Status = Erstattet wählt
- **THEN** zeigt die Liste nur erstattete Transaktionen

#### Scenario: Filter Produkt
- **WHEN** der Nutzer das Produkt „demo.annual“ wählt
- **THEN** zeigt die Liste nur Transaktionen dieses Produkts, und die Auswahl bietet nur Produkte an, die im Index vorkommen

#### Scenario: Filter Projekt
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt = B wählt
- **THEN** zeigt die Liste nur Transaktionen von Projekt B, Tages- und Gesamtsummen beziehen sich nur auf Projekt B, und die Produktauswahl bietet nur Produkte von Projekt B an

### Requirement: Transaktionsdetails
Die Detailansicht MUST technische Kennungen, das Projekt mit Name und Icon, Kauf- und Ablaufzeitpunkt, Ereignistyp, die gelieferten Finanzkomponenten in Originalwährung (Brutto, Steuer, Provision, Proceeds), separat das Netto-Modell, den aktuellen Abo-Zustand und den Indexstand zeigen. Ist der Kunde im Kundenbestand, MUST sie einen Eintrag „Kunde“ zeigen, der das Kundendetail öffnet. E-Mail-Adressen und Subscriber-Attribute MUST NOT angezeigt werden.

#### Scenario: Details öffnen
- **WHEN** der Nutzer eine Transaktion antippt
- **THEN** zeigt die App die Originalkomponenten und getrennt davon das Netto-Modell

#### Scenario: Vom Kauf zum Kunden
- **GIVEN** der Kunde der Transaktion ist im Kundenbestand
- **WHEN** der Nutzer in den Transaktionsdetails „Kunde“ antippt
- **THEN** öffnet sich das Kundendetail dieses Kunden

#### Scenario: Projekt in den Details
- **WHEN** der Nutzer eine Transaktion von Projekt B öffnet
- **THEN** nennt die Detailansicht Projekt B mit Name und Icon

