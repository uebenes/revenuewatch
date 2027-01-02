# period-comparison Specification

## Purpose

Legt die festen Zeitraumkarten fest, mit denen Übersicht und AdMob den aktuellen Stand gegen einen gleichwertigen Vergleichszeitraum stellen, und regelt, wann ein Vergleich belastbar ist und wie er dargestellt wird.

## Requirements

### Requirement: Feste Zeitraumkarten
Übersicht und AdMob-Übersicht MUST in dieser Reihenfolge eine Heute-Karte und Karten für Gestern, Letzte 7 Tage, Dieser Monat, Letzter Monat, Dieses Jahr und Letztes Jahr zeigen. „Dieser Monat“ und „Dieses Jahr“ reichen bis einschließlich gestern; „Letzte 7 Tage“ umfasst die sieben abgeschlossenen Tage bis gestern; „Letztes Jahr“ umfasst das ganze vorige Kalenderjahr und MUST an jedem Tag erscheinen.

#### Scenario: Normaler Tag
- **GIVEN** heute ist der 9. Dezember 2026
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt sie Heute, Gestern (8. Dez.), Letzte 7 Tage (2.–8. Dez.), Dieser Monat (1.–8. Dez.), Letzter Monat (November), Dieses Jahr (1. Jan.–8. Dez.) und Letztes Jahr (1. Jan.–31. Dez. 2025)

#### Scenario: Monatserster
- **WHEN** heute der erste Tag eines Monats ist
- **THEN** entfällt die Karte „Dieser Monat“, weil noch kein Tag des Monats abgeschlossen ist

#### Scenario: Jahresbeginn
- **WHEN** heute der 1. Januar 2027 ist
- **THEN** entfällt die Karte „Dieses Jahr“, und die Karte „Letztes Jahr“ zeigt den 1. Januar bis 31. Dezember 2026

### Requirement: Vergleichszeiträume
Jede Zeitraumkarte MUST einen gleichwertigen Vergleichszeitraum verwenden und ihn als Text nennen: Gestern ggü. gleichem Wochentag der Vorwoche, Letzte 7 Tage ggü. den 7 Tagen davor, Dieser Monat ggü. gleich vielen Tagen des Vormonats (höchstens bis Monatsende), Letzter Monat ggü. vorletztem Monat, Dieses Jahr ggü. gleichem Zeitraum des Vorjahres, Letztes Jahr ggü. vorletztem Jahr.

#### Scenario: Kürzerer Vormonat
- **GIVEN** heute ist der 31. März
- **WHEN** die Karte „Dieser Monat“ (1.–30. März) verglichen wird
- **THEN** ist der Vergleichszeitraum der 1.–28. bzw. 29. Februar

#### Scenario: Schaltjahr
- **GIVEN** gestern war der 29. Februar
- **WHEN** die Karte „Dieses Jahr“ verglichen wird
- **THEN** endet der Vergleichszeitraum im Vorjahr am 28. Februar

#### Scenario: Letztes Jahr ist ein Schaltjahr
- **GIVEN** heute ist ein Tag im Jahr 2029
- **WHEN** die Karte „Letztes Jahr“ verglichen wird
- **THEN** steht das ganze Jahr 2028 (366 Tage) dem ganzen Jahr 2027 (365 Tage) gegenüber

### Requirement: Tagesgrenzen je Quelle
Zeitraumkarten MUST RevenueCat-Tage in UTC und AdMob-Tage in der Reporting-Zeitzone des AdMob-Kontos abgrenzen. „Heute“ und „Gestern“ gelten je Quelle in deren Zeitzone.

#### Scenario: Pazifische AdMob-Zeitzone
- **GIVEN** die AdMob-Reporting-Zeitzone ist America/Los_Angeles und es ist 02:00 UTC
- **WHEN** die Heute-Karte berechnet wird
- **THEN** ist der AdMob-Anteil der Tag nach Los-Angeles-Zeit (dort noch der Vortag) und der RevenueCat-Anteil der UTC-Tag

