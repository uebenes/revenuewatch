## ADDED Requirements

### Requirement: Mehrere Projekte mit je einem Key
Die App MUST mehrere RevenueCat-Projekte gleichzeitig verbinden können, jedes mit einem eigenen Secret-Key. Jedes verbundene Projekt ist ein einbezogenes Projekt, auch wenn sein Key ungültig ist oder entfernt wurde. Nach dem Speichern eines Keys und in den Einstellungen MUST die App anbieten, ein weiteres Projekt hinzuzufügen; das Hinzufügen MUST NOT Keys oder Daten anderer Projekte verändern.

#### Scenario: Zweites Projekt hinzufügen
- **GIVEN** Projekt A ist verbunden
- **WHEN** der Nutzer einen gültigen Key von Projekt B speichert
- **THEN** sind beide Projekte einbezogen, die Daten von Projekt A bleiben unverändert, und die Summen enthalten Projekt B ab dem nächsten Abruf

#### Scenario: Weiteres Projekt im Onboarding
- **WHEN** der Nutzer im Onboarding den Key des ersten Projekts gespeichert hat
- **THEN** sieht er Name und Icon des Projekts und kann ein weiteres Projekt hinzufügen oder fortfahren

### Requirement: Key einem Projekt zuordnen
Die Zuordnung eines Keys MUST über die Projekt-ID erfolgen, nicht über Namen. Sieht ein Key mehrere Projekte, MUST der Nutzer genau eines davon für diesen Key wählen.

#### Scenario: Key mit Zugriff auf mehrere Projekte
- **WHEN** die Projektliste eines Keys zwei Projekte enthält
- **THEN** zeigt die App eine Auswahl und verbindet nur das gewählte Projekt mit diesem Key

### Requirement: Key eines Projekts ersetzen
Die App MUST je Projekt anbieten, dessen Key zu ersetzen. Gehört der neue Key zum selben Projekt, MUST die App nur den Key ersetzen und alle Daten behalten. Gehört er nicht zu diesem Projekt, MUST sie nichts speichern und das erklären. Gibt der Nutzer beim Hinzufügen den Key eines bereits verbundenen Projekts ein, MUST die App dessen Key ersetzen und kein zweites Projekt anlegen.

#### Scenario: Neuer Key für dasselbe Projekt
- **WHEN** der Nutzer für Projekt A einen anderen Key desselben Projekts speichert
- **THEN** verwendet die App ab sofort den neuen Key, und Cache, Transaktionsindex und Kundenbestand von Projekt A bleiben erhalten

#### Scenario: Key eines anderen Projekts beim Ersetzen
- **WHEN** der Nutzer bei Projekt A „Key ersetzen“ wählt und einen Key von Projekt B eingibt
- **THEN** speichert die App nichts und erklärt, dass der Key zu einem anderen Projekt gehört

#### Scenario: Bereits verbundenes Projekt hinzufügen
- **GIVEN** Projekt A ist verbunden
- **WHEN** der Nutzer über „Projekt hinzufügen“ einen neuen Key von Projekt A speichert
- **THEN** ersetzt die App den Key von Projekt A, und die Projektliste enthält Projekt A weiterhin einmal

### Requirement: Projekt entfernen
Die Einstellungen MUST je Projekt „Entfernen“ anbieten. Nach Bestätigung MUST die App Key, Icon, Cache, Transaktionsindex und Kundenbestand nur dieses Projekts löschen. Ist es das letzte Projekt, gilt „Verbindung trennen“. Daten verschiedener Projekte MUST nie vermischt werden.

#### Scenario: Eines von drei Projekten entfernen
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer eines entfernt und bestätigt
- **THEN** sind nur dessen Key und Daten gelöscht, und die Summen enthalten es nicht mehr

#### Scenario: Letztes Projekt entfernen
- **GIVEN** nur ein Projekt ist einbezogen
- **WHEN** der Nutzer es entfernen will
- **THEN** fragt die App wie bei „RevenueCat trennen“, ob die Daten gelöscht oder behalten werden sollen

### Requirement: Verbindungsstatus je Projekt
Die App MUST den Verbindungsstatus je Projekt führen. Lehnt RevenueCat den Key eines Projekts ab oder liefert die Projektliste des Keys das Projekt nicht mehr, MUST die App das Projekt mit „Key ungültig – erneut verbinden“ kennzeichnen und „Key ersetzen“ anbieten. Seine gespeicherten Daten MUST erhalten bleiben und in Summen als veraltet mit Nennung des Projekts gekennzeichnet sein. Andere Projekte MUST davon unberührt bleiben.

#### Scenario: Ein Key wird widerrufen
- **GIVEN** die Projekte A und B sind einbezogen
- **WHEN** RevenueCat den Key von Projekt B mit HTTP 401 ablehnt
- **THEN** ruft die App nur für Projekt A weiter ab und nennt Projekt B im Bereich RevenueCat und in den Einstellungen als „Key ungültig – erneut verbinden“

#### Scenario: Key danach ersetzt
- **GIVEN** der Key von Projekt B ist ungültig
- **WHEN** der Nutzer einen neuen Key von Projekt B speichert
- **THEN** ruft die App Projekt B wieder ab, ohne dessen Transaktionshistorie neu aufzubauen

