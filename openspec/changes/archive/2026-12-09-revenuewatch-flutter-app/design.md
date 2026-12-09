# Design: RevenueWatch Flutter-App

## Context

Ausgangspunkt ist der Python/Flask-PoC unter `poc/`. Er enthält die validierten fachlichen Regeln (`poc/SPEC.md`, F-01 bis F-09), die RevenueCat-Chart-Reduktionen (`poc/moneta/analytics.py`, `poc/moneta/services/overview.py`), die Transaktions-Normalisierung und -Deduplizierung (`poc/moneta/transactions.py`, `poc/moneta/sync.py`), das Netto-Modell (`poc/moneta/net_model.py`) und das Midnight-Glass-Design (`poc/static/dark-glass.css`, Logo 04A unter `poc/static/branding/revenuewatch/`). Der PoC verlagert alle Secrets und Caches auf einen Server. Die Ziel-App hat keinen Server, deshalb wandern Sicherheits-, Cache- und Sync-Verantwortung auf das Gerät. Motivation und Umfang: siehe `proposal.md`. Anforderungen: siehe `specs/`.

Rahmenbedingungen:
- Öffentliche App für iOS und Android, ein RevenueCat-Projekt und ein AdMob-Konto pro Installation.
- RevenueCat REST API v2 mit Secret-Key vom Gerät; Rate-Limit für Charts/Metrics 25 Anfragen pro Minute (im PoC per 2,6-s-Taktung gelöst).
- AdMob API v1 (`accounts.list`, `accounts.apps.list`, `accounts.networkReport.generate`) mit OAuth-Scope `admob.readonly`. `accounts.apps.list` akzeptiert laut Referenz nur diesen Scope; `admob.report` allein reicht für die App-Liste nicht.
- Solange der OAuth-Consent-Screen im Status „Testing“ ist, laufen Autorisierungen nach 7 Tagen ab (Google-Richtlinie, gilt für alle Scopes außer Name/E-Mail/Profil); höchstens 100 Testnutzer. Für den öffentlichen Betrieb muss die App veröffentlicht und ggf. von Google geprüft werden.
- Google lässt für neue Android-OAuth-Clients keine Custom-Scheme-Redirects mehr zu; ohne Backend gibt es kein Client-Secret und keinen serverseitigen Code-Austausch.
- Hintergrundausführung ist auf iOS (BGTaskScheduler) nicht planbar und auf Android durch Doze/WorkManager gedrosselt.

## Goals / Non-Goals

**Goals:**
- Eine Codebasis (Flutter/Dart) mit klarer Schichtung: Datenquellen → Repositories → Domain-Berechnungen → UI-State → Widgets.
- Fachlogik (Perioden, Quoten, Netto, Deduplizierung) als reine, ohne Flutter testbare Dart-Funktionen, portiert inklusive der PoC-Testfälle.
- Demo- und Echtdaten über dieselben Repository-Schnittstellen, damit die gesamte UI im Demo-Modus testbar ist.
- Offline-first: Die UI liest immer aus der lokalen Datenbank bzw. aus Demodaten; Netzwerk aktualisiert nur den Speicher.

**Non-Goals:**
- Kein eigener Server, keine Cloud-Synchronisierung zwischen Geräten, kein Nutzerkonto bei RevenueWatch.
- Keine Verschlüsselung der gesamten Datenbank (SQLCipher), da bewusst nur Secrets geschützt werden.
- Keine Third-Party-Analytics und keine Crash-Reporting-SDKs in v1; Absturzberichte kommen ausschließlich aus App Store Connect bzw. der Play Console.
- Kein Tablet-spezifisches Layout in v1. Tablets nutzen das Telefonlayout mit begrenzter Inhaltsbreite.
- Kein AdMob-CSV-Import.

## Decisions

### D1 Projektstruktur und Schichten

Das Flutter-Projekt liegt unter `app/`, der PoC bleibt unverändert. Struktur nach Features:

```
app/lib/
  core/        Theme, l10n, Formatierer, HTTP-Basis, Rate-Limiter, Fehlerklassen
  data/        drift-Datenbank, Tabellen, DAOs, Migrationen
  domain/      reine Dart-Logik: periods, metrics (Gewichtung), net_model, dedupe
  sources/
    revenuecat/  API-Client, DTOs, Mapper, Transaktions-Sync
    admob/       Auth, API-Client, Report-Parser, Backfill
    demo/        deterministischer Demodaten-Generator
  features/    combined, revenuecat, admob, transactions, settings,
               onboarding, premium, ads, rating, charts
```

