# Design

Motivation siehe proposal.md, Anforderungen siehe `specs/`. Pfade relativ zu `app/`.

## Context

- `RevenueCatScreen._load` ruft sieben Charts und danach `/metrics/overview` ab. `runRcPlan` arbeitet innerhalb eines Projekts nacheinander, und der `RateLimiter` erzwingt `minGap` = 2,4 s. Bei 8 Anfragen sind das mindestens 7 × 2,4 = 16,8 s. Der Bildschirm übernimmt neue Werte erst nach der letzten Anfrage.
- RevenueCat dokumentiert für „Charts & Metrics“ 25 Anfragen pro Minute und API-Key. Ein Mindestabstand oder eine Grenze für gleichzeitige Anfragen wird dort nicht erwähnt (geprüft am 28.12.2026). Antworten nennen den Verbrauch in `RevenueCat-Rate-Limit-Current-Usage` und `-Current-Limit`.
- `cachedSeries` verlangt exakt denselben Zeitraum. Weil das Kartenfenster „bis gestern“ reicht, passt nach jedem UTC-Tageswechsel kein gespeicherter Abruf mehr, obwohl die Punkte noch in `rc_chart_points` liegen.
- Die Zahler-Phase sortiert nach letztem Kauf, neueste zuerst. Wer gerade gekauft hat, verlängert aber meist nicht heute. Heutige Verlängerungen stehen deshalb oft weit hinten, und neue Käufer findet erst die Vervollständigung nach allen Zahlern.
- Audience-Bedingungen auf `mostRecentPurchaseAt` funktionieren live. `mostRecentRenewalAt` steht in der OpenAPI-Spec. Ein Erstkauf war nach höchstens rund einer Stunde in den Audience-Daten (Spike in `audience-based-payer-sync`).
- ARR ist laut RevenueCat-Doku der MRR am Periodenende × 12.

## Goals / Non-Goals

**Goals:**
- Die Ladezeit der Übersicht hängt von der langsamsten Antwort ab, nicht von der Zahl der Karten.
- Heutige Käufe brauchen eine Zahl von Anfragen, die von den heutigen Käufen abhängt, nicht von der Zahl aller Zahler.
- Netto-Karte und ARR kosten keine Anfrage.

**Non-Goals:**
- Keine Priorisierung im `RateLimiter`, keine Schema-Änderung.
- Kein Rückgriff auf ältere Zeiträume auf den Detailseiten.
- Keine höhere Parallelität der Kunden-Abrufe.

## Decisions

### 1. Chart-Limiter ohne Mindestabstand
Der Limiter für Charts und Metrics bekommt `minGap` = 0. Das gleitende Fenster (25 je 60 s) bleibt und hält auch ein festes Minutenfenster des Servers ein. `Retry-After` hält den Limiter weiter insgesamt an. Der Audience-Limiter bleibt unverändert.

Live gemessen am 28.12.2026 (ein Projekt, nur lesend, je Runde ein anderes Zeitfenster gegen Cache-Effekte, 65 s Pause zwischen den Runden):

| Runde | Anfragen | gleichzeitig | Status | alle fertig nach |
| --- | --- | --- | --- | --- |
| nacheinander, ohne Abstand (2 Läufe) | 8 | 1 | 8 × 200 | 8,1 / 7,2 s |
| begrenzt | 8 | 4 | 8 × 200 | 5,7 s |
| parallel (2 Läufe) | 8 | 8 | 8 × 200 | 3,6 / 3,5 s |
| ganzes Kontingent | 25 | 25 | 25 × 200 | 3,5 s |

Kein einziges 429, und die Antwortzeiten steigen bei 25 gleichzeitigen Anfragen nicht. Den Rest der Wartezeit verursacht allein `ltv_per_customer` (Umsatz pro Nutzer) mit rund 3,5 s; die übrigen Antworten lagen parallel bei 0,2 bis 1,2 s. Die Header melden ein Limit von 25. Mehr als 25 Anfragen pro Minute wurden bewusst nicht getestet. Eine eigene Obergrenze für gleichzeitige Anfragen ist deshalb nicht nötig.