### Requirement: Abrufe nur mit dem Key des Projekts
Jeder RevenueCat-Abruf außer der Projektliste MUST auf ein einbezogenes Projekt beschränkt sein und dessen Key verwenden. Eine Anfrage oder ein Paginierungslink, der auf ein anderes Projekt zeigt, MUST NOT ausgeführt werden.

#### Scenario: Abruf für ein anderes Projekt
- **WHEN** eine Anfrage oder ein Paginierungslink im Abruf von Projekt A auf ein anderes Projekt zeigt
- **THEN** wird die Anfrage nicht ausgeführt, auch wenn das andere Projekt einbezogen ist

### Requirement: Projektname und Icon aktualisieren
Die App MUST Name und Icon-URL jedes Projekts bei der Aktualisierung der RevenueCat-Daten höchstens einmal täglich mit dem Key des Projekts neu abrufen und Änderungen übernehmen.

#### Scenario: Projekt umbenannt
- **WHEN** ein einbezogenes Projekt in RevenueCat umbenannt wurde
- **THEN** zeigt die App nach dem nächsten Abruf der Projektdaten den neuen Namen

### Requirement: Reihenfolge der Projekte
Die App MUST Projekte überall, wo sie aufgelistet oder als „erstes einbezogenes Projekt“ gewählt werden, alphabetisch nach Name ohne Unterscheidung von Groß- und Kleinschreibung ordnen; bei gleichem Namen entscheidet die Projekt-ID.

#### Scenario: Erstes einbezogenes Projekt
- **GIVEN** die Projekte „zeta“, „Alpha“ und „beta“ sind einbezogen
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** ist „Alpha“ gewählt, und der Projektfilter listet „Alpha“, „beta“, „zeta“

### Requirement: Verbindungsanzeige mit mehreren Projekten
Onboarding, Einstellungen und Verbindungsdetails MUST bei genau einem einbezogenen Projekt dessen Namen und bei mehreren die Zahl der einbezogenen Projekte zeigen. Die Verbindungsdetails MUST zusätzlich alle einbezogenen Projekte mit Icon, Name, maskiertem Key und Status auflisten.

#### Scenario: Drei Projekte verbunden
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer die Einstellungen öffnet
- **THEN** zeigt der Eintrag RevenueCat „3 Projekte“, und die Verbindungsdetails listen alle drei mit Icon und Name

#### Scenario: Ein Projekt verbunden
- **WHEN** genau ein Projekt einbezogen ist und der Nutzer im Onboarding RevenueCat verbunden hat
- **THEN** zeigt das Onboarding „Verbunden mit“ und den Projektnamen

### Requirement: Projekt-Icons
Die App MUST für jedes Projekt das von RevenueCat gelieferte Icon anzeigen und lokal speichern, damit es offline verfügbar ist. Liefert RevenueCat kein Icon oder kann es nicht geladen werden, MUST die App einen Platzhalter mit den Initialen des Projektnamens auf einer aus der Projekt-ID abgeleiteten, festen Farbe zeigen. Screenreader MUST den Projektnamen erhalten.

#### Scenario: Projekt ohne Icon
- **WHEN** RevenueCat für ein Projekt kein Icon liefert
- **THEN** zeigt die App die Initialen des Projektnamens auf einer festen Farbe

#### Scenario: Offline
- **GIVEN** das Icon eines Projekts wurde einmal geladen
- **WHEN** die App ohne Netzwerk geöffnet wird
- **THEN** zeigt sie das gespeicherte Icon

### Requirement: Projektkennzeichnung nur bei mehreren Projekten
Projekt-Icons in Listenzeilen und Projektfilter MUST nur erscheinen, wenn mehr als ein Projekt einbezogen ist. Mit genau einem einbezogenen Projekt MUST die Darstellung ohne Projektkennzeichnung bleiben.

#### Scenario: Ein Projekt einbezogen
- **WHEN** genau ein Projekt einbezogen ist
- **THEN** zeigen Transaktionen, Kunden und Detailseiten weder Projekt-Icons noch einen Projektfilter

## MODIFIED Requirements

### Requirement: Key eingeben mit Anleitung
Die App MUST die Eingabe eines RevenueCat-Secret-API-Keys (v2) per Texteingabe oder Einfügen anbieten und dazu eine lokalisierte Anleitung zeigen, die empfiehlt, einen eigenen Key nur mit Leserechten (Charts/Metrics, Kundeninformationen, Audiences, Projektkonfiguration) anzulegen. Die Anleitung MUST erklären, dass ein Key zu einem Projekt gehört und weitere Projekte mit je einem eigenen Key hinzugefügt werden.

#### Scenario: Anleitung anzeigen
- **WHEN** der Nutzer „RevenueCat verbinden“ öffnet
- **THEN** sieht er das Eingabefeld und die Anleitung zum Anlegen eines Read-only-Keys, die auch die Leseberechtigung für Audiences und den Hinweis „ein Key je Projekt“ nennt

