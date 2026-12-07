# Verifikationsprotokoll

## RevenueWatch-Umbenennung · aktuell verifiziert

- Python: `python -W error::ResourceWarning -m unittest discover -s tests -v` mit isoliertem privaten Datenpfad und fehlender Provider-Env-Datei: **66 Tests, 63 bestanden, 3 Live-Tests ausdrücklich übersprungen**. Sechs neue Branding-/Galerie-Tests prüfen UI/Anmeldung, alle drei CSV-Dateinamen, Paketname, Release-Prefix und kompatible CLI-Aliase.
- Frontend: `node --experimental-default-type=module --test static/js/tests/*.test.mjs`: **14 Tests bestanden, 0 Fehler**. Keine Änderung der JS-Daten-/Präferenzverträge.
- `python scripts/build_package.py` und `python scripts/verify_release.py dist/revenuewatch-poc.zip`: ZIP-Manifest/CRC/Digests und sauberes Entpacken geprüft; dort erneut **66 Python-Tests (3 Live übersprungen), 14 Node-Tests**, HTTP-Smoke inklusive RevenueWatch-Startseite, 24 AdMob-Punkten, ES-Modulen/Plattform-SVG, fehlendem Provider-Key (503), leerem Index, Settings-Speichern/Read-back und blockiertem Fremd-Origin (403).
- Live-PoC **http://192.168.188.28:8791/**: nur den zugehörigen Python-Appserver neu gestartet, vorherige Laufzeitumgebung unverändert übernommen. Startseite und AdMob-CSV-Export HTTP 200; Download `revenuewatch-admob-monthly.csv`. Settings-Antwort vor/nach Neustart identisch.
- Browser: RevenueWatch in Titel, Navigation/Breadcrumb und Footer; kein alter sichtbarer Produktname. Bei 390 CSS-px Dokumentbreite 390, kein horizontaler Überlauf. Desktop bei 1440px geprüft. Kein Logo ausgewählt oder installiert.
- Keine neue echte Provider-API-Testsuite in diesem Rename-Lauf. Die unten aufgeführten Live-Provider-Ergebnisse gehören zum früheren Refactoring, nicht zur erneuten Rename-Abnahme. Native mobile App und AdMob-OAuth weiterhin nicht implementiert; verbindlicher Zielumfang bleibt erhalten.

## Früherer Refactoring-Stand (historisches Protokoll)

- Python-Suite: 60 Tests entdeckt; Offline-Modus **57 bestanden, 3 Live-Tests ausdrücklich übersprungen**.
- Separater Lauf mit `MONETA_LIVE_TESTS=1` und externer privater Env-Datei: **60 bestanden**, keine übersprungenen Tests. Darin echte RevenueCat-Kennzahl/Auflösungs-Matrix bis 24 Monate, aktueller 28-Tage-Kundenwert und historische kombinierte Summe.
- Frontend: **14 dependency-freie Node-Tests bestanden**; Cache, Abort-/Race-Guards, Metric-Auswahl, Datum/Währung, Preference-Migration, Settings-POST und Feature-Lazy-Loading.
- Alle 31 Python-Dateien im Quellpaket lesbar formatiert; Produktions-JavaScript in getrennten ES-Modulen.
- Laufende refaktorierte Webapp gestartet; verschachtelte ES-Module werden ausgeliefert. Im mobilen Browser vier Tabs, elf geladene interne Module, beim AdMob-Start ausschließlich eine AdMob-API-Anfrage.

## Dokumentationsupdate: AdMob-Zielfeature

F-09/A-08 und `docs/ADMOB_OAUTH.md` sind verbindliche Zielanforderungen, keine implementierte oder bereits verifizierte AdMob-Anbindung. Die bisherigen Tests prüfen weiterhin den CSV-PoC. Echte OAuth-/AdMob-API-Abnahmen stehen vor Freigabe der Ziel-App noch aus.

## Befehle

```sh
python -m unittest discover -s tests -v
MONETA_LIVE_TESTS=1 MONETA_ENV_FILE=/path/to/private.env \
  python -m unittest discover -s tests -v
node --experimental-default-type=module --test static/js/tests/*.test.mjs
```

Live-Prüfungen sind echte API-Lesezugriffe; Unit-Fixtures sind klar isolierte Testdaten und keine angeblichen Live-Ergebnisse. Es wurde für dieses Refactoring kein neuer Full-Sync gestartet und keine Provider-Schreibaktion ausgeführt.

## Distributionsprüfung

Abgeschlossen mit dem finalen Release-Builder und einem frischen temporären HOME:

- ZIP-Manifest/CRC/SHA-256: bestanden.
- 60 Python-Tests mit fehlenden Provider-Credentials: bestanden, 3 Live-Fälle bewusst übersprungen.
- 14 native Node-Frontend-Tests: bestanden.
- Deployment validation: `scripts/verify_release.py` ran against the final ZIP in an isolated HOME/data directory. It verified 60 Python tests (3 explicitly skipped live), 14 Node tests, nested ES-module and platform-asset delivery, no-key JSON 503, empty-index operation, Settings save/read-back and cross-origin blocking.
- Prüflauf nutzte isoliertes HOME/Datenverzeichnis; kein privater Index, Key oder `.env` im ZIP.

Release: `dist/revenuewatch-poc.zip`. SHA-256: siehe `dist/revenuewatch-poc.zip.sha256`. Der Live-Testlauf gegen die echte RevenueCat-API wurde separat vor dem Clean-Release durchgeführt und ist nicht Bestandteil des ZIP-Smokes.