### Requirement: Gleicher Kalenderzeitraum beider Quellen
Die Karten „Letzter Monat“ und „Letztes Jahr“ samt Vergleichszeitraum MUST für alle verbundenen Quellen denselben Kalendermonat bzw. dasselbe Kalenderjahr verwenden. Maßgeblich ist der laufende UTC-Tag, wenn RevenueCat verbunden ist, sonst der laufende Tag der AdMob-Reporting-Zeitzone. Ein darin enthaltener, in der AdMob-Zeitzone noch laufender Tag MUST mit seinem vorläufigen Wert zählen.

#### Scenario: Jahreswechsel mit pazifischer AdMob-Zeitzone
- **GIVEN** beide Quellen sind verbunden, die AdMob-Reporting-Zeitzone ist America/Los_Angeles und es ist der 1. Januar 2027, 03:00 UTC
- **WHEN** die Karte „Letztes Jahr“ berechnet wird
- **THEN** umfassen der RevenueCat- und der AdMob-Anteil beide das Jahr 2026, und der Vergleich beider Anteile das Jahr 2025

#### Scenario: Monatswechsel mit pazifischer AdMob-Zeitzone
- **GIVEN** beide Quellen sind verbunden, die AdMob-Reporting-Zeitzone ist America/Los_Angeles und es ist der 1. März, 03:00 UTC
- **WHEN** die Karte „Letzter Monat“ berechnet wird
- **THEN** umfassen beide Anteile den Februar, und der Vergleich beider Anteile den Januar

#### Scenario: AdMob-Zeitzone vor UTC
- **GIVEN** beide Quellen sind verbunden, die AdMob-Reporting-Zeitzone ist Asia/Tokyo und es ist der 31. Dezember 2026, 20:00 UTC
- **WHEN** die Karte „Letztes Jahr“ berechnet wird
- **THEN** umfassen beide Anteile das Jahr 2025

#### Scenario: Nur AdMob verbunden
- **GIVEN** nur AdMob ist verbunden, und in dessen Zeitzone ist noch der 31. Dezember 2026
- **WHEN** die Karte „Letztes Jahr“ berechnet wird
- **THEN** umfasst sie das Jahr 2025

### Requirement: Delta-Darstellung
Ein Vergleich MUST als absolute Veränderung und Prozentveränderung gezeigt werden, mit Richtungssymbol und Farbe; die Richtung MUST auch ohne Farbe erkennbar sein. Veränderungen unter 0,5 % gelten als unverändert. Für die Summe der Heute-Karte und die Heute-Karte der AdMob-Übersicht gilt beim Vergleichswert 0 abweichend „Vergleich der Heute-Summe“.

#### Scenario: Anstieg
- **WHEN** der Wert 120 € und der Vergleichswert 100 € beträgt
- **THEN** zeigt die Karte „▲ 20,00 € (20 %)“ in der Farbe für Anstieg

#### Scenario: Vergleichswert null
- **WHEN** der Vergleichswert einer Zeitraumkarte 0 ist
- **THEN** zeigt die Karte statt einer Prozentangabe „–“

### Requirement: Nur vollständige Zeiträume vergleichen
Ein Delta MUST nur angezeigt werden, wenn aktueller und Vergleichszeitraum für jede einbezogene Quelle vollständig abgedeckt sind. Andernfalls MUST die Karte „Vergleich nicht verfügbar“ zeigen. Fehlen im aktuellen Zeitraum Tage, MUST der Wert als unvollständig gekennzeichnet sein.

#### Scenario: AdMob-Historie zu kurz
- **GIVEN** AdMob-Daten liegen erst seit 8 Monaten vor
- **WHEN** die Karte „Dieses Jahr“ im Dezember verglichen wird
- **THEN** zeigt sie den Wert, aber „Vergleich nicht verfügbar“ statt eines Deltas

#### Scenario: Lücke im aktuellen Zeitraum
- **WHEN** für einen Tag der letzten 7 Tage kein AdMob-Wert vorliegt
- **THEN** ist die Karte „Letzte 7 Tage“ als unvollständig gekennzeichnet und zeigt kein Delta

### Requirement: Heute-Karte
Die Heute-Karte MUST den RevenueCat-Umsatz des laufenden UTC-Tages bis jetzt und die vorläufigen AdMob-Einnahmen des laufenden AdMob-Tages zeigen, jeweils mit Stand-Uhrzeit. Der AdMob-Anteil MUST als vorläufig gekennzeichnet sein und hat auf der Karte der Übersicht kein eigenes Delta. Die Summe zeigt den Vergleich nach „Vergleich der Heute-Summe“. In der AdMob-Übersicht zeigt die Heute-Karte nur den AdMob-Anteil mit dem Vergleich nach „Heute-Vergleich in der AdMob-Übersicht“.

