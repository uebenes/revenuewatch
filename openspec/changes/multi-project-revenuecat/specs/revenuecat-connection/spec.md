## ADDED Requirements

### Requirement: Reihenfolge der Projekte
Die App MUST Projekte überall, wo sie aufgelistet oder als „erstes einbezogenes Projekt“ gewählt werden, alphabetisch nach Name ohne Unterscheidung von Groß- und Kleinschreibung ordnen; bei gleichem Namen entscheidet die Projekt-ID.

#### Scenario: Erstes einbezogenes Projekt
- **GIVEN** die Projekte „zeta“, „Alpha“ und „beta“ sind einbezogen
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** ist „Alpha“ gewählt, und die Projektauswahl listet „Alpha“, „beta“, „zeta“

### Requirement: Verbindungsanzeige mit mehreren Projekten
Onboarding, Einstellungen und Verbindungsdetails MUST bei genau einem einbezogenen Projekt dessen Namen und bei mehreren die Zahl der einbezogenen Projekte zeigen. Die Verbindungsdetails MUST zusätzlich alle einbezogenen Projekte mit Icon und Name auflisten.

#### Scenario: Drei Projekte verbunden
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer die Einstellungen öffnet
- **THEN** zeigt der Eintrag RevenueCat „3 Projekte“, und die Verbindungsdetails listen alle drei mit Icon und Name

#### Scenario: Ein Projekt verbunden
- **WHEN** genau ein Projekt einbezogen ist und der Nutzer im Onboarding RevenueCat verbunden hat
- **THEN** zeigt das Onboarding „Verbunden mit“ und den Projektnamen

### Requirement: Auswahl der einbezogenen Projekte
Nach erfolgreicher Prüfung des Keys MUST die App alle zugänglichen Projekte mit Name und Icon auflisten und den Nutzer die einzubeziehenden Projekte wählen lassen, standardmäßig alle. Mindestens ein Projekt MUST gewählt sein. Die Zuordnung MUST über die Projekt-ID erfolgen, nicht über Namen. Die Auswahl MUST in den Einstellungen jederzeit änderbar sein.

#### Scenario: Key mit drei Projekten
- **WHEN** der Nutzer einen gültigen Key speichert, der Zugriff auf drei Projekte hat
- **THEN** zeigt die App alle drei Projekte mit Name und Icon, alle sind ausgewählt

#### Scenario: Key mit einem Projekt
- **WHEN** der Key Zugriff auf genau ein Projekt hat
- **THEN** bezieht die App dieses Projekt ein, ohne eine Auswahl zu verlangen

#### Scenario: Alle Projekte abwählen
- **WHEN** der Nutzer in der Auswahl alle Projekte abwählt
- **THEN** kann er die Auswahl nicht bestätigen und sieht den Hinweis, dass mindestens ein Projekt nötig ist

#### Scenario: Projekt nachträglich einbeziehen
- **GIVEN** von drei Projekten sind zwei einbezogen
- **WHEN** der Nutzer in den Einstellungen das dritte Projekt hinzunimmt
- **THEN** lädt die App dessen Daten, und alle Summen enthalten es ab dem nächsten Abruf

### Requirement: Abrufe nur für einbezogene Projekte
Alle RevenueCat-Abrufe außer der Projektliste MUST auf die einbezogenen Projekte beschränkt sein. Eine Anfrage oder ein Paginierungslink, der auf ein anderes Projekt zeigt, MUST NOT ausgeführt werden.

#### Scenario: Abruf außerhalb der Auswahl
- **WHEN** eine Anfrage oder ein Paginierungslink auf ein Projekt zeigt, das nicht einbezogen ist
- **THEN** wird die Anfrage nicht ausgeführt

### Requirement: Neue Projekte im Konto
Die App MUST die Projektliste bei jeder Aktualisierung der RevenueCat-Daten höchstens einmal täglich neu abrufen. Ein neu zugängliches Projekt MUST NOT automatisch einbezogen werden. Die Einstellungen MUST darauf hinweisen und das Einbeziehen anbieten. Name und Icon bekannter Projekte MUST dabei aktualisiert werden.

#### Scenario: Neues Projekt angelegt
- **GIVEN** der Nutzer hat in RevenueCat ein viertes Projekt angelegt
- **WHEN** die App die Projektliste neu abruft
- **THEN** bleiben die Summen unverändert, und die Einstellungen zeigen „1 neues Projekt verfügbar“ mit der Möglichkeit, es einzubeziehen

#### Scenario: Projekt umbenannt
- **WHEN** ein einbezogenes Projekt in RevenueCat umbenannt wurde
- **THEN** zeigt die App nach dem nächsten Abruf der Projektliste den neuen Namen

