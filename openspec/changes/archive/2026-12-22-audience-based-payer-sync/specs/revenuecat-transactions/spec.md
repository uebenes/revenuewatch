# Spec Delta

## ADDED Requirements

### Requirement: Zahler über die Audience-Abfrage aufzählen
Die App MUST zahlende Kunden über die Audience-Abfrage von RevenueCat aufzählen, indem sie die Zeitachse in Fenster nach Erstkaufzeitpunkt aufteilt. Ein Fenster, dessen Gesamtzahl die gelieferten Kunden übersteigt, MUST weiter geteilt werden, bis jedes Fenster vollständig geliefert wird. Neuere Fenster MUST zuerst bearbeitet werden.

#### Scenario: Großes Projekt mit wenigen Zahlern
- **GIVEN** ein Projekt mit 20.000 Kunden, von denen 1.000 gekauft haben, und ein leerer Index
- **WHEN** die Vervollständigung läuft
- **THEN** ruft die App Abos, Käufe und Events nur für die 1.000 Zahler ab und keine Daten der übrigen Kunden

#### Scenario: Fenster mit zu vielen Treffern
- **WHEN** die Abfrage für ein Fenster 180 Kunden meldet, aber nur 50 liefert
- **THEN** teilt die App das Fenster und fragt die Teilfenster ab, bis jedes vollständig geliefert wird

#### Scenario: Viele Erstkäufe an einem Tag
- **GIVEN** an einem Tag hatten 70 Kunden ihren Erstkauf, 40 im App Store und 30 im Play Store
- **WHEN** die Vervollständigung dieses Tagesfenster erreicht
- **THEN** teilt die App es nach Store und findet alle 70 Zahler

#### Scenario: Fenster nicht weiter teilbar
- **GIVEN** an einem einzigen Tag hatten mehr als 50 Kunden im selben Store und Land ihren Erstkauf
- **WHEN** die Vervollständigung dieses Fenster erreicht
- **THEN** prüft die App die gelieferten Kunden, wertet den Durchlauf aber nicht als vollständig

### Requirement: Nur geänderte Zahler erneut prüfen
Für jeden aufgezählten Zahler MUST die App die Details nur abrufen, wenn er neu ist, sich sein Abo-Status laut Audience-Abfrage seit der letzten Prüfung geändert hat oder die letzte Prüfung älter als 30 Tage ist. Zahler, die die Aktualisierung der Zahler im selben Lauf bereits geprüft hat, MUST NOT erneut abgerufen werden. Der Gesamtumsatz der Audience-Abfrage MUST NOT als Änderungssignal dienen, weil er mit dem aktuellen Wechselkurs umgerechnet wird.

#### Scenario: Unveränderter Zahler
- **GIVEN** ein Zahler, dessen letzter Kauf über 400 Tage zurückliegt, wurde gestern geprüft, und sein Status ist unverändert
- **WHEN** der nächste Durchlauf ihn aufzählt, auch mit einem durch den Wechselkurs geänderten Gesamtumsatz
- **THEN** ruft die App für ihn keine Abos, Käufe oder Events ab

#### Scenario: Verlängerung
- **GIVEN** das Abo eines Zahlers wurde seit der letzten Prüfung verlängert
- **WHEN** der nächste Lauf stattfindet
- **THEN** nimmt die App die Verlängerung über die Aktualisierung der Zahler in den Index auf, und der Durchlauf ruft seine Details nicht ein zweites Mal ab

#### Scenario: Kündigung ohne neuen Kauf
- **WHEN** der Status eines Zahlers laut Audience-Abfrage von aktiv zu abgelaufen wechselt
- **THEN** ruft die App seine Details ab und aktualisiert den Abo-Zustand der Transaktionen

