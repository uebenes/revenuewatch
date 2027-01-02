# admob-reporting Specification

## Purpose

Definiert, wie RevenueWatch AdMob-Werbeeinnahmen und Werbekennzahlen als echte Tagesdaten abruft, lokal speichert, korrigiert und korrekt gewichtet über Tage, Wochen und Monate darstellt.

## Requirements

### Requirement: Tagesdaten aus dem Netzwerkbericht
Die App MUST AdMob-Daten lesend über den Netzwerkbericht der AdMob API je Tag, App und Plattform abrufen. Gespeichert werden geschätzte Einnahmen, Impressionen, Anfragen, passende Anfragen und Klicks. Mediationsberichte MUST NOT zusätzlich zum Netzwerkbericht summiert werden.

#### Scenario: Erster Abruf
- **WHEN** AdMob verbunden ist und ein Abruf läuft
- **THEN** speichert die App je Tag, App und Plattform die gelieferten Zählwerte und Einnahmen

### Requirement: Idempotente Speicherung
Jeder Tageswert MUST eindeutig über Publisher-ID, App, Plattform und Berichtstag gespeichert werden. Wiederholte Abrufe MUST bestehende Werte ersetzen und nicht addieren.

#### Scenario: Wiederholter Abruf
- **WHEN** derselbe Tag zweimal abgerufen wird
- **THEN** existiert genau ein Wert je App und Plattform für diesen Tag, mit dem zuletzt gelieferten Stand

### Requirement: Nachträgliche Korrekturen
Bei jedem Abruf MUST die App die letzten 7 Berichtstage erneut abrufen und die gespeicherten Werte aktualisieren, weil AdMob geschätzte Einnahmen nachträglich korrigiert.

#### Scenario: Korrigierter Wert
- **WHEN** AdMob die Einnahmen eines Tages von vor drei Tagen nachträglich ändert
- **THEN** zeigt die App nach dem nächsten Abruf den korrigierten Wert

### Requirement: Historie bis zum Beginn des vorletzten Jahres
Nach dem Verbinden MUST die App die Historie bis zum 1. Januar des vorletzten Kalenderjahres in Abschnitten nachladen, mit dem neuesten Zeitraum zuerst, und den Fortschritt anzeigen. Ein unterbrochener Backfill MUST fortgesetzt werden. Nicht verfügbare Zeiträume MUST als fehlend ausgewiesen werden.

#### Scenario: Verbinden mitten im Jahr
- **GIVEN** heute ist der 15. Juni 2027, und das AdMob-Konto hat seit 2023 Daten
- **WHEN** der Nutzer AdMob verbindet und das Nachladen abgeschlossen ist
- **THEN** liegen die Tageswerte ab dem 1. Januar 2025 vor, und die Karte „Letztes Jahr“ zeigt ein Delta

#### Scenario: Backfill unterbrochen
- **WHEN** die App während des Backfills geschlossen wird
- **THEN** setzt sie beim nächsten Start den Backfill dort fort, wo er unterbrochen wurde

#### Scenario: Konto jünger als 24 Monate
- **WHEN** das AdMob-Konto erst seit 8 Monaten Daten hat
- **THEN** zeigt die App für ältere Zeiträume „keine Daten verfügbar“ statt Nullwerten

#### Scenario: Historie nach alter Grenze beendet
- **GIVEN** eine frühere App-Version hat die Historie nach 24 Monaten beendet, obwohl sie den 1. Januar des vorletzten Jahres nicht erreicht hat und dort noch Daten vorlagen
- **WHEN** der Nutzer nach dem Update den Bereich AdMob öffnet
- **THEN** lädt die App die fehlenden älteren Monate nach, ohne vorhandene Tage zu verlieren

#### Scenario: Keine älteren Daten
- **GIVEN** die Historie wurde beendet, weil das Konto davor keine Daten hat
- **WHEN** der Nutzer den Bereich AdMob erneut öffnet
- **THEN** fordert die App die Historie nicht noch einmal an

