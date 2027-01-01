# Design

## Context

Motivation: siehe proposal.md – Why. Ausgangslage im Code (Pfade relativ zu `app/`):

- `comparisonCards(today)` in `lib/domain/period_cards.dart` liefert alle Zeitraumkarten allein aus dem Datum. Übersicht, AdMob-Übersicht und Ladeplan nutzen dieselbe Funktion.
- `overviewPlan` in `lib/domain/load_plan.dart` bildet daraus genau eine Brutto-Tagesreihe, deren Beginn der früheste Tag aller Karten und Vergleiche ist.
- `overviewCards` in `lib/domain/overview.dart` berechnet die Karten je Quelle mit deren eigenem „heute“ (`rcToday` in UTC, `adToday` in der AdMob-Zeitzone) und addiert sie nach `CardPeriod`.
- Der AdMob-Backfill (`lib/sources/admob/admob_sync.dart`) endet an `oldestReportDay` = Monatsanfang minus 24 Monate oder nach zwölf leeren Monaten. Danach steht `backfillDone` dauerhaft auf wahr, und `AdMobScreen._backfill` ruft `backfillStep` nur noch bei Lücken auf.

### Entscheidungen des Nutzers (01.01.2027)

- „Letztes Jahr“ erscheint dauerhaft, nicht nur am 1. Januar oder im Januar, auch wenn dafür mehr Daten geladen und gespeichert werden.
- Zugestimmt zu: Karte in beiden Übersichten, längere AdMob-Historie, gleicher Kalenderzeitraum beider Quellen auch für „Letzter Monat“, längere Demo-Daten.

### Prüfung der APIs vom 01.01.2027

**RevenueCat** (live, rein lesend, zwei Projekte): `GET /projects/{id}/charts/revenue` mit `resolution=0`, `realtime=true`, `expand_periods=false`, Ende 31.12.2026.

| Beginn | Tage in der Antwort | Größe | Dauer |
|---|---|---|---|
| 01.01.2025 | 730 von 730 | 95 KB | 1,0 s |
| 01.01.2024 | 1.096 von 1.096 | 141 KB | 1,1 s |
| 01.01.2023 | 1.461 von 1.461 | 187 KB | 1,2 s |

- Keine Kürzung und kein Fehler. Der längste Zeitraum dieser Änderung sind 1.096 Tage.
- Tage ohne Umsatz kommen als 0, nie als null. Das gilt auch für das zweite Projekt, das noch gar keinen Umsatz hat. Ein junges Projekt macht „Letztes Jahr“ also nicht unvollständig.