#### Scenario: Rückkehr eines alten Zahlers
- **GIVEN** ein Zahler mit abgelaufenem Abo und letztem Kauf vor über 400 Tagen
- **WHEN** er erneut kauft und der nächste Durchlauf ihn mit Status aktiv aufzählt
- **THEN** ruft die App seine Details ab und nimmt den Kauf in den Index auf

### Requirement: Rückfall auf die Kundenliste
Ist die Audience-Abfrage nicht verfügbar (fehlende Berechtigung, Endpunkt fehlt, unbrauchbare Antwort), MUST die App die Vervollständigung über die seitenweise Kundenliste durchführen. Eine fehlende Audiences-Berechtigung MUST NOT als ungültiger Key gelten. Nach einer fehlenden Berechtigung MUST die App die Audience-Abfrage nach einer Key-Änderung oder spätestens nach 24 Stunden erneut versuchen.

#### Scenario: Key ohne Audiences-Berechtigung
- **GIVEN** der Key hat Leserechte für Kundeninformationen, aber nicht für Audiences
- **WHEN** die Vervollständigung startet und die Audience-Abfrage mit HTTP 403 beantwortet wird
- **THEN** prüft die App die Kundenliste seitenweise wie bisher und zeigt keinen Zustand „Erneut verbinden erforderlich“

#### Scenario: Berechtigung nachträglich ergänzt
- **GIVEN** die Audience-Abfrage war vor 25 Stunden wegen fehlender Berechtigung nicht verfügbar, und der Nutzer hat den Key inzwischen erweitert
- **WHEN** der nächste Durchlauf startet
- **THEN** verwendet die App die Audience-Abfrage

### Requirement: Keine personenbezogenen Felder aus der Audience-Abfrage
Aus Antworten der Audience-Abfrage MUST die App nur die für die Vervollständigung nötigen Felder (Kunden-ID, Status, Gesamtumsatz mit Währung, Zeitpunkte erstes und letztes Erscheinen) übernehmen. E-Mail-Adressen und Subscriber-Attribute MUST NOT gespeichert, protokolliert oder angezeigt werden.

#### Scenario: Kunde mit E-Mail-Attribut
- **WHEN** die Audience-Abfrage für einen Kunden eine E-Mail-Adresse liefert
- **THEN** erscheint die Adresse weder in der Datenbank noch im Checkpoint noch im Log

## MODIFIED Requirements

### Requirement: Vervollständigung im Hintergrund
Die App MUST neue zahlende Kunden über eine Vervollständigung finden, die die Zahler über die Audience-Abfrage aufzählt und die Zahler jedes Fensters sofort prüft. Sie MUST ohne Nutzeraktion laufen: im Vordergrund nach der Aktualisierung der Zahler, ohne die Bedienung zu blockieren, und im Hintergrund-Task innerhalb dessen Zeitbudget. Sie MUST nach jedem Block einen Checkpoint speichern und nach Unterbrechung (App im Hintergrund, Frist, Netzwerkfehler) dort fortsetzen.

#### Scenario: Unterbrechung
- **WHEN** die App während einer Vervollständigung in den Hintergrund wechselt
- **THEN** pausiert die Vervollständigung am nächsten Checkpoint und wird vom Hintergrund-Task bzw. beim nächsten Öffnen ab dort fortgesetzt

#### Scenario: Index während der Vervollständigung
- **GIVEN** eine Vervollständigung läuft
- **THEN** bleibt der Index lesbar und wächst laufend, und erst ein fehlerfrei abgeschlossener Durchlauf setzt die Abdeckungsangabe „vollständig geprüft“

#### Scenario: Erstsync in einer kurzen Sitzung
- **GIVEN** ein Projekt mit 20.000 Kunden und 1.000 Zahlern und ein leerer Index
- **WHEN** der Nutzer die App für einige Minuten geöffnet hat
- **THEN** ist die Vervollständigung abgeschlossen oder weit fortgeschritten, ohne dass die Kundenliste abgerufen wurde

