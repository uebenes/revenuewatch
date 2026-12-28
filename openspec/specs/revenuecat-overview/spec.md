# revenuecat-overview Specification

## Purpose

Definiert die RevenueCat-Übersicht: welche Abo-Kennzahlen mit welcher Semantik, über welche Zeiträume und Auflösungen angezeigt werden, damit Umsätze, Bestände und Raten fachlich korrekt bleiben.

## Requirements

### Requirement: Auswählbare Kennzahlen
Jede Detailseite MUST genau eine dieser Kennzahlen als Kurve zeigen: Bruttoumsatz nach Erstattungen, Netto-Modell (Basis Netto der Seite Umsatz), Neue Kunden, Aktive Kunden, MRR, ARR, Aktive zahlende Abos, Churn-Rate und Umsatz pro Nutzer.

#### Scenario: Kennzahl wählen
- **WHEN** der Nutzer die Karte Churn-Rate antippt
- **THEN** zeigt die Detailseite genau eine Kurve für die Churn-Rate

#### Scenario: Netto wählen
- **WHEN** der Nutzer auf der Detailseite Umsatz die Basis Netto wählt
- **THEN** zeigt die Kurve das Netto-Modell, gekennzeichnet als „Netto (Modell)“

### Requirement: Kennzahl-Semantik
Jede Kennzahl MUST ihre Quelle und Einheit bewahren: Bruttoumsatz ist der Umsatz nach Erstattungen in der Berichtswährung; Neue Kunden zählt nach Kohortendatum, nicht Installationen; MRR und Aktive zahlende Abos sind Periodenendbestände; ARR ist der MRR am Periodenende × 12; Churn-Rate ist die native Rate je Periode; Umsatz pro Nutzer ist der 30-Tage-ARPU nach Neukundenkohorten.

#### Scenario: Bestand über Monate
- **WHEN** MRR mit monatlicher Auflösung für 12 Monate angezeigt wird
- **THEN** ist jeder Punkt der MRR-Wert am Periodenende, und die Zusammenfassung zeigt den letzten Wert statt einer Summe

#### Scenario: Prozentwert
- **WHEN** RevenueCat eine Churn-Rate von 4,2 liefert
- **THEN** zeigt die App 4,2 % und multipliziert den Wert nicht erneut mit 100

### Requirement: Bestände und Raten nicht summieren
Die App MUST Bestandskennzahlen (MRR, ARR, Aktive Abos, Aktive Kunden) über Zeiträume nicht summieren und Raten nicht aus Einzelraten mitteln. Bei gröberer Auflösung MUST die native Auflösung des Anbieters verwendet werden.

#### Scenario: Wochenauflösung Churn
- **WHEN** der Nutzer Churn-Rate mit Wochenauflösung wählt
- **THEN** zeigt die App die von RevenueCat für Wochen gelieferten Raten und keinen Mittelwert täglicher Raten

### Requirement: Zeiträume
Die App MUST folgende Zeiträume anbieten: letzte 7, 30 und 90 abgeschlossenen Tage, laufender Monat bis gestern, letzter Monat sowie 12 und 24 abgeschlossene Kalendermonate. Standard ist 30 Tage. Tagesgrenzen MUST in UTC gelten. Der tatsächliche Zeitraum (Start- und Enddatum) MUST sichtbar sein.

#### Scenario: Laufender Monat am Monatsersten
- **WHEN** heute der erste Tag eines Monats ist
- **THEN** ist der Zeitraum „laufender Monat“ nicht auswählbar, weil noch kein Tag abgeschlossen ist

#### Scenario: Tatsächlicher Zeitraum
- **WHEN** der Nutzer 12 Monate wählt
- **THEN** zeigt die App Start- und Enddatum der zwölf abgeschlossenen Kalendermonate

### Requirement: Auflösungen
Die App MUST die Auflösungen Tag, Woche und Monat anbieten und die native Auflösung von RevenueCat anfordern. Bei den Zeiträumen 7 und 30 Tage MUST die Monatsauflösung nicht wählbar sein; wechselt der Nutzer zu einem dieser Zeiträume, gilt Tagesauflösung.