#### Scenario: Heute am Nachmittag
- **WHEN** der Nutzer um 14:00 die Übersicht öffnet
- **THEN** zeigt die Heute-Karte den Gesamtwert mit angenähertem Vergleich, den RevenueCat-Anteil mit „Stand 14:00“ und den AdMob-Anteil mit „vorläufig“ und Stand-Uhrzeit, ohne eigenes Delta für AdMob

### Requirement: Quelle des RevenueCat-Werts für heute
Der RevenueCat-Anteil der Heute-Karte MUST die Summe des von RevenueCat gelieferten Bruttoumsatzes des laufenden UTC-Tages über alle einbezogenen Projekte sein. Liefert RevenueCat für ein Projekt keinen Wert für den laufenden Tag, MUST die App dessen Anteil aus bezahlten Transaktionen des Index mit Betrag in Berichtswährung bilden und die Anzahl ausgelassener Käufe in anderer Währung nennen.

#### Scenario: Wert von RevenueCat
- **WHEN** RevenueCat für den laufenden Tag einen als unvollständig markierten Wert liefert
- **THEN** zeigt die Heute-Karte diesen Wert als Stand bis jetzt

#### Scenario: Rückfall auf den Index
- **GIVEN** RevenueCat liefert keinen Wert für den laufenden Tag
- **WHEN** der Index heute zwei EUR-Käufe und einen USD-Kauf ohne EUR-Betrag enthält
- **THEN** zeigt die Heute-Karte die Summe der EUR-Käufe und den Hinweis „+ 1 Kauf in anderer Währung“

#### Scenario: Zwei Projekte
- **WHEN** RevenueCat für heute 30 € in Projekt A und 12 € in Projekt B liefert
- **THEN** zeigt die Heute-Karte einen RevenueCat-Anteil von 42 €

#### Scenario: Wert eines Projekts fehlt
- **GIVEN** RevenueCat liefert für Projekt A 30 €, für Projekt B aber keinen Heute-Wert, und der Index von Projekt B enthält heute EUR-Käufe über 9 €
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie einen RevenueCat-Anteil von 39 €

### Requirement: Heute-Delta aus Transaktionen
Der RevenueCat-Anteil der Heute-Karte MUST die Veränderung in Prozent zum gleichen Wochentag der Vorwoche bis zur gleichen UTC-Uhrzeit zeigen. Vergleichswert je Projekt ist der Bruttoumsatz des Vorwochentags mal dem Anteil bezahlter Käufe in Berichtswährung, der laut Transaktions-Index bis dahin angefallen war. Ist der Index eines einbezogenen Projekts nicht vollständig geprüft oder seit Ende des Vorwochentags nicht aktualisiert, MUST das Delta entfallen.

#### Scenario: Vergleich bis zur gleichen Uhrzeit
- **GIVEN** der Vorwochentag hatte 100 € Umsatz, und laut Index fiel die Hälfte davon bis 14:00 UTC an
- **WHEN** der heutige RevenueCat-Wert mit Stand 14:00 UTC 60 € beträgt
- **THEN** zeigt der RevenueCat-Anteil „▲ 20 %“ ohne absoluten Betrag

#### Scenario: Index einige Stunden alt
- **GIVEN** der Index ist vollständig geprüft und wurde zuletzt vor drei Stunden aktualisiert
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt der RevenueCat-Anteil das Delta sofort

#### Scenario: Index nicht vollständig geprüft
- **WHEN** der Transaktions-Index noch nicht vollständig geprüft ist
- **THEN** zeigt der RevenueCat-Anteil kein Delta

#### Scenario: Ein Projekt noch nicht geprüft
- **GIVEN** zwei Projekte sind einbezogen, und Projekt B ist noch nicht vollständig geprüft
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie den RevenueCat-Anteil ohne Delta

### Requirement: Detail zu einer AdMob-Karte
In der AdMob-Übersicht MUST das Antippen einer Zeitraumkarte ein Detail-Sheet öffnen, das für deren Zeitraum alle AdMob-Kennzahlen und die Aufteilung der Einnahmen nach App zeigt (siehe admob-reporting).

