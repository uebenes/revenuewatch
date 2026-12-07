# Changelog

## RevenueWatch-Umbenennung

- Produktname für Web-PoC und geplante mobile Ziel-App auf RevenueWatch festgelegt. UI/Anmeldung, Downloads, Paketmetadaten, Release-Prefix und aktuelle Dokumentation angepasst.
- Release: `dist/revenuewatch-poc.zip`; neuer CLI-Alias `revenuewatch-sync`, bisheriger Alias bleibt kompatibel.
- Python-Namespace `moneta`, `MONETA_*`, Browser-Präferenzen und private Daten-/Settingspfade bleiben unverändert. Keine Datenmigration oder Credential-Änderung.
- Keine Auswahl/Installation eines Logos, keine Änderung historischer Recherche/Designarchive. Native App und AdMob-OAuth weiterhin nicht implementiert; F-09 bleibt Pflichtumfang.

## Refactoring-Paket

### Struktur

- Python-Fachlogik, Providerzugriff, Konfiguration, Zugriffsschutz und HTTP-Einstiege modularisiert.
- RevenueCat-Client und benötigte Chart-Helfer ins Paket integriert; keine Abhängigkeit von einem externen privaten Reporting-Skript.
- Frontend aus einem monolithischen Skript in native JavaScript-Module zerlegt; HTML/CSS/JS lesbar formatiert.
- Konfiguration für andere Rechner statt fester Benutzer-/Dateipfade; `.env.example` und Abhängigkeiten ergänzt.
- Tests und ausdrücklich aktivierbare Live-Prüfungen getrennt; Clean-Install-/Paketprüfung ergänzt.
- README, Produkt-/Technik-Spec, Architektur, API-, Betriebs- und Sicherheitsdokumentation erstellt.
- Release-Builder mit Positivliste, Manifest und SHA-256; private Laufzeitdaten ausgeschlossen.

### Erhaltenes Verhalten

- Vier Tabs, ein auswählbares Diagramm, Lazy Loading, Cache und Race-/Abort-Guards.
- Midnight Glass, mobile Navigation, Long-Press-Crosshair ohne Tooltip-Labels.
- Alle RevenueCat-/AdMob-Kennzahlen und belegte Perioden-/Währungsregeln.
- Aktive Kunden mit separater verlässlicher 28-Tage-Ansicht.
- Transaktionsfilter, Tagesgruppen, Pagination, Details, farbige Typen und lokale Plattform-Icons.
- Einstellbare MwSt./Store-Gebühr konsistent für Netto-Ausgaben, ohne Veränderung von Provider-Proceeds.
- Ausdrücklich freigegebener passwortfreier LAN-Modus und optionaler Login.

### Verbindliche Zielanforderung ergänzt

AdMob-Direktabruf über offizielle API und Google-OAuth ist als MUSS-Feature F-09 mit Abnahme A-08 spezifiziert. Dokumentation umfasst Einrichtung, minimale Scopes, Refresh-Tokens, Tagesdaten, Hintergrund-Sync, Zeitzone/Währung, Cache, Korrekturen und Trennen/Widerruf. Keine OAuth-Implementierung oder neue Provider-Freigabe in diesem Dokumentationsupdate.

### Nicht als neue Funktionen behauptet

Kein AdMob-Livezugang, keine zusätzliche Historienrekonstruktion, kein öffentlicher Produktionsbetrieb und keine automatisch eingerichteten Hintergrundjobs. Die Refaktorierung ersetzt keine Provider- oder Sicherheitsfreigabe.

Ausgeführte Tests und Einschränkungen: `docs/VERIFICATION.md`.
