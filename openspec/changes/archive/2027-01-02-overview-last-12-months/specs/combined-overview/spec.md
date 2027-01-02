# Spec Delta

## ADDED Requirements

### Requirement: 12-Monats-Verlauf
Die Übersicht MUST unter dem Titel „Letzte 12 Monate“ die letzten 12 abgeschlossenen Kalendermonate als gestapelte Monatsbalken aus RevenueCat- und AdMob-Anteil mit Legende zeigen, den ältesten Monat zuerst. Der laufende Monat MUST NOT enthalten sein. Beim Ablesen MUST der Monat mit Jahr, Gesamtsumme und den Anteilen der verbundenen Quellen erscheinen.

#### Scenario: Zeitraum
- **GIVEN** heute ist der 9. Dezember 2026
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt der Verlauf zwölf Balken von Dezember 2025 bis November 2026

#### Scenario: Monatserster
- **WHEN** heute der 1. Januar 2027 ist
- **THEN** zeigt der Verlauf Januar bis Dezember 2026

#### Scenario: Monat ablesen
- **GIVEN** im November 2026 fielen 800 € Abo-Umsatz und 200 € Werbeeinnahmen an
- **WHEN** der Nutzer den Balken dieses Monats per Long-Press abliest
- **THEN** zeigt die App „Nov. 2026“, 1.000 € als Gesamtsumme und die Beträge 800 € und 200 €

#### Scenario: Nur eine Quelle
- **WHEN** nur RevenueCat verbunden ist
- **THEN** zeigen Balken, Legende und abgelesene Werte nur den Abo-Umsatz, und die Monate gelten nicht wegen AdMob als unvollständig

#### Scenario: Offline
- **GIVEN** das Gerät ist offline, und die Tageswerte sind gespeichert
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** zeigt der Verlauf die Monate aus den gespeicherten Werten

### Requirement: Monatswerte im 12-Monats-Verlauf
Ein Monatsbalken MUST die Summe der Tageswerte beider Quellen für denselben Kalendermonat in der gewählten Umsatzbasis zeigen, abgegrenzt nach „Gleicher Kalenderzeitraum beider Quellen“ (period-comparison). Fehlen einer verbundenen Quelle Tage des Monats, MUST der Monat als unvollständig gekennzeichnet sein und nur die vorhandenen Werte zeigen; ein ganz fehlender Anteil MUST als unbekannt erscheinen, nicht als 0.

#### Scenario: Gleich wie die Karte
- **WHEN** die Übersicht die Karte „Letzter Monat“ und den 12-Monats-Verlauf zeigt
- **THEN** stimmen Gesamtsumme und Anteile des letzten Balkens mit der Karte überein

#### Scenario: AdMob-Konto jünger als 12 Monate
- **GIVEN** AdMob-Daten liegen erst seit dem 10. Juni 2026 vor
- **WHEN** der Nutzer im Dezember 2026 die Monate Mai und Juni abliest
- **THEN** zeigt Mai den Abo-Anteil mit „AdMob unbekannt“, Juni beide Anteile, und beide Monate sind als unvollständig gekennzeichnet

#### Scenario: Monatswechsel mit pazifischer AdMob-Zeitzone
- **GIVEN** beide Quellen sind verbunden, die AdMob-Reporting-Zeitzone ist America/Los_Angeles und es ist der 1. März, 03:00 UTC
- **WHEN** der Verlauf berechnet wird
- **THEN** ist der letzte Balken für beide Quellen der Februar, und der dort noch laufende 28. bzw. 29. Februar zählt mit seinem vorläufigen Wert

#### Scenario: Umsatzbasis umstellen
- **WHEN** der Nutzer die Umsatzbasis von Brutto auf Netto stellt
- **THEN** zeigen die Monatsbalken sofort den RevenueCat-Anteil nach dem Netto-Modell und den AdMob-Anteil unverändert

### Requirement: Achse des 12-Monats-Verlaufs
Die Achse des 12-Monats-Verlaufs MUST ganze Beträge ohne Nachkommastellen beschriften und den ersten und letzten Monat mit Jahr nennen. Abgelesene Beträge MUST die in der Währung üblichen Nachkommastellen behalten.

#### Scenario: Vierstellige Monatsbeträge
- **WHEN** der höchste Monat bei 8.400 € liegt und die App auf Deutsch läuft
- **THEN** ist der mittlere Achsenwert mit „5.000 €“ statt „5.000,00 €“ beschriftet

#### Scenario: Sehr kleine Beträge
- **WHEN** der höchste Monat bei 4,20 € liegt
- **THEN** ist der mittlere Achsenwert mit „2,50 €“ beschriftet und nicht gerundet

### Requirement: Gleiche Währung in gestapelten Balken
Im 30-Tage- und im 12-Monats-Verlauf MUST ein Balken nur Beträge derselben Währung stapeln. Liegen die AdMob-Beträge in einer anderen Währung als die RevenueCat-Beträge vor, MUST der Verlauf nur den RevenueCat-Anteil als Balken zeigen und auf die Abweichung hinweisen. Beim Ablesen MUST jeder Anteil in seiner eigenen Währung erscheinen, ohne Gesamtsumme. Eine Umrechnung MUST NOT stattfinden.

#### Scenario: Gleiche Währung
- **WHEN** beide Quellen Beträge in EUR liefern
- **THEN** stapelt jeder Balken beide Anteile, und Achse, Gesamtsumme und Anteile sind in EUR beschriftet

#### Scenario: AdMob noch in anderer Währung
- **GIVEN** die RevenueCat-Beträge liegen in EUR und die AdMob-Beträge in USD vor
- **WHEN** der Nutzer einen Balken abliest
- **THEN** ist nur der RevenueCat-Anteil als Balken gezeichnet, der AdMob-Betrag steht in USD, es gibt keine Gesamtsumme, und unter dem Verlauf steht der Hinweis auf die abweichende Währung

## MODIFIED Requirements

### Requirement: Aufbau der Übersicht
Der Bereich Übersicht MUST von oben nach unten die Heute-Karte, die Zeitraumkarten (siehe period-comparison), den Verlauf der letzten 30 abgeschlossenen Tage und den Verlauf der letzten 12 abgeschlossenen Monate zeigen. Er MUST keine Auswahl von Zeitraum, Auflösung oder Kennzahl anbieten.

#### Scenario: Übersicht öffnen
- **WHEN** RevenueCat und AdMob verbunden sind und der Nutzer die Übersicht öffnet
- **THEN** sieht er Heute, die Zeitraumkarten, den 30-Tage-Verlauf und den 12-Monats-Verlauf ohne vorherige Auswahl