### Requirement: Neue Käufer auf Anforderung finden
Pull-to-Refresh in den Transaktionen MUST zusätzlich zu den Zahlern einen Durchlauf der Vervollständigung auslösen, unabhängig vom Intervall der automatischen Durchläufe. Ist ein vor der Anforderung begonnener Durchlauf offen, MUST die App ihn zu Ende führen und, wenn er fehlerfrei war, sofort einen weiteren Durchlauf anschließen. Wird der angeforderte Durchlauf unterbrochen, MUST die Anforderung für den nächsten Lauf bestehen bleiben.

#### Scenario: Erstkauf eines bisher nicht zahlenden Kunden
- **GIVEN** ein vollständiger Durchlauf ist abgeschlossen, und ein Kunde ohne bisherigen Kauf hat gekauft und wird von der Audience-Abfrage bereits geführt
- **WHEN** der Nutzer in den Transaktionen Pull-to-Refresh auslöst
- **THEN** aktualisiert die App die Zahler, durchläuft die Vervollständigung und zeigt den Kauf danach in der Liste

#### Scenario: Angefangener Durchlauf hat den Käufer schon passiert
- **GIVEN** ein Durchlauf ist unterbrochen und hat das Fenster des neuen Käufers bereits abgearbeitet
- **WHEN** der Nutzer Pull-to-Refresh auslöst
- **THEN** führt die App den Durchlauf zu Ende und schließt einen weiteren Durchlauf an, der den Käufer findet

### Requirement: Inkrementelle Folgedurchläufe
Im Rückfall auf die Kundenliste MUST nach einem fehlerfreien Durchlauf jeder weitere Durchlauf nur Kunden prüfen, die seit dessen Start aktiv waren (`last_seen_at` bzw. `first_seen_at`, mit einem Tag Sicherheitsabstand). Spätestens nach 30 Tagen MUST wieder ein Durchlauf über alle Kunden erfolgen. Mit der Audience-Abfrage zählt jeder Durchlauf alle Zahler auf, und es gilt „Nur geänderte Zahler erneut prüfen“.

#### Scenario: Folgedurchlauf
- **GIVEN** die Audience-Abfrage ist nicht verfügbar, und ein vollständiger Durchlauf über die Kundenliste ist abgeschlossen
- **WHEN** eine Stunde später der nächste Durchlauf startet
- **THEN** prüft er nur Kunden, die seit dem Start des vorigen Durchlaufs aktiv waren

#### Scenario: Folgedurchlauf mit Audience-Abfrage
- **GIVEN** die Audience-Abfrage ist verfügbar, und ein vollständiger Durchlauf ist abgeschlossen
- **WHEN** eine Stunde später der nächste Durchlauf startet
- **THEN** zählt er alle Zahler auf und ruft Details nur für neue oder geänderte Zahler ab

### Requirement: Abdeckung offenlegen
Der Bereich MUST den Stand der letzten Aktualisierung zeigen, den Fortschritt einer laufenden oder pausierten Vervollständigung (geprüfte Zahler bzw. im Rückfall geprüfte Kunden) und ob der Index als vollständig geprüft gilt. Läuft die Vervollständigung im Rückfall wegen fehlender Audiences-Berechtigung, MUST der Bereich darauf hinweisen.

#### Scenario: Noch kein vollständiger Durchlauf
- **WHEN** noch nie eine Vervollständigung abgeschlossen wurde
- **THEN** zeigt der Bereich „Historie noch nicht vollständig geprüft – wird im Hintergrund ergänzt“ bzw. während des Laufs die Zahl der geprüften Zahler

#### Scenario: Rückfall wegen fehlender Berechtigung
- **GIVEN** der Key hat keine Audiences-Berechtigung
- **WHEN** der Nutzer die Transaktionen öffnet
- **THEN** zeigt der Bereich neben dem Fortschritt einen Hinweis, dass die Vervollständigung mit Audiences-Leserechten deutlich schneller wäre
