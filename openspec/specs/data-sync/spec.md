# data-sync Specification

## Purpose

Legt fest, wann und wie RevenueWatch Daten von RevenueCat und AdMob aktualisiert, damit die Anzeige aktuell ist, Rate-Limits eingehalten werden und Fehler nachvollziehbar bleiben.

## Requirements

### Requirement: Stale-while-revalidate beim Öffnen
Beim Öffnen eines Bereichs MUST die App zuerst die gecachten Daten anzeigen und, wenn diese älter als die Frische-Grenze sind, im Hintergrund aktualisieren. Die Frische-Grenze beträgt 15 Minuten für RevenueCat-Kennzahlen und 60 Minuten für AdMob-Berichte. In der Übersicht MUST für den RevenueCat-Wert von heute eine Grenze von 2 Minuten und für AdMob eine von 15 Minuten gelten.

#### Scenario: Veraltete Daten beim Öffnen
- **GIVEN** die RevenueCat-Daten sind 30 Minuten alt
- **WHEN** der Nutzer den Bereich RevenueCat öffnet
- **THEN** zeigt die App sofort die gecachten Werte und aktualisiert sie anschließend ohne blockierende Ladeanzeige

#### Scenario: Frische Daten
- **GIVEN** die AdMob-Daten sind 10 Minuten alt
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** stellt die App keine neue Anfrage an AdMob

#### Scenario: Heute-Wert nach fünf Minuten
- **GIVEN** Heute-Wert und Tagesreihe von RevenueCat sind fünf Minuten alt
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** ruft die App den Heute-Wert neu ab, die Tagesreihe aber nicht

### Requirement: Nur benötigte Daten laden
Die App MUST nur die Daten der aktiven Ansicht abrufen: für die Übersicht die Tagesreihe des Bruttoumsatzes über den Zeitraum der Zeitraumkarten, den laufenden Tag und die AdMob-Tageswerte; für die RevenueCat-Übersicht die Reihen der Kennzahlkarten; für eine Detailseite die gewählte Kennzahl mit Zeitraum, Auflösung und Filtern samt Vorperiode. Andere Ansichten MUST NOT vorsorglich geladen werden; ausgenommen sind der geplante Hintergrund-Sync und das Nachladen der AdMob-Historie.

#### Scenario: Kennzahl wechseln
- **WHEN** der Nutzer von der Detailseite Umsatz zur Detailseite MRR wechselt
- **THEN** werden nur die MRR-Reihe für Zeitraum und Vorperiode abgerufen, und die Kennzahlkarten werden nicht erneut geladen

#### Scenario: Übersicht öffnen
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** ruft die App keine Reihen für Churn-Rate, Umsatz pro Nutzer oder gefilterte Detailseiten ab

#### Scenario: App-Start mit der Übersicht
- **WHEN** die App mit der Übersicht startet und der Nutzer den Bereich RevenueCat nicht öffnet
- **THEN** ruft die App keine Reihen der Kennzahlkarten ab

### Requirement: Manuelle Aktualisierung
Jeder Datenbereich MUST eine manuelle Aktualisierung per Pull-to-Refresh anbieten, die die Frische-Grenze ignoriert, Rate-Limits aber weiterhin einhält.

#### Scenario: Pull-to-Refresh
- **WHEN** der Nutzer im Bereich AdMob nach unten zieht
- **THEN** ruft die App die aktuellen Berichtsdaten ab und aktualisiert den Stand

### Requirement: Veraltete Antworten überschreiben keine neue Auswahl
Trifft eine Antwort für eine nicht mehr aktuelle Auswahl ein (anderer Zeitraum, andere Kennzahl), MUST die App sie verwerfen oder nur cachen, aber nicht anzeigen.

#### Scenario: Schneller Zeitraumwechsel
- **WHEN** der Nutzer erst 12 Monate und sofort danach 3 Monate wählt und die Antwort für 12 Monate zuletzt eintrifft
- **THEN** zeigt die App die Daten für 3 Monate

### Requirement: Rate-Limits und Wiederholungen
Die App MUST die Rate-Limits der Anbieter einhalten (RevenueCat-Charts/Metrics höchstens 25 Anfragen pro Minute je Projekt über alle Aufrufer, RevenueCat-Audiences höchstens 60 Anfragen pro Minute je Projekt über alle Aufrufer). Ein Projekt, das auf sein Limit wartet, MUST NOT die Kennzahl-Abrufe anderer Projekte verzögern. Bei HTTP 429 und 5xx MUST sie Retry-After beachten und mit begrenztem exponentiellem Backoff höchstens dreimal wiederholen.