### Requirement: Berichtswährung und Zeitzone
Die App MUST Berichte in der Berichtswährung der App anfordern und die tatsächliche Antwortwährung prüfen; Beträge einer anderen Währung MUST NOT als Berichtswährung beschriftet werden. Berichtstage MUST in der Reporting-Zeitzone des AdMob-Kontos gelten, und diese Zeitzone MUST angezeigt werden.

#### Scenario: Abweichende Antwortwährung
- **WHEN** die Antwort eine andere Währung als angefordert enthält
- **THEN** speichert die App die Beträge mit der tatsächlichen Währung und kennzeichnet die Abweichung

### Requirement: Wechsel der Berichtswährung
Ändert der Nutzer die Berichtswährung, MUST die App die AdMob-Daten bei der nächsten möglichen Aktualisierung in der neuen Währung abrufen, ohne die Frische-Grenze abzuwarten, und danach die Historie in der neuen Währung nachladen. Beträge in der alten Währung MUST NOT mit der neuen beschriftet oder zu ihr addiert werden; noch nicht neu geladene Tage gelten als fehlend. Bis der erste Abruf in der neuen Währung gelingt, MUST der bisherige Stand erhalten bleiben.

#### Scenario: Von EUR auf USD
- **GIVEN** die AdMob-Historie ist vollständig in EUR geladen
- **WHEN** der Nutzer die Berichtswährung auf USD ändert und online ist
- **THEN** ruft die App die letzten Tage und danach die Historie in USD ab, und kein EUR-Betrag erscheint als USD

#### Scenario: Abruf scheitert
- **WHEN** der erste Abruf nach dem Wechsel scheitert
- **THEN** bleiben die bisherigen Beträge in ihrer alten Währung gespeichert und so beschriftet

#### Scenario: Währungen bereits vermischt
- **GIVEN** eine frühere App-Version hat nach einem Wechsel nur die letzten Tage in der neuen Währung gespeichert
- **WHEN** die App die AdMob-Daten das nächste Mal aktualisiert
- **THEN** lädt sie die Tage mit alter Währung neu

#### Scenario: AdMob liefert eine andere Währung als angefordert
- **WHEN** AdMob auf die Anfrage in der neuen Währung dauerhaft mit einer anderen antwortet
- **THEN** aktualisiert die App danach wieder nur nach der üblichen Frische-Grenze

### Requirement: Vorläufige Tage
Der heutige Tag und Tage innerhalb der Korrekturfrist MUST als vorläufig gekennzeichnet werden. Die App MUST anzeigen, dass AdMob-Daten mit einigen Stunden Verzögerung vorliegen.

#### Scenario: Heutiger Tag
- **WHEN** die Kurve den heutigen Tag enthält
- **THEN** ist dieser Punkt als vorläufig markiert

### Requirement: Nur ausgewählte Apps auswerten
Alle Kennzahlen, Karten, Sheets, Kurven und Exporte des Bereichs AdMob sowie der AdMob-Anteil der Übersicht MUST ausschließlich die vom Nutzer ausgewählten Apps (siehe admob-connection) enthalten. Die App MUST die Tageswerte aller Apps des Kontos speichern, damit eine geänderte Auswahl ohne erneuten Abruf wirkt. Die Anzahl der einbezogenen Apps MUST im Bereich sichtbar sein.

#### Scenario: App abgewählt
- **WHEN** der Nutzer eine App aus der Auswahl entfernt
- **THEN** sinken Einnahmen und Impressionen sofort um die Werte dieser App, ohne API-Aufruf

#### Scenario: Anzeige des Umfangs
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** sieht er, wie viele Apps einbezogen sind, z. B. „2 von 4 Apps“

### Requirement: Kennzahlen
Die Analyse des Bereichs AdMob MUST genau eine dieser Kennzahlen gleichzeitig als Kurve zeigen: Werbeeinnahmen, eCPM, Impressionen, Anfragen, Match Rate, Show Rate, CTR. Einnahmen je Plattform ergeben sich über den Plattformfilter.

#### Scenario: Kennzahl wählen
- **WHEN** der Nutzer Show Rate wählt
- **THEN** zeigt die Analyse genau eine Kurve für die Show Rate