```
  Widgets --> Riverpod-Provider --> Repository (Interface)
                                       |            |
                             RealRepository     DemoRepository
                              |        |              |
                        drift-DAO   API-Client   DemoGenerator
                              ^        |
                              +--------+ (Sync schreibt, UI liest per Stream)
```

*Alternative:* Clean Architecture mit Use-Case-Klassen pro Aktion. Für den Umfang wäre das zu viel Boilerplate.

### D2 State-Management: Riverpod

Riverpod (mit Code-Generierung) für DI und reaktiven State. Repositories werden per Provider eingesetzt. Der Demo-Modus tauscht die Repository-Provider über einen Override auf Top-Level-Ebene aus und erfüllt so die strikte Trennung aus `demo-mode`. Race-Guards (`data-sync`: veraltete Antworten) ergeben sich aus der Provider-Familie je Auswahl (Kennzahl, Zeitraum, Auflösung): Eine Antwort landet immer nur in ihrer eigenen Familie.

*Alternativen:* Bloc ist expliziter, aber deutlich verbosier. Provider ist zu schwach für Overrides und asynchrones Caching.

### D3 Persistenz: drift auf SQLite

drift liefert typisierte Tabellen, Migrationen mit Schema-Tests und reaktive Streams, die sich gut mit Riverpod verbinden. Die Datenbank ist unverschlüsselt (Entscheidung des Nutzers). Kerntabellen:

| Tabelle | Schlüssel | Inhalt |
|---|---|---|
| `rc_chart_points` | project, chart, measure, resolution, currency, date | value (nullable), incomplete, fetched_at |
| `rc_overview` | project, currency | Kacheln, active_customers_28d, fetched_at |
| `rc_transactions` | project, store, transaction_id | normalisierte Zeile, amount, currency, amount_report_ccy, type, country, … |
| `rc_tx_details` | project, store, transaction_id | Originalkomponenten (gross/tax/commission/proceeds) |
| `rc_sync_state` | project, mode | Checkpoint, Fortschritt, coverage_complete, last_ok, last_error |
| `admob_daily` | publisher, app_id, platform, date | earnings_micros, currency, impressions, requests, matched, clicks, provisional, fetched_at |
| `admob_sync_state` | publisher | backfill_cursor, last_complete_day, timezone, currency, last_ok, last_error |
| `settings` | key | Netto-Modell, Sprache, Präferenzen, Berichtswährung, Bewertungszähler, install_marker |

AdMob-Beträge werden als Micros (int) gespeichert, RevenueCat-Beträge als Dezimalzahl (double, aus der API). Unbekannte Werte sind `NULL`. Jeder Sync schreibt in einer Transaktion, damit ein Abbruch keine Teilstände hinterlässt (`local-cache`).

*Alternativen:* sqflite (untypisiert, Migrationen per Hand), Isar/Hive (keine SQL-Aggregationen, Vorgabe war SQLite).

### D4 Secrets: flutter_secure_storage

Unter iOS die Keychain mit `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`: Hintergrund-Sync ist damit möglich, und Backups und Migrationen sind ausgeschlossen. Unter Android EncryptedSharedPreferences mit Keystore, ergänzt um `android:allowBackup="false"` bzw. Ausschlussregeln für die Secret-Datei. Verwaiste Keychain-Einträge erkennt die App über einen `install_marker` in der SQLite-Datenbank: Fehlt er beim Start, werden alle Secure-Storage-Einträge gelöscht (`secure-credentials`).

Die optionale App-Sperre verwendet `local_auth`. Für die Vorschau im App-Umschalter wird ein Overlay bei `AppLifecycleState.inactive` eingeblendet, unter Android zusätzlich `FLAG_SECURE` bei aktiver Sperre.

### D5 Google-Autorisierung ohne Backend: google_sign_in (v7)

Das Paket `google_sign_in` ≥ 7 trennt Authentifizierung und Autorisierung. Für den Scope `admob.readonly` wird über `authorizationClient` ein Access-Token angefordert, beim ersten Mal interaktiv, danach still (`authorizationForScopes`). Unter Android läuft das über Credential Manager/AuthorizationClient (Google Play Services), unter iOS über das GoogleSignIn-SDK, das Refresh-Tokens selbst in der Keychain hält. Unter Android verlangt google_sign_in 7 zusätzlich die Client-ID eines Web-Clients als `serverClientId`; der Android-Client selbst wird über Paketname und SHA-1 registriert. Die App speichert selbst kein Refresh-Token. Access-Tokens hält sie nur im Speicher. Trennen ruft `disconnect()` auf, was den Zugriff bei Google widerruft, und zusätzlich `signOut()`.