#### Scenario: Monatsauflösung
- **WHEN** der Nutzer 12 Monate mit Monatsauflösung wählt
- **THEN** besteht die Kurve aus höchstens 12 Punkten aus der nativen Monatsauflösung

#### Scenario: Wechsel auf 7 Tage
- **GIVEN** die Auflösung ist Monat
- **WHEN** der Nutzer den Zeitraum 7 Tage wählt
- **THEN** wechselt die Auflösung auf Tag, und Monat ist deaktiviert

### Requirement: Aktive Kunden mit 28-Tage-Fenster
Die Karte Aktive Kunden MUST die eindeutigen Kunden der letzten 28 Tage aus der RevenueCat-Übersicht zeigen. Die Kurve der Detailseite Aktive Kunden MUST unabhängig vom gewählten Zeitraum auf die letzten 28 abgeschlossenen Tage in Tagesauflösung begrenzt sein; Zeitraum, Woche und Monat sind dort deaktiviert. Das 28-Tage-Fenster MUST sichtbar sein.

#### Scenario: Aktive Kunden bei 12 Monaten
- **GIVEN** auf den Detailseiten ist der Zeitraum 12 Monate mit Monatsauflösung eingestellt
- **WHEN** der Nutzer die Detailseite Aktive Kunden öffnet
- **THEN** zeigt die Kurve die letzten 28 Tage in Tagesauflösung mit dem Hinweis „28-Tage-Fenster“, und auf anderen Detailseiten gilt weiterhin 12 Monate mit Monatsauflösung

### Requirement: Unvollständige Werte ausschließen
Von RevenueCat als unvollständig markierte Punkte und unreife Kohorten MUST die App aus Kurven, Summen, Sparklines und Zeitraumkarten ausschließen und als Lücke darstellen, nicht als 0. Einzige Ausnahme ist der unvollständige laufende Tag in der Heute-Karte (siehe period-comparison).

#### Scenario: Unvollständiger letzter Tag
- **WHEN** RevenueCat den letzten Tag als unvollständig markiert
- **THEN** fehlt dieser Punkt in Kurve und Summe, und die App weist auf die ausgeschlossenen Tage hin

#### Scenario: Heutiger Tag
- **WHEN** RevenueCat für heute einen unvollständigen Umsatzwert liefert
- **THEN** erscheint er nur in der Heute-Karte und in keiner Kurve, Summe oder Zeitraumkarte

### Requirement: Kennzahlbeschreibung
Jede Kennzahl MUST eine über ein Info-Symbol neben dem Titel der Detailseite abrufbare Kurzbeschreibung mit Berechnungsbasis, Einheit und Einschränkungen haben.

#### Scenario: Beschreibung öffnen
- **WHEN** der Nutzer auf der Detailseite Umsatz pro Nutzer das Info-Symbol antippt
- **THEN** erklärt die App, dass es sich um den 30-Tage-ARPU nach Neukundenkohorten handelt

### Requirement: Kennzahlkarten der Übersicht
Die RevenueCat-Übersicht MUST in dieser Reihenfolge je eine Karte für Bruttoumsatz, Netto (Modell), Aktive zahlende Abos, MRR, ARR, Neue Kunden, Aktive Kunden, Churn-Rate und Umsatz pro Nutzer zeigen, jeweils mit Wert, Bezugsfenster und Sparkline. Karten und Kurven MUST unabhängig geladen und gecacht werden; der Ausfall einer Karte MUST die übrigen nicht entfernen.

#### Scenario: Karte schlägt fehl
- **WHEN** der Abruf der Churn-Reihe fehlschlägt, die übrigen Daten aber vorliegen
- **THEN** zeigt die Übersicht alle anderen Karten und für Churn-Rate einen Fehlerhinweis mit Wiederholen-Aktion