#### Scenario: Einnahmen Android
- **WHEN** der Nutzer Werbeeinnahmen und Plattform Android wählt
- **THEN** zeigt die Kurve die Android-Einnahmen der ausgewählten Apps

### Requirement: Gewichtete Quoten
Quoten MUST für jeden Punkt und jede Summe aus den zugrunde liegenden Zählwerten berechnet werden: eCPM = Einnahmen / Impressionen × 1000; Match Rate = passende Anfragen / Anfragen × 100; Show Rate = Impressionen / passende Anfragen × 100; CTR = Klicks / Impressionen × 100. Eine Division durch 0 ergibt unbekannt.

#### Scenario: Wöchentliche eCPM
- **WHEN** die eCPM mit Wochenauflösung angezeigt wird
- **THEN** ist jeder Wochenwert die Summe der Einnahmen geteilt durch die Summe der Impressionen der Woche × 1000 und kein Mittelwert der Tageswerte

#### Scenario: Keine Impressionen
- **WHEN** an einem Tag 0 Impressionen vorliegen
- **THEN** ist die eCPM für diesen Tag unbekannt

### Requirement: Zeiträume und Auflösungen
Der Bereich AdMob MUST dieselben Zeiträume wie RevenueCat sowie die Auflösungen Tag, Woche und Monat anbieten und sie aus den lokal gespeicherten Tageswerten berechnen, ohne für einen Kennzahl- oder Auflösungswechsel erneut einen Bericht abzurufen.

#### Scenario: Auflösung wechseln
- **WHEN** der Nutzer von Tag auf Monat wechselt
- **THEN** berechnet die App die Monatswerte lokal und stellt keine Anfrage an AdMob

### Requirement: Fehler und Quoten
Bei API-Fehlern, Quota-Überschreitung (HTTP 429) oder leeren Berichten MUST die App den letzten gültigen Stand behalten, als veraltet kennzeichnen und die Fehlerklasse anzeigen. Ein leerer Bericht für einen Zeitraum mit vorhandenen Daten MUST NOT gespeicherte Werte löschen.

#### Scenario: Quota überschritten
- **WHEN** AdMob mit HTTP 429 antwortet
- **THEN** behält die App die vorhandenen Daten, zeigt „Vorübergehend zu viele Anfragen“ und wiederholt später gemäß data-sync

### Requirement: AdMob-Übersicht mit Zeiträumen
Die Unteransicht Übersicht des Bereichs AdMob MUST die Heute-Karte und die Zeitraumkarten (siehe period-comparison) mit den Einnahmen der ausgewählten Apps zeigen. Die Heute-Karte MUST „vorläufig“ und die Reporting-Zeitzone nennen und den angenäherten Vergleich mit der Vorwoche zeigen (period-comparison „Heute-Vergleich in der AdMob-Übersicht“).

#### Scenario: AdMob-Übersicht öffnen
- **WHEN** der Nutzer den Bereich AdMob öffnet
- **THEN** sieht er Heute mit „Vorläufig · Kontozeit America/Los_Angeles“ und angenähertem Vergleich mit der Vorwoche und darunter die Zeitraumkarten mit Delta

### Requirement: Detail-Sheet einer Zeitraumkarte
Das Detail-Sheet MUST für den Zeitraum der Karte geschätzte Einnahmen, eCPM, Anfragen, Impressionen, passende Anfragen, Klicks, CTR, Match Rate, Show Rate und CPC sowie je ausgewählter App deren Einnahmen und Anteil zeigen. CPC MUST als Einnahmen / Klicks berechnet werden; bei 0 Klicks ist CPC unbekannt.

#### Scenario: Sheet für heute
- **WHEN** der Nutzer die Heute-Karte antippt
- **THEN** zeigt das Sheet alle Kennzahlen des heutigen vorläufigen Tages und je App Einnahmen mit Anteilsbalken

#### Scenario: Keine Klicks
- **WHEN** im Zeitraum 0 Klicks vorliegen
- **THEN** zeigt das Sheet für CPC „unbekannt“