Ein Hintergrund-Sync ohne UI nutzt nur die stille Autorisierung. Schlägt sie fehl, wird der Lauf ausgelassen und beim nächsten Vordergrundstart erneut versucht. Erst bei eindeutigem Widerruf bzw. `invalid_grant` wird „Erneut verbinden“ gesetzt.

*Alternative:* `flutter_appauth` mit PKCE und eigenem Refresh-Token. Unter iOS ginge das (Reversed-Client-ID-Schema), unter Android verbietet Google Custom-Scheme-Redirects für neue Clients, und App-Links-Redirects sind für installierte Apps nicht vorgesehen. Daher nur als Fallback für iOS, falls die stille Autorisierung dort nicht dauerhaft hält.

Die Verifizierung prüft ein früher Spike (Task 1.6): Der Scope muss stilles Erneuern über mindestens mehrere Tage auf beiden Plattformen nachweisen.

### D6 RevenueCat-Client

Der Client basiert auf `dio`:
- Host-Allowlist `api.revenuecat.com`, nur HTTPS, `followRedirects: false`.
- Pfadprüfung `/projects/{id}/…` sowie Prüfung der Paginierungslinks wie in `poc/moneta/providers/revenuecat.py`.
- Ein globaler Limiter (Token-Bucket, 25 pro Minute für `/charts/` und `/metrics/`, Mindestabstand 2,4 s).
- Retry für 429/5xx mit `Retry-After`, höchstens drei Wiederholungen.
- Fehler werden in Klassen abgebildet (`auth`, `rateLimit`, `network`, `server`, `invalidResponse`), ohne Response-Bodies.

Chart-Zuordnung wie im PoC: `revenue` (Measure „Revenue“), `mrr`, `actives`, `customers_new`, `churn`, ARPU-Chart, `customers_active` für die 28-Tage-Kurve, `/metrics/overview` für `active_users`. Beim Implementieren werden die Measure-Namen gegen die Live-API verifiziert, analog zu den PoC-Live-Tests.

### D7 Transaktions-Sync auf dem Gerät

Ausgangslage (live geprüft am 2026-12-09): Die API v2 hat keine projektweite Transaktionsliste. `/subscriptions` und `/purchases` auf Projektebene suchen nur nach einer Store-Kennung. Die Kundenliste ist unsortiert, liefert keine `active_entitlements` (auch nicht mit `expand`) und braucht etwa 0,5 s pro Seite à 100 Kunden. Die Customer-Information-Endpunkte sind auf 480 Anfragen pro Minute begrenzt. Ein Projekt mit 20.000 Kunden braucht für eine Prüfung aller Kunden deshalb mindestens rund 42 Minuten. Der ursprünglich aus dem PoC portierte Ablauf (Quick-Sync mit Budget, Full-Sync nur auf Knopfdruck, Liste erst nach Abschluss) war dafür ungeeignet.

Zwei Phasen (`sources/revenuecat/tx_sync.dart`):
- **Zahler**: bekannte zahlende Kunden (ID → letzter Kauf in `rc_sync_state`, Modus `payers`), neueste zuerst, ohne Kundenliste. Zahler ohne Kauf seit mehr als 400 Tagen werden übersprungen; neue Käufe setzen App-Nutzung voraus und fallen in die Vervollständigung.
- **Vervollständigung**: Kundenliste Seite für Seite, Kandidaten einer Seite sofort prüfen. Der Checkpoint enthält nur Cursor und offene Kunden der aktuellen Seite. Nach einem fehlerfreien Durchlauf prüfen Folgedurchläufe nur Kunden mit `last_seen_at`/`first_seen_at` ab dessen Start minus einem Tag; alle 30 Tage wieder alle. Fällig frühestens eine Stunde nach dem letzten Durchlauf.
- Netzwerk-, Server- und Rate-Limit-Fehler beenden den Lauf am Checkpoint; andere Fehler zählen den Kunden als fehlgeschlagen, und der Durchlauf gilt dann nicht als vollständig.
- Ein exklusiver Lock über ein DB-Flag mit Lease-Zeit, damit ein abgestürzter Lauf nicht dauerhaft blockiert.
- Event-Match nur explizit; Dedupe über (store, transaction_id).

