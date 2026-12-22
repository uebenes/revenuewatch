# Design

## Context

Siehe proposal.md – Why. Ausgangslage im Code:

- `TxSync` (`app/lib/sources/revenuecat/tx_sync.dart`) hat zwei Phasen: **Zahler** (bekannte Zahler, neueste Käufe zuerst) und **Vervollständigung** (`/customers?limit=100` seitenweise, Kandidaten je Seite prüfen, Checkpoint mit Cursor und offenen Kunden der Seite, inkrementell über `last_seen_at`/`first_seen_at`, alle 30 Tage voll).
- `_customer(id)` lädt Abos und Käufe parallel und, nur bei Zahlern, Events und Abo-Transaktionen. Für Nicht-Zahler kostet ein Kunde also zwei Anfragen ohne Ergebnis.
- Die Customer-Endpunkte erlauben 480 Anfragen pro Minute, es laufen höchstens 4 Kunden gleichzeitig. Der globale Limiter in `RevenueCatClient` gilt nur für `/charts/` und `/metrics/`.
- Kunden werden im Index nur gehasht gespeichert (`customerRef`). Die Zahlerliste (Kunden-ID → letzter Kauf) liegt im Sync-Zustand.
- Der Hintergrund-Task (`background_sync.dart`, workmanager) gibt der Zahler-Phase höchstens die halbe Restzeit, der Rest geht an die Vervollständigung.

Audience-Preview (Doku und Live-Test vom Dezember 2026):

