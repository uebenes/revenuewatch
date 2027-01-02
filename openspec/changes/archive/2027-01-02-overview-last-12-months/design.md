# Design

## Context

Motivation: siehe proposal.md – Why. Ausgangslage im Code (Pfade relativ zu `app/`):

- `overviewPlan` (`lib/domain/load_plan.dart`) lädt eine Brutto-Tagesreihe ab dem 1. Januar des vorletzten Jahres bis gestern. Die AdMob-Historie reicht ebenso weit zurück. Die letzten 12 abgeschlossenen Monate beginnen frühestens am 1. Januar des Vorjahres und liegen damit immer darin.
- `overviewBars` (`lib/domain/overview.dart`) bildet die 30 Tagesbalken. `sumDays` und `_split` bilden die Summen der Zeitraumkarten samt Vollständigkeit, Währungsregel und fehlenden Projekten.
- `StackedBarChart` (`lib/features/charts/stacked_bars.dart`) zeichnet beliebig viele Balken. Datums- und Achsenformat kommen von außen; beschriftet werden nur der erste und der letzte Balken.
- Diagramm und Legende sind in `lib/features/overview/overview_screen.dart` direkt in die Liste geschrieben.

### Entscheidung des Nutzers (02.01.2027)

- 12 abgeschlossene Monate, ohne den laufenden Monat.
- Die Währungen in den gestapelten Balken müssen gleich sein (Rückmeldung während der Umsetzung, führte zu D5 und D6).

## Goals / Non-Goals

**Goals:**
- Monatsbalken entstehen aus derselben Summenlogik wie die Karte „Letzter Monat“, damit beide nie voneinander abweichen.
- Ein Balken enthält nie zwei Währungen.
- Kein zusätzlicher Abruf und kein eigener Zwischenspeicher für Monatswerte.

**Non-Goals:**
- Keine Änderung an Geste oder Achse des 30-Tage-Verlaufs; die Zeichnung ändert sich nur bei abweichender Währung.
- Keine Umrechnung mit Wechselkursen.

## Decisions

### D1: Zeitraum aus `periodRange(PeriodId.months12, …)`

Eine Funktion `overviewMonthsRange(today)` neben `overviewHistoryRange` liefert den Zeitraum. „Letzte 12 Monate“ bedeutet damit dasselbe wie auf den Detailseiten. `overviewPlan` bezieht den Zeitraum in die Berechnung des Beginns ein. Das ändert das Ergebnis heute nicht, hält den Verlauf aber abgedeckt, falls sich die Karten einmal ändern.

*Alternative: 11 abgeschlossene Monate plus laufender.* Vom Nutzer verworfen; der letzte Balken wäre am Monatsanfang fast leer und sähe wie ein Einbruch aus.

### D2: Monatsbalken aus Tageswerten mit `sumDays` und `_split`

`overviewMonthBars(OverviewInput)` bildet je Monat (`bucketsIn(range, Resolution.month)`) einen `OverviewBar` mit dem Monatsersten als Datum. Beide Quellen verwenden denselben Kalendermonat; maßgeblich ist `rcToday`, ohne RevenueCat `adToday`. Unvollständig ist ein Monat, wenn `_split` nicht vollständig ist oder Projekte fehlen, wie bei `OverviewCard.incomplete`.

Umsatzbasis und Netto-Modell wirken automatisch, weil `OverviewInput` bereits umgerechnete Tageswerte enthält.

*Alternative: Monatsreihe von RevenueCat abrufen.* Verworfen: eine weitere Anfrage je Projekt, und die Werte könnten wegen eines anderen Abrufzeitpunkts von der Karte „Letzter Monat“ abweichen.

### D3: Gemeinsame Karte für beide Verläufe

Titel, Diagramm und Legende baut eine gemeinsame Funktion in `overview_screen.dart` (wie dort schon `periodCard`), die Balken, Titel, Datums- und Achsenformat erhält. Beide Verläufe nutzen es; der 30-Tage-Verlauf behält den Key `overview-bars`, der neue erhält `overview-month-bars`. Titel ist `periodMonths(12)`, Datumsformat `monthYear`.

Die Keys `stacked-bars` und `chart-readout` im Diagramm kommen dadurch zweimal vor. In Flutter ist das zulässig, weil sie in getrennten Teilbäumen liegen; Tests müssen sie innerhalb des jeweiligen Verlaufs suchen.

