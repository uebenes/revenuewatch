# Design

## Context

Siehe proposal.md für die Motivation. Ausgangslage im Code:

- `RcConnection` (`app/lib/app/settings.dart`) speichert genau ein Projekt (`projectId`, `projectName`, `maskedKey`) als JSON in den Einstellungen.
- `RevenueCatClient` hat ein optionales `projectId` und erzwingt über `safeRevenueCatPath` Pfade unter `/projects/{projectId}/`. `listProjects()` liest nur `id` und `name`.
- Alle RevenueCat-Tabellen der Drift-Datenbank (Schema-Version 4) haben bereits `project` im Primärschlüssel bzw. Index: Chart-Punkte, Fetches, Heute, Options, Übersicht, Transaktionen, Details, Sync-State, Zahler, Audience-State, Kunden, Abos, Lebenszyklus-Ereignisse.
- Die Chart- und Audience-Limiter sind statische Instanzen (`sharedChartLimiter`, `sharedAudienceLimiter`) und gelten für den ganzen Prozess.
- Für AdMob gibt es mit `AdmobApps` (Spalten `selected`, `acknowledged`) bereits ein Muster für „Auswahl mit Standard alle, neue Einträge melden“.
- Der Dashboard-Link für Kunden (`app/lib/domain/customers.dart`) nimmt die Projekt-ID schon als Parameter.

## Goals / Non-Goals

**Goals:**
- Ein Key, mehrere einbezogene Projekte. Alle bestehenden Datenpfade bleiben je Projekt getrennt, Summen entstehen erst beim Lesen.
- Bestehende Installationen werden ohne Datenverlust und ohne neue Verbindung migriert.
- Keine Erhöhung der Rate-Limit-Budgets, sondern Verteilung der vorhandenen Budgets.

**Non-Goals:**
- Mehrere Keys bzw. Konten gleichzeitig.
- Abgleich von Store, Land oder Produkt über Projekte hinweg (Filter bei „Alle Projekte“).
- Projektübergreifende Raten (Churn, ARPU) oder eine eigene Neuberechnung dieser Raten.
- Ein Projektfilter in der gemeinsamen Übersicht. Sie zeigt immer die Summe.

## Decisions

### 1. Projektliste in der Datenbank statt in den Einstellungen

Neue Tabelle `RcProjects` (`id`, `name`, `iconUrl`, `iconUrlLarge`, `selected`, `acknowledged`, `accessible`, `lastListedAt`). Die Spalten folgen dem Muster von `AdmobApps`. `RcConnection` behält nur noch `maskedKey` und Verbindungsmetadaten.

- *Warum:* Die Projektliste ist Anbieterdaten mit Zustand je Eintrag, wie die AdMob-Apps. Ein JSON-Feld in den Einstellungen müsste jedes Mal vollständig neu geschrieben werden, und „Alle lokalen Daten löschen“ deckt die Datenbank ohnehin ab.
- *Alternative:* Liste in `RcConnection` als JSON-Array. Einfacher, aber ohne sauberes Löschen einzelner Projekte und ohne Abfragen per Join (z. B. Transaktionen nur einbezogener Projekte).

### 2. Ein Client je Projekt statt eines Clients mit Projektmenge

Der Client bleibt projektgebunden (`projectId`). Ein Provider liefert je einbezogenem Projekt eine Instanz mit demselben Key. `safeRevenueCatPath` prüft weiter gegen genau ein Projekt. Die statischen Limiter werden von allen Instanzen geteilt.

- *Warum:* Die bestehende Sicherheitsprüfung und alle Aufrufer (`projectPath`, `TxSync`, Repositories) bleiben unverändert. Mehrere Projekte entstehen durch Iteration oberhalb des Clients, nicht durch Sonderfälle darin.
- *Alternative:* Ein Client mit erlaubter Projektmenge und Projekt-Parameter je Aufruf. Das würde alle Signaturen ändern und die Prüfung „Paginierungslink zeigt auf anderes Projekt“ aufweichen.

