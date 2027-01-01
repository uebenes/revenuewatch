# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