**AdMob** (Dokumentation, https://developers.google.com/admob/api/reference/rest/v1/accounts.networkReport/generate): Für `dateRange` sind weder eine Grenze in die Vergangenheit noch eine Höchstlänge oder eine Aufbewahrungsfrist genannt. Dokumentiert sind höchstens 100.000 Zeilen je Bericht; die vorhandenen Monatsblöcke bleiben weit darunter. Live nicht geprüft, weil dafür eine interaktive Anmeldung nötig ist (Task 5.3).

## Goals / Non-Goals

**Goals:**
- Die Karte entsteht aus den vorhandenen reinen Funktionen, ohne Sonderweg in der Oberfläche.
- Keine zusätzliche RevenueCat-Anfrage und keine Schema-Migration.

**Non-Goals:**
- Keine getrennte Ablage abgeschlossener Jahre.
- „Dieser Monat“ und „Dieses Jahr“ bleiben je Quelle abgegrenzt. Weicht die AdMob-Zeitzone von UTC ab, kann einer Quelle dort für einige Stunden der erste Tag fehlen; die Karte ist dann wie bisher „unvollständig“, addiert aber keine verschiedenen Zeiträume.
- Keine längere Transaktionshistorie in den Demo-Daten.

## Decisions

### D1: Neuer Wert `CardPeriod.lastYear`, immer zuletzt

`comparisonCards` hängt am Ende ohne Bedingung eine Karte an: 1. Januar bis 31. Dezember von `t.year - 1`, Vergleich dasselbe für `t.year - 2`. Reihenfolge damit wie bei den Monaten: laufender vor abgeschlossenem Zeitraum.

`cardPeriodTitle` und `cardPeriodCompare` sind erschöpfende `switch`-Ausdrücke; der Compiler zeigt alle Stellen, die den neuen Wert behandeln müssen. Die Detail-Sheets arbeiten mit dem Zeitraum der Karte und brauchen keine Änderung.

*Alternativen: nur am 1. Januar oder nur im Januar zeigen.* Vom Nutzer verworfen.

### D2: Eine Tagesreihe statt getrennter Abrufe

`overviewPlan` bleibt unverändert und beginnt durch D1 automatisch am 1. Januar des vorletzten Jahres. Am 1. Januar 2027 ist das 01.01.2025 bis 31.12.2026.

*Alternative: abgeschlossene Jahre einmalig laden und separat cachen.* Verworfen: Erstattungen ändern auch ältere Tage, und gemessen kostet ein Jahr mehr nur rund 45 KB und 0,1 s. Zwei Reihen müssten außerdem für Karten, Sheets und Verlauf zusammengeführt werden.

`cachedSeries` findet nur exakt gleiche Zeiträume. Nach dem Update gibt es für den neuen Zeitraum daher bis zum ersten Abruf keinen Stand, genau wie heute nach jedem Tageswechsel.

### D3: Gemeinsamer Kalenderzeitraum für abgeschlossene Zeiträume

Sind beide Quellen verbunden, übernimmt der AdMob-Anteil in `overviewCards` für `lastMonth` und `lastYear` die `PeriodCardRange` der RevenueCat-Karte, statt sie aus `adToday` zu bilden. Weil die Karte diesen Zeitraum als `adRange` weitergibt, rechnet auch das Sheet richtig. Alle anderen Karten bleiben unverändert.

```
  1. Januar 2027, 03:00 UTC, AdMob in Los Angeles (dort 31. Dezember 2026)

                    RevenueCat     AdMob bisher    AdMob neu
  Letzter Monat     Dez. 2026      Nov. 2026       Dez. 2026
  Letztes Jahr      2026           2025            2026
```

Der 31. Dezember zählt dann mit seinem vorläufigen Teilwert. Das entspricht dem heutigen Umgang mit vorläufigen Tagen; das Delta bleibt. Ist der laufende AdMob-Tag noch nicht abgerufen, ist die Karte bis zum nächsten Abruf „unvollständig“.

*Alternative: Karte ausblenden, bis beide Quellen im neuen Jahr sind.* Verworfen: Die Karte soll immer da sein.

### D4: AdMob-Grenze am 1. Januar des vorletzten Jahres

`oldestReportDay(today)` liefert `DateTime.utc(today.year - 2, 1, 1)`. Das sind im Januar 24 und im Dezember 35 volle Monate, also nie weniger als bisher; die Analyse über 24 Monate bleibt abgedeckt. Backfill und Lückenschluss nutzen die Funktion bereits beide. `backfillMonths` entfällt; `backfillPercent` rechnet gegen die Zahl der Monate von `oldestReportDay(today)` bis heute.

*Alternative: fest 36 Monate.* Verworfen: lädt je nach Monat bis zu ein Jahr, das keine Karte braucht.

Gespeicherte Tage werden nie gelöscht, nur weil die Grenze weiterrückt.

### D5: Nach alter Grenze beendete Historie fortsetzen

Wer AdMob mit einer alten App-Version ab Februar 2027 verbindet, hat eine beendete Historie, die nicht bis zum 1. Januar 2025 reicht. Ältere Verbindungen sind nicht betroffen.

Eine reine Funktion in `admob_sync.dart` entscheidet, ob die Historie wirklich vollständig ist. Trotz `backfillDone` ist sie es **nicht**, wenn alle Bedingungen gelten:

1. `backfillCursor` liegt nach `oldestReportDay(today)`.
2. `oldestData` ist bekannt.
3. Zwischen `backfillCursor` und `oldestData` liegen weniger als zwölf Monate. Sonst endete die Historie wegen leerer Monate und wird nicht erneut angefordert.

`RealAdMobRepository.snapshot` liefert als `backfillDone` das Ergebnis dieser Funktion, damit `AdMobScreen` den Backfill startet, und `backfillStep` verwendet dieselbe Funktion anstelle von `s.backfillDone`. Jeder Schritt verschiebt den Cursor nach hinten, das Nachladen endet also an der Grenze oder nach zwölf leeren Monaten.

Folge: Auch am 1. Januar eines neuen Jahres löst das nichts aus, weil die Grenze dann nach vorn rückt.

*Alternative: `backfillDone` per Migration zurücksetzen.* Verworfen: träfe auch vollständige Historien und braucht eine Schema-Version.

### D6: Demo-Daten

- RevenueCat-Reihen beginnen am früheren Termin von „Monatsanfang minus 25 Monate“ und 1. Januar des vorletzten Jahres, AdMob am 1. Januar des vorletzten Jahres.
- Die künstlichen Lücken liegen heute bei einem Drittel bzw. der Hälfte der Reihe. Mit längeren Reihen fielen die AdMob-Lücken meist in „Letztes Jahr“, und die Karte wäre im Demo-Modus dauerhaft unvollständig. Sie wandern deshalb fest in den **Dezember des vorletzten Jahres** (zwei Tage RevenueCat, drei Tage AdMob). Dieser Monat liegt an jedem Tag des Jahres in den letzten 24 abgeschlossenen Monaten, die Lücken bleiben also in der Analyse sichtbar.
- Folge: „Dieses Jahr“ zeigt im Demo-Modus immer ein Delta, „Letztes Jahr“ zeigt den vollen Wert mit „Vergleich nicht verfügbar“. Jede Lücke in den letzten 24 Monaten trifft eine der beiden Jahreskarten; hier stört sie am wenigsten.

### D7: Texte

| Datei | `cardLastYear` | `cmpPrevYear` |
|---|---|---|
| en | Last year | vs. year before |
| de | Letztes Jahr | ggü. vorletztem Jahr |
| fr | Année dernière | vs. année précédente |
| es | Año pasado | vs. año anterior |
| pt_BR | Ano passado | vs. ano anterior |
| it | Anno scorso | vs. anno precedente |
| nl | Vorig jaar | vs. jaar ervoor |
| pl | Poprzedni rok | vs. rok wcześniej |
| tr | Geçen yıl | önceki yıla göre |
| ja | 昨年 | 前々年比 |
| ko | 지난해 | 전전년 대비 |
| zh_Hans | 去年 | 较前一年 |

`app_pt.arb` und `app_zh.arb` entstehen per Skript (siehe `app/docs/LOCALIZATION.md`).

## Risks / Trade-offs

- [AdMob liefert möglicherweise weniger als 35 Monate] → Die App behandelt das wie heute: ältere Tage gelten als nicht verfügbar, die Karte zeigt den Wert mit „Vergleich nicht verfügbar“.
- [AdMob-Konto erst im Lauf des vorletzten Jahres gestartet] → Kein Delta für „Letztes Jahr“, obwohl RevenueCat vollständig ist. Gewollt nach „Nur vollständige Zeiträume vergleichen“.
- [Mehr Zeilen je Aktualisierung, bis 1.096 je Projekt] → Schreiben läuft wie bisher in einer Transaktion. Alte Punkte desselben Zeitraums werden ersetzt, der Bestand wächst also nicht mit jeder Aktualisierung.
- [Andere Demo-Werte durch die geänderte Zufallsfolge] → Golden-Bilder neu erzeugen und prüfen; Tests mit festen Demo-Werten anpassen.
- [Demo-Transaktionen reichen nur 400 Tage zurück] → Gegen Jahresende nennt das Demo-Sheet „Letztes Jahr“ wenige Käufe bei vollem Umsatz. Hingenommen, weil mehr Transaktionen auch Demo-Kunden und Filter ändern würden.

## Migration Plan

Keine Schema-Änderung. Nach dem Update lädt die Übersicht einmal die längere Reihe; AdMob setzt nur nach D5 fort. Ein Rückschritt auf die alte Version ist ohne Datenverlust möglich, zusätzliche Tage bleiben ungenutzt liegen.