*Alternative:* kleinerer Abstand, z. B. 300 ms. Verworfen: Er schützt vor keiner dokumentierten Grenze.

### 2. Parallele Abrufe, Anzeige je Karte
`runRcPlan` startet alle veralteten Reihen eines Projekts in Planreihenfolge gleichzeitig und meldet jede fertige Reihe über `onResult`. Der Limiter ist FIFO, die Planreihenfolge ist also auch die Sendereihenfolge: Bei Detailseiten bleibt der Zeitraum vor der Vorperiode.

`RevenueCatScreen` reiht `/metrics/overview` vor den Charts ein. `fetchOverview` bekommt dafür wie `fetchToday` einen Parameter `onQueued`; die Charts starten, sobald der Abruf eingereiht ist, nicht erst nach seiner Antwort. Die Charts folgen in Kartenreihenfolge. Nach jedem Ergebnis liest der Bildschirm den Cache dieser Kennzahl neu und entfernt nur deren Ladezustand. Karten mit derselben Reihe (Brutto und Netto, MRR und ARR) werden gemeinsam fertig. MRR, ARR, Aktive Abos und Aktive Kunden zeigen ihren Wert schon nach dem Overview-Abruf, die Sparkline folgt.

Bei mehreren Projekten wird eine Reihe erst gemeldet, wenn sie für alle Projekte fertig oder fehlgeschlagen ist. So springt kein Wert über eine Teilsumme. Dasselbe gilt für die Overview-Werte.

`LatestOnly` je Lauf verhindert, dass ein älterer Lauf Ladezustände eines neueren entfernt. `runRcPlan` wird auch von der Übersicht (eine Reihe) und den Detailseiten benutzt; ohne `onResult` bleibt sein Ergebnis unverändert.

Sync-Status, Reauth-Markierung und Bewertungs-Signale werden weiter einmal am Ende behandelt.

### 3. Letzter Stand nach Tageswechsel
Findet `cachedSeries` für eine Karte keinen exakten Abruf, liefert ein neuer Lesezugriff `latestSeries` den jüngsten gespeicherten Abruf derselben Chart, Auflösung und Währung ohne Filter, mit gleicher Zahl von Perioden (`bucketsIn`, nicht Tage: zwölf Monate haben 365 oder 366 Tage) und früherem Ende. Der Snapshot nennt seinen Zeitraum.

`kpiFigure` rechnet dann mit dem Tag nach dem Ende dieses Zeitraums als „heute“. Dadurch bleiben Summe, Delta und Sparkline in sich stimmig. Die Karte nennt das Enddatum („Stand bis 27.12.“) und gilt als veraltet, der Abruf startet also trotzdem.

MRR, ARR, Aktive Abos und Aktive Kunden nehmen ihren Wert weiter aus dem gespeicherten Overview-Abruf (`rc_overview`, ohne Zeitraum) und nennen dessen Abrufdatum, wenn er nicht von heute ist. Delta und Sparkline kommen aus der älteren Reihe. Churn-Rate und Umsatz pro Nutzer betrifft der Rückgriff nur nach einem Monatswechsel.

Bei mehreren Projekten gilt während des Ladens der jüngste Zeitraum, den alle einbezogenen Projekte gemeinsam haben, sonst der jeweils vorhandene. Schlägt danach ein Projekt fehl, rechnet die Karte im neuen Zeitraum: Das fehlgeschlagene Projekt trägt seine gespeicherten Tage bei, ist als veraltet genannt, und seine fehlenden Tage gelten als Teilsumme. Das erfüllt das bestehende Szenario „Ein Projekt fällt aus“ auch nach einem Tageswechsel; heute liefert `cachedSeries` dort nichts.

