# Proposal

## Why

Der Blick auf „Heute“ ist der Grund, die App mehrmals am Tag zu öffnen. Er erscheint aber spät, hat für die Summe keinen Vergleich, und die Karten der Übersicht führen beim Antippen nirgendwohin. Außerdem mischt die Übersicht RevenueCat brutto mit AdMob-Einnahmen, von denen keine Abzüge mehr abgehen.

## What Changes

**Heute zuerst**
- RevenueCat-Heute und AdMob laden zuerst und parallel; jeder Wert erscheint, sobald er da ist. Die lange Tagesreihe folgt danach.
- Der nicht sichtbare Bereich RevenueCat ruft beim App-Start keine Kennzahlen mehr ab. Bisher belegt er das Anfragelimit vor dem Heute-Wert.
- Die Übersicht aktualisiert sich bei der Rückkehr aus dem Hintergrund und nach einem Transaktions-Sync.
- Frische-Grenze in der Übersicht für Heute: RevenueCat 2 statt 15 Minuten, AdMob 15 statt 60 Minuten. Alle übrigen Grenzen bleiben.

**Vergleich für Heute**
- Die Summe der Heute-Karte zeigt eine als Näherung („ca.“) gekennzeichnete Veränderung gegenüber dem gleichen Wochentag der Vorwoche bis zur gleichen Uhrzeit.
- RevenueCat: Tagesumsatz der Vorwoche mal Anteil, der laut Transaktions-Index bis zu dieser Uhrzeit angefallen war. Das Delta braucht damit keinen höchstens 15 Minuten alten Index mehr.
- AdMob: Tageswert der Vorwoche anteilig nach Uhrzeit, weil die AdMob API keine Stundenwerte liefert.
- Die Heute-Karte im Bereich AdMob zeigt denselben angenäherten Vergleich für die AdMob-Einnahmen.
- Der Vergleich steht wie auf den Zeitraumkarten rechts neben dem Wert.
- War der Vergleichswert 0, erscheint der Betrag ohne Prozentangabe.

**Detail-Sheets**
- Heute-Karte und Zeitraumkarten öffnen ein Sheet mit den Details von RevenueCat und AdMob aus lokalen Daten.

**Brutto oder Netto**
- Neue Einstellung „Umsatz in der Übersicht“: Brutto (Standard) oder Netto (Modell). Sie gilt für die ganze Übersicht samt Sheets und CSV.

**AdMob-Lücken**
- Nach mehr als einer Woche ohne AdMob-Abruf blieben die Tage dazwischen bisher leer, und Monats- und Jahreskarte verloren ihren Vergleich. Die App lädt solche Lücken künftig selbst nach, auch bereits entstandene.

**Nicht enthalten:** eigene AdMob-Zwischenstände je Uhrzeit, ein Sheet für einzelne Tage des 30-Tage-Verlaufs sowie Netto auf den Kennzahlkarten des Bereichs RevenueCat.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `combined-overview`: Umsatzbasis wählbar statt immer brutto; Detail-Sheets für Heute- und Zeitraumkarten.
- `period-comparison`: Heute-Summe mit angenähertem Delta; neue Berechnung des Vergleichswerts; Darstellung bei Vergleichswert 0.
- `admob-reporting`: Lücken nach längerer Pause werden geschlossen.
- `net-revenue-model`: Netto-Modell gilt auch in der Übersicht, wenn dort Netto gewählt ist.
- `data-sync`: Heute zuerst laden, eigene Frische-Grenzen für Heute, Aktualisierung bei Rückkehr in die App, kein Abruf durch unsichtbare Bereiche.
- `revenuecat-transactions`: Die Übersicht übernimmt neue Transaktionen nach dem Sync; das Heute-Delta hängt nicht mehr davon ab.
- `revenue-charts`: CSV der Übersicht nennt die gewählte Basis.
- `demo-mode`: Demo deckt Heute-Vergleich, Sheets und Umsatzbasis ab.

## Impact

- **Code (`app/lib`)**: `features/overview`, `features/revenuecat/revenuecat_screen.dart`, `features/admob`, `features/settings`, `features/charts/csv_export.dart`, `domain/overview.dart`, `domain/rc_today.dart`, `repositories/*`, `sources/admob/admob_sync.dart`, `data/tx_dao.dart`, `app/settings.dart`, `app/sync_policy.dart`.
- **Daten**: keine Schema-Änderung; ein neuer Eintrag in der Tabelle `settings`.
- **Anbieter-APIs**: keine neuen Endpunkte. Heute-Wert und AdMob-Bericht werden häufiger abgerufen, dafür entfallen Abrufe für unsichtbare Bereiche.
- **Texte**: neue Einträge in allen Sprachdateien unter `app/lib/l10n`.
