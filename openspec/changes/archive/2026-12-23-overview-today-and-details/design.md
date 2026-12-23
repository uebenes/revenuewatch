# Design

Motivation siehe proposal.md, Anforderungen siehe `specs/`.

## Context

- `OverviewScreen._load` führt die Abrufe nacheinander aus (RC-Tagesreihe, RC-Heute, AdMob) und liest den Cache erst nach dem letzten neu.
- `AppShell` baut alle Tabs in einem `IndexedStack`. `RevenueCatScreen` ruft deshalb schon beim App-Start bis zu sieben Charts und `/metrics/overview` ab. Alle teilen sich je Projekt einen `RateLimiter` mit 2,4 s Mindestabstand (FIFO). Der Heute-Abruf kann so bis zu etwa 19 s warten. `TransactionsScreen` wartet bereits auf Sichtbarkeit.
- `AdMobScreen` lädt ebenfalls sofort und setzt die Historie fort (`backfillStep`). `refreshRecent` holt erst die App-Liste, dann den Bericht. `backfillStep` schreibt auch `lastOk`; dieser Zeitpunkt sagt also nichts über den Stand von heute.
- Die Übersicht reagiert weder auf die Rückkehr in die App noch auf `TxSyncState.revision`. Ein Delta, das erst nach dem Zahler-Sync möglich wird, erscheint deshalb nicht.
- `refreshRecent` holt sieben Tage einschließlich heute (`heute-6` bis `heute`). Der Vergleichstag `heute-7` ist nicht dabei und liegt nach dem Verbinden erst mit dem ersten Backfill-Schritt vor.
- Die Übersicht lädt nicht neu, wenn das Gerät wieder online ist, und reagiert weder auf `dataVersionProvider` (App-Auswahl) noch auf Fortschritte des AdMob-Backfills. Die anderen Bereiche tun das.
- Im Demo-Modus ist AdMob-Heute fest das 0,45-Fache eines Tages mit Stand Mitternacht. Ein Vergleich nach Uhrzeit ergäbe dort 0.
- Die AdMob API v1 bietet im Netzwerkbericht als Zeitdimensionen nur `DATE`, `WEEK` und `MONTH` (Discovery-Dokument, Revision 20261216, geprüft am 23.12.2026).

## Goals / Non-Goals

**Goals:**
- Heute erscheint nach genau einer Anfrage je Quelle und wartet auf keinen anderen Chart-Abruf der App.
- Der Vergleich nutzt nur lokale Daten und ist beim Öffnen sofort da.
- Vergleichs- und Basislogik bleiben reine, ohne Netz testbare Funktionen.

**Non-Goals:**
- Keine Schema-Änderung, keine neuen Endpunkte, keine Priorisierung im `RateLimiter`.
- Kein Umbau der Lade-Logik anderer Bereiche über die Sichtbarkeit hinaus.

## Decisions

### 1. Ladefolge der Übersicht
Drei unabhängige Jobs, die gleichzeitig starten: RC-Heute, RC-Tagesreihe, AdMob. RC-Heute bucht den Limiter vor der Tagesreihe: Der Job der Tagesreihe startet erst, wenn alle Heute-Abrufe eingereiht sind. Er wartet nicht auf deren Antwort. Nach jedem Job liest die Übersicht den Cache neu und entfernt nur dessen Ladezustand; `LatestOnly` gilt weiter je Lauf. Bei mehreren Projekten wird nach jedem Projekt neu gelesen, sofern der Heute-Wert dadurch nicht kurzzeitig zur Teilsumme wird: Solange ein Projekt noch lädt und keinen heutigen Wert hat, bleibt der Platzhalter „wird geladen“.

Fehler, Reauth-Markierung und Bewertungs-Signale werden wie bisher einmal nach allen Jobs behandelt, aber erst nach der Anzeige.