### Requirement: Bezugsfenster und Deltas der Kennzahlkarten
Die Karten MUST diese Bezugsfenster verwenden: MRR, ARR und Aktive Abos aktuell mit Delta zum Stand vor 28 Tagen; Bruttoumsatz, Netto (Modell) und Neue Kunden als Summe der letzten 28 abgeschlossenen Tage mit Delta zu den 28 Tagen davor; Aktive Kunden 28 Tage, Churn-Rate letzter Monat und Umsatz pro Nutzer letzte reife Kohorte, jeweils ohne Delta.

#### Scenario: Umsatz-Karte
- **WHEN** der Umsatz der letzten 28 Tage 1.200 € und der 28 Tage davor 1.000 € beträgt
- **THEN** zeigt die Karte 1.200 € mit „Letzte 28 Tage“ und „▲ 200,00 € (20 %)“

#### Scenario: Churn-Karte
- **WHEN** der Nutzer die Karte Churn-Rate ansieht
- **THEN** zeigt sie die Rate des letzten abgeschlossenen Monats ohne Delta

### Requirement: Detailseite je Kennzahl
Das Antippen einer Kennzahlkarte MUST eine Detailseite öffnen, die oben den Wert des Zeitraums samt Zeitraumangabe, darunter die Kurve und eine Statistik zeigt, gefolgt von den Einstellungen Zeitraum, Auflösung, Filter und Vorperiode. Die Seite Umsatz MUST zusätzlich die Basis Brutto oder Netto (Modell) anbieten; die Karte Bruttoumsatz öffnet sie mit Basis Brutto, die Karte Netto (Modell) mit Basis Netto.

#### Scenario: Umsatz-Detail öffnen
- **WHEN** der Nutzer die Karte Bruttoumsatz antippt
- **THEN** öffnet sich die Detailseite „Umsatz“ mit Summe des Zeitraums, Kurve, Statistik und den Einstellungen einschließlich Basis Brutto/Netto

#### Scenario: Netto-Karte öffnen
- **GIVEN** auf der Detailseite Umsatz war zuletzt die Basis Brutto gewählt
- **WHEN** der Nutzer die Karte Netto (Modell) antippt
- **THEN** öffnet sich die Detailseite „Umsatz“ mit Basis Netto, und der Nutzer kann dort auf Brutto umschalten

### Requirement: Kopfwert und Statistik nach Kennzahlart
Für Flusskennzahlen (Umsatz, Netto, Neue Kunden) MUST der Kopfwert die Summe des Zeitraums sein, die Statistik Summe, Durchschnitt je Auflösungsschritt und Maximum. Für Bestände und Raten MUST der Kopfwert der letzte Wert sein, die Statistik letzter Wert, Minimum und Maximum. Ein Delta zur Vorperiode MUST nur für Fluss- und Bestandskennzahlen erscheinen.

#### Scenario: MRR-Detail
- **WHEN** der Nutzer die Detailseite MRR für 12 Monate öffnet
- **THEN** zeigt der Kopf den MRR am Ende des Zeitraums mit Delta zum MRR am Ende der Vorperiode, und die Statistik zeigt letzten Wert, Minimum und Maximum

#### Scenario: Churn-Detail
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** zeigt der Kopf die letzte Rate ohne Delta und ohne Durchschnitt aus Einzelraten

### Requirement: Filter Store, Land und Produkt
Die Detailseite MUST Filter nach Store, Land und Produkt anbieten, deren Werte die App von RevenueCat bezieht und serverseitig anwenden lässt. Filter, die RevenueCat für eine Kennzahl nicht unterstützt, MUST ausgeblendet sein. Ist „Alle Projekte“ gewählt, MUST die Filter Store, Land und Produkt deaktiviert sein, weil ihre Werte je Projekt verschieden sind. Aktive Filter MUST sichtbar sein und gelten für Kopfwert, Kurve, Statistik und Vorperiode, nicht für die Übersicht.

#### Scenario: Filter Land
- **WHEN** der Nutzer auf der Detailseite Umsatz Land = DE wählt
- **THEN** zeigen Kopfwert, Kurve, Statistik und Vorperiode nur den deutschen Umsatz, und die Umsatz-Karte der Übersicht bleibt ungefiltert

#### Scenario: Nicht unterstützter Filter
- **WHEN** der Nutzer die Detailseite Neue Kunden öffnet
- **THEN** werden Store- und Produktfilter nicht angeboten