### D4: Achsenformat ohne überflüssige Nachkommastellen

`Formatters` erhält ein Format für Achsenbeträge: ab 10.000 kompakt wie bisher, sonst ohne Nachkommastellen, wenn der Betrag ganzzahlig ist. `niceAxisMax` erzeugt Schritte von 1, 2, 2,5 oder 5 × 10^k; gebrochene Werte gibt es daher nur bei sehr kleinen Beträgen, und die behalten ihre Nachkommastellen.

Grund: Für die Beschriftung bleiben 46 Pixel. „5.000,00 €“ braucht bei 10,5 Pixel Schriftgröße geschätzt rund 49 Pixel und würde mit „…“ gekürzt, „5.000 €“ rund 35 Pixel.

*Alternativen:* Immer auf ganze Beträge runden – falsch bei 2,50 €. Achsenrand nach Textbreite berechnen – ändert die Geometrie beider Verläufe samt Geste, für diese Änderung zu viel.

### D5: Währungswechsel setzt die AdMob-Historie zurück

Ausgangslage: Beide Quellen werden in der Berichtswährung angefordert. `setReportCurrency` verwirft aber nur die RevenueCat-Daten. Der nächste AdMob-Abruf ersetzt acht Tage und setzt `admobSyncState.currency` auf die neue Währung; die älteren Zeilen bleiben in der alten und werden in `snapshot()` mitsummiert.

- `AdMobSync._store` löscht in derselben Transaktion alle Zeilen, deren Währung von der des neuen Berichts abweicht. Gab es solche, verfällt die Abdeckung außerhalb des Berichtszeitraums, und die Historie beginnt wieder an dessen Anfang. Den Rest erledigen Lückenschluss und Backfill wie nach dem ersten Verbinden, samt Fortschritt. Weil das am Zeilenbestand hängt und nicht am Wechsel selbst, repariert es auch schon vermischte Daten.
- Gelöscht wird erst mit einem gültigen Bericht in der Hand. Getrennte Konten mit behaltenem Stand verlieren also nichts.
- `snapshot()` lässt Zeilen mit anderer Währung als `state.currency` aus und wertet ihre Tage als fehlend, damit vermischte Daten auch offline nicht addiert werden.
- Die zuletzt **angeforderte** Währung wird als Einstellung gespeichert. Weicht sie von der Berichtswährung ab, gilt der Stand als veraltet, und Übersicht und AdMob-Bereich rufen sofort ab. Der Vergleich mit der angeforderten statt der gelieferten Währung verhindert ständige Abrufe, falls AdMob einmal anders antwortet.
- Die Nachlade-Schleife im AdMob-Bereich liest das Repository vor jedem Schritt neu, sonst liefe sie nach einem Wechsel in der alten Währung weiter.

*Alternativen:* Alles sofort in `setReportCurrency` löschen – verliert offline und bei getrenntem Konto den Stand. Währung in den Primärschlüssel aufnehmen – Migration und doppelter Bestand ohne Nutzen.

### D6: Bei abweichender Währung nur RevenueCat stapeln

Zwischen Wechsel und erstem Abruf sowie bei getrenntem Konto liegt AdMob in einer anderen Währung vor. `StackedBar` erhält dafür die Angabe, ob der AdMob-Anteil vergleichbar ist; wenn nicht, zählt er weder zur Höhe noch wird er gezeichnet. Beim Ablesen wird er in seiner eigenen Währung formatiert. Der Hinweis nutzt den vorhandenen Text `currencyDiffers`.

## Risks / Trade-offs

- [Nach einem Währungswechsel sind ältere Monate unvollständig, bis die Historie neu geladen ist] → Sie füllen sich wie beim ersten Verbinden, neueste zuerst; falsche Summen wären schlimmer.

- [Bei einem jungen AdMob-Konto sind viele Monate dauerhaft „unvollständig“] → Gewollt nach „Nur vergleichbare Perioden summieren“; der vorhandene Anteil bleibt sichtbar.
- [Während des Nachladens der AdMob-Historie füllen sich die Monate erst nach und nach] → Die Übersicht liest bei jedem Fortschritt neu, und der Fortschritt ist sichtbar.
- [Lange Währungskürzel oder stark vergrößerte Schrift können die Achse weiterhin kürzen] → Wie beim 30-Tage-Verlauf; das Ablesen zeigt den vollen Betrag.