#### Scenario: Karte Gestern antippen
- **WHEN** der Nutzer in der AdMob-Übersicht die Karte „Gestern“ antippt
- **THEN** öffnet sich ein Sheet mit den Kennzahlen und der App-Aufteilung für gestern

### Requirement: Teilsummen über Projekte in der Übersicht
Fehlt für einen Tag oder Zeitraum der RevenueCat-Wert einzelner einbezogener Projekte, MUST die Übersicht (Heute-Karte, Zeitraumkarten, 30-Tage- und 12-Monats-Verlauf) den RevenueCat-Anteil als Teilsumme der vorhandenen Projekte zeigen, als unvollständig gekennzeichnet und mit Nennung der fehlenden Projekte. Ein Delta MUST dabei trotzdem erscheinen; fehlende Projektwerte allein lösen nicht „Vergleich nicht verfügbar“ aus. Fehlen alle Projektwerte, gilt „Nur vollständige Zeiträume vergleichen“.

#### Scenario: Zeitraumkarte mit fehlendem Projekt
- **GIVEN** zwei Projekte sind einbezogen, und für Projekt B fehlen in den letzten 7 Tagen zwei Tage
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt die Karte „Letzte 7 Tage“ den RevenueCat-Anteil als unvollständige Teilsumme mit dem Hinweis „ohne Projekt B“ und ein Delta zum Vergleichszeitraum

#### Scenario: Tag im Verlauf ablesen
- **GIVEN** für einen Tag liegt nur der Wert von Projekt A vor
- **WHEN** der Nutzer diesen Balken im 30-Tage-Verlauf abliest
- **THEN** zeigt die App den Abo-Anteil von Projekt A als unvollständig mit „ohne Projekt B“

#### Scenario: Monat im Verlauf ablesen
- **GIVEN** für zwei Tage im Juli liegt nur der Wert von Projekt A vor
- **WHEN** der Nutzer den Juli im 12-Monats-Verlauf abliest
- **THEN** zeigt die App den Abo-Anteil als unvollständige Teilsumme mit „ohne Projekt B“

### Requirement: Heute-Wert ohne gültigen Key
Kann die App ein Projekt nicht abrufen, weil sein Key ungültig ist oder fehlt, und liegt für heute kein gespeicherter Wert vor, MUST sein Heute-Anteil als fehlend gelten. Der Transaktions-Index MUST NOT als Ersatz dienen, weil er nicht mehr aktuell ist.

#### Scenario: Key eines Projekts ungültig
- **GIVEN** RevenueCat liefert für Projekt A 30 €, und der Key von Projekt B ist seit gestern ungültig
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie 30 € als unvollständige Teilsumme mit „ohne Projekt B“

### Requirement: Vergleich der Heute-Summe
Die Summe der Heute-Karte in der Übersicht MUST die Veränderung gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen Uhrzeit als Betrag und Prozentwert zeigen, gekennzeichnet als Näherung („ca.“). Maßgeblich ist je Quelle die Stand-Uhrzeit des angezeigten Werts. Der Vergleich MUST entfallen, wenn einer verbundenen Quelle der heutige Wert oder der Vergleichswert fehlt oder die Währungen abweichen.

#### Scenario: Vergleich am Mittag
- **GIVEN** heute sind bis 12:20 60,00 € angefallen, am gleichen Wochentag der Vorwoche bis 12:20 näherungsweise 50,00 €
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt die Heute-Karte rechts neben der Summe „ca. ▲ 10,00 € (20 %)“ und nennt den Vergleich mit der Vorwoche zur gleichen Uhrzeit

#### Scenario: Älterer Stand
- **GIVEN** das Gerät ist offline, und der gespeicherte Heute-Wert hat den Stand 10:00
- **WHEN** der Nutzer die Übersicht um 12:00 öffnet
- **THEN** vergleicht die App mit der Vorwoche bis 10:00

#### Scenario: Vorwoche ohne Umsatz
- **GIVEN** der Vergleichswert ist 0 € und der heutige Wert 12,00 €
- **WHEN** die Heute-Karte angezeigt wird
- **THEN** zeigt sie „ca. ▲ 12,00 €“ ohne Prozentangabe