#### Scenario: Filter beim Verlassen
- **WHEN** der Nutzer die Detailseite mit aktivem Filter verlässt und später erneut öffnet
- **THEN** ist kein Filter mehr aktiv

#### Scenario: Filter bei allen Projekten
- **GIVEN** auf der Detailseite Umsatz ist Projekt A mit Land = DE gewählt
- **WHEN** der Nutzer auf „Alle Projekte“ wechselt
- **THEN** entfällt der Landfilter, und Store, Land und Produkt sind deaktiviert, bis ein einzelnes Projekt gewählt ist

### Requirement: Einstieg in die Kundensicht
Die RevenueCat-Übersicht MUST oberhalb der Kennzahlkarten einen kompakten Button „Kunden“ mit Symbol und Text zeigen, der die Kunden-Seite (siehe revenuecat-customers) innerhalb des Bereichs RevenueCat öffnet. Der Button MUST auch angezeigt werden, solange der Kundenbestand noch geladen wird.

#### Scenario: Kunden öffnen
- **WHEN** der Nutzer in der RevenueCat-Übersicht „Kunden“ antippt
- **THEN** öffnet sich die Kunden-Seite, und die Tab-Navigation bleibt sichtbar

#### Scenario: Umschalter unverändert
- **WHEN** der Nutzer den Bereich RevenueCat öffnet
- **THEN** bietet der Umschalter weiterhin nur Übersicht und Transaktionen an

### Requirement: Kennzahlkarten über mehrere Projekte
Sind mehrere Projekte einbezogen, MUST jede summierbare Kennzahlkarte der RevenueCat-Übersicht die Summe über alle einbezogenen Projekte zeigen. Die Karten Churn-Rate und Umsatz pro Nutzer MUST statt eines Werts den Hinweis „je Projekt“ zeigen und beim Antippen die Detailseite mit dem ersten einbezogenen Projekt öffnen. Fehlt der Wert eines Projekts, gilt „Teilsummen bei fehlenden Projektwerten“.

#### Scenario: Umsatz-Karte mit zwei Projekten
- **WHEN** zwei Projekte einbezogen sind und in den letzten 28 Tagen 700 € bzw. 500 € Umsatz hatten
- **THEN** zeigt die Umsatz-Karte 1.200 €

#### Scenario: Churn-Karte mit mehreren Projekten
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** zeigt die Karte Churn-Rate „je Projekt“ ohne Wert und ohne Sparkline

#### Scenario: Ein Projekt fällt aus
- **GIVEN** zwei Projekte sind einbezogen, und für die Umsatz-Karte liegt ein gültiger Stand von gestern vor
- **WHEN** der Abruf für eines der Projekte fehlschlägt
- **THEN** verwendet die Umsatz-Karte für dieses Projekt den Stand von gestern, kennzeichnet die Karte als veraltet und nennt das betroffene Projekt

#### Scenario: Projekt ohne gespeicherten Stand fällt aus
- **GIVEN** zwei Projekte sind einbezogen, und für Projekt B liegt noch kein Stand vor
- **WHEN** der Abruf für Projekt B fehlschlägt
- **THEN** zeigt die Umsatz-Karte den Umsatz von Projekt A als Teilsumme mit dem Hinweis „ohne Projekt B“

### Requirement: Summe über Projekte nur für summierbare Kennzahlen
Über mehrere Projekte MUST die App nur Bruttoumsatz, Netto-Modell, Neue Kunden, Aktive Kunden, MRR, ARR und Aktive zahlende Abos zusammenfassen, und zwar Punkt für Punkt als Summe der Projektwerte. Churn-Rate und Umsatz pro Nutzer MUST NOT über Projekte summiert, gemittelt oder neu berechnet werden.

#### Scenario: MRR zweier Projekte
- **WHEN** Projekt A am Periodenende einen MRR von 300 € und Projekt B einen von 200 € hat
- **THEN** zeigt „Alle Projekte“ für diesen Punkt einen MRR von 500 €

