# API-Verträge

Basis: gleiche Origin wie die Webapp. JSON in UTF-8; CSV mit UTF-8-BOM. Ohne berechtigten LAN-/Login-Zugriff werden API-Aufrufe abgewiesen. Provider-Credentials werden nie zurückgegeben. Dies ist eine Referenz der Datenformen, kein Satz erfundener API-Ergebnisse.

## Gemeinsame Parameter

`period`: `last_month`, `month` (bis gestern), `30d`, `90d`, `shared`, `1m` … `24m`. Kalendermonate sind vollständig, Enddatum inklusive. `month` ist am ersten Monatstag ohne abgeschlossenen Tag nicht verfügbar.

`aggregation`: `d`, `w`, `m`; native API-Auflösung. `metric` wird vor Provider-Zugriff validiert. Ein angefordertes Metric löst nur die entsprechende Chartquelle aus. Ohne `metric` bleibt der ältere Bulk-Modus kompatibel.

Datum: `YYYY-MM-DD`; Zeitstempel: ISO-8601/UTC. Geldwerte: numerisch plus Einheit, keine bereits formatierten Euro-Strings. Unbekannte Werte: `null`; unbekannte Zeitreihen: leer und Status/Fehlerhinweis.

## Aktive Frontend-Endpunkte

### GET `/api/revenuecat-overview?period=12m`

Antwortfelder:
- `app`, `currency`, `period: {start,end,label}`, `updated_at`.
- `revenuecat`: `status`, `message`, `gross`, `net`, `mrr`, `active_subscriptions`, `transactions`, `incomplete_days`.
- Zusätzlich `active_customers`, `active_customers_period: P28D`, `active_customers_status`: aktuelle eindeutige 28-Tage-Kunden, unabhängig vom historischen Umsatzzeitraum.
- `net_model`: gespeicherte Netto-Annahmen.

Keine vollständige tägliche Chartserie in dieser Antwort. Zusammenfassung und einzelne Kurve sind getrennte Requests und Caches.

### GET `/api/analytics?period=12m&aggregation=m&metric=gross`

Metrics: `gross`, `net`, `new_users`, `mrr`, `subscriptions`, `churn_rate`, `revenue_per_user`, explizit `active_customers`.

Datenform:
- `period: {start,end,label}`, `aggregation`, `updated_at`, `message`, `net_model`.
- `metrics`: Liste der tatsächlich angeforderten Metrics; bei Einzelauswahl genau eines.
- Metric: `id`, `label`, `unit` (`EUR`, `count`, `percent`), `description`, `status`, `message`, `points: [{date,value}]`, `incomplete_points`.

**Sonderfall aktive Kunden:** effektiver Zeitraum sind immer die letzten 28 abgeschlossenen Tage, effektive Auflösung `d`, auch wenn ein älterer Umsatzzeitraum oder `m` übergeben wurde. Der Rückgabewert beschreibt die wirksame Auswahl. Bulk-Abfragen behalten die bisherigen sieben Langfristkennzahlen, um keine falsche Aktivkundenhistorie zu erzeugen.

### GET `/api/analytics-export.csv`

Gleiche Parameter, Frontend immer mit ausgewählter `metric`. Spalten: `date`, `metric`, `value`, `unit`, `aggregation`, `basis`. Netto-Basis enthält die aktuell verwendeten Prozentsätze; aktive Kunden exportieren das begrenzte reale Zeitfenster.

### GET `/api/admob-analytics?months=24&metric=revenue`

`months`: ganze Zahl 1–24, rückwärts ab letztem importierten vollständigen Monat. Metrics: `revenue`, `ecpm`, `impressions`, `requests`, `match_rate`, `show_rate`, `ctr`, `android_revenue`, `ios_revenue`.

Antwort:
- `status: historical|unavailable`, `aggregation: m`.
- `period`, `requested_months`, `available_months`, `coverage: {start,end,complete,missing_months}`, `message`.
- `summary`: Einnahmen, Plattform-Einnahmen, Impressionen, Anfragen, matched requests, Klicks und korrekt gewichtete Raten.
- `metrics`: dieselbe Point-/Metric-Struktur wie oben, nur gewählte Kennzahl.
- `rows`: für selektive Frontend-Antworten leer, um unnötige Rohzeilen zu vermeiden; Bulk-/CSV-Pfad kann Monatszeilen enthalten.

Monatsimport ist nicht Live-AdMob. Kein `d`/`w`-Parameter.

### GET `/api/admob-export.csv?months=24`

Normalisierte reale Monatszeilen mit Umsatz/Plattformen, eCPM, Anfragen, Match/Show Rate, Impressionen, Klicks und CTR. Keine künstliche Aufteilung auf Tage.

### GET `/api/transactions`

Parameter:
- `period`: `recent` (30 Tage inklusive heute), `today`, `month` (inklusive heute), ansonsten Analyseperioden wie oben.
- `page`: ab 1, `limit`: 1–100, Standard 25.
- `q`: Suche in Produkt/Kunden-/Transaktions-/öffentlicher Kennung, höchstens 255 Zeichen.
- `store`, `type`, `country`: `all` oder vorhandene exakte Werte; Länder-ISO.