#### Scenario: HTTP 429
- **WHEN** RevenueCat mit 429 und Retry-After: 10 antwortet
- **THEN** wartet die App mindestens 10 Sekunden vor der nächsten Anfrage an diesen Endpunkt

#### Scenario: Viele Fenster in der Vervollständigung
- **WHEN** die Vervollständigung in einer Minute für ein Projekt mehr als 60 Fenster abfragen müsste
- **THEN** sendet die App für dieses Projekt höchstens 60 Audience-Anfragen in dieser Minute und setzt danach fort

#### Scenario: Detailseite über drei Projekte
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer eine Detailseite mit „Alle Projekte“ und Vorperiode öffnet
- **THEN** ruft die App je Projekt zwei Charts ab, zuerst den Zeitraum und dann die Vorperiode, und sendet je Projekt zusammen mit allen anderen Aufrufern höchstens 25 Chart-Anfragen pro Minute

### Requirement: Keine endlosen Wiederholungen bei Autorisierungsfehlern
Bei Autorisierungsfehlern (HTTP 401/403, Google invalid_grant) MUST die App automatische Wiederholungen für diese Quelle einstellen und den Zustand „Erneut verbinden erforderlich“ anzeigen. Bei RevenueCat gilt das nur für das betroffene Projekt; Abrufe der übrigen Projekte MUST weiterlaufen. Ausgenommen ist HTTP 403 auf die RevenueCat-Audience-Abfrage: Er bedeutet nur eine fehlende Teilberechtigung und führt zum Rückfall (siehe revenuecat-transactions).

#### Scenario: Widerrufener Key
- **WHEN** RevenueCat für ein Projekt mit HTTP 401 antwortet
- **THEN** stoppt die App weitere automatische Abrufe dieses Projekts und zeigt in Bereich und Einstellungen „Key ungültig – erneut verbinden“, bei mehreren Projekten mit dem Projektnamen

#### Scenario: Übrige Projekte laufen weiter
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Transaktions-Sync für Projekt A mit HTTP 401 abbricht
- **THEN** synchronisiert die App danach Projekt B und C im selben Lauf

#### Scenario: Fehlende Audiences-Berechtigung
- **WHEN** RevenueCat die Audience-Abfrage mit HTTP 403 beantwortet
- **THEN** laufen die übrigen RevenueCat-Abrufe weiter, und die App zeigt keinen Zustand „Erneut verbinden erforderlich“

### Requirement: Hintergrund-Aktualisierung
Die App MUST eine optionale, standardmäßig aktivierte Hintergrund-Aktualisierung anbieten, die über die Plattformmechanismen höchstens etwa stündlich RevenueCat-Zusammenfassungen und neue AdMob-Tage abruft. Bei mehreren einbezogenen Projekten MUST sie die Projekte mit gültigem Key in der Reihenfolge ihrer ältesten Aktualisierung abrufen, damit bei knappem Zeitbudget kein Projekt dauerhaft übergangen wird. Die App MUST korrekt funktionieren, auch wenn das Betriebssystem Hintergrundläufe verzögert oder auslässt.

#### Scenario: Hintergrundlauf ausgelassen
- **GIVEN** das Betriebssystem hat seit zwei Tagen keinen Hintergrundlauf ausgeführt
- **WHEN** der Nutzer die App öffnet
- **THEN** aktualisiert die App nach der Stale-while-revalidate-Regel im Vordergrund

#### Scenario: Hintergrund-Aktualisierung abgeschaltet
- **WHEN** der Nutzer die Hintergrund-Aktualisierung in den Einstellungen deaktiviert
- **THEN** führt die App keine Abrufe mehr durch, während sie nicht im Vordergrund ist

#### Scenario: Budget reicht nicht für alle Projekte
- **GIVEN** drei Projekte sind einbezogen, und der letzte Hintergrundlauf hat nur Projekt A und B aktualisiert
- **WHEN** der nächste Hintergrundlauf startet
- **THEN** aktualisiert er zuerst Projekt C