### Requirement: Teilsummen bei fehlenden Projektwerten
Fehlt für einen Punkt oder eine Karte der Wert einzelner einbezogener Projekte, MUST die App die Summe der vorhandenen Projektwerte als Teilsumme zeigen. Eine Teilsumme MUST als unvollständig gekennzeichnet sein und beim Ablesen die fehlenden Projekte nennen; fehlende Werte zählen nicht als 0. Ein Delta zur Vorperiode MUST auch für eine Teilsumme erscheinen, ohne zusätzlichen Hinweis am Delta. Fehlen alle Projektwerte, ist der Punkt eine Lücke.

#### Scenario: Unvollständiger Punkt eines Projekts
- **GIVEN** Projekt A hat für einen Tag 40 € Umsatz
- **WHEN** RevenueCat diesen Tag für Projekt B als unvollständig markiert
- **THEN** zeigt „Alle Projekte“ für diesen Tag 40 € als unvollständig, und beim Ablesen steht „ohne Projekt B“

#### Scenario: Kein Projekt liefert einen Wert
- **WHEN** für einen Tag keines der einbezogenen Projekte einen vollständigen Wert hat
- **THEN** ist dieser Tag in „Alle Projekte“ eine Lücke

#### Scenario: Kopfwert aus Teilsumme
- **GIVEN** auf der Detailseite Umsatz ist „Alle Projekte“ gewählt, und für Projekt B fehlen im Zeitraum Tage
- **WHEN** die Seite den Kopfwert zeigt
- **THEN** ist der Kopfwert als unvollständig gekennzeichnet und zeigt das Delta zur Vorperiode ohne zusätzlichen Hinweis

### Requirement: Projektfilter auf Detailseiten
Sind mehrere Projekte einbezogen, MUST jede Detailseite als ersten Filter das Projekt anbieten. Für summierbare Kennzahlen MUST „Alle Projekte“ der Standard sein. Für Churn-Rate und Umsatz pro Nutzer MUST „Alle Projekte“ nicht wählbar sein, und die Seite MUST mit dem ersten einbezogenen Projekt öffnen. Die Projektwahl gilt nur auf dieser Seite und wird beim Verlassen zurückgesetzt.

#### Scenario: Umsatz eines Projekts
- **WHEN** der Nutzer auf der Detailseite Umsatz das Projekt B wählt
- **THEN** zeigen Kopfwert, Kurve, Statistik und Vorperiode nur den Umsatz von Projekt B

#### Scenario: Churn-Rate bei mehreren Projekten
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** ist ein einzelnes Projekt gewählt, und „Alle Projekte“ wird nicht angeboten

#### Scenario: Wechsel von Umsatz auf Churn
- **GIVEN** auf der Detailseite Umsatz ist „Alle Projekte“ gewählt
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** zeigt sie die Rate des ersten einbezogenen Projekts und nennt dessen Namen

### Requirement: Ausgeschriebene Namen für MRR und ARR
Karten und Detailseiten MUST MRR und ARR mit ausgeschriebenem Namen und Abkürzung in Klammern betiteln, in jeder unterstützten Sprache übersetzt. Der CSV-Export MAY nur die Abkürzung verwenden.

#### Scenario: MRR-Karte auf Deutsch
- **WHEN** der Nutzer die RevenueCat-Übersicht auf Deutsch öffnet
- **THEN** heißt die Karte „Monatlich wiederkehrender Umsatz (MRR)“

#### Scenario: Schmales Gerät
- **WHEN** die Übersicht bei 360 Pixeln Breite und größter Schrift angezeigt wird
- **THEN** ist der Name vollständig lesbar und nicht abgeschnitten

### Requirement: ARR aus MRR
ARR MUST als MRR × 12 aus den vorhandenen MRR-Werten berechnet werden, für Karte, Kurve, Vorperiode, Statistik und CSV, ohne eigenen Abruf. Die Kennzahlbeschreibung MUST die Formel nennen und ARR als Hochrechnung kennzeichnen, nicht als Prognose.

