# revenuecat-transactions Specification

## Purpose

Bietet eine Liste einzelner RevenueCat-Zahlungen auf Basis eines lokalen, deduplizierten Index, weil die öffentliche RevenueCat-API v2 keinen globalen Transaktionsfeed bereitstellt. Online ist der Abruf die maßgebliche Quelle; der Index dient als Zwischenspeicher und für den Offline-Betrieb.

## Requirements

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
Beim Öffnen der Unteransicht Transaktionen MUST die App sofort den vorhandenen Index zeigen und, wenn die letzte Aktualisierung älter als 15 Minuten ist, die bekannten zahlenden Kunden aktualisieren, heutige Käufe zuerst, ohne vorher die vollständige Kundenliste abzurufen. Neue Transaktionen MUST bereits während des Laufs in der Liste erscheinen. Pull-to-Refresh MUST diese Aktualisierung unabhängig vom Alter auslösen. Zahler ohne Kauf seit mehr als 400 Tagen MAY übersprungen werden.

#### Scenario: Öffnen mit altem Index
- **GIVEN** die letzte Aktualisierung ist zwei Stunden her
- **WHEN** der Nutzer im Bereich RevenueCat die Unteransicht Transaktionen öffnet
- **THEN** zeigt die App den vorhandenen Index, aktualisiert die bekannten Zahler mit Fortschrittsanzeige und ergänzt die Liste laufend

#### Scenario: Großes Projekt
- **GIVEN** ein Projekt mit 20.000 Kunden, von denen 1 % gekauft hat
- **WHEN** der Nutzer die Unteransicht öffnet
- **THEN** sind die ersten aktuellen Transaktionen nach wenigen Sekunden sichtbar, ohne dass alle Kunden geprüft werden müssen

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

### Requirement: Währungen nicht umrechnen
Beträge MUST in Originalwährung angezeigt werden. Summen in der Berichtswährung MUST nur Beträge enthalten, für die der Anbieter einen expliziten Betrag in der Berichtswährung geliefert hat; andere Währungen MUST separat ausgewiesen werden. Eine Umrechnung mit aktuellen Wechselkursen ist verboten.

#### Scenario: Einmalkauf ohne Event
- **GIVEN** zu einem Einmalkauf liefert RevenueCat kein Event mit Kaufwährung, nur `revenue_in_usd`
- **THEN** zeigt die App den USD-Betrag als USD an, und er zählt nur bei Berichtswährung USD zur Summe

#### Scenario: USD-Kauf
- **WHEN** eine Transaktion nur in USD ohne EUR-Betrag vorliegt
- **THEN** zählt sie nicht zur EUR-Summe, sondern erscheint als „+ 9,99 USD“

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

### Requirement: Abdeckung offenlegen
Der Bereich MUST den Stand der letzten Aktualisierung zeigen, den Fortschritt einer laufenden oder pausierten Vervollständigung (geprüfte Zahler bzw. im Rückfall geprüfte Kunden) und ob der Index als vollständig geprüft gilt. Läuft die Vervollständigung im Rückfall wegen fehlender Audiences-Berechtigung, MUST der Bereich darauf hinweisen.

#### Scenario: Noch kein vollständiger Durchlauf
- **WHEN** noch nie eine Vervollständigung abgeschlossen wurde
- **THEN** zeigt der Bereich „Historie noch nicht vollständig geprüft – wird im Hintergrund ergänzt“ bzw. während des Laufs die Zahl der geprüften Zahler

#### Scenario: Rückfall wegen fehlender Berechtigung
- **GIVEN** der Key hat keine Audiences-Berechtigung
- **WHEN** der Nutzer die Transaktionen öffnet
- **THEN** zeigt der Bereich neben dem Fortschritt einen Hinweis, dass die Vervollständigung mit Audiences-Leserechten deutlich schneller wäre

### Requirement: Zahler-Aktualisierung für die Heute-Karte
Beim Öffnen der Übersicht oder der RevenueCat-Übersicht MUST die App die bekannten zahlenden Kunden wie beim Öffnen der Transaktionen aktualisieren, wenn die letzte Aktualisierung älter als 15 Minuten ist, damit die heutigen Käufe im Detail-Sheet (siehe combined-overview) aktuell sind. Neue Transaktionen MUST in der geöffneten Übersicht ohne erneutes Öffnen wirken. Es gilt „Gegenseitiger Ausschluss“.

#### Scenario: Übersicht mit altem Index
- **GIVEN** die letzte Aktualisierung der Zahler ist eine Stunde her
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** aktualisiert die App die Zahler im Hintergrund, und das danach geöffnete Heute-Sheet enthält die neuen Käufe

#### Scenario: Historie wird vollständig
- **GIVEN** die Übersicht ist geöffnet und zeigt mangels vollständig geprüfter Historie keinen Vergleich für heute
- **WHEN** die Vervollständigung abschließt
- **THEN** erscheint der Vergleich, ohne dass der Nutzer die Übersicht neu öffnet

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
Die App MUST zuerst die heutigen Käufe aller einbezogenen Projekte mit gültigem Key prüfen und danach die Aktualisierung der Zahler für alle diese Projekte abschließen, bevor sie eine Vervollständigung beginnt. Die Vervollständigung MUST die Projekte nacheinander bearbeiten, beginnend mit dem Projekt, dessen letzter fehlerfreier Durchlauf am längsten zurückliegt bzw. nie stattfand. Checkpoints, Abdeckung und Audiences-Rückfall MUST je Projekt geführt werden.