*Alternative:* Priorität im `RateLimiter`. Verworfen: mehr Zustand in einem gemeinsam genutzten Baustein, und nach Entscheidung 2 nicht mehr nötig.

### 2. Unsichtbare Bereiche
`RevenueCatScreen` ruft erst ab, wenn Bereich und Unteransicht sichtbar sind, nach dem Muster von `TransactionsScreen`. Den Cache liest er weiter sofort. Beim Sichtbarwerden gelten die normalen Frische-Grenzen.

`AdMobScreen` bleibt aktiv, weil die Historie auch ohne Besuch des Bereichs nachladen muss (admob-reporting). Damit nicht zwei Aktualisierungen parallel laufen, teilt `RealAdMobRepository.refresh()` einen laufenden Abruf mit allen Aufrufern (Single-Flight). Der Backfill beginnt wie bisher nach der Aktualisierung.

### 3. AdMob-Heute schneller
`refreshRecent` fragt App-Liste und Bericht parallel ab und speichert zuerst die Apps, dann den Bericht. So bleibt die Regel für neue Apps unverändert. Der Bericht beginnt künftig bei `heute-7`, damit der Vergleichstag nach jedem Abruf vorliegt; die Korrekturfrist für die Kennzeichnung „vorläufig“ bleibt bei sieben Tagen.

`AdMobSnapshot` erhält `recentAt`: spätestes `fetchedAt` der Zeilen ab `heute-6` (der Backfill schreibt nur ältere Tage), ersatzweise `lastOk`. Frische-Prüfung und Stand-Uhrzeit von AdMob-Heute verwenden `recentAt`.

### 4. Vergleichswert „bis zur gleichen Uhrzeit“
`T` ist der Stand des angezeigten Werts, nicht die aktuelle Uhrzeit. Sonst sähe ein zwei Stunden alter Wert wie ein Rückgang aus. `T` gilt je Projekt (`rc_today.fetchedAt`) und für AdMob (`recentAt`).

**RevenueCat, je Projekt `p`:**

```
Vergleich_p = G_p(Tag-7) x I_p(Tag-7, 00:00 bis T-7d) / I_p(Tag-7, ganzer Tag)
```

`G` ist der gespeicherte Chart-Wert des Tages, `I` die Summe bezahlter Käufe in Berichtswährung aus dem Index.
- `G = 0` ergibt 0.
- `I(ganzer Tag) = 0` bei `G ≠ 0` (nur Käufe in anderer Währung): Anteil nach vergangener Tageszeit wie bei AdMob.
- `G` unbekannt: kein Vergleich. `G` wird direkt aus `RcChartPoints` gelesen, unabhängig vom abgerufenen Zeitraum, damit er auch am ersten Start eines Tages vorliegt.
- Der Index gilt als ausreichend, wenn `complete` gesetzt ist und sowohl die letzte Zahler-Aktualisierung als auch der letzte fehlerfreie Durchlauf nach dem Ende des Vergleichstags begonnen haben. Der heutige Teil des Index spielt keine Rolle.

*Alternative (bisher):* Index heute gegen Index Vorwoche. Verworfen: braucht einen frischen Index, und Betrag und angezeigter Wert passen nicht zusammen.

**AdMob:** `Einnahmen(Tag-7) x vergangener Anteil des AdMob-Tages bei T`. Der Anteil nutzt die tatsächliche Tageslänge in der Kontozeitzone (23 bis 25 Stunden) und liegt zwischen 0 und 1.

*Alternativen:* eigene Zwischenstände speichern (wirkt erst nach 7 Tagen, lückenhaft, Migration), Delta nur für RevenueCat (große Zahl ohne Vergleich). Vom Nutzer entschieden: anteilig, weil sofort verfügbar.