Im Vordergrund steuert `TxSyncController` beide Phasen unabhängig vom sichtbaren Bereich. Die Liste liest während des Laufs gedrosselt neu, und ein Wechsel in den Hintergrund pausiert am nächsten Checkpoint. Gleichzeitig laufen höchstens vier Kunden-Abrufe; 429 wird mit `Retry-After` wiederholt.

Pro Kunde fragt die App `/customers/{id}/subscriptions` und `/customers/{id}/purchases` parallel ab (Einmalkäufe wie „Werbung entfernen“). Events und Abo-Transaktionen lädt sie nur bei Kunden mit Kauf. Einmalkäufe (`normalizePurchase`) haben immer den Typ „Einmalkauf“ und nehmen die Store-Produktkennung aus den mitgelieferten Entitlements. Der Betrag kommt aus dem passenden `NON_RENEWING_PURCHASE`-Event in Kaufwährung, sonst aus `revenue_in_usd` als USD; das ist keine Umrechnung durch die App. Gemessen kostet die zweite Abfrage etwa 15 % Durchsatz (rund 930 statt 1.100 Kunden pro Minute).

### D8 AdMob-Reports

Zuerst `accounts.list`, danach `networkReport:generate` mit:
- Dimensionen `DATE`, `APP`, `PLATFORM`
- Metriken `ESTIMATED_EARNINGS`, `IMPRESSIONS`, `AD_REQUESTS`, `MATCHED_REQUESTS`, `CLICKS`
- `localizationSettings.currencyCode` gleich der Berichtswährung

Die Antwort ist ein JSON-Array aus Header-, Row- und Footer-Objekten, das inkrementell geparst wird. Die Antwortwährung und die Zeitzone stehen im Header bzw. Footer und werden geprüft.

Backfill rückwärts in Monatsblöcken bis 24 Monate, Cursor in `admob_sync_state`. Bei jedem Abruf werden die letzten 7 Tage neu geladen. Persistiert wird per Upsert auf den Schlüssel (publisher, app, platform, date). Die App-Liste (Name, Plattform, App-ID) kommt aus `accounts.apps.list` und wird bei jeder Aktualisierung abgeglichen; Apps, die nur noch in historischen Berichten vorkommen, werden aus den APP-/PLATFORM-Dimensionen ergänzt. Gespeichert werden immer alle Apps des Kontos; die App-Auswahl des Nutzers liegt in `settings` (bzw. einer Tabelle `admob_apps` mit app_id, name, platform, selected) und wirkt erst als Filter in den Abfragen. Eine geänderte Auswahl braucht deshalb keinen erneuten Abruf. Wochen und Monate werden lokal per SQL aus Summen der Zählwerte berechnet, Quoten erst danach. Die Gewichtungsfunktionen liegen in `domain/metrics.dart`, portiert aus `poc/moneta/admob.py`.

### D9 Gesamtsicht und Zeitzonen

RevenueCat-Tage sind UTC, AdMob-Tage folgen der Konto-Zeitzone. Für die gestapelte Kurve werden beide Reihen über ihr Kalenderdatum ausgerichtet, ohne Verschiebung. Den Unterschied zeigt ein Hinweis (`combined-overview`). Woche und Monat werden je Quelle in ihrer eigenen Zeitzone gebildet und dann über das Periodenlabel verbunden. Die Summe eines Punkts wird nur gebildet, wenn beide Anteile in derselben Währung vorliegen und nicht `NULL` sind.

### D10 Charts: eigener CustomPainter

Ein eigenes Chart-Widget auf `CustomPainter` statt `fl_chart`. Gründe:
- exakte Lückenlogik (Segmente statt durchgezogener Linie)
- gestapelte Flächen für die Gesamtsicht
- vollständige Kontrolle über die Gestenerkennung: `LongPressGestureRecognizer` mit 450 ms, Drag nach Aktivierung, und ein vertikaler Scroll gewinnt die Gesture-Arena vor der Aktivierung
- `Semantics` mit eigener Punktnavigation

*Alternative:* `fl_chart` würde Zeit beim Rendern sparen, erzwingt aber eigene Tooltip-Logik und kämpft mit der Gesture-Arena in `ScrollView`s.

### D11 Lokalisierung

