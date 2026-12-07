# Architektur und Entwicklung

## Systemgrenzen

```text
Browser (ES-Module, nur aktiver Tab)
    │ gleiche Origin: JSON / CSV / lokale Assets
    ▼
Flask-HTTP-Schicht
    ├── Host-/LAN-/Session-Schutz
    ├── Parameter- und Modellvalidierung
    └── Anwendungsdienste
         ├── RevenueCat-Client ── GET ── RevenueCat API v2
         ├── AdMob-Parser ─────── lokale Monats-CSV
         ├── Transaktionsleser ── privater veröffentlichter Index
         └── Netto-Modell ─────── private lokale Konfiguration

Separater CLI-Sync ── GET / sichere Pagination ── RevenueCat
    └── privater Checkpoint → deduplizierter veröffentlichter Index
```

Das Backend ist kein Proxy für beliebige URLs. Der Browser erhält keine Provider-Credentials. Der CLI-Sync ist vom interaktiven HTTP-Request entkoppelt und startet nicht beim Öffnen einer Seite.

## Verantwortlichkeiten

- **Konfiguration:** ein zentraler Ort für Env-Datei, Bind-/Host-/Netzfreigaben, private Datenpfade und AdMob-CSV. Keine Benutzer-Home-Abhängigkeit in fachlichen Modulen.
- **Provider:** vollständiger lesender RevenueCat-v2-Client innerhalb des Pakets, inklusive Chart-Helfern. Kein Import eines externen Reporting-Skripts.
- **Zeiträume:** inklusive UTC-Tagesgrenzen, vollständige Kalendermonate, Kurzzeiträume und Transaktions-inklusive-heute getrennt.
- **Übersicht:** Umsatzsummen, Periodenendbestände, aktuelle aktive Kunden; unabhängige Fehler-/Cache-Grenzen.
- **Chart-Analytik:** Kennzahl vor Fetch filtern, native Auflösung, eindeutige Measures, Ausschluss unvollständiger Werte, spezielle 28-Tage-Grenze aktiver Kunden.
- **AdMob:** Schema-/Dubletten-/Plattformprüfung und gewichtete Kennzahlen aus realen Monatszeilen.
- **Netto-Modell:** genau eine Formel/Validierung/Persistenz für Übersicht, Kurve, Export und Details.
- **Transaktionen:** Normalisierung, Privacy, sichere Typzuordnung, Deduplizierung, Filter/Pagination/Tagessummen. Kein Netzwerk beim reinen Indexlesen.
- **Sync:** Rate-Limit, sichere Pagination, Kandidaten/Fullscan, Checkpoint/Sperre und Veröffentlichung. Keine sensitiven Exception-Bodies im Log.
- **HTTP/Sicherheit:** möglichst dünne Routen, kontrollierte lokale Asset-Auslieferung, Zugriffsschutz und sichere lokale Schreibaktion.

Die Root-Einstiege/Kompatibilitätsmodule dienen älteren Skripten und Tests. Neue Funktionalität gehört in das entsprechende Paketmodul, nicht zurück in einen Root-Monolithen.

## Frontend-Komposition

- Einstieg initialisiert Präferenzen, Navigation und nur die aktive Feature-Ansicht.
- Formatierer und DOM-Helfer sind klein und providerunabhängig.
- API-Schicht besitzt Cache, Abort-/Race-Guards und explizite Neuladung; keine Credentials.
- Chart-Modul rendert exakt die erhaltenen Punkte, Lücken und Einheiten. Keine clientseitige Finanzaggregation und keine künstliche Interpolation.
- Overview-Modul kontrolliert unabhängige Quellen-/Zeitraum-/Metric-Auswahl.
- Transaktionsmodul kontrolliert Liste/Filter/Pagination/Detaildialog; Originalwährung bleibt erhalten.
- Settings-Modul speichert nur lokale Prozentwerte, invalidiert betroffene Antworten und ändert keine Provider-Proceeds.
- CSS bleibt Midnight Glass, aber lesbar strukturiert. Assets werden lokal geladen; kein zusätzliches Framework/Chart-CDN.

## Datenflüsse

### AdMob-Start

1. Präferenz auflösen.
2. Einen lokalen Monats-API-Request mit ausgewählter Kennzahl senden.
3. Summary und eine Kurve darstellen.
4. Kein RevenueCat-/Transaktions-/Settings-Prefetch.

### RevenueCat-Tab

