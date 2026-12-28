# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Summe über Projekte nur für summierbare Kennzahlen
Über mehrere Projekte MUST die App nur Bruttoumsatz, Netto-Modell, Neue Kunden, Aktive Kunden, MRR, ARR und Aktive zahlende Abos zusammenfassen, und zwar Punkt für Punkt als Summe der Projektwerte. Churn-Rate und Umsatz pro Nutzer MUST NOT über Projekte summiert, gemittelt oder neu berechnet werden.

#### Scenario: MRR zweier Projekte
- **WHEN** Projekt A am Periodenende einen MRR von 300 € und Projekt B einen von 200 € hat
- **THEN** zeigt „Alle Projekte“ für diesen Punkt einen MRR von 500 €
