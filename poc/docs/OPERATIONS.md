# Betrieb und Konfiguration

## Voraussetzungen und Installation

- Python 3.11 oder neuer; Linux empfohlen für den Sync-Prozess mit Dateisperre.
- Flask und Requests aus `requirements.txt`; keine native Datenbank oder Redis erforderlich.
- Node.js 22+ nur zum Testen der JavaScript-Module, nicht für den laufenden Server.

```sh
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
cp .env.example .env
python app.py
```

Die Codebasis muss im ausgelieferten Quellbaum bleiben: `static/` und `data/` liegen neben dem Einstieg. Nicht nur `app.py` kopieren. Der PoC verwendet einen lokalen Entwicklungsserver, keine zugesicherte produktive Internet-Deploymentkonfiguration.

## Kompatibilität der RevenueWatch-Umbenennung

Der öffentliche Produktname ist RevenueWatch. `moneta` bleibt der interne Python-Namespace; `MONETA_*`, vorhandene Browser-Präferenzschlüssel sowie `~/.config/revenue-cockpit` bleiben unverändert. Vorhandene Settings, Zugang, Caches und Transaktionsindex müssen nicht verschoben werden. Installierte CLI-Einstiege können `revenuewatch-sync` verwenden; `moneta-sync` bleibt als Kompatibilitätsalias erhalten.

## Konfigurationsvariablen

Umgebungsvariablen haben Vorrang vor der gewählten `.env`-Datei. Keine Passwörter/API-Keys in Shell-History, Screenshots oder Release-Pakete schreiben.

- `MONETA_ENV_FILE`: optionaler Pfad zur KEY=VALUE-Datei; Standard Projekt-`.env`.
- `REVENUECAT_API_KEY`: lesender Secret Key. Charts/Overview und Customer Information entsprechend den benötigten Funktionen freigeben, keine unnötigen Schreibrechte.
- `REVENUECAT_PROJECT_ID`: eindeutiges Projekt. Explizit setzen, besonders bei Keys für mehrere Projekte.
- `MONETA_HOST`: Bind-Adresse, Standard `127.0.0.1`.
- `MONETA_PORT`: Standard `8791`.
- `MONETA_DATA_DIR`: privates Laufzeitverzeichnis, Standard `~/.config/revenue-cockpit`.
- `MONETA_ADMOB_CSV`: normalisierter AdMob-Import; Standard `data/admob_monthly.csv` im Paket.
- `MONETA_LAN_NO_AUTH`: nur `1` aktiviert den expliziten passwortfreien Modus.
- `MONETA_TRUSTED_NETWORKS`: freigegebene direkte Quellnetze für den passwortfreien Modus. Standard nur Loopback.
- `MONETA_ALLOWED_HOSTS`: erlaubte Hostnamen; Standard localhost, 127.0.0.1 und konfigurierte Bind-Adresse.
- `MONETA_BOOTSTRAP_DIR`: optionales Verzeichnis alter Discovery-Hinweise für bekannte Zahler. Nicht zum Ersetzen frischer monetärer Daten verwenden.
- `MONETA_LIVE_TESTS`: nur `1` aktiviert Provider-Integrationstests.

Optionale weitere CLI-Parameter und tatsächlich unterstützte Defaults mit `python sync_transactions.py --help` prüfen. Keine Vermutung über alte feste Zeitstempel oder Benutzer-Home-Pfade übernehmen.

## Zugang

Beim ersten Start wird die private Auth-Konfiguration im Laufzeitverzeichnis angelegt, nicht im Repository. Generierten Zugang dort lesen; keine Zugangsdaten an andere Benutzer des Pakets weitergeben. Vorhandene Auth-Datei/Netto-Einstellungen/Transaktionsindex bleiben bei gleichem `MONETA_DATA_DIR` erhalten.

Passwortfrei im eigenen LAN nur mit expliziter Bind-Adresse und Quellnetz, z. B.:

```sh
MONETA_HOST=192.168.188.28 \
MONETA_LAN_NO_AUTH=1 \
MONETA_TRUSTED_NETWORKS=192.168.188.0/24 \
python app.py
```

Dieses Beispiel passt nicht automatisch zu jedem Netzwerk. Keine Portfreigabe am Router. Ein Reverse Proxy ändert Quelladressen; die App vertraut nicht pauschal `X-Forwarded-For`. Öffentliches Hosting würde zusätzliche Authentifizierung, TLS und ein eigenes Deployment-/Threat-Review erfordern.

## Geplante direkte AdMob-Verbindung · Ziel-App-Pflichtfeature

Der aktuelle Code hat noch keinen AdMob-OAuth-Flow. Für die Ziel-App sind Cloud-Projekt/aktivierte API, OAuth-Client und Consent Screen, einmalige Kontoautorisierung, sicher gespeicherter Refresh-Token und automatischer Datenabruf erforderlich. Scope bevorzugt `admob.report`; Erweiterungen nur bei konkretem Bedarf. Privater Pi: lokaler Loopback-Flow; spätere Web-App: geeigneter HTTPS-Callback und Google-Freigaben. Testing-Tokens können nach sieben Tagen ablaufen. Betrieb muss Token-Erneuerung/Widerruf, Sync-Zeitplan, Quoten, Cache und Berichtsverzögerung behandeln. Keine Google-Passwörter speichern.

Vollständiger Zielablauf, Sicherheits- und Abnahmeregeln: [ADMOB_OAUTH.md](ADMOB_OAUTH.md). Es gibt dafür aktuell noch keine ausführbaren Setup-/Sync-Kommandos; keine OAuth-Datei allein als fertige Verbindung deklarieren.