### Requirement: Filter App und Plattform in der Analyse
Die Analyse MUST einen Filter nach App (alle ausgewählten Apps oder eine einzelne) und nach Plattform (alle, Android, iOS) anbieten. Die Filter wirken innerhalb der Auswahl aus admob-connection, gelten für Kopfwert, Kurve und Vorperiode und werden lokal ohne Abruf berechnet.

#### Scenario: Nur iOS
- **WHEN** der Nutzer in der Analyse die Plattform iOS wählt
- **THEN** zeigen Kopfwert, Kurve und Vorperiode nur iOS-Werte der ausgewählten Apps, ohne Anfrage an AdMob

#### Scenario: Nicht ausgewählte App
- **WHEN** eine App in den Einstellungen nicht ausgewählt ist
- **THEN** erscheint sie nicht im App-Filter der Analyse

### Requirement: Kopfwert der Analyse
Die Analyse MUST oberhalb der Kurve den Wert der gewählten Kennzahl für den gesamten Zeitraum mit Zeitraumangabe zeigen. Für Beträge und Anzahlen MUST ein Delta zur Vorperiode erscheinen, für Quoten nicht. Quoten im Kopfwert MUST gemäß „Gewichtete Quoten“ aus den Summen berechnet werden.

#### Scenario: eCPM im Kopf
- **WHEN** der Nutzer eCPM für 30 Tage wählt
- **THEN** zeigt der Kopf Summe der Einnahmen / Summe der Impressionen × 1000 für die 30 Tage mit Delta zur Vorperiode

#### Scenario: Quote im Kopf
- **WHEN** der Nutzer Match Rate wählt
- **THEN** zeigt der Kopf die gewichtete Match Rate des Zeitraums ohne Delta

### Requirement: Aufteilung nach App in der Analyse
Die Analyse MUST unterhalb der Einstellungen die Einnahmen des gewählten Zeitraums je ausgewählter App mit Plattform, Betrag und Anteil in Prozent zeigen.

#### Scenario: Drei Apps
- **WHEN** drei Apps ausgewählt sind
- **THEN** zeigt die Liste drei Einträge, deren Anteile zusammen 100 % ergeben

### Requirement: Lücken nach längerer Pause schließen
Fehlen zwischen dem ältesten abgedeckten Berichtstag und heute Tage, MUST die App sie nach der nächsten Aktualisierung selbsttätig nachladen, höchstens bis zum 1. Januar des vorletzten Kalenderjahres zurück. Dabei MUST sie auch die sieben Tage vor der Lücke erneut abrufen, weil deren Werte noch vorläufig waren. Das Nachladen MUST NOT die Anzeige der heutigen Werte verzögern und MUST nach einer Unterbrechung fortgesetzt werden.

#### Scenario: App zwei Wochen nicht geöffnet
- **GIVEN** der letzte AdMob-Abruf war vor 14 Tagen um 10:00
- **WHEN** der Nutzer die App öffnet
- **THEN** erscheinen zuerst die Werte für heute, danach lädt die App die fehlenden Tage nach, und „Dieser Monat“ ist nicht mehr unvollständig

#### Scenario: Letzter Tag vor der Pause
- **GIVEN** für den Tag des letzten Abrufs ist nur der Teilwert bis 10:00 gespeichert
- **WHEN** die Lücke geschlossen ist
- **THEN** steht für diesen Tag der von AdMob gelieferte Wert des ganzen Tages

#### Scenario: Bereits vorhandene Lücke
- **GIVEN** vor dem Update der App ist eine Lücke entstanden, und die Historie gilt als vollständig geladen
- **WHEN** die App nach dem Update AdMob zum ersten Mal aktualisiert
- **THEN** schließt sie auch diese Lücke

#### Scenario: Unterbrochen
- **WHEN** die App während des Nachladens geschlossen wird
- **THEN** lädt sie die übrigen Tage nach der nächsten Aktualisierung nach

#### Scenario: Keine Lücke
- **WHEN** alle Tage seit dem ältesten abgedeckten Tag vorliegen und die Historie vollständig geladen ist
- **THEN** stellt die App nach der Aktualisierung keine weitere Berichtsanfrage
