# Tasks

## 1. Spike: Audience-Preview live prüfen

- [x] 1.1 Live-Probe `app/test/live/audience_probe_test.dart` anlegen (nur lesend, Muster wie `tx_new_buyer_probe_test.dart`, Kunden-IDs gekürzt, `email` nie ausgeben): Preview mit `firstPurchaseAt`-Fenstern abfragen, `total_customers`, `is_approximate` und die Anzahl im `customer_sample` ausgeben, Fenster halbieren, bis jedes höchstens 50 Kunden hat. Prüfen, ob die Summe der Blätter zur Zahl der Zahler aus dem bestehenden Index bzw. Scan passt. Verifikation: `./do test --live test/live/audience_probe_test.dart` läuft durch und gibt die Fenster mit ihren Zahlen aus.
- [x] 1.2 Mit der Probe die Prüfpunkte 3–8 aus design.md („Vorab zu prüfen“) beantworten: Granularität, Zeitzone und Grenzen von `between`; Einmalkäufe und Sandbox; Genauigkeit von `total_customers`; Felder aus `GET .../audiences/filter_options`; Abdeckung bei Projekten mit mehreren Apps; Antwort bei einem Key ohne `audiences:audiences:read` (Status und Fehlerformat). Verifikation: Ergebnisse stehen in design.md unter „Vorab zu prüfen“.
- [x] 1.3 Prüfpunkt 1 (Stabilität von `total_spent`) mit der Probe an zwei Tagen messen, die `total_spent` je gekürzter Kunden-ID als lokale Datei unter `app/.secrets/` ablegt und beim zweiten Lauf vergleicht. Prüfpunkt 2 (Verzögerung) mit einem Sandbox- oder Testkauf bzw. dem nächsten echten Erstkauf messen. Verifikation: Ergebnisse und die gewählte Variante von D3/D3a stehen in design.md.
- [x] 1.4 Ergebnisse einarbeiten: D1–D3 und die Delta-Specs anpassen, falls ein Ergebnis das Verhalten ändert (z. B. anderes Änderungssignal, zusätzliche Teilbedingung, Fenster pro App). Verifikation: `openspec validate audience-based-payer-sync --strict` ist erfolgreich, und design.md hat keine offenen Prüfpunkte mehr.

## 2. Client: Audience-Abfrage und Rate-Limit

- [x] 2.1 `RevenueCatClient` um eine POST-Anfrage für `/audiences/actions/preview` mit Pfadprüfung auf das eigene Projekt erweitern (wie bei `get`), inklusive 429/5xx-Wiederholungen mit Retry-After. Verifikation: neue Fälle in `test/sources/rc_client_test.dart` (Erfolg, 429 mit Retry-After, 5xx, Pfad eines fremden Projekts wird abgelehnt) sind grün.
- [x] 2.2 Prozessweiten Limiter für `/audiences/` mit 60 Anfragen pro Minute ergänzen (`RateLimiter` mit passendem `maxPerWindow`/`minGap`), getrennt vom Limiter für Charts und Metrics. Verifikation: Test mit Fake-Uhr zeigt höchstens 60 Audience-Anfragen pro Minute, und Charts-Anfragen werden davon nicht gebremst.
- [x] 2.3 Parser für die Preview-Antwort schreiben, der nur `app_user_id`, `status`, `total_spent`, `currency`, `first_seen_at` und `last_seen_at` übernimmt und eine Antwort ohne `stats.total_customers` oder `customer_sample` als unbrauchbar meldet. Verifikation: Unit-Test mit einer Fixture unter `test/fixtures/` (inklusive gesetzter `email`) zeigt, dass die E-Mail im Ergebnisobjekt nicht vorkommt und unvollständige Antworten abgelehnt werden.

## 3. Datenbank