#### Scenario: Autorisierung einer Quelle abgelaufen
- **GIVEN** RevenueCat und AdMob sind verbunden, und die AdMob-Autorisierung ist abgelaufen (`invalid_grant`)
- **WHEN** ein Hintergrundlauf startet
- **THEN** lässt er nur AdMob aus und aktualisiert RevenueCat-Zusammenfassungen und Transaktionen im selben Lauf; „Erneut verbinden“ verlangt die App beim nächsten AdMob-Abruf im Vordergrund

### Requirement: Vervollständigung nur in Etappen
Die Vervollständigung der Transaktionshistorie MUST in Etappen laufen: im Hintergrund-Task nur innerhalb des Zeitbudgets (iOS etwa 25 Sekunden, Android höchstens 4 Minuten) und höchstens die Hälfte davon für die Aktualisierung der Zahler, im Vordergrund nur, solange die App sichtbar ist. Jede Etappe MUST an einem Checkpoint enden (nach einem abgefragten Fenster oder einem geprüften Block von Kunden); die App MUST NOT die Bedienung blockieren, bis die Historie vollständig ist.

#### Scenario: App-Start auf großem Projekt
- **GIVEN** ein Projekt mit 20.000 Kunden und unvollständiger Historie
- **WHEN** die App startet
- **THEN** sind alle Bereiche sofort bedienbar, und die Vervollständigung läuft ohne Blockade im Hintergrund weiter

#### Scenario: Kurzer Hintergrundlauf unter iOS
- **GIVEN** die Vervollständigung über die Audience-Abfrage ist begonnen
- **WHEN** ein Hintergrundlauf mit etwa 25 Sekunden Budget endet
- **THEN** sind die in diesem Lauf abgefragten Fenster als erledigt gespeichert, und der nächste Lauf setzt beim nächsten offenen Fenster fort

### Requirement: Sync-Status je Quelle
Die Einstellungen MUST je Quelle den Sync-Status zeigen: letzter erfolgreicher Abruf, letzter Fehler (Fehlerklasse, Zeitpunkt) und ob gerade synchronisiert wird.

#### Scenario: Status nach Fehler
- **WHEN** der letzte AdMob-Abruf wegen eines Netzwerkfehlers fehlschlug
- **THEN** zeigen die Einstellungen „Letzter Fehler: Netzwerk, <Zeitpunkt>“ und den letzten erfolgreichen Abruf

### Requirement: Zeitbudget über mehrere Projekte
Sind mehrere Projekte einbezogen, MUST die Obergrenze von höchstens der Hälfte des Zeitbudgets für die Aktualisierung der Zahler im Hintergrund-Task für alle einbezogenen Projekte zusammen gelten. Jeder Checkpoint MUST einem Projekt zugeordnet sein.

#### Scenario: Zahler mehrerer Projekte im Hintergrund
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** ein Hintergrundlauf mit etwa 25 Sekunden Budget startet
- **THEN** verwendet die Aktualisierung der Zahler aller drei Projekte zusammen höchstens etwa 12 Sekunden, und die restliche Zeit steht der Vervollständigung zur Verfügung

### Requirement: Heute zuerst laden
Beim Aktualisieren der Übersicht MUST die App die Heute-Werte von RevenueCat und AdMob gleichzeitig und vor allen anderen Abrufen anfordern. Jeder Wert MUST erscheinen, sobald er vorliegt, ohne auf die andere Quelle, die Tagesreihe oder weitere Abrufe zu warten. Der Fehler eines Abrufs MUST NOT die Anzeige der übrigen verhindern.

#### Scenario: Tagesreihe ist langsam
- **GIVEN** Heute-Wert und Tagesreihe sind veraltet
- **WHEN** der Nutzer die Übersicht öffnet und die Tagesreihe erst nach 20 Sekunden eintrifft
- **THEN** zeigt die Heute-Karte den neuen RevenueCat-Wert, sobald dessen eigene Antwort da ist

#### Scenario: AdMob schlägt fehl
- **WHEN** der AdMob-Abruf mit einem Netzwerkfehler endet
- **THEN** zeigt die Heute-Karte den neuen RevenueCat-Wert und den letzten gespeicherten AdMob-Wert

#### Scenario: App-Start
- **WHEN** die App mit der Übersicht startet
- **THEN** ist je Projekt die Anfrage nach dem Heute-Wert die erste Chart-Anfrage an RevenueCat