**Summe:** Der Vergleich entsteht nur, wenn jede verbundene Quelle einen heutigen Wert und einen Vergleichswert in derselben Währung hat. Fehlt der Heute-Wert einzelner Projekte, vergleicht die App nur die vorhandenen (wie „Teilsummen über Projekte“). Das RevenueCat-Prozent auf der Karte nutzt denselben Vergleichswert. Die bisherigen `todayDelta`, `todayDeltaOf` und `RcTodayIndex` entfallen.

### 5. Darstellung
Rechts neben der Summe steht wie auf den Zeitraumkarten z. B. „ca. ▲ 12,30 € (18 %)“ und darunter „ggü. Vorwoche, gleiche Uhrzeit“; bei großer Schrift (`largeText`) unter der Summe. Ein sehr langer Wert wird verkleinert, damit der Vergleich Platz hat. Die Heute-Karte im Bereich AdMob nutzt dasselbe Widget (`TodayValueRow`) mit dem AdMob-Vergleichswert aus Entscheidung 4. Bei Vergleichswert 0 und Wert ungleich 0 steht „ca. ▲ 12,30 €“, bei beidem 0 „unverändert“. Diese Ausnahme gilt nur für die beiden Heute-Karten; alle anderen Karten behalten „–“. Das Info-Sheet erklärt die Näherung.

### 6. Umsatzbasis
`AppSettings.overviewBasis` (vorhandenes Enum `RcBasis`, Schlüssel `overview_basis`, unbekannt → brutto). Umgerechnet wird an einer Stelle: beim Aufbau von `OverviewInput` für Tageswerte, Heute-Wert und Vergleichswert. Karten, Balken, Sheets und CSV rechnen danach unverändert. Das Modell ist linear, Prozentwerte je Quelle ändern sich dadurch nicht, wohl aber die der Summe.

In den Einstellungen steht die Auswahl direkt über dem Netto-Modell. Die Übersicht zeigt bei Netto die Kennzeichnung „Netto (Modell)“ an der Heute-Karte; die Prozentsätze stehen im Info-Sheet und in den Detail-Sheets.

### 7. Detail-Sheets
Ein Sheet `showOverviewSheet` auf Basis von `showRwSheet` für alle Karten:

```
+----------------------------------------+
| Titel, Zeitraum                        |
| Summe, Delta, Vergleichszeitraum       |
|----------------------------------------|
| * RevenueCat                    Betrag |
|   Vergleichswert, Delta                |
|   Brutto bzw. Netto (Modell)           |
|   Käufe: neu, Verlängerung, einmalig,  |
|          erstattet                     |
|   Top-5-Produkte                       |
|   je Projekt (nur bei mehreren)        |
|   nur Heute: letzte 5 Käufe            |
|----------------------------------------|
| * AdMob                         Betrag |
|   Vergleichswert, Delta                |
|   eCPM, Impressionen, Klicks, CTR      |
|   Einnahmen je App (AppShareList)      |
+----------------------------------------+
```

- Beträge kommen aus denselben `OverviewCard`- bzw. Heute-Werten wie die Karte, damit beide nie abweichen.
- Käufe und Produkte kommen über eine neue Aggregat-Abfrage in `TxDao` aus dem Index und stehen unter „Laut Transaktions-Index“, weil ihre Summe vom Chart-Wert abweichen kann (Erstattungen, andere Währungen). Produktbeträge folgen der Umsatzbasis.
- Kennzahlen und App-Liste von AdMob nutzen `summarizeAdDays` und `AppShareList`. Der Zeitraum ist der der Quelle (UTC bzw. Kontozeit).
- Das Info-Symbol der Heute-Karte bleibt ein eigenes Ziel und öffnet weiter das Info-Sheet.

### 8. Rückkehr und neue Transaktionen
Ein `AppLifecycleListener` in der Übersicht startet bei `onResume` ein normales `_load()`, wenn der Bereich sichtbar ist. Dasselbe gilt beim Wechsel zurück in den Bereich. Frische Daten lösen keinen Abruf aus; nach einem Tageswechsel gelten automatisch die neuen Tage.