*Alternative:* Lücken im neuen Zeitraum zeigen. Verworfen: Ohne den gestrigen Tag gäbe es nur Teilsummen ohne Delta.

### 4. ARR als abgeleitete Kennzahl
`RcMetric.arr` nutzt wie `net` die Chart einer anderen Kennzahl: `chartMetricFor(arr)` = `mrr`. Gespeichert wird nur MRR; die Umrechnung × 12 erfolgt bei der Anzeige in Karte, Kurve, Vorperiode, Statistik und CSV. Filter und Summen über Projekte ergeben sich aus MRR. Die Umrechnung je Kennzahl liegt an einer Stelle in `domain/` und umfasst auch das Netto-Modell. Stellen, die heute direkt auf `RcMetric.net` prüfen, nutzen `chartMetricFor`.

Die CSV nennt als Berechnungsbasis `revenuecat; arr=mrr*12`.

*Alternative:* die Chart `arr` abrufen. Verworfen: eine Anfrage mehr für denselben Wert.

### 5. Netto-Karte
`RcKpi.net` steht direkt nach `gross` und nutzt dieselbe Reihe. Das Netto-Modell ist linear, daher ist es gleich, ob Tageswerte oder Summen umgerechnet werden. Eine Änderung des Modells wirkt sofort, weil der Bildschirm `netModelProvider` beobachtet.

Beide Karten öffnen die Detailseite Umsatz. Das Antippen setzt die gespeicherte Basis auf Brutto bzw. Netto, der Umschalter dort bleibt bedienbar. `RcDetailPage(metric: net)` würde die Basis fest auf Netto halten und wird deshalb nicht verwendet; dieser Sonderfall entfällt.

*Alternativen:* eine zweite Zeile in der Umsatzkarte (leicht zu übersehen) oder ein Umschalter Brutto/Netto für die ganze Seite (nie beides zugleich sichtbar). Der Nutzer hat sich am 28.12.2026 für die eigene Karte entschieden. Gerechnet wird bewusst mit dem Netto-Modell aus dem Bruttoumsatz, nicht mit den Nettowerten von RevenueCat.

Kartenreihenfolge: MRR, ARR, Bruttoumsatz, Netto (Modell), Aktive zahlende Abos, Neue Kunden, Aktive Kunden, Churn-Rate, Umsatz pro Nutzer.

### 6. Namen
`metricMrr` und `metricArr` enthalten den ausgeschriebenen Namen mit Abkürzung in Klammern. Die CSV nutzt schon heute die interne Kennung (`mrr`, `arr`), Kurztexte sind dafür nicht nötig. Beide Karten nennen als Bezugsfenster „Aktuell · brutto“, damit neben der Netto-Karte klar ist, welche Basis gilt. Der Info-Text zu MRR nennt die Normalisierung auf einen Monat und den Ausschluss von Einmalkäufen; der zu ARR nennt „MRR × 12“ und dass es eine Hochrechnung ist, keine Prognose. Beide nennen „brutto, vor Abzug von Umsatzsteuer und Store-Gebühr“.

### 7. Schritt „Heute“ im Transaktions-Sync
Vor der Zahler-Phase läuft ein neuer Schritt mit zwei Quellen:

1. **Audience-Abfrage** für `mostRecentPurchaseAt` und `mostRecentRenewalAt` am heutigen UTC-Tag. Sie findet auch neue Käufer. Die Probe (Task 3.1) klärt, ob eine der beiden Bedingungen genügt; dann entfällt die andere.
2. **Lokal fällige Abos**: Abos aus `rc_subscriptions`, deren Periode seit dem letzten Snapshot endete oder in den nächsten 24 Stunden endet. Die Stores buchen teils vor dem Periodenende ab. Diese Quelle deckt die Verzögerung der Audience-Daten und Keys ohne Audiences-Berechtigung ab.