`flutter gen-l10n` mit ARB-Dateien. Englisch ist die Referenz (`app_en.arb`), dazu de, fr, es, pt_BR, it, nl, pl, tr, ja, ko, zh_Hans. Ein Testskript in CI prüft vollständige Schlüssel und gleiche Platzhalter. Zahlen und Währungen werden über `intl` (`NumberFormat.currency` mit explizitem Währungscode) formatiert. Die Locale-Auflösung bildet `pt_*` auf `pt_BR` und `zh_*` auf `zh_Hans` ab. Für `zh_Hant` gibt es in v1 keine Übersetzung, deshalb fällt es auf Englisch zurück.

Die Datenschutzerklärung wird als statische Seite (z. B. GitHub Pages) gehostet. Das ist kein Backend und für Google-Verifizierung und Stores ohnehin nötig.

### D12 Werbung und Einwilligung

`google_mobile_ads` mit adaptivem verankertem Banner (`AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize`) in einem `Scaffold`-Slot zwischen Body und `NavigationBar`. Er wird nur eingehängt, wenn ein Ad geladen ist, sonst hat er Höhe 0.

Die Einwilligung läuft über die UMP-API aus `google_mobile_ads` (`ConsentInformation`, `ConsentForm.loadAndShowConsentFormIfRequired`). Der ATT-Dialog erscheint danach über das IDFA-Explainer-Formular von UMP bzw. `app_tracking_transparency`.

Das Ads-SDK wird lazy initialisiert: erst wenn das Entitlement „premium“ fehlt und das Onboarding abgeschlossen ist. Debug-Builds verwenden Googles Test-Ad-Unit-IDs über `--dart-define`.

### D13 Premium: purchases_flutter

`purchases_flutter` wird mit dem öffentlichen SDK-Key des RevenueWatch-eigenen RevenueCat-Projekts konfiguriert (getrennt von der Nutzerverbindung, D6). Es gibt ein Non-Consumable-Produkt `revenuewatch_premium` in beiden Stores, Entitlement `premium` und anonyme App-User-ID.

Der Premium-Status kommt aus `CustomerInfo`: Das SDK cached ihn offline, zusätzlich hält die App lokal den letzten bekannten Status, damit die Ads-Entscheidung beim Kaltstart synchron fällt. Mit dem `CustomerInfo`-Listener wird der Banner nach dem Kauf sofort entfernt.

Dogfooding: Dasselbe RevenueCat-Projekt und dasselbe AdMob-Konto kann der Entwickler in seiner eigenen Installation als Auswertungsquelle verbinden.

### D14 Bewertungen

`in_app_review` für den nativen Dialog, `openStoreListing` für den manuellen Eintrag. Die Zähler (Erstinstallation, Sitzungstage, letzte Anfrage, Anfragen der letzten 365 Tage, Sitzungsfehler) liegen in `settings`. Die Entscheidungslogik ist eine reine Funktion in `domain/` und unit-getestet.

### D15 Hintergrund-Sync

`workmanager` mit einem periodischen Task (60 min, Netzwerk erforderlich). Unter iOS ist er als BGAppRefresh registriert, das System entscheidet über die Ausführung. Der Task läuft in einem eigenen Isolate: Er öffnet die drift-Datenbank, liest Secrets, aktualisiert die RevenueCat-Übersicht, lädt neue AdMob-Tage, aktualisiert die Zahler (höchstens die halbe Restzeit) und setzt die Vervollständigung fort. Das Zeitbudget beträgt unter iOS etwa 25 Sekunden und unter Android 4 Minuten; Transaktionen werden nur blockweise vollständig geschrieben.

### D16 Demo-Generator

Ein deterministischer PRNG (Seed aus App-Version und UTC-Datum) erzeugt 24 Monate plausibler Reihen:
- Wachstum, Wochenrhythmus, Saisonalität
- einzelne Lücken und vorläufige Tage
- Transaktionen in EUR, USD und JPY mit allen Ereignistypen

Die Werte werden im Speicher gehalten (nicht in drift), damit Demo und Echtdaten getrennt bleiben (`demo-mode`). Tests verwenden denselben Generator mit festem Datum.

### D17 Teststrategie

