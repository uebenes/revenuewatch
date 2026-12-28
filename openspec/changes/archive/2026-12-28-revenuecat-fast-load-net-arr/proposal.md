# Proposal

## Why

Die RevenueCat-Übersicht zeigt neue Werte erst nach mindestens 17 Sekunden, und in den Transaktionen erscheinen heutige Käufe oft erst spät im Lauf. Außerdem ist „MRR“ ohne Erklärung unverständlich, der Nettoumsatz ist nur über einen Umschalter auf der Detailseite erreichbar, und ARR fehlt ganz.

## What Changes

**RevenueCat-Übersicht schneller**
- Kennzahlen werden je Projekt parallel abgerufen. Der künstliche Abstand von 2,4 s zwischen zwei Anfragen entfällt; die Grenze von 25 Anfragen pro Minute bleibt.
- Der Abruf der aktuellen Werte (MRR, Aktive Abos, Aktive Kunden) startet zuerst.
- Jede Karte zeigt ihren neuen Wert, sobald er da ist, statt auf alle Abrufe zu warten.
- Beim ersten Öffnen nach einem UTC-Tageswechsel zeigen die Karten den letzten gespeicherten Stand statt einer leeren Karte.

**Transaktionen: heute zuerst**
- Jede Aktualisierung prüft zuerst Kunden, die heute gekauft oder verlängert haben, auch neue Käufer. Danach folgen die übrigen Zahler und die Historie.
- Events und Transaktionen eines Zahlers werden nur noch geladen, wenn sich seine Abos oder Käufe geändert haben. Solange das Kontingent reicht, werden mehr Kunden gleichzeitig abgefragt.
- Die Vervollständigung lädt die nächsten Audience-Fenster voraus.

**Neue und klarere Kennzahlen**
- MRR und ARR stehen nach „Aktive zahlende Abos“, die Übersicht beginnt mit dem Bruttoumsatz.
- Neue Karte „Netto (Modell)“ direkt unter Bruttoumsatz, berechnet mit dem Netto-Modell aus den Einstellungen, mit Delta und Sparkline.
- Neue Kennzahl ARR (MRR × 12) mit Karte und Detailseite, ohne zusätzlichen Abruf.
- MRR und ARR tragen ihren ausgeschriebenen Namen, z. B. „Monatlich wiederkehrender Umsatz (MRR)“, in allen Sprachen. Beide sind als brutto gekennzeichnet.

**Nicht enthalten:** Netto-Werte für MRR und ARR, die eigenen Nettowerte von RevenueCat („Proceeds“) und Änderungen an der Übersicht „Heute“ und an den Texten der Website.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `revenuecat-overview`: Karten für Netto und ARR, ausgeschriebene Namen für MRR und ARR, schrittweise Anzeige der Karten, letzter Stand nach einem Tageswechsel.
- `net-revenue-model`: Das Netto-Modell gilt auch für die neue Netto-Karte; die übrigen Kennzahlkarten bleiben brutto.
- `revenuecat-transactions`: Heutige Käufe werden vor den übrigen Zahlern geprüft, bei mehreren Projekten zuerst in allen Projekten. Details werden nur bei geänderten Käufen geladen.
- `data-sync`: Kennzahl-Abrufe eines Projekts laufen parallel, ohne Wartezeit unterhalb des Rate-Limits; Kunden- und Audience-Abrufe nutzen freies Kontingent.

## Impact

- **App (`app/lib`)**: `core/rate_limiter.dart`, `sources/revenuecat/rc_client.dart`, `sources/revenuecat/audience.dart`, `sources/revenuecat/tx_sync.dart`, `repositories/`, `domain/` (Kennzahlen, Ladeplan), `features/revenuecat/`, `features/transactions/`, Demo-Daten, 14 Sprachdateien.
- **Dokumentation**: `README.md`, `app/docs/TESTING.md`, `app/docs/VERIFICATION.md`.
- **APIs**: keine neuen Endpunkte. Neue Bedingungen für die vorhandene Audience-Abfrage. Die Zahl der Chart-Anfragen bleibt gleich, sie kommen aber gebündelt.
- **Datenbank**: neue Tabelle `rc_payer_details` (Schema v6), keine Änderung an vorhandenen Daten.
- **Abhängigkeiten**: keine neuen.