- [x] 3.1 Schema auf Version 3 heben: Zahler-Zustand um `total_spent`, `currency`, `status` und den Zeitpunkt der letzten Detailprüfung erweitern; Zustand für Verfügbarkeit der Preview (zuletzt geprüft, Ergebnis, Key-Fingerprint) und den neuen Checkpoint-Typ `audience` aufnehmen. Migration von Version 2 schreiben, `build_runner` ausführen. Verifikation: Migrationstest unter `test/drift/` (v2 → v3, Daten bleiben erhalten) ist grün.

## 4. Sync: Zahler über Fenster aufzählen

- [x] 4.1 Neue Vervollständigung über die Preview in `TxSync` (D1): Startfenster vom Projektbeginn bis morgen, Halbierung bei `total_customers` größer als das Sample oder bei `is_approximate`, neueste Fenster zuerst, Checkpoint nach jeder Preview-Antwort und jedem Zahler-Block, Fortsetzen ab Checkpoint, Lock wie bisher. Verifikation: Tests in `test/sources/tx_sync_test.dart` mit gemockter Preview: 180 Zahler werden vollständig gefunden, keiner doppelt; Abbruch per Deadline mitten im Lauf und Fortsetzen ergibt dasselbe Ergebnis; für Nicht-Zahler fällt keine Customer-Anfrage an.
- [x] 4.2 Nicht teilbare Tagesfenster (D2): Teilung nach `latestStore`, danach nach `latestStoreCountry` (Spike); ist das nicht möglich, Fenster als unvollständig markieren, Durchlauf nicht als fehlerfrei werten und den Rückfall-Scan höchstens alle 30 Tage einplanen. Verifikation: Test mit einem Tag mit 70 Erstkäufen zeigt Teilung bzw. die Abdeckung „nicht vollständig geprüft“.
- [x] 4.3 Änderungserkennung (D3/D3a gemäß Spike): Details nur für neue Zahler, bei geändertem `status` oder bei einer letzten Prüfung älter als 30 Tage laden, nicht für Zahler, die die Zahler-Phase im selben Lauf geprüft hat; `total_spent` ist kein Signal; Werte nach erfolgreicher Prüfung speichern. Verifikation: Tests für die Szenarien „Unveränderter Zahler“, „Verlängerung“, „Kündigung ohne neuen Kauf“ und „Rückkehr eines alten Zahlers“ aus der Delta-Spec revenuecat-transactions sind grün.
- [x] 4.4 Auslöser anbinden: Pull-to-Refresh, Echtzeit-Abgleich und automatische Durchläufe starten den neuen Durchlauf; ein offener Durchlauf wird zu Ende geführt und, wenn er fehlerfrei war, ein weiterer angeschlossen; ein alter `/customers`-Checkpoint wird verworfen, sobald die Preview verfügbar ist. Verifikation: Tests zu „Neue Käufer auf Anforderung finden“ (beide Szenarien) und zum Verwerfen des alten Checkpoints sind grün.

## 5. Rückfall und Fehlerbehandlung

- [x] 5.1 Verfügbarkeit der Preview (D5): Bei 403, 404 oder unbrauchbarer Antwort den bisherigen Scan über `/customers` ausführen; neuer Versuch nach Key-Änderung oder spätestens nach 24 Stunden; ein 403 auf Audiences setzt nicht „Erneut verbinden erforderlich“, ein 401 schon. Verifikation: Tests für die Szenarien „Key ohne Audiences-Berechtigung“ und „Berechtigung nachträglich ergänzt“ (revenuecat-transactions) und „Fehlende Audiences-Berechtigung“ (data-sync) sind grün.
- [x] 5.2 Internes Feature-Flag in den Einstellungen (ohne UI), das die Preview abschaltet und den Rückfall-Scan erzwingt (Rollback laut Migrationsplan). Verifikation: Test zeigt, dass mit gesetztem Flag keine Audience-Anfrage gesendet wird.
- [x] 5.3 Datenminimierung absichern: sicherstellen, dass weder Log (`AppLog`) noch Checkpoint-JSON noch Datenbank Felder außer den erlaubten aus der Preview enthalten. Verifikation: Test durchsucht nach einem Lauf mit einer Fixture, die eine E-Mail enthält, Checkpoint, Datenbankzeilen und das erfasste Log nach der Adresse und findet sie nicht.