1. Zusammenfassung und ausgewählte Kurve unabhängig anfragen.
2. Backend lädt nur nötige Charts; aktuelle aktive Kunden separat kurz cachen.
3. Metric-/Auflösungswechsel lädt nicht erneut eine unveränderte Summary.
4. Bei Rückkehr Browser-Cache nutzen; inaktive SVGs entfernen.

### Netto speichern

1. Zwei Prozentfelder im Browser validieren.
2. Same-Origin JSON-POST, serverseitig finite 0–100 prüfen.
3. Private atomare Speicherung.
4. Netto-Caches invalidieren.
5. Künftige Reads/Exports mit gleichem Modell; indexierte Details beim Lesen neu berechnen.
6. Provider-Originalwerte bleiben unverändert.

### Sync/Transaktionslesen

1. CLI nimmt exklusive Sperre und liest ggf. denselben Checkpoint weiter.
2. Kunden/Abos/Events/Transaktionen nur lesend abrufen.
3. Production/Ownership prüfen, Event-IDs explizit matchen, Store+Transaktions-ID deduplizieren.
4. Fortschritt privat sichern; alten veröffentlichten Index währenddessen nicht als neuen Stand überschreiben.
5. UI liest Index ohne Netzaufruf; Datum, Währung und Abdeckung transparent halten.

## Cache- und Zustandsmodell

- Browser: fünf Minuten JSON, Schlüssel inklusive Quelle, Zeitraum, Aggregation und Metric. Abandoned Responses dürfen keine neue Auswahl überschreiben.
- Server: kurze Übersicht-/Current-Metrics-Caches und private aggregierte Chart-Antworten. Roh-Caches dürfen nicht unbemerkt auf ein anderes Projekt zeigen.
- Einstellungen: persistente appweite Annahmen, kein Browser-only-Finanzmodell.
- Sync: veröffentlichter Index, Fortschritt und Checkpoint sind unterschiedliche Zustände.
- Read-only heißt Provider-read-only; lokale Settings-/Indexdateien sind notwendige Schreibzustände.

## Verbindliche Erweiterung: AdMob-API-Adapter

Nach F-09 ergänzt die Ziel-App neben dem bestehenden CSV-Adapter einen lesenden Google-AdMob-Reportadapter, eine serverseitige OAuth-/Tokenverwaltung und einen geplanten inkrementellen Sync. Gemeinsames normalisiertes Tages-/Monatsmodell, explizite Reporting-Zeitzone/Währung und Datenherkunft verhindern Doppelzählung. Der Browser liest weiterhin Cache/selektive Kurven; Google-Reports werden nicht pro Kennzahlwahl vollständig neu erzeugt.

CSV ist optionaler Import/Fallback, nicht die Zielvoraussetzung. Konto/App-Zuordnung, Token-Refresh, Widerruf, Backfill, idempotente Korrekturen und Verbindungszustände sind Bestandteil der Umsetzung, keine bereits vorhandenen Module. Details: [ADMOB_OAUTH.md](ADMOB_OAUTH.md).

## Erweiterungsregeln

Eine neue Kennzahl MUSS Quelle, Measure, Einheit, Zeitraum, Aggregationssemantik und Nullverhalten definieren. Dann selektiven Backend-Fetch, Auswahl/Export und Regressionstest ergänzen. Raten nicht mitteln, Bestände nicht summieren.

Ein neuer Datenprovider braucht einen eigenen Adapter, explizite Credentials/Scopes und eine sichere Abdeckungsdefinition. AdMob-OAuth ist nicht durch ein grünes UI-Badge implementiert.

Neue Chart-Interaktion im gemeinsamen Chart-Modul ändern, nicht separat für AdMob und RevenueCat duplizieren. Long-Press/Scroll-Cancel sowie Tastatur regressionsprüfen.

Keine Formatierungs-/API-Änderung ohne Tests der aktiven Pfade. Legacy-Endpoints können separat gepflegt werden; sie sind kein Grund, das alte All-Charts-Frontend wiederherzustellen.

## Tests und Release

Offline-Tests isolieren Provider, temporäre Datenpfade und Netto-Konfiguration. Live-Tests benötigen explizite Aktivierung und eigene Keys. Frontend-Tests prüfen zumindest Formatierung, Auswahl-/Cachelogik und syntaxgültige Module; reale Browser-QA ergänzt Netzwerkverhalten, Touch und Responsive Layout.

Der Quellpaket-Builder verwendet eine Positivliste, erzeugt Datei-SHA-256 und prüft das ZIP selbst. Ein endgültiger Release muss zusätzlich aus einem neuen Verzeichnis ohne externe Skripte oder privaten Home-State starten. Tatsächliche Ergebnisse und finaler Modulindex: `docs/VERIFICATION.md`.
