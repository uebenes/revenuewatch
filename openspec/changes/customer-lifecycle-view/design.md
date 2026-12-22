# Design

## Context

Siehe proposal.md – Why und „Ableitung der Zustände“. Ausgangslage im Code:

- `TxSync._customer(id)` lädt für jeden Zahler `/customers/{id}/subscriptions`, `/purchases` und `/events` sowie die Transaktionen jedes Abos. Gespeichert werden nur die Transaktionszeilen (`RcTransactions`); vom Abo landen `status`, `auto_renewal_status`, `gives_access` und `current_period_ends_at` als Schnappschuss im JSON der Zeile. Events werden nur zum Zuordnen von Typ und Betrag genutzt und dann verworfen.
- Kunden stehen im Index nur als `customerRef` = `customer_` + die ersten 16 Hex-Zeichen von sha256(`app_user_id`) (`lib/domain/transactions.dart`). Die Zahlerliste im Sync-Zustand hält die `app_user_id` bereits im Klartext.
- Nach `audience-based-payer-sync` kennt der Sync alle Zahler und prüft sie erneut, wenn sich `total_spent` oder `status` ändert. Erst dadurch ist ein vollständiger Kundenbestand möglich.
- Die RevenueCat-Übersicht (`revenuecat_screen.dart`) ist eine `ListView` aus Kennzahlkarten; Detailseiten werden per `Navigator.push` innerhalb des Bereichs geöffnet (`RcDetailPage`).
- `url_launcher` ist bereits eine Abhängigkeit.

## Goals / Non-Goals

**Goals:**
- Kundensicht vollständig aus lokalen Daten, offline lesbar, ohne zusätzliche API-Anfragen außer dem Einmal-Nachladen für bestehende Installationen (D2).
- Eine einzige, getestete Stelle, die den Zustand eines Kunden ableitet (D3).
- Kacheln, Liste und Auswertungen zeigen dieselben Zahlen.

**Non-Goals:**
- Keine Aktionen beim Anbieter (nur lesend, siehe app-shell).
- Keine Kohortenanalyse und keine Prognosen.
- Keine Kunden ohne Kauf (Nicht-Zahler erscheinen nicht).
- Keine E-Mail-Adressen und Subscriber-Attribute.

## Decisions

### D1: Lokaler Kundenbestand mit drei Tabellen

- `RcCustomers`: `project`, `app_user_id`, `customer_ref` (derselbe Hash wie im Index, für die Verknüpfung mit Transaktionen), abgeleiteter Zustand und Kennzahlen (siehe D3) sowie `checked_at`.
- `RcSubscriptions`: je Abo-Objekt `id`, `app_user_id`, `product_id`, `store`, `status`, `auto_renewal_status`, `gives_access`, `starts_at`, `current_period_ends_at`, `ends_at`, `trialing`-Merkmal und `snapshot_at`. Nur Production, ohne Family Sharing (dieselben Regeln wie der Index).
- `RcLifecycleEvents`: Events eines Kunden, die für den Lebenszyklus nötig sind: Kündigung, Aufhebung der Kündigung, Ablauf, Zahlungsproblem, Produktwechsel, Pause. Gespeichert werden nur Typ, Zeitpunkt, Abo- bzw. Produktbezug, `cancel_reason` und `expiration_reason`. Andere Felder des Event-Bodys werden verworfen.

Geschrieben wird alles in `_checkBatch` derselben Transaktion wie die Indexzeilen, damit Kundenbestand und Index nie auseinanderlaufen. Ein Kunde wird bei jeder Detailprüfung vollständig ersetzt (Abos und Events löschen und neu schreiben), sodass verschwundene Abos nicht hängen bleiben.

*Alternative:* nur abgeleitete Werte speichern und Rohdaten verwerfen. Verworfen, weil die Zeitleiste im Kundendetail die einzelnen Abos und Events braucht und sich die Ableitung (D3) ändern können soll, ohne alles neu abzurufen.

### D2: Bestehende Installationen nachladen