#### Scenario: Beide Werte null
- **WHEN** der heutige Wert und der Vergleichswert 0 € betragen
- **THEN** zeigt die Heute-Karte „unverändert“

#### Scenario: AdMob gerade verbunden
- **GIVEN** das AdMob-Konto wurde eben verbunden, und die Historie lädt noch nach
- **WHEN** der erste Abruf abgeschlossen ist
- **THEN** liegt der AdMob-Wert des gleichen Tages der Vorwoche für den Vergleich vor

#### Scenario: Grundlage fehlt
- **GIVEN** für den gleichen Tag der Vorwoche liegt kein AdMob-Wert vor
- **WHEN** beide Quellen verbunden sind und die Heute-Karte angezeigt wird
- **THEN** zeigt die Summe keinen Vergleich

### Requirement: Anordnung des Heute-Vergleichs
Auf den Heute-Karten der Übersicht und der AdMob-Übersicht MUST der Vergleich wie auf den Zeitraumkarten rechts neben dem Wert stehen. Bei stark vergrößerter Schrift MUST er unter dem Wert stehen.

#### Scenario: Normale Schrift
- **WHEN** eine Heute-Karte mit Vergleich bei normaler Schriftgröße angezeigt wird
- **THEN** steht der Vergleich rechtsbündig neben dem Wert

#### Scenario: Große Schrift
- **WHEN** der Nutzer die Übersicht mit 200 % Schriftgröße auf einem 360 Pixel breiten Gerät öffnet
- **THEN** steht der Vergleich unter der Summe, und kein Text ist abgeschnitten

### Requirement: Heute-Vergleich in der AdMob-Übersicht
Die Heute-Karte der AdMob-Übersicht MUST die Veränderung gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen Uhrzeit als Betrag und Prozentwert zeigen, gekennzeichnet als Näherung („ca.“). Vergleichswert ist der „AdMob-Vergleichswert für heute“ der ausgewählten Apps; das Verhalten beim Vergleichswert 0 entspricht „Vergleich der Heute-Summe“. Fehlt der heutige Wert oder der Vergleichswert, MUST der Vergleich entfallen.

#### Scenario: AdMob-Heute mit Vergleich
- **GIVEN** die ausgewählten Apps haben heute bis 12:00 Kontozeit 0,60 € eingenommen, am gleichen Wochentag der Vorwoche insgesamt 1,00 €
- **WHEN** der Nutzer die AdMob-Übersicht öffnet
- **THEN** zeigt die Heute-Karte rechts neben dem Wert „ca. ▲ 0,10 € (20 %)“ und nennt den Vergleich mit der Vorwoche zur gleichen Uhrzeit

#### Scenario: AdMob-Vorwochentag fehlt
- **GIVEN** für den gleichen Tag der Vorwoche liegt kein AdMob-Wert vor
- **WHEN** der Nutzer die AdMob-Übersicht öffnet
- **THEN** zeigt die Heute-Karte den Wert ohne Vergleich

### Requirement: AdMob-Vergleichswert für heute
Der AdMob-Vergleichswert für heute MUST die Tageseinnahmen des gleichen Wochentags der Vorwoche sein, multipliziert mit dem Anteil des laufenden AdMob-Tages, der bis zum Stand des heutigen Werts vergangen ist. Der Anteil MUST in der Reporting-Zeitzone des Kontos berechnet werden.

#### Scenario: Mittags
- **GIVEN** der AdMob-Tag der Vorwoche hatte 1,00 € und der heutige Wert hat den Stand 12:00 Kontozeit
- **WHEN** der Vergleichswert berechnet wird
- **THEN** beträgt er 0,50 €

### Requirement: Vorwochentag ohne Käufe im Index
Liegt für den Vorwochentag Bruttoumsatz vor, aber laut Transaktions-Index kein bezahlter Kauf in Berichtswährung, MUST der RevenueCat-Vergleichswert für heute der Tagesumsatz multipliziert mit dem vergangenen Anteil des UTC-Tages sein.

#### Scenario: Nur Käufe in anderer Währung
- **GIVEN** der Vorwochentag hatte 40 € Umsatz ausschließlich aus USD-Käufen ohne EUR-Betrag
- **WHEN** der Heute-Wert den Stand 12:00 UTC hat
- **THEN** beträgt der Vergleichswert 20 €