Die Übersicht hört auf `TxSyncState.revision` und liest dann nur den Cache neu, gebündelt (höchstens etwa einmal pro Sekunde), weil der Sync die Revision je Fortschrittsschritt erhöht.

Ebenfalls nur neu gelesen wird bei Änderungen von `dataVersionProvider` und `backfillProgressProvider`. Kommt das Gerät wieder online, startet `_load()` wie in den anderen Bereichen.

### 9. Demo-Daten für Heute
AdMob-Heute wächst im Demo-Modus wie RevenueCat-Heute mit dem Anteil des vergangenen Tages (in der Demo-Kontozeitzone), deterministisch je Tag; `recentAt` ist die aktuelle Uhrzeit. Das Demo-Repository liefert den RevenueCat-Vergleichswert aus dem vorhandenen `rcToday().previous`.

### 10. AdMob-Lücken schließen
Der Fehler (aus dem Code abgeleitet, per Test zu bestätigen): `refreshRecent` holt nur die letzten Tage, und `backfillStep` läuft nur rückwärts vom Cursor bzw. gar nicht mehr, sobald `backfillDone` gesetzt ist.

- **Erkennen:** Lücke = Tage ohne Zeile in `admobCoverage` zwischen dem ältesten abgedeckten Tag und heute. Das kommt ohne neuen Zustand aus, findet alte Lücken und setzt nach einer Unterbrechung von selbst fort.
- **Laden:** `backfillStep` schließt zuerst Lücken, vom neuesten Tag rückwärts in Monatsblöcken, und setzt erst danach die Historie fort; die Prüfung steht vor dem Abbruch bei `backfillDone`. Der Block mit dem ältesten fehlenden Tag beginnt sieben Tage früher: Der Tag direkt vor der Lücke ist der letzte Abruftag und enthält nur einen Teilwert. Da dieser Block zuletzt läuft, bleibt der Bedarf bis dahin erkennbar. Jeder erfolgreich abgerufene Tag gilt als abgedeckt, auch ohne Einnahmen; die Schleife endet also sicher.
- **App-Auswahl:** Für Lücken gilt die Regel des laufenden Kontos (neue Apps nicht automatisch einbeziehen), nicht die der Erstauswahl.
- **Auslösen:** `AdMobSnapshot.hasGaps` ergänzt die Bedingung in `AdMobScreen._backfill`. Der Bereich prüft nach jeder erfolgreichen AdMob-Aktualisierung (Änderung von `lastOk` im Sync-Status), auch wenn die Übersicht sie ausgelöst hat, etwa bei Rückkehr nach langer Pause. Der Fortschrittsbalken erscheint nur für die Historie, nicht für Lücken.

*Alternative:* `refreshRecent` bis zum letzten Abruf verlängern. Verworfen: verzögert AdMob-Heute und schließt vorhandene Lücken nicht.

## Risks / Trade-offs

- [AdMob-Näherung ignoriert Tagesverlauf und Verzögerung der AdMob-Daten; der Vergleich fällt eher zu negativ aus] → Kennzeichnung „ca.“ und Erklärung im Info-Sheet. Später durch gespeicherte Zwischenstände ersetzbar, ohne die Darstellung zu ändern.
- [Wenige Käufe pro Tag: Der Vergleich springt mit jedem Kauf] → Betrag steht immer neben dem Prozentwert.
- [Index großer Projekte lange nicht vollständig, dann kein Delta] → wie bisher bewusst: kein Vergleich statt eines falschen.
- [Häufigere AdMob-Abrufe stoßen an ein Kontingent] → 15 Minuten Untergrenze, Single-Flight; bei HTTP 429 gilt die bestehende Regel „letzter Stand bleibt“.
- [RevenueCat-Bereich lädt beim ersten Öffnen erst dann] → Cache erscheint sofort, danach Aktualisierung ohne Blockade.