Antwort:
- `items`: aktuelle Seite, neueste Käufe zuerst.
- Zeile: `id` (opaque URL-Kennung), `transaction_id`, `customer_id` (sanitisiert), `product`, `purchased_at`, `date`, `store`, `type`, `country`, `amount`, `currency`, `amount_eur`, `status`, `subscription_id`.
- `total`, `page`, `page_size`, `has_more`.
- `groups: [{date,count,amount_eur,other_currencies}]`: Tagesaggregate aller gefilterten Indexzeilen, nicht bloß dieser Seite.
- `summary: {count,amount_eur,other_currencies}`.
- `filters: {stores,countries,types}`, `coverage`, `message`.

Es ist ein lokaler Index, kein globaler Live-Feed. `amount_eur` ist nur bei explizitem historischen EUR-Betrag gesetzt. Fremdwährungen nicht relabeln/umrechnen.

### GET `/api/transactions/{id}`

Antwort `item`, `coverage`, `net_model`. `item` ergänzt die Listenzeile um:
- `expiration_at`, `effective_expiration_at`.
- `original_currency_revenue: {currency,gross,tax,commission,proceeds}`.
- `net_model_eur`: beim Lesen mit aktuellen Einstellungen berechnet.
- `subscription`: aktueller Status/Auto-Renewal/Zugriff/Periodenende/Snapshot, kein historischer Zahlungsstatus.
- `event`: explizit gematchter Typ, Periodentyp, Verlängerungsnummer; kann fehlen.
- `source`/Indexmetadaten, sofern geliefert.

Keine E-Mails, Subscriber-Attribute, API-Schlüssel oder mutierenden Provider-Aktionen.

### GET `/api/transactions/status`

Indexabdeckung: `complete`, `updated_at`, `indexed_customers`, `known_customers`, `sync_running`, `status`, `mode`, Fehler-/API-Call-Zähler und Einschränkungen. Eine abgeschlossene Vollenumeration allein ist keine Behauptung einer atomaren Echtzeithistorie.

### GET `/api/settings`

Nur lokale Konfiguration/Indexinformationen, keine Provider-Abfrage:
- `revenuecat: {configured,access}`.
- `admob: {status,coverage}`.
- `transactions`: Indexstatus.
- `security: {lan_only,password_required}`.
- `currency`, `net_model: {vat,store_fee,vat_percent,store_fee_percent}`.

`vat`/`store_fee` sind Bruchteile, die `_percent`-Werte Eingabe-Prozentzahlen. Keine Credential-Werte.

### POST `/api/settings/net-model`

Content-Type MUSS `application/json` sein. Exakt diese Felder:

```json
{"vat_percent": 19, "store_fee_percent": 15}
```

Das Beispiel ist eine Konfiguration, kein angebliches API-Ergebnis. Endliche Zahlen 0–100; keine Booleans, Strings, `null`, zusätzlichen/fehlenden Felder. Antwort: `net_model` mit gespeichertem Modell. Same-Origin-/Fetch-Site-Prüfung zusätzlich zur Host-/LAN-/Session-Prüfung. Cache-Invalidierung nach Erfolg. Keine Provider-Schreiboperation.

## Geplante Ziel-App-Erweiterung: AdMob OAuth/API

**Noch nicht implementiert; verbindlicher Umfang nach F-09.** Die Ziel-App benötigt geschützte Verbindungs-/OAuth-Start- und Callback-Aktionen, Konto-/App-Auswahl, Verbindungs-/Sync-Status sowie Trennen/Widerruf. Konkrete neue URL-Verträge sind vor der Implementierung festzulegen; diese Referenz behauptet keine bereits existierenden OAuth-Endpunkte.

Der AdMob-Analysevertrag muss für echte API-Tagesdaten die gewählte Aggregation, Datenquelle, Konto/App, Währung, Reporting-Zeitzone, tatsächliche Abdeckung, vorläufige Tage und Abruf-/Datenstand unterscheiden. Bestehende CSV-Clients bleiben kompatibel; API- und Importzeilen dürfen nicht doppelt gezählt werden. Tokens werden unter keinen Umständen Teil der JSON-Antworten. Spezifikation: [ADMOB_OAUTH.md](ADMOB_OAUTH.md).

## HTML/Assets

- GET `/`: App-Oberfläche.
- GET/POST `/login`: optionaler privater Zugang; im ausdrücklich freigegebenen passwortfreien LAN-Modus weiter zur App.
- GET `/assets/...`: lokale JavaScript-/CSS-/SVG-Ressourcen aus dem Asset-Verzeichnis. Keine beliebigen Systemdateien.

## Legacy-Kompatibilität

`/api/dashboard` und `/api/export.csv` bleiben für frühere Clients verfügbar, sind nicht mehr die Startanfragen der vier Tabs. Gesamtsummen nur bei gleicher vollständiger Abdeckung; ältere Bulk-Analysen sind kein Grund, alle Kurven im Frontend zu laden.

## Fehler

- `400`: ungültige Auswahl/Parameter.
- `401`: fehlende Anmeldung, wenn Login erforderlich ist.
- `403`: nicht freigegebene Quelladresse oder unzulässiger Settings-Origin.
- `404`: unbekannter Umsatz/Asset.
- `415`: Settings-Schreibaktion ohne JSON.
- `429`: Login-Ratenlimit.
- Provider-Ausfall/fehlender Key: ehrlicher Fehler-/Unavailable-Status oder `503`, keine Ersatzwerte. Frontend muss beide Fälle behandeln.

Die genauen Verträge sind durch Regressionstests abgesichert. Ein HTTP-200-Envelope mit Metric-Status `error` ist keine erfolgreiche Provider-Abfrage.