Zuerst werden die Kunden aus der Audience-Abfrage geprüft, danach die lokal fälligen, jeder Kunde einmal. Dafür dient die vorhandene Detailprüfung `_checkBatch`; Audience-Werte werden wie in der Vervollständigung gespeichert. Hier geprüfte Kunden gelten im selben Lauf als erledigt, für die übrigen Zahler wie für die Vervollständigung.

Weil der Schritt bei mehreren Projekten in einem eigenen `TxSync.run` läuft, lassen sich die geprüften IDs nicht im Speicher weitergeben. Die Zahler-Phase überspringt deshalb Zahler, deren `rc_payers.checked_at` nicht vor dem Beginn des Schritts „Heute“ liegt. Fehlgeschlagene Kunden behalten ihren alten Zeitpunkt und werden regulär nachgeholt. Neue Käufer stehen danach in `rc_payers` und gelten für die Vervollständigung als bekannte Zahler.

- Meldet die Abfrage mehr als 50 Kunden, wird das Tagesfenster wie bisher nach Store und Land geteilt. Bleibt es unvollständig, finden die übrigen Phasen den Rest.
- Ist die Audience-Abfrage als nicht verfügbar gespeichert, entfällt Quelle 1. Ein 403 führt wie bisher nicht zu „Erneut verbinden erforderlich“, und kein Fehler, der „nicht verfügbar“ bedeutet, bricht den Lauf ab.
- Der Schritt hat keinen eigenen Checkpoint: Nach einer Unterbrechung läuft er erneut, das kostet wenige Anfragen. „Letzte Aktualisierung“ gilt weiter erst nach der ganzen Zahler-Phase.
- Bei mehreren Projekten läuft er zuerst für alle Projekte, dann folgen die Zahler. Es gilt weiter eine gemeinsame Sperre.
- `TxSyncPhase.today` steuert die Fortschrittsanzeige „Heutige Käufe werden geladen“. Der Schritt gehört zu `payers: true`: Öffnen, Pull-to-Refresh, Abgleich mit der Echtzeit-Chart und Hintergrund-Task lösen ihn damit aus, und `TxSyncController` behandelt ihn wie die Zahler-Phase (nicht durch eine weitere Aktualisierung unterbrechen). Stellen, die nur auf `TxSyncPhase.payers` prüfen, z. B. in `transactions_screen.dart`, müssen `today` einschließen.

*Alternative:* nur die Sortierung der Zahler ändern. Verworfen: Neue Käufer kämen weiterhin erst nach allen Zahlern.

## Risks / Trade-offs

- [RevenueCat drosselt gleichzeitige Anfragen künftig oder bei anderen Projekten] → In der Messung trat das nicht auf (Entscheidung 1). 429 wird wie bisher mit `Retry-After` behandelt.
- [Das Minutenkontingent ist schneller verbraucht: Übersicht 8 Anfragen, drei manuelle Aktualisierungen in einer Minute 24] → Danach wartet der Limiter wie bisher; die Karten zeigen solange den alten Wert.
- [Audience-Daten hinken nach] → Lokal fällige Abos decken Verlängerungen ab. Ein Erstkauf kann bis zu etwa einer Stunde fehlen; der Abgleich mit der Echtzeit-Chart bleibt bestehen. Käufe kurz vor Mitternacht UTC erscheinen eventuell erst am Folgetag in den Audience-Daten und kommen dann über die übrigen Phasen.
- [Karte mit altem Zeitraum wird für aktuell gehalten] → Enddatum auf der Karte und Ladezeichen.
- [Lange Kennzahlnamen brechen um] → Layout-Tests bei 360 Pixeln und größter Schrift.
- [Netto-Karte wird als Auszahlung verstanden] → Kennzeichnung „Netto (Modell)“; Prozentsätze und Hinweis auf der Detailseite.

## Migration Plan

Keine Datenmigration. Ein Rollback der App-Version ist ohne Weiteres möglich; gespeicherte Daten behalten ihr Format.