### 3. Summen beim Lesen, Cache je Projekt

Repositories lesen Chart-Punkte, Übersicht und Heute-Wert je Projekt aus dem bestehenden Cache und summieren im Domain-Layer nach Datum. Fehlen einzelne Projektwerte, entsteht eine Teilsumme, die die fehlenden Projekte mitführt (für Kennzeichnung und Ablesen); das Delta zur Vorperiode wird normal berechnet. Erst wenn alle Projektwerte fehlen, ist der Punkt eine Lücke. Dafür gibt es eine reine Funktion, die sich ohne Netz testen lässt. Ob eine Kennzahl summierbar ist, steht als Eigenschaft in `RcMetricDef` (`summable`).

- *Warum:* Kein neues Cache-Schema, keine doppelten Daten. Abwählen eines Projekts wirkt sofort, ohne Neuberechnung gespeicherter Summen.
- *Alternative:* Summen als eigener Pseudo-Projekt-Eintrag (`project = '*'`) cachen. Spart Rechenzeit, erzeugt aber Inkonsistenzen bei Auswahländerungen und verletzt „Daten nie vermischen“.

### 4. Fetch-Planung über Projekte

Ein `RcFetch` bekommt ein Projektfeld. „Alle Projekte“ wird beim Laden in N Fetches aufgelöst, die über den gemeinsamen Limiter laufen. Die Reihenfolge ist: zuerst der Zeitraum für alle Projekte, dann die Vorperiode, damit die Hauptkurve zuerst vollständig ist. Bestehende Regeln zum Verwerfen veralteter Antworten greifen unverändert, weil sie über die Fetch-Identität arbeiten.

### 5. Sync über Projekte

`TxSyncController` behält eine einzige Sperre. Ein Lauf durchläuft zuerst die Zahler-Aktualisierung aller einbezogenen Projekte (neueste Käufe zuerst innerhalb jedes Projekts) und danach die Vervollständigung je Projekt in der Reihenfolge „ältester fehlerfreier Durchlauf zuerst“. Checkpoints, Audience-State und Abgleich mit der Echtzeit-Chart bleiben je Projekt in den vorhandenen Tabellen. Der Hintergrund-Task teilt sein Budget nicht fest auf, sondern arbeitet in dieser Reihenfolge, bis das Budget erschöpft ist. Die Regel „höchstens die Hälfte für Zahler“ gilt für alle Projekte zusammen.

- *Alternative:* Feste Budgetanteile je Projekt. Verschwendet Zeit bei kleinen Projekten und verhungert bei vielen Projekten trotzdem.

### 6. Icons

Icons werden mit dem vorhandenen `dio` geladen (ohne Auth-Header, nur `https`) und als Datei unter dem App-Support-Verzeichnis (`path_provider`) gespeichert, Dateiname aus der Projekt-ID. Neu geladen wird nur, wenn sich `icon_url` ändert. In der Liste wird das kleine Icon verwendet, in Auswahl und Details das große. Der Platzhalter mit Initialen nutzt eine Farbe aus einer festen Palette, die per Hash aus der Projekt-ID gewählt wird, verschieden von den Quell- und Ereignisfarben.

- *Warum:* Keine neue Abhängigkeit wie `cached_network_image`. Die Icons sind wenige kleine Dateien, die offline verfügbar sein müssen.
- *Datenschutz:* Beim Laden wird nur die von RevenueCat gelieferte URL abgerufen. Es werden keine Finanz- oder Nutzerdaten übertragen (vgl. local-cache „Daten bleiben auf dem Gerät“).

### 7. Abfragen über Projekte in Transaktionen und Kunden

Index- und Kundenabfragen filtern auf `project IN (einbezogene Projekte)` statt auf ein einzelnes Projekt. Der Projektfilter schränkt diese Menge weiter ein. Kunden werden in der UI über `(project, appUserId)` identifiziert, auch in der Navigation zum Kundendetail und beim Wiederherstellen des Navigationszustands.