#### Scenario: Pull-to-Refresh mit zwei Projekten
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer in den Transaktionen Pull-to-Refresh auslöst
- **THEN** prüft die App zuerst die heutigen Käufe beider Projekte, aktualisiert dann die Zahler beider Projekte und durchläuft danach die Vervollständigung je Projekt

#### Scenario: Neu hinzugefügtes Projekt
- **GIVEN** Projekt A ist vollständig geprüft, Projekt B wurde gerade hinzugefügt
- **WHEN** die nächste Vervollständigung startet
- **THEN** beginnt sie mit Projekt B

#### Scenario: Unterbrechung im zweiten Projekt
- **WHEN** die Vervollständigung während Projekt B unterbrochen wird
- **THEN** setzt der nächste Lauf am Checkpoint von Projekt B fort, und der Stand von Projekt A bleibt unverändert

### Requirement: Heutige Käufe zuerst prüfen
Jede Aktualisierung der Zahler MUST zuerst die Kunden prüfen, die laut Audience-Abfrage am heutigen UTC-Tag gekauft oder verlängert haben, danach Kunden, deren Abo-Periode seit ihrer letzten Prüfung endete oder innerhalb von 24 Stunden endet, und erst dann die übrigen Zahler, neueste Käufe zuerst. Ein Kunde MUST NOT im selben Lauf doppelt geprüft werden.

#### Scenario: Verlängerung eines Jahresabos
- **GIVEN** 1.000 bekannte Zahler, und ein Jahresabo mit letztem Kauf vor einem Jahr wurde heute verlängert
- **WHEN** der Nutzer die Transaktionen öffnet und die Aktualisierung startet
- **THEN** erscheint die Verlängerung unter heute, bevor die übrigen Zahler geprüft sind

#### Scenario: Neuer Käufer
- **GIVEN** ein Kunde hat heute zum ersten Mal gekauft und wird von der Audience-Abfrage bereits geführt
- **WHEN** die Aktualisierung der Zahler startet
- **THEN** erscheint sein Kauf, bevor die übrigen Zahler geprüft sind und bevor die Vervollständigung beginnt

#### Scenario: Fortschritt
- **WHEN** die heutigen Käufe geprüft werden
- **THEN** nennt die Fortschrittsanzeige, dass heutige Käufe geladen werden, und gefundene Käufe erscheinen laufend in der Liste

### Requirement: Heutige Käufe ohne Audience-Abfrage
Ist die Audience-Abfrage nicht verfügbar, MUST die App heutige Käufe allein über die lokal bekannten Abo-Perioden vorziehen und die Aktualisierung fortsetzen. Eine fehlende Audiences-Berechtigung MUST NOT als ungültiger Key gelten.

#### Scenario: Key ohne Audiences-Berechtigung
- **GIVEN** der Key hat keine Audiences-Berechtigung, und ein Abo wurde heute verlängert
- **WHEN** die Aktualisierung der Zahler startet
- **THEN** prüft die App diesen Kunden vor den übrigen Zahlern und zeigt keinen Zustand „Erneut verbinden erforderlich“

### Requirement: Details nur bei geänderten Käufen laden
Bei der Aktualisierung der Zahler MUST die App für jeden Zahler Abos und Käufe abrufen, Events und Abo-Transaktionen aber nur, wenn sich Abos oder Käufe seit dem letzten Laden dieser Details geändert haben. Verlängerung, Kündigung, Erstattung und Produktwechsel MUST als Änderung gelten.

#### Scenario: Unveränderter Zahler
- **GIVEN** Abos und Käufe eines Zahlers sind unverändert, und seine Details wurden danach nach mehr als einer Stunde noch einmal geladen
- **WHEN** die nächste Aktualisierung der Zahler läuft
- **THEN** ruft die App für ihn nur Abos und Käufe ab, und seine Transaktionen bleiben im Index

#### Scenario: Erstattung
- **GIVEN** ein Kauf eines Zahlers wurde seit der letzten Prüfung erstattet
- **WHEN** die Aktualisierung der Zahler läuft
- **THEN** lädt die App seine Events und Transaktionen neu und zeigt den Kauf als erstattet

### Requirement: Übersprungene Details absichern
Nach einer Änderung MUST die App die Details nach frühestens einer Stunde ein weiteres Mal laden, bevor sie sie überspringt. Spätestens nach sieben Tagen und bei geänderter Berichtswährung MUST sie die Details in jedem Fall neu laden. Zeitabhängige Angaben der Kundensicht MUST auch für übersprungene Kunden aktuell bleiben.

#### Scenario: Sieben Tage ohne Änderung
- **GIVEN** die Details eines unveränderten Zahlers wurden zuletzt vor sieben Tagen geladen
- **WHEN** die Aktualisierung der Zahler läuft
- **THEN** lädt die App seine Events und Transaktionen neu

#### Scenario: Aktive Tage
- **GIVEN** ein Zahler mit aktivem Abo wurde drei Tage lang nur ohne Details geprüft
- **WHEN** der Nutzer ihn in der Kundensicht öffnet
- **THEN** sind seine aktiven Tage um drei gewachsen