- **Unit:** Domain-Logik, also Perioden, Gewichtung, Netto, Dedupe, Bewertungslogik, Locale-Auflösung. Die PoC-Testfälle aus `poc/tests/` werden portiert.
- **Daten:** drift mit In-Memory-SQLite, Migrationstests über `drift_dev schema`.
- **Clients:** HTTP gemockt (`http_mock_adapter`), Fixture-JSON ohne echte Daten.
- **Widget und Golden:** zentrale Screens in Demo-Daten, für de, ja und 360 dp Breite.
- **Integration:** `integration_test` im Demo-Modus auf Emulator und Simulator.
- **Live-Tests:** nur mit `--dart-define=LIVE_TESTS=true` und eigenen Keys, nie in CI mit Secrets im Log.

## Risks / Trade-offs

- [RevenueCat-Secret-Key auf Endgeräten] → In der Anleitung zum Read-only-Key mit minimalen Rechten raten, gerätegebunden speichern, nie anzeigen und nur an api.revenuecat.com senden. Restrisiko: Bei einem kompromittierten Gerät ist der Key lesbar; das wird in der Datenschutzerklärung benannt.
- [Google-Verifizierung des AdMob-Scopes verzögert den Release] → Consent-Screen, Datenschutzerklärung und Domain früh einreichen (Tasks 1.4 und 1.5). Bis zur Freigabe laufen TestFlight- und Internal-Testing-Builds mit Testnutzern.
- [Stille Google-Autorisierung hält nicht dauerhaft (v. a. im Hintergrund)] → Frühen Spike (Task 1.6) durchführen. Im Vordergrund Fallback auf interaktive Autorisierung mit klarem Status. Unter iOS gibt es AppAuth als Ausweichlösung.
- [RevenueCat-Rate-Limit macht die Prüfung aller Kunden auf großen Projekten langsam (20.000 Kunden ≈ 42 Minuten)] → Zahler zuerst und sofort sichtbar, Vervollständigung fortsetzbar im Hintergrund, Folgedurchläufe inkrementell, Abdeckung klar ausweisen.
- [iOS führt den Hintergrund-Sync selten oder nie aus] → Die App bleibt durch Stale-while-revalidate im Vordergrund korrekt; Hintergrund ist ein Zusatz.
- [AdMob-Tageszeitzone und RevenueCat-UTC passen nicht zusammen] → Ausrichtung nach Kalenderdatum plus sichtbarer Hinweis, keine stille Verschiebung.
- [Ads-SDK verschlechtert den Datenschutz-Eindruck einer Finanz-App] → Keine Übergabe von Nutzerdaten, Werbung nur in Free, Premium vollständig ohne Ads-SDK. Klare Privacy Labels bzw. Data Safety.
- [Apple-Review stößt sich an notwendigen Fremdzugängen] → Demo-Modus mit vollem Funktionsumfang und Review-Notiz mit Hinweis auf „Demo ansehen“.
- [Übersetzungsqualität in 12 Sprachen] → Englisch und Deutsch werden manuell gepflegt, die übrigen maschinell vorübersetzt und vor dem Release von Muttersprachlern geprüft. Fachbegriffe stehen in einem Glossar.
- [RevenueCat-Chart- oder Measure-Namen ändern sich] → Measure-Zuordnung zentral halten, Live-Test-Suite und Fehlerstatus „Kennzahl nicht verfügbar“ statt Absturz.

## Migration Plan

Greenfield, es gibt keine Datenmigration. Rollout:
1. Google-Cloud-Projekt, OAuth-Consent-Screen, Datenschutzerklärung und Bundle-IDs anlegen. Verifizierung parallel zur Entwicklung beantragen.
2. Interne Builds (TestFlight, Play Internal Testing) mit Testnutzern im OAuth-Testing-Status.
3. Geschlossener Beta-Test mit Dogfooding auf den eigenen Konten.
4. Nach bestandener Google-Verifizierung und Abnahme der Live-Tests: Store-Release, Android als gestaffelter Rollout.

Rollback: Store-Releases lassen sich nicht zurückziehen. Kritische Fehler werden per Hotfix-Release und angehaltenem gestaffelten Rollout behandelt. drift-Migrationen sind nur vorwärts gerichtet; der Cache darf im Zweifel verworfen werden (`local-cache`).

## Open Questions

- Endgültige Bundle-/Application-IDs, Support-E-Mail und Domain für die Datenschutzerklärung. Das betrifft nur die Konfiguration.
- Genaue Preisstufe je Storefront (Ziel 4,99 €). Wird in den Store-Konsolen festgelegt.
- Ob nach Version 1 eine Tablet-Layout-Variante folgt.
