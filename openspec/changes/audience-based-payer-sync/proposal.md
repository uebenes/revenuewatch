# Proposal

## Why

Die Vervollständigung der Transaktionshistorie prüft heute jeden Kunden des Projekts einzeln (mindestens zwei Anfragen pro Kunde bei 480 Anfragen pro Minute). Bei Projekten mit mehreren 10.000 Kunden dauert der erste vollständige Durchlauf deshalb über eine Stunde reine API-Zeit. Die Nutzer öffnen die App meist nur Sekunden bis Minuten, und das Betriebssystem gibt dem Hintergrund-Task wenig Zeit (iOS etwa 25 Sekunden, selten ausgeführt). So bleibt die Historie oft tage- bis monatelang unvollständig. Dabei haben typischerweise nur wenige Prozent der Kunden überhaupt gekauft, und nur diese sind für den Index relevant.

Die RevenueCat-API v2 bietet mit `POST /projects/{project_id}/audiences/actions/preview` eine gefilterte Kundenabfrage (unter anderem nach `firstPurchaseAt`), die die Gesamtzahl der Treffer und bis zu 50 Kunden mit `total_spent`, `status` und `last_seen_at` liefert. Damit lassen sich die zahlenden Kunden direkt aufzählen, ohne alle Kunden abzurufen.

## What Changes

- Zahlende Kunden werden über die Audience-Preview gefunden: Die Zeitachse wird in `firstPurchaseAt`-Fenster aufgeteilt, die so lange halbiert werden, bis jedes Fenster höchstens 50 Kunden enthält. Jeder Zahler liegt in genau einem Fenster.
- Abos, Käufe, Events und Transaktionen werden nur noch für zahlende Kunden abgerufen, und bei Folgedurchläufen nur für Zahler, die neu sind oder deren `total_spent` bzw. `status` sich seit dem letzten Durchlauf geändert hat.
- Die seitenweise Prüfung der vollständigen Kundenliste (`/customers`) wird **BREAKING** zum Rückfall: Sie läuft nur noch, wenn der Key keine Audiences-Berechtigung hat (HTTP 403) oder die Preview nicht verwendbar ist.
- Die Anleitung zum Anlegen des Keys empfiehlt zusätzlich die Leseberechtigung für Audiences. Fehlt sie, weist die App darauf hin, ohne die Verbindung zu blockieren.
- Felder aus der Preview werden nur übernommen, soweit sie gebraucht werden. `email` und Subscriber-Attribute werden sofort verworfen und nie gespeichert.
- Die Zeitbudget-Regel für den Hintergrund-Task (halbe Zeit für die Zahler) wird auf den neuen Ablauf angepasst. Der bestehende workmanager-Task bleibt; nativer Code für lange Hintergrundläufe (BGProcessingTask, BGContinuedProcessingTask, Foreground Service) ist nicht Teil dieses Changes.

Nicht Teil dieses Changes: Kundenlisten, Abo-Lebenszyklus und Kundendetails in der Oberfläche (eigener Change `customer-lifecycle-view`).

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `revenuecat-transactions`: Die Vervollständigung findet Zahler über die Audience-Preview statt über die vollständige Kundenliste; Folgedurchläufe prüfen nur geänderte Zahler; die Kundenliste wird zum Rückfall; personenbezogene Felder der Preview werden verworfen.
- `data-sync`: Die Etappen-Regel und das Zeitbudget beziehen sich auf den neuen Ablauf; das Rate-Limit der Audiences-Endpunkte (60 Anfragen pro Minute) wird eingehalten.
- `revenuecat-connection`: Die Key-Anleitung nennt die Audiences-Leseberechtigung; eine fehlende Berechtigung führt zu einem Hinweis und zum Rückfall statt zu einem Verbindungsfehler.

## Impact

- Code: `app/lib/sources/revenuecat/tx_sync.dart` (neue Phase zum Aufzählen der Zahler, Checkpoint je Fenster, Änderungserkennung), `app/lib/sources/revenuecat/rc_client.dart` (POST-Anfrage, eigener Rate-Limiter für Audiences), `app/lib/background/background_sync.dart` (Budgetaufteilung), Datenbank (gespeicherter `total_spent`/`status` je Zahler, neue Schema-Version), Demo-Modus (Abdeckungsanzeige ohne Netzwerk).
- Texte: Key-Anleitung `rcGuide` in allen 14 Sprachdateien `app/lib/l10n/app_*.arb` um die Audiences-Leseberechtigung ergänzen; neue Texte für den Berechtigungshinweis (Onboarding, Einstellungen, Transaktionen) in allen Sprachen.
- API: neuer Endpunkt `POST /v2/projects/{project_id}/audiences/actions/preview` mit Berechtigung `audiences:audiences:read`.
- Bestehende Nutzer: Keys ohne Audiences-Berechtigung funktionieren weiter über den Rückfall.
- Vor der Umsetzung sind Annahmen zur Preview live zu prüfen (siehe design.md, Abschnitt „Vorab zu prüfen“).