### 8. Projektfilter-UI

Der Projektfilter ist ein Chip am Anfang der vorhandenen `FilterChipRow`. Er erscheint nur, wenn mehr als ein Projekt einbezogen ist. Auf Detailseiten nicht summierbarer Kennzahlen fehlt die Option „Alle Projekte“. Bei „Alle Projekte“ sind die Chips Store, Land und Produkt deaktiviert, mit Begründung in der Semantik und als Tooltip-Text der Auswahl.

## Risks / Trade-offs

- [Charts-Limit 25/min wird mit mehreren Projekten schnell erreicht, z. B. dauert „Alle Projekte“ mit Vorperiode bei drei Projekten beim ersten Abruf etwa 15 s] → Cache je Projekt wird wiederverwendet. Zuerst wird der Zeitraum geladen, dann die Vorperiode. Die RevenueCat-Übersicht lädt Karten weiter unabhängig, sodass schnelle Karten früh erscheinen.
- [Rate-Limit gilt laut Doku pro Key, laut 429-Text pro Projekt] → Die App rechnet konservativ mit einem gemeinsamen Limit für alle Projekte. Gilt es tatsächlich pro Projekt, ist das nur langsamer, nicht falsch.
- [Teilsummen können niedriger wirken als der tatsächliche Gesamtwert, z. B. wenn ein großes Projekt fehlt] → Teilsummen sind als unvollständig gekennzeichnet und nennen die fehlenden Projekte. Das Delta erscheint bewusst ohne eigenen Hinweis (Entscheidung des Nutzers); die Kennzeichnung des Werts erklärt einen scheinbaren Rückgang.
- [Heute-Delta entfällt, solange ein neu einbezogenes Projekt noch nicht vollständig geprüft ist] → Die Vervollständigung beginnt mit diesem Projekt (Reihenfolge „ältester Durchlauf zuerst“).
- [Icon-URLs zeigen auf einen fremden Host, der langsam oder nicht erreichbar sein kann] → Laden im Hintergrund mit kurzem Timeout. Bis dahin und bei Fehlern erscheint der Platzhalter.
- [Viele Projekte, z. B. eine Agentur mit 20 Apps] → Auswahl in den Einstellungen und Standard „alle“ beibehalten. Keine harte Obergrenze, die Sync-Reihenfolge verhindert das Verhungern einzelner Projekte.

## Migration Plan

1. Schema-Version 4 → 5: Tabelle `RcProjects` anlegen.
2. Beim ersten Start nach dem Update: Ist `RcConnection` mit `projectId` vorhanden, wird ein Eintrag mit `selected = true`, `acknowledged = true` und dem gespeicherten Namen angelegt. `RcConnection` wird ohne Projektfelder neu geschrieben.
3. Beim nächsten Abruf der Projektliste werden Icons ergänzt. Weitere Projekte des Keys werden mit `selected = false`, `acknowledged = false` angelegt und erscheinen als „neues Projekt verfügbar“.
4. Alle vorhandenen Cache-, Index- und Kundendaten bleiben unverändert gültig, weil sie bereits nach Projekt geschlüsselt sind.
5. Rollback: Eine ältere App-Version kann Schema 5 nicht lesen. Wie bei früheren Schemawechseln gibt es keinen Downgrade-Pfad. Nötig ist auch keiner, weil die Stores kein Downgrade anbieten.

## Open Questions

- Liefert `GET /projects` mit einem `sk_`-Key tatsächlich alle Projekte des Kontos mit `icon_url`? Laut Nutzer ja. Vor der Umsetzung live gegen die API prüfen, auch ob die Icon-URLs ohne Auth abrufbar sind.
- Gilt das Charts-Limit pro Key oder pro Projekt? Ändert nur die Ladezeit, nicht das Verhalten. Kann bei der Umsetzung anhand der 429-Antworten beobachtet werden.