Nach der Migration hat der Index Transaktionen, aber keinen Kundenbestand. Die Migration setzt deshalb für alle bekannten Zahler den Zeitpunkt der letzten Detailprüfung zurück. Der nächste Durchlauf von `audience-based-payer-sync` prüft dann jeden Zahler einmal neu. Die Kosten sind proportional zu den Zahlern. Bis dahin zeigt die Kunden-Seite den Fortschritt („Kunden werden geladen: 312 von 1.000“) statt leerer oder falscher Zahlen.

### D3: Zustand als reine Funktion

`deriveCustomer(subscriptions, lifecycleEvents, purchases, now)` in `lib/domain/customers.dart` liefert Zustand, Merkmal Testphase, Grund und Zeitpunkt der Kündigung, Ablaufgrund, aktive Zeit, Beginn, Ende und Anzahl der Abos. Die Regeln stehen in proposal.md („Ableitung der Zustände“) und in der Spec `revenuecat-customers`. Unbekannte Werte von `status` werden über `gives_access` eingeordnet, nie als Fehler behandelt.

Die abgeleiteten Werte werden beim Schreiben in `RcCustomers` gespeichert, damit Listen, Filter, Sortierung und Kacheln per SQL laufen. Weil der Zustand „gekündigt, läuft noch“ mit der Zeit in „abgelaufen“ übergeht, ohne dass ein Sync läuft, werden beim Öffnen der Kunden-Seite alle Kunden neu abgeleitet, deren gespeichertes Ende in der Vergangenheit liegt. Das ist ein lokaler, kleiner Schritt ohne Netzwerk.

Anzahl der Verlängerungen und Umsatz kommen aus dem Index (`RcTransactions` über `customer_ref`): Verlängerungen zählen als Zeilen vom Typ Verlängerung, die nicht erstattet sind. Der Umsatz wird wie in den Transaktionen gebildet: Summe in der Berichtswährung nur aus explizit gelieferten Beträgen, andere Währungen separat (Regel „Währungen nicht umrechnen“). `total_spent` aus der Audience-Abfrage wird nicht angezeigt, weil es umgerechnet ist.

### D4: Kacheln und Listen aus derselben Quelle

Kacheln zählen per SQL über `RcCustomers`, mit denselben Filtern wie die Liste. Die `stats` der Audience-Abfrage werden nicht angezeigt, weil die Zahlen sonst bei verzögerter Audience-Datenlage oder Sandbox-Kunden von der Liste abweichen würden.

### D5: Navigation und Seitenaufbau

- Ein kompakter Button „Kunden“ (Symbol und Text, Quellfarbe Violett, Trefferfläche mindestens 44×44) steht als erstes Element der `ListView` der RevenueCat-Übersicht, rechtsbündig über den Kennzahlkarten. Er öffnet `CustomersPage` per `Navigator.push` wie `RcDetailPage`. Der Umschalter Übersicht | Transaktionen bleibt unverändert.
- `CustomersPage`: Kopf mit Stand und gegebenenfalls Ladefortschritt, darunter die Kacheln (horizontal umbrechend, Tipp setzt den Zustandsfilter), eine Filterzeile (Zustand, Produkt, Store, Testphase, Suche) und die Liste (paginiert wie die Transaktionen). Darunter die Auswertungen (D6).
- `CustomerDetailPage`: Kopf mit `app_user_id` (kopierbar), Zustand und Kennzahlen; Zeitleiste; Transaktionen des Kunden mit Sprung zu den bestehenden Transaktionsdetails; Button „In RevenueCat öffnen“ (öffnet den Dashboard-Link mit `url_launcher` im externen Browser).
- Aus den Transaktionsdetails führt ein Eintrag „Kunde“ zur `CustomerDetailPage`, wenn der Kunde im Bestand ist.
- Ausgewählte Filter der Kunden-Seite werden wie die anderen Ansichtseinstellungen gespeichert; die Unterseite selbst wird beim Neustart nicht wiederhergestellt (wie die Detailseiten der Kennzahlen).

### D6: Auswertungen in diesem Change

Weil der Nutzer ausdrücklich „detaillierte Kundenanalysen“ möchte und die Daten nach D1–D3 ohnehin vorliegen, gehören drei kompakte Auswertungen in diesen Change:

- **Bald endende Abos:** Kunden im Zustand „gekündigt, läuft noch“, nach Ablaufdatum sortiert. Umgesetzt als voreingestellte Sortierung, wenn dieser Zustand gefiltert ist, plus Kachel mit der Zahl der in den nächsten 7 Tagen endenden Abos.
- **Kündigungsgründe:** Anzahl abgelaufener Kunden nach Grund (freiwillig, Zahlungsfehler, unbekannt) für die Zeiträume 30 Tage, 90 Tage und 12 Monate, nach Ablaufzeitpunkt.
- **Aktive Zeit:** Verteilung aller Kunden mit Abo auf unter 1 Monat, 1–3, 3–12 und über 12 Monate.

Die Auswertungen sind Balken bzw. Zahlen ohne eigene Detailseite; ein Tipp auf einen Balken filtert die Liste. Weitere Analysen sind ausdrücklich nicht Teil dieses Changes.

### D7: Datenminimierung und Lebenszyklus der Daten

- Gespeichert werden nur die in D1 genannten Felder. E-Mail, Subscriber-Attribute und sonstige Event-Felder werden beim Parsen verworfen.
- Der Kundenbestand gehört zum RevenueCat-Cache: „RevenueCat trennen“ mit „Daten löschen“, Projektwechsel und „Alle lokalen Daten löschen“ entfernen ihn; „Daten behalten“ behält ihn als historischen Stand.
- Die `app_user_id` verlässt das Gerät nur im Dashboard-Link, den der Nutzer selbst öffnet.

### D8: Demo-Modus

Der Demo-Generator erzeugt deterministisch etwa 300 Kunden mit allen Zuständen (inklusive Testphase, Pause, Zahlungsproblem, Ablauf aus beiden Gründen, Produktwechsel, Wiederaufnahme, nur Einmalkauf), passend zu den bestehenden Demo-Transaktionen (gleiche `customerRef`). Der Button „In RevenueCat öffnen“ ist im Demo-Modus deaktiviert.

## Risks / Trade-offs

- [Events-Endpunkt liefert alte Kündigungs-Events nicht] → Der Ablaufgrund fällt auf „unbekannt“; Zustand und aktive Zeit stammen aus den Abo-Objekten und bleiben korrekt. Der Spike misst die Abdeckung.
- [`cancel_reason` fehlt oder hat unbekannte Werte] → Zuordnung nur für bekannte Werte, sonst „unbekannt“; keine Vermutung.
- [Große Projekte mit vielen Tausend Zahlern] → Liste paginiert über SQL mit Indizes auf Zustand, Produkt und Ende; Kacheln per `COUNT`.
- [Abgeleiteter Zustand veraltet zwischen Syncs] → Neuableitung beim Öffnen für Kunden mit abgelaufenem Ende (D3).
- [Nachladen nach dem Update dauert] → Fortschrittsanzeige statt Teilzahlen (D2); die Kosten sind durch `audience-based-payer-sync` proportional zu den Zahlern.
- [Dashboard-Link-Format ändert sich] → Link aus Projekt-ID und `app_user_id` an einer Stelle gebaut; bei falschem Format landet der Nutzer im Dashboard, nicht in der App-Fehlerbehandlung.

## Migration Plan

- Schema-Version um eins erhöhen (auf die Version von `audience-based-payer-sync` folgend): drei neue Tabellen mit Indizes; Zeitpunkt der letzten Detailprüfung aller Zahler zurücksetzen (D2).
- Rollback: Tabellen bleiben ungenutzt, wenn der Button ausgeblendet wird; keine Änderung an bestehenden Tabellen außer dem Zurücksetzen des Prüfzeitpunkts.

## Vorab zu prüfen (Spike, vor der Umsetzung)

Siehe proposal.md („Vor dem Festschreiben live zu prüfen“): Aufbewahrung der Events, Werte von `cancel_reason`, Dashboard-Link, Abfolge der Abo-Objekte und Events bei Produktwechsel und Wiederaufnahme. Zusätzlich die genauen Typnamen und Zeitfelder der Lebenszyklus-Events im v2-Events-Endpunkt (z. B. `PURCHASES_CANCELLATION`, Zeitpunkt des Events). Ergebnisse werden hier nachgetragen; ändern sie das Verhalten, werden auch die Delta-Specs angepasst.