### Requirement: Projekt nicht mehr zugänglich
Liefert die Projektliste ein einbezogenes Projekt nicht mehr, MUST die App keine weiteren Abrufe für dieses Projekt ausführen, es in den Einstellungen als „nicht mehr zugänglich“ kennzeichnen und dem Nutzer anbieten, es samt seinen Daten zu entfernen. Bis dahin MUST seine Daten als historischer Stand gekennzeichnet bleiben.

#### Scenario: Projekt in RevenueCat gelöscht
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** die Projektliste eines davon nicht mehr enthält
- **THEN** ruft die App für dieses Projekt nichts mehr ab und kennzeichnet es in den Einstellungen als „nicht mehr zugänglich“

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

### Requirement: Key prüfen vor dem Speichern
Die App MUST einen eingegebenen Key vor dem Speichern durch einen lesenden Abruf der zugänglichen Projekte prüfen und ihn nur bei Erfolg speichern. Offensichtlich falsche Formate (z. B. öffentliche SDK-Keys) MUST mit einer erklärenden Meldung abgelehnt werden.

#### Scenario: Gültiger Key
- **WHEN** der Nutzer einen gültigen Secret-Key eingibt
- **THEN** ruft die App die Projekte ab, speichert den Key sicher und zeigt die zugänglichen Projekte mit Name und Icon an

#### Scenario: Ungültiger Key
- **WHEN** RevenueCat den Key mit HTTP 401 ablehnt
- **THEN** speichert die App nichts und zeigt „Key ungültig oder ohne Berechtigung“

#### Scenario: Öffentlicher SDK-Key
- **WHEN** der Nutzer einen öffentlichen SDK-Key (z. B. mit Präfix „appl_“ oder „goog_“) eingibt
- **THEN** weist die App ihn ab und erklärt, dass ein Secret-Key (v2) benötigt wird

#### Scenario: Key ohne Projekte
- **WHEN** die Projektliste des Keys leer ist
- **THEN** speichert die App nichts und erklärt, dass der Key auf kein Projekt Zugriff hat

### Requirement: Projektwechsel
Speichert der Nutzer einen neuen Key, MUST die App alle bisher einbezogenen Projekte, auf die der neue Key keinen Zugriff gibt, samt ihren Daten verwerfen, bevor sie zum ersten Mal abruft. Projekte, auf die der neue Key weiterhin Zugriff gibt, MUST mit ihren Daten erhalten bleiben. Das Abwählen eines Projekts MUST nur dessen Daten verwerfen. Daten verschiedener Projekte MUST nie vermischt werden.

#### Scenario: Neuer Key für anderes Projekt
- **WHEN** der Nutzer einen Key speichert, der keines der bisherigen Projekte sieht
- **THEN** löscht die App Cache, Transaktionsindex und Kundenbestand aller bisherigen Projekte vor dem ersten Abruf

#### Scenario: Neuer Key für dieselben Projekte
- **WHEN** der Nutzer einen neuen Key speichert, der dieselben Projekte sieht
- **THEN** bleiben Cache, Transaktionsindex und Kundenbestand aller Projekte erhalten

#### Scenario: Projekt abwählen
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer ein Projekt abwählt und bestätigt
- **THEN** löscht die App nur Cache, Transaktionsindex und Kundenbestand dieses Projekts, und die Summen enthalten es nicht mehr

### Requirement: Hinweis auf fehlende Audiences-Berechtigung
Beim Speichern eines Keys MUST die App lesend prüfen, ob er die Audience-Abfrage für die einbezogenen Projekte erlaubt. Fehlt die Berechtigung, MUST sie den Key trotzdem speichern und einen Hinweis zeigen, dass die Vervollständigung der Transaktionen mit Audiences-Leserechten deutlich schneller ist. Die Einstellungen MUST denselben Hinweis zeigen, solange die Berechtigung für ein einbezogenes Projekt fehlt.

#### Scenario: Key ohne Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key speichert, dessen Audience-Abfrage mit HTTP 403 beantwortet wird
- **THEN** speichert die App den Key, zeigt die Projekte und den Hinweis auf die fehlende Audiences-Berechtigung

#### Scenario: Key mit Audiences-Berechtigung
- **WHEN** der Nutzer einen gültigen Key mit Audiences-Leserechten speichert
- **THEN** zeigt die App keinen Hinweis

## REMOVED Requirements

### Requirement: Genau ein Projekt
**Reason**: Ein Key kann mehrere Projekte abrufen, und die App wertet nun alle gewählten Projekte gemeinsam aus.
**Migration**: Ersetzt durch „Auswahl der einbezogenen Projekte“ und „Abrufe nur für einbezogene Projekte“. Bei bestehenden Installationen wird das bisherige Projekt zum einzigen einbezogenen Projekt, die übrigen Projekte des Keys erscheinen als neue Projekte.