### Requirement: Aktualisierung bei Rückkehr
Kehrt die App aus dem Hintergrund zurück, ist das Gerät wieder online oder wechselt der Nutzer zur Übersicht, während sie bereits geladen ist, MUST die sichtbare Übersicht nach denselben Regeln wie beim Öffnen aktualisieren. Hat inzwischen ein neuer Tag begonnen, MUST sie die Karten für den neuen Tag zeigen.

#### Scenario: App nach einer Stunde wieder öffnen
- **GIVEN** die App lag eine Stunde im Hintergrund, und die Übersicht ist sichtbar
- **WHEN** der Nutzer zur App zurückkehrt
- **THEN** zeigt sie sofort den letzten Stand und ruft den Heute-Wert neu ab

#### Scenario: Kurz gewechselt
- **GIVEN** die Heute-Werte sind eine Minute alt
- **WHEN** der Nutzer zur App zurückkehrt
- **THEN** stellt die Übersicht keine neue Anfrage

#### Scenario: Wieder online
- **GIVEN** die Übersicht wurde offline geöffnet und zeigt veraltete Heute-Werte
- **WHEN** das Gerät wieder eine Verbindung hat
- **THEN** ruft die Übersicht die Heute-Werte ab, ohne dass der Nutzer etwas tut

### Requirement: Parallele Kennzahl-Abrufe
Die App MUST die für eine Ansicht nötigen RevenueCat-Kennzahlen eines Projekts gleichzeitig abrufen und MUST NOT zwischen Anfragen warten, solange das Rate-Limit nicht ausgeschöpft ist und keine Wartezeit nach HTTP 429 gilt. Der Fehler eines Abrufs MUST die übrigen nicht abbrechen.

#### Scenario: RevenueCat-Übersicht mit leerem Cache
- **GIVEN** in der letzten Minute wurde keine Kennzahl abgerufen
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** sendet die App alle nötigen Anfragen sofort, ohne auf vorherige Antworten zu warten

#### Scenario: Kontingent ausgeschöpft
- **GIVEN** für ein Projekt wurden in den letzten 60 Sekunden bereits 25 Kennzahl-Anfragen gesendet
- **WHEN** der Nutzer erneut aktualisiert
- **THEN** wartet die App, bis das Limit weitere Anfragen erlaubt, und die Karten zeigen solange ihre bisherigen Werte

### Requirement: Kunden-Abrufe nach freiem Kontingent
Die App MUST bei der Aktualisierung der Zahler und bei der Vervollständigung über die Audience-Abfrage mehrere Blöcke von Kunden gleichzeitig abfragen, solange das Kontingent der Kunden-Endpunkte (480 Anfragen pro Minute je Projekt) dafür Platz hat und keine Wartezeit nach HTTP 429 gilt. Sonst MUST sie höchstens einen Block mit vier Kunden gleichzeitig abfragen.

#### Scenario: Freies Kontingent
- **GIVEN** in der letzten Minute wurden keine Kunden abgefragt
- **WHEN** die Aktualisierung der Zahler startet
- **THEN** fragt die App mehr als vier Kunden gleichzeitig ab

#### Scenario: Kontingent fast verbraucht
- **GIVEN** die Anfragen der letzten Minute lassen keinen Platz für weitere gleichzeitige Blöcke
- **WHEN** die Aktualisierung der Zahler weiterläuft
- **THEN** fragt die App höchstens vier Kunden gleichzeitig ab, und kein Kunde wird ausgelassen

### Requirement: Audience-Fenster vorausladen
Die Vervollständigung MUST die nächsten offenen Audience-Fenster abrufen, während sie das aktuelle bearbeitet, höchstens vier gleichzeitig und ohne Wartezeit unterhalb von 60 Anfragen pro Minute. Sie MUST die Fenster weiter der Reihe nach verarbeiten und speichern. Kurz vor einer Frist MUST NOT sie weitere Fenster vorausladen.

#### Scenario: Unterbrechung mit vorausgeladenen Fenstern
- **WHEN** ein Lauf endet, während Antworten für spätere Fenster noch nicht verarbeitet sind
- **THEN** bleiben diese Fenster im Checkpoint offen, und der nächste Lauf fragt sie erneut ab