## 6. Hintergrund-Task

- [x] 6.1 Budgetaufteilung in `background_sync.dart` an den neuen Ablauf anpassen (D8): höchstens die halbe Restzeit für die Zahler-Phase, danach die Vervollständigung über die Preview, Ende am Checkpoint vor Ablauf des Budgets. Verifikation: Test in `test/background/background_sync_test.dart` für das Szenario „Kurzer Hintergrundlauf unter iOS“ (25 s, Fake-Uhr) ist grün: Abgefragte Fenster sind als erledigt gespeichert, und der nächste Lauf setzt fort.

## 7. Verbindung, Hinweise und Texte

- [x] 7.1 Beim Speichern des Keys zusätzlich die Preview lesend prüfen; bei 403 den Key trotzdem speichern und den Hinweis auf die fehlende Audiences-Berechtigung zeigen. Verifikation: Widget- oder Connector-Test zu beiden Szenarien von „Hinweis auf fehlende Audiences-Berechtigung“ ist grün.
- [x] 7.2 Hinweis in den Einstellungen (RevenueCat-Verbindung) und in der Abdeckungsanzeige der Transaktionen zeigen, solange die Berechtigung fehlt; Fortschritt in geprüften Zahlern statt in geprüften Kunden anzeigen. Verifikation: Widget-Tests für „Rückfall wegen fehlender Berechtigung“ und „Noch kein vollständiger Durchlauf“ sind grün.
- [x] 7.3 `rcGuide` um die Audiences-Leseberechtigung ergänzen und die neuen Hinweistexte in allen 14 Sprachdateien `app/lib/l10n/app_*.arb` anlegen; Lokalisierung neu generieren. Verifikation: `test/tool/check_arb_test.dart` und `test/l10n` sind grün.
- [x] 7.4 `app/docs/SETUP.md` (Abschnitt RevenueCat: Berechtigungen des Secret Keys) und `app/docs/TESTING.md` (neue Live-Probe) aktualisieren. Verifikation: Beide Dokumente nennen die Audiences-Leseberechtigung bzw. den Aufruf der Probe.

## 8. Demo-Modus

- [x] 8.1 Demo-Repositories an die geänderte Abdeckungsanzeige anpassen (Fortschritt in Zahlern, kein Berechtigungshinweis), ohne Netzwerkzugriff. Verifikation: bestehende Demo-Tests unter `test/sources/demo_*` und `test/repositories` sind grün, und im Demo-Modus erscheint kein Hinweis auf fehlende Berechtigungen.

## 9. Integration

- [x] 9.1 `test/live/tx_sync_live_test.dart` um einen Lauf über die Preview ergänzen: Dauer, Zahl der Preview- und Customer-Anfragen und gefundene Zahler ausgeben und mit dem Rückfall-Scan vergleichen. Verifikation: `./do test --live test/live/tx_sync_live_test.dart` zeigt für das Testprojekt dieselben Zahler bei deutlich weniger Customer-Anfragen.
- [x] 9.2 Gesamtprüfung: `./do test` (alle Unit- und Widget-Tests) und `flutter analyze` ohne Fehler; manuell in der App auf einem Gerät einen Erstsync mit leerem Index durchführen und Abdeckung sowie Einstellungen prüfen. Verifikation: Tests grün, Analyse sauber, Erstsync endet mit „vollständig geprüft“.

## Workflow follow-up

- Nach der Umsetzung Delta-Specs synchronisieren und den Change archivieren.
- `customer-lifecycle-view` baut auf diesem Change auf.