### Requirement: Key prüfen vor dem Speichern
Die App MUST einen eingegebenen Key vor dem Speichern durch einen lesenden Abruf der zugänglichen Projekte prüfen und ihn nur bei Erfolg speichern. Offensichtlich falsche Formate (z. B. öffentliche SDK-Keys oder Developer-Keys) MUST mit einer erklärenden Meldung abgelehnt werden.

#### Scenario: Gültiger Key
- **WHEN** der Nutzer einen gültigen Secret-Key eingibt
- **THEN** ruft die App das Projekt des Keys ab, speichert den Key sicher und zeigt das Projekt mit Name und Icon an

#### Scenario: Ungültiger Key
- **WHEN** RevenueCat den Key mit HTTP 401 ablehnt
- **THEN** speichert die App nichts und zeigt „Key ungültig oder ohne Berechtigung“

#### Scenario: Öffentlicher SDK-Key
- **WHEN** der Nutzer einen öffentlichen SDK-Key (z. B. mit Präfix „appl_“ oder „goog_“) eingibt
- **THEN** weist die App ihn ab und erklärt, dass ein Secret-Key (v2) benötigt wird

#### Scenario: Developer-Key
- **WHEN** der Nutzer einen Developer-Key mit Präfix „dk_“ eingibt
- **THEN** weist die App ihn ab und erklärt, dass je Projekt ein Secret-Key (v2) benötigt wird

#### Scenario: Key ohne Projekte
- **WHEN** die Projektliste des Keys leer ist
- **THEN** speichert die App nichts und erklärt, dass der Key auf kein Projekt Zugriff hat

### Requirement: Verbindung trennen
Die App MUST in den Einstellungen „RevenueCat trennen“ anbieten. Nach Bestätigung MUST sie die Keys aller Projekte löschen, keine weiteren RevenueCat-Abrufe ausführen und den Nutzer entscheiden lassen, ob gecachte RevenueCat-Daten und der Transaktionsindex aller Projekte gelöscht oder als historischer Stand behalten werden. Verbindet der Nutzer danach ein behaltenes Projekt erneut, MUST dessen Datenstand weiterverwendet werden; behaltene Projekte ohne Key bleiben historisch.

#### Scenario: Trennen mit Löschen
- **WHEN** der Nutzer trennt und „Daten löschen“ wählt
- **THEN** sind alle Keys, der RevenueCat-Cache und der Transaktionsindex aller Projekte entfernt

#### Scenario: Trennen mit Behalten
- **WHEN** der Nutzer trennt und „Daten behalten“ wählt
- **THEN** sind alle Keys entfernt, die Daten bleiben sichtbar und sind als „getrennt – historischer Stand“ gekennzeichnet

#### Scenario: Eines von zwei behaltenen Projekten erneut verbinden
- **GIVEN** die Projekte A und B wurden mit „Daten behalten“ getrennt
- **WHEN** der Nutzer einen Key von Projekt A speichert
- **THEN** ruft die App Projekt A wieder ab, und Projekt B bleibt als historischer Stand gekennzeichnet, mit den Aktionen „Key eingeben“ und „Entfernen“

### Requirement: Hinweis auf fehlende Audiences-Berechtigung
Beim Speichern eines Keys MUST die App lesend prüfen, ob er die Audience-Abfrage für sein Projekt erlaubt. Fehlt die Berechtigung, MUST sie den Key trotzdem speichern und einen Hinweis zeigen, dass die Vervollständigung der Transaktionen mit Audiences-Leserechten deutlich schneller ist. Die Einstellungen MUST denselben Hinweis zeigen, solange die Berechtigung für ein einbezogenes Projekt fehlt, bei mehreren Projekten mit Nennung der betroffenen Projekte.

#### Scenario: Key ohne Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key speichert, dessen Audience-Abfrage mit HTTP 403 beantwortet wird
- **THEN** speichert die App den Key, zeigt den Projektnamen und den Hinweis auf die fehlende Audiences-Berechtigung

#### Scenario: Key mit Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key mit Audiences-Leserechten speichert
- **THEN** zeigt die App keinen Hinweis

#### Scenario: Berechtigung fehlt nur in einem Projekt
- **GIVEN** der Key von Projekt A erlaubt die Audience-Abfrage, der Key von Projekt B nicht
- **WHEN** der Nutzer die Einstellungen öffnet
- **THEN** nennt der Hinweis nur Projekt B

## REMOVED Requirements

### Requirement: Genau ein Projekt
**Reason**: Die App wertet mehrere Projekte gemeinsam aus, jedes mit eigenem Key.
**Migration**: Ersetzt durch „Mehrere Projekte mit je einem Key“ und „Abrufe nur mit dem Key des Projekts“. Bei bestehenden Installationen bleiben das bisherige Projekt, sein Key und seine Daten als erstes Projekt verbunden.

### Requirement: Projektwechsel
**Reason**: Ein Key eines anderen Projekts fügt dieses hinzu, statt das bisherige zu ersetzen.
**Migration**: Ersetzt durch „Mehrere Projekte mit je einem Key“, „Key eines Projekts ersetzen“ und „Projekt entfernen“. Wer das bisherige Projekt nicht mehr sehen will, entfernt es.