#### Scenario: ARR-Karte
- **GIVEN** der MRR beträgt aktuell 500 € und betrug vor 28 Tagen 400 €
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** zeigt die ARR-Karte 6.000 € mit „▲ 1.200,00 € (25 %)“

#### Scenario: Kein zusätzlicher Abruf
- **WHEN** die Kennzahlkarten geladen werden
- **THEN** ruft die App für MRR und ARR zusammen genau eine Kurve ab

#### Scenario: ARR exportieren
- **WHEN** der Nutzer die Detailseite ARR als CSV exportiert
- **THEN** nennt die Berechnungsbasis, dass ARR aus MRR × 12 berechnet ist

### Requirement: Netto-Karte
Die Übersicht MUST direkt unter der Karte Bruttoumsatz eine Karte „Netto (Modell)“ zeigen. Wert, Delta und Sparkline MUST aus denselben Tageswerten wie Bruttoumsatz mit dem eingestellten Netto-Modell berechnet werden, ohne eigenen Abruf. MRR, ARR und Umsatz pro Nutzer bleiben brutto; die Karten MRR und ARR MUST als brutto gekennzeichnet sein.

#### Scenario: Netto der letzten 28 Tage
- **GIVEN** USt 19 %, Store-Gebühr 15 % und 1.190 € Bruttoumsatz in den letzten 28 Tagen
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** zeigt die Karte „Netto (Modell)“ 850,00 €

#### Scenario: Basis von MRR und ARR
- **WHEN** der Nutzer die Karten MRR und ARR ansieht
- **THEN** nennen beide „brutto“, und ihre Beschreibung erklärt, dass Umsatzsteuer und Store-Gebühr noch enthalten sind

#### Scenario: Abruf für Bruttoumsatz schlägt fehl
- **WHEN** der Abruf der Umsatz-Reihe fehlschlägt und kein Stand gespeichert ist
- **THEN** zeigen Bruttoumsatz und Netto (Modell) einen Fehlerhinweis, alle anderen Karten bleiben nutzbar

### Requirement: Karten einzeln aktualisieren
Jede Kennzahlkarte MUST ihren neuen Wert anzeigen, sobald er vorliegt, ohne auf die Abrufe anderer Karten zu warten. Bis dahin zeigt sie den bisherigen Wert mit Ladezeichen. Sind mehrere Projekte einbezogen, MUST ein Wert erst wechseln, wenn der Abruf für alle Projekte beendet ist.

#### Scenario: Langsame Kennzahl
- **WHEN** die Reihe für Umsatz pro Nutzer drei Sekunden länger braucht als alle übrigen
- **THEN** zeigen alle übrigen Karten ihre neuen Werte bereits vorher, und nur Umsatz pro Nutzer lädt noch

#### Scenario: Aktuelle Werte zuerst
- **WHEN** die aktuellen Werte vorliegen, die Kurven aber noch laden
- **THEN** zeigen MRR, ARR, Aktive zahlende Abos und Aktive Kunden bereits ihren neuen Wert

#### Scenario: Zwei Projekte unterschiedlich schnell
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Umsatz von Projekt A vorliegt und der von Projekt B noch lädt
- **THEN** behält die Karte Bruttoumsatz ihren bisherigen Wert und zeigt keine Teilsumme

### Requirement: Letzter Stand nach Tageswechsel
Liegt für das aktuelle Fenster einer Kennzahlkarte noch kein Abruf vor, MUST die App den jüngsten gespeicherten Stand derselben Karte zeigen, mit dem Datum dieses Stands und in sich vollständig berechnet. Sie MUST die aktuellen Werte trotzdem abrufen.

#### Scenario: Erstes Öffnen am Morgen
- **GIVEN** die Übersicht wurde gestern zuletzt geladen
- **WHEN** der Nutzer sie heute zum ersten Mal öffnet
- **THEN** zeigen die Karten sofort die Werte von gestern mit dem Datum ihres Stands und wechseln nach dem Abruf auf die aktuellen Werte

#### Scenario: Offline am nächsten Tag
- **GIVEN** das Gerät ist offline, und der letzte Stand ist von gestern
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** bleiben die Werte von gestern mit dem Datum ihres Stands sichtbar