## AdMob-Import · aktueller PoC

Das mitgelieferte Dataset sind echte aggregierte Monatszahlen bis Juli 2026. Für eigene Daten CSV-Pfad konfigurieren. Schema:

```text
month,revenue_eur,android_revenue_eur,ios_revenue_eur,ecpm_eur,requests,matched_requests,match_rate_pct,show_rate_pct,impressions,clicks,ctr_pct
```

`month` ist `YYYY-MM`. Alle Geldwerte EUR. Keine Dubletten; Plattformumsätze müssen den Gesamtumsatz ergeben; keine negativen oder nicht endlichen Werte. Aktueller/unvollständiger Monat wird nicht als vollständiger Archivmonat ausgegeben. Ein CSV-Austausch ist kein AdMob-OAuth und erzeugt keine täglichen Daten.

Vor Ersetzen Backup erstellen, Datei validieren und die neuen Daten in der App prüfen. Der Paketbuilder enthält ausschließlich den vorgesehenen aggregierten Import, keine beliebigen Dateien aus `data/`.

## Transaktions-Synchronisierung

```sh
python sync_transactions.py --help
python sync_transactions.py --quick
python sync_transactions.py --full
python sync_transactions.py --full --resume
```

- **Quick:** begrenzte Discovery/Kandidatenprüfung. Kann zuvor unbekannte Altprofile mit zwischenzeitlichen Käufen übersehen. Beim ersten Setup ist eine vollständige Aufnahme sinnvoll.
- **Full:** alle aufgelisteten Kunden prüfen; große Projekte können Stunden dauern. Keine Provider-Schreibaktionen.
- **Resume:** nur denselben nicht abgeschlossenen Lauf fortsetzen. Nicht mit einem beliebigen alten Endstand verwechseln.
- Separate Dateisperre verhindert gleichzeitige Syncs.
- Sichere Pagination bleibt auf RevenueCat und demselben Projekt; externe Redirects werden nicht mit Bearer-Key verfolgt.
- Der veröffentlichte Index bleibt während eines neuen Laufs lesbar; Fortschritt/Checkpoint sind davon getrennt.
- UI-„Neu laden“ liest nur den veröffentlichten Index, startet keinen Provider-Sync.

Keine Cronjobs oder Autostarts werden durch das Paket eingerichtet. Log-Ausgaben sollten Zähler/Status enthalten, keine Keys oder rohe Kundenattribute. Ein fertiger Full-Sync ist keine atomare Echtzeitgarantie.

## Daten, Backup und Migration

Privates Datenverzeichnis enthält Auth/Session-Schlüssel, Netto-Modell, Provider-Chartcache und Transaktionsindex/Checkpoint. Es gehört **nicht** in ein Quellcode-ZIP. Verzeichnisse 0700, private Dateien 0600.

Für Migration zwischen eigenen Rechnern:
1. App und Sync geordnet stoppen.
2. Quellcode getrennt vom privaten Datenverzeichnis übertragen.
3. Laufzeitdaten verschlüsselt/sicher kopieren und Berechtigungen prüfen.
4. `.env`/Keys separat einrichten, keine exportierten Klartext-Credentials im Paket.
5. Bind-/Host-/Netzfreigaben anpassen, dann Smoke-Test und Read-back der Netto-Einstellungen.

Gleicher Datenpfad erlaubt das Beibehalten des bestehenden SmartDeer-Index. Frische Installation ohne Index zeigt leer/unbekannt, nicht fiktive Zahlungen.

## Fehlersuche

- **Keine RevenueCat-Daten:** Key/Projekt/Berechtigungen prüfen; Serverantwort vs. Metric-Status unterscheiden. Nie den Key zur Diagnose posten.
- **Langsame erste RC-Kurve:** echte Provider-Abfrage und Rate-Limit können warten. Tab-Rückkehr sollte Cache verwenden; DevTools darf keine versteckten anderen Diagramme laden.
- **HTTP 429:** API-Kontingent/Retry-After respektieren; keine parallelen Vollaufnahmen starten.
- **AdMob endet im Archivmonat:** erwartetes Verhalten, bis ein neuer vollständiger Monatsimport vorliegt.
- **Aktive Kunden nur 28 Tage:** beabsichtigt, ältere RevenueCat-Daten sind unzuverlässig.
- **Summen stimmen nicht mit Zahlungen überein:** Originalwährung, Refunds, Indexstand, gewählte Perioden und Brutto-vs.-Modell prüfen. Fremdwährungen nicht heimlich umrechnen.
- **403 im LAN:** direkte Quelladresse und `MONETA_TRUSTED_NETWORKS` prüfen; keine globalen Trust-All-Workarounds.
- **400 Host:** freigegebenen Namen/Bind-Adresse verwenden oder bewusst `MONETA_ALLOWED_HOSTS` konfigurieren.
- **Neue Netto-Werte fehlen:** Settings-Speicherung prüfen; andere offene Browser neu laden. Provider-Proceeds ändern sich absichtlich nicht.

## Tests und Veröffentlichung

Offline-Suite muss ohne Provider-Key laufen; Live-Suite gesondert aktivieren. Vor Weitergabe ZIP in ein neues Verzeichnis entpacken und ohne privaten Home-Zugriff starten. Manifest-Digests und externe ZIP-SHA-256 prüfen. Konkrete ausgeführte Befehle/Ergebnisse: `docs/VERIFICATION.md`.