- `POST /v2/projects/{project_id}/audiences/actions/preview` mit `rules.groups[].conditions[]` (Bedingungen einer Gruppe sind UND-verknüpft), Berechtigung `audiences:audiences:read`, Rate-Limit 60 Anfragen pro Minute.
- Die Antwort enthält `stats.total_customers` (mit `is_approximate`) und `customer_sample` mit höchstens 50 Einträgen: `app_user_id`, `first_seen_at`, `last_seen_at`, `latest_product_name`, `status`, `total_spent`, `currency`, `email`.
- Die Bedingung `firstPurchaseAt` `between` nimmt `{"from":"YYYY-MM-DD","to":"YYYY-MM-DD"}`.
- Quellen: [Developer API – Audience](https://www.revenuecat.com/docs/api-v2/audience), [Audiences](https://www.revenuecat.com/docs/dashboard-and-metrics/audiences). Der Vorschlag, den Endpunkt so zu verwenden, stammt aus einem Gespräch mit dem RevenueCat-Assistenten; dass `rules` direkt im Body funktioniert, ist durch einen Live-Test belegt, nicht durch die Doku.
- Beispiel-Request aus dem Live-Test (Bedingungen `status` is `active`, `firstPurchaseAt` between, `totalRenewals` greaterThanOrEqual `1`):

```json
{"rules": {"groups": [{"conditions": [
  {"field": "status", "operator": "is", "value": "active"},
  {"field": "firstPurchaseAt", "operator": "between", "value": "{\"from\":\"2026-11-01\",\"to\":\"2026-12-31\"}"},
  {"field": "totalRenewals", "operator": "greaterThanOrEqual", "value": "1"}
]}]}}
```

  Der Wert von `between` ist ein JSON-String, kein Objekt.

## Goals / Non-Goals

**Goals:**
- Der erste vollständige Durchlauf kostet Anfragen proportional zur Zahl der **Zahler**, nicht der Kunden.
- Folgedurchläufe laden Details nur für neue oder geänderte Zahler.
- Ein Durchlauf ist weiterhin unterbrechbar und fortsetzbar (Checkpoint), auch im kurzen iOS-Budget.
- Ohne Audiences-Berechtigung verhält sich die App wie heute.

**Non-Goals:**
- Kein nativer Code für längere Hintergrundläufe.
- Keine neue Oberfläche außer Texten (Abdeckung, Key-Hinweis). Kundenlisten folgen in `customer-lifecycle-view`.
- Für später vorgemerkt, falls der neue Ablauf bei sehr großen Projekten nicht reicht: iOS BGProcessingTask über `registerProcessingTask` von workmanager (Minuten, meist nachts und am Strom) und ein längeres Android-Budget (bis 10 statt 4 Minuten). Beides erst nach Messungen mit dem neuen Ablauf.
- Keine Änderung an Zahler-Phase, Echtzeit-Abgleich und Transaktionsdarstellung außer dem, was die Specs nennen.

## Decisions

### D1: Zahler über `firstPurchaseAt`-Fenster aufzählen (Halbierung)

Jeder Zahler hat genau einen Erstkauf. Fenster über die Zeitachse zerlegen sie deshalb in disjunkte Mengen, die zusammen alle Zahler enthalten. Ablauf eines Durchlaufs:

```
  Start: ein Fenster [Projektbeginn .. heute + 1 Tag]
  solange offene Fenster:
     preview(fenster)
     total_customers > 50 und Fenster > 1 Tag  --> halbieren, beide offen
     total_customers > 50 und Fenster = 1 Tag  --> D2
     sonst                                     --> customer_sample ist vollstaendig:
                                                   Zahler pruefen (D3), Fenster erledigt
```

- Projektbeginn: frühester bekannter Zeitpunkt (`created_at` des Projekts, sonst 2010-01-01). Ein zu frühes Datum kostet nur wenige leere Abfragen.
- Abgeschnitten heißt `total_customers > Anzahl in customer_sample` und nicht starr „> 50“. Ist `is_approximate` gesetzt, wird ebenfalls geteilt, solange das Fenster länger als ein Tag ist.
- Fenster werden mit den neuesten zuerst bearbeitet, damit aktuelle Käufer früh im Index stehen.
- Nur Production: `firstPurchaseAt` enthält keine Sandbox-Käufe (Spike, Prüfpunkt 4). Die Detailprüfung filtert trotzdem wie heute (`environment=production`, Store, kein Family Sharing), z. B. für Zahler mit nur `promotional`-Käufen.
- Datumswerte nur als `YYYY-MM-DD`, beide Grenzen inklusiv; Teilfenster sind `[from .. mitte]` und `[mitte + 1 Tag .. to]`.

*Alternativen:* Feste Monatsfenster wären einfacher, laufen aber bei großen Projekten über 50 und sind bei kleinen verschwenderisch. Mit Fenstern nach `last_seen_at` würde sich ein Kunde zwischen den Abfragen bewegen und könnte verloren gehen. `firstPurchaseAt` ändert sich dagegen nie.

**Kosten:** etwa 2 × (Zahler / 50) Preview-Anfragen. Bei 1.000 Zahlern sind das rund 40 Anfragen, bei 60 pro Minute also unter einer Minute.

### D2: Mehr als 50 Erstkäufe an einem Tag

Ein Tagesfenster mit mehr als 50 Treffern wird über eine zusätzliche Bedingung weiter geteilt (Spike, Prüfpunkt 6):

1. nach Store: je ein Teilfenster `latestStore is <store>` für die Stores `app_store`, `play_store`, `amazon`, `stripe`, `rc_billing`, `paddle`, `promotional` und ein Restfenster `latestStore isNotAnyOf <diese Stores>`,
2. ein Store-Teilfenster mit mehr als 50 Treffern danach nach Land: `latestStoreCountry isAnyOf <Hälfte der Ländercodes>` und `isAnyOf <andere Hälfte>`, rekursiv halbiert, plus ein Restfenster `latestStoreCountry isNotAnyOf <alle Codes>`.

Die Teilfenster jeder Stufe schließen sich gegenseitig aus und decken zusammen das Tagesfenster ab. Lässt sich ein Fenster trotzdem nicht unter 50 bringen (Restfenster oder ein einzelnes Land), gilt es als **nicht vollständig aufgezählt**:

- Der Durchlauf wird nicht als fehlerfrei gewertet, die Abdeckung bleibt „nicht vollständig geprüft“.
- Die gelieferten Zahler dieses Fensters werden trotzdem geprüft.
- Für ein solches Projekt wird höchstens alle 30 Tage zusätzlich der Rückfall-Scan (D5) eingeplant.

### D3: Änderungserkennung über `status` und Prüfalter

Pro Zahler werden `status` und der Zeitpunkt der letzten erfolgreichen Detailprüfung gespeichert (`total_spent` und `currency` nur zur Information). Im Durchlauf werden die Details (`_customer`) nur geladen, wenn einer dieser Fälle zutrifft:

- der Zahler ist neu (nicht in der Zahlerliste),
- `status` weicht vom gespeicherten Wert ab,
- die letzte Detailprüfung ist älter als 30 Tage (Sicherheitsnetz).

Zahler, die die Zahler-Phase im selben Lauf schon geprüft hat (Kauf in den letzten 400 Tagen), werden nicht noch einmal geladen, außer sie sind neu. Verlängerungen, Erstattungen und Abläufe dieser Zahler erfasst wie bisher die Zahler-Phase. Bei älteren Zahlern ändert ein erneuter Kauf nach Ablauf den `status` (abgelaufen → aktiv). Eine Erstattung ohne Statuswechsel bei einem Zahler, dessen letzter Kauf über 400 Tage zurückliegt, fällt spätestens nach 30 Tagen auf.

**D3a (Spike, Prüfpunkt 1):** `total_spent` scheidet als Signal aus. Der Wert ist die USD-Summe, umgerechnet mit dem aktuellen Kurs, und ändert sich deshalb ohne Kauf. Eine Abfrage in USD bietet die Preview nicht. Eine zusätzliche Abfrage über Datumsbedingungen (`mostRecentPurchaseAt`, `latestExpirationAt`, `subscriptionOptOutAt`) funktioniert live; sie ist vorgemerkt, falls die 30 Tage für ältere Zahler zu lang sind.

*Alternative:* `last_seen_at` als Signal. Es ändert sich aber bei jedem App-Start eines Kunden und würde damit fast alle aktiven Zahler erneut prüfen.

### D4: Checkpoint und Ablauf im Sync

Die Vervollständigung bekommt einen neuen Checkpoint-Typ (`audience`) mit:

- der Liste offener Fenster (from/to, optional Zusatzbedingung),
- den offenen Zahlern des aktuellen Fensters (ID, `status`, `total_spent`, `currency`),
- dem Startzeitpunkt und einem Fehlerzähler.

Ein Fenster ist erledigt, sobald alle seine Zahler geprüft sind. Nach jedem Block (Preview-Antwort oder Zahler-Block) wird der Checkpoint gespeichert. Die bestehende Regel, dass nur ein Sync gleichzeitig läuft (Lock mit Lease), gilt unverändert.

Eine eigene Phase bekommt nur der neue Durchlauf: Die Zahler-Phase bleibt unverändert und deckt weiterhin Verlängerungen bekannter Zahler ab, falls die Audience-Daten nachhinken. Ein Durchlauf ersetzt die heutige Vervollständigung, also inklusive der Auslöser durch Pull-to-Refresh und Echtzeit-Abgleich. Den 30-Tage-Volldurchlauf braucht er nicht, weil jeder Durchlauf alle Zahler aufzählt.

### D5: Rückfall auf die Kundenliste

Die Preview gilt als nicht verfügbar bei:

- HTTP 403 auf den Audiences-Endpunkt (fehlende Berechtigung),
- HTTP 404 (Endpunkt nicht vorhanden),
- einem anderen 4xx außer 401 und 429 (z. B. 400, weil sich das Format der Bedingungen geändert hat; der Status bei fehlender Berechtigung ist live nicht gemessen),
- einer Antwort, der `stats.total_customers` oder `customer_sample` fehlt.

Dann läuft die heutige Vervollständigung über `/customers` unverändert. Das Ergebnis der Verfügbarkeitsprüfung wird gespeichert. Nach einem 403 versucht die App die Preview erst nach einer Key-Änderung oder spätestens nach 24 Stunden erneut, damit ein nachträglich erweiterter Key ohne Neuverbindung wirkt.

Ein 403 auf Audiences ist **kein** Autorisierungsfehler der Quelle: Er setzt nicht „Erneut verbinden erforderlich“ (data-sync). Ein 401 behält die bestehende Bedeutung.

### D6: Eigener Rate-Limiter für Audiences

Für `/audiences/` gibt es einen prozessweiten Limiter mit 60 Anfragen pro Minute, analog zum bestehenden Limiter für Charts und Metrics. Für 429 und Retry-After gelten die vorhandenen Regeln.

### D7: Datenminimierung

Aus `customer_sample` werden nur `app_user_id`, `status`, `total_spent`, `currency`, `first_seen_at` und `last_seen_at` in ein internes Objekt übernommen. `email` und alle weiteren Felder werden beim Parsen verworfen; sie landen weder in der Datenbank noch im Log noch im Checkpoint. Die `app_user_id` wird wie heute als Zahler-Schlüssel im Sync-Zustand gehalten. Im Index bleibt der Kunde gehasht (`customerRef`). Ob die ID sichtbar gemacht wird, entscheidet `customer-lifecycle-view`.

### D8: Budget im Hintergrund-Task

Die Aufteilung bleibt: höchstens die Hälfte der Restzeit für die Zahler-Phase, danach die Vervollständigung. Bei 60 Preview-Anfragen pro Minute bewältigt das iOS-Budget von etwa 25 Sekunden rund 10 Fenster pro Lauf plus Detailprüfungen. Weil der Checkpoint je Fenster gilt, kommt auch das kurze Budget sicher voran.

## Risks / Trade-offs

- [Audience-Daten hinken nach (Data-Warehouse)] → Die Zahler-Phase bleibt bestehen und erfasst neue Transaktionen bekannter Zahler direkt. Ein Erstkäufer erscheint erst, wenn die Audience-Daten ihn führen. Der Spike misst die Verzögerung, und die Spec beschreibt das Verhalten ehrlich.
- [`total_spent` schwankt ohne Kauf (bestätigt)] → D3/D3a: Signal ist `status` mit 30-Tage-Sicherheitsnetz, die Zahler-Phase deckt die letzten 400 Tage ab.
- [Endpunkt oder Felder ändern sich] → D5: Rückfall auf die Kundenliste. Antworten werden streng validiert und bei Unklarheit nicht verwendet.
- [Mehr als 50 Erstkäufe an einem Tag ohne zusätzliche Teilbedingung] → D2: Das Fenster wird als unvollständig markiert, und die Abdeckung bleibt ehrlich.
- [Bestehende Keys ohne Berechtigung] → Rückfall und Hinweis in den Einstellungen, ohne Blockade.
- [Projekte mit mehreren Apps] → Eine Preview deckt laut Spike das ganze Projekt ab (Prüfpunkt 7).

## Migration Plan

- Datenbank: Zahler-Zustand um `status`, `total_spent`, `currency` und den Zeitpunkt der letzten Detailprüfung erweitern; neuer Checkpoint-Typ; Schema-Version erhöhen.
- Ein laufender alter Checkpoint (`/customers`) wird beim ersten Lauf mit verfügbarer Preview verworfen, und ein Audience-Durchlauf startet. Der Index bleibt erhalten, weil er nach Store und Transaktions-ID dedupliziert.
- Rollback: Ein Feature-Flag in den Einstellungen (intern, nicht in der UI) schaltet auf den Rückfall-Scan um.

## Vorab zu prüfen (Spike, vor der Umsetzung)

Der Spike ist der erste Task. Seine Ergebnisse werden in diesem Dokument nachgetragen; ändern sie das Verhalten (z. B. D3a), werden auch die Delta-Specs angepasst, bevor die Umsetzung beginnt.

1. Bleibt `total_spent` für denselben Kunden ohne Kauf über mehrere Tage gleich? (entscheidet D3/D3a)
2. Verzögerung: Wann erscheint ein neuer Erstkauf in der Preview?
3. Granularität und Zeitzone von `between` (Tag? Grenzen inklusiv?), Verhalten bei `to` = heute.
4. Sind Einmalkäufe in `firstPurchaseAt` enthalten? Kann man die Umgebung (Sandbox) filtern?
5. Ist `total_customers` bei mehr als 50 Treffern exakt? Wann ist `is_approximate` gesetzt?
6. Welche Felder liefert `filter_options` (Teilbedingungen für D2, eventuell `lastPurchaseAt` oder die Anzahl der Transaktionen)?
7. Projekte mit mehreren Apps: Deckt eine Preview alle Apps ab?
8. Antwort auf einen Key ohne `audiences:audiences:read` (403? Fehlerformat?)

### Ergebnisse (Live-Test am 22.12.2026, Testprojekt mit 20.587 Kunden und 242 Zahlern, zwei Apps: App Store und Play Store)

Probe: `app/test/live/audience_probe_test.dart`. Die Halbierung braucht 20 Preview-Anfragen (10 Blätter, das größte mit 34 Kunden). Die Summe der Blätter ergibt 242, und es gibt keine Duplikate. Das entspricht genau `firstPurchaseAt isNotEmpty`. Alle 242 Kunden haben laut `/customers/{id}/subscriptions|purchases` mindestens einen Production-Kauf. Von den 50 zuletzt aktiven Kunden mit `firstPurchaseAt isEmpty` haben 2 Käufe, und zwar nur Sandbox-Käufe. Die Rate-Limit-Header melden `RevenueCat-Rate-Limit-Current-Limit: 60`.

1. **`total_spent` ist nicht stabil.** Der Wert ist die USD-Bruttosumme (`total_revenue_in_usd.gross` aller Abos und Käufe), umgerechnet mit **einem aktuellen Kurs** in die Projektwährung. Bei 25 Zahlern mit Käufen von 2024 bis 2026 ist das Verhältnis `total_spent / USD-Summe` überall gleich (0,9342). Der Wert ändert sich also mit dem Wechselkurs, auch ohne Kauf. Eine Abfrage in USD ist nicht möglich: Der Query-Parameter `currency` wird ignoriert, und ein Feld `currency` im Body wird abgelehnt (400). Ein Vergleich mit Toleranz trennt eine Monatsverlängerung (bei 300 € Gesamtumsatz rund 3 %) nicht zuverlässig von Kursschwankungen. → D3a: Das Signal ist stattdessen `status` mit 30-Tage-Sicherheitsnetz, siehe D3 (entschieden am 22.12.2026). Ein Vergleich an zwei Tagen ist damit nicht mehr entscheidend; die Probe legt trotzdem `.secrets/audience_snapshot.json` an und vergleicht bei jedem weiteren Lauf.
2. **Verzögerung:** Ein Kauf von 11:45 UTC war um 12:48 UTC in der Preview (Tagesfenster und `total_spent`), also nach höchstens rund einer Stunde. Ein Kauf vom Vortag (14:07 UTC) war ebenfalls enthalten.
3. **`between`:** Werte nur als `YYYY-MM-DD`. Uhrzeiten werden abgelehnt („Audience date range value is invalid“), ebenso `from` > `to` („inverted“). Beide Grenzen sind inklusiv: Die Einzeltage 01.–23.12. ergeben zusammen genau das Fenster 01.–23.12. `from` = `to` ist erlaubt. Ein `to` in der Zukunft ist erlaubt. Die Zeitzone lässt sich nicht genau bestimmen; beide Testkäufe lagen in ihrem UTC-Tag. Für den Ablauf ist das ohne Bedeutung, weil die Fenster lückenlos aneinandergrenzen und das Startfenster bis morgen reicht.
4. **Einmalkäufe und Sandbox:** `firstPurchaseAt` enthält keine Sandbox-Käufe: 11 Kunden mit `hasMadeSandboxPurchase` sind alle Nicht-Zahler. Eine Bedingung für die Umgebung gibt es nicht; sie ist auch nicht nötig. Einmalkäufe hat das Testprojekt nicht (`hasMadeNonSubscriptionPurchase` = 0), laut Doku zählen sie zu `total_spent`. 8 Zahler haben `latestStore` = `promotional` und `total_spent` = 0; die Detailprüfung filtert sie wie bisher (Store, Family Sharing).
5. **`total_customers`** ist auch bei 20.587 Treffern exakt (`is_approximate` = false) und stimmt mit der Summe der Blätter überein. Die Regel „teilen bei `is_approximate`“ bleibt als Absicherung.
6. **Felder:** `GET .../audiences/filter_options` braucht `fields` (wiederholt: `fields=a&fields=b`) und liefert nur Felder mit offenen Werten (`latestProduct`, `mediaSource`, Attribution, Custom Attributes). Bedingungen sind laut OpenAPI-Spec unter anderem möglich für `latestStore`, `latestStoreCountry`, `latestProduct`, `appConfigId`, `country`, `status`, `mostRecentPurchaseAt`, `mostRecentRenewalAt`, `latestExpirationAt`, `subscriptionOptOutAt` und `totalRenewals`. Live geprüft: `latestStore is app_store|play_store|promotional` (162 + 72 + 8 = 242) sowie `after`, `afterOrOn` und `between` auf den Datumsfeldern; `within` mit `7d` wird abgelehnt. `latestStoreCountry` nimmt ISO-Codes in Großbuchstaben (`DE`; `de` und `DEU` treffen nichts), `isAnyOf`/`isNotAnyOf` nehmen kommagetrennte Werte, und `isNotAnyOf` schließt leere Werte ein (`isAnyOf DE,US` 200 + `isNotAnyOf DE,US` 42 = 242; gleich bei `latestStore`). → D2 teilt über `latestStore`, danach über `latestStoreCountry`.
7. **Mehrere Apps:** Eine Preview deckt das ganze Projekt ab (App Store und Play Store zusammen 234 + 8 promotional). `app_uuid` im Sample ist für beide Apps gleich und keine App-ID. Eine Abfrage je App ist nicht nötig.
8. **Fehlende Berechtigung:** Laut Doku brauchen Preview und `filter_options` `audiences:audiences:read`. Ein ungültiger Key ergibt 401 (`type` = `authentication_error`). Der Status bei einem gültigen Key ohne Audiences-Recht ist live noch nicht gemessen (siehe tasks.md 1.2). Die Umsetzung behandelt 403 wie in D5 und zusätzlich jeden 4xx außer 401 und 429 auf den Audiences-Endpunkten als „nicht verfügbar“.

## Open Questions

- Status der Preview bei einem gültigen Key ohne `audiences:audiences:read` (Prüfpunkt 8) bei Gelegenheit live messen; die Umsetzung ist für 403 und andere 4xx gleich robust.
