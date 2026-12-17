# Tasks

## 1. Projektgerüst

- [x] 1.1 Astro-Projekt unter `website/` anlegen (`output: 'static'`, TypeScript, `.nvmrc` mit Node 22 (≥ 22.23.4, Vorgabe von Astro 7), Vitest, `html-validate`, `node-html-parser`) und `.gitignore` um `website/node_modules`, `website/dist`, `website/deploy.env` ergänzen; prüfen: `npm ci && npm run build` in `website/` erzeugt `dist/`
- [x] 1.2 `website/src/site.config.ts` mit Domains, Store-Links (leer), Kontaktadresse und AdMob-Publisher-Zeile anlegen; prüfen: Projekt kompiliert (`npm run build`) (Sprachliste mit Präfixen und hreflang-Codes liegt im URL-Modul `src/lib/urls.ts`)
- [x] 1.3 Zentrales URL-Modul (kanonische URL je Sprache/Seite, Slugs de vs. andere, alternative Fassungen) mit Unit-Tests für die Matrix aus der Spec „Kanonische Adressen je Sprache“ und „Stabile Adressen der Rechtstexte“; prüfen: `npm test` grün

## 2. `./do web` – Build und Tests

- [x] 2.1 `./do` um `web dev|test|build` erweitern (Node-Versionsprüfung, `npm ci` bei fehlendem `node_modules` oder neuerer Lock-Datei, Hilfe-Text, unbekannter Unterbefehl → Hilfe + Exit ≠ 0); App-Befehle unverändert; prüfen: `./do --help`, `./do web build`, `./do web foo` (Exit ≠ 0), `git diff` zeigt keine Änderung an den App-Funktionen und `./do test` startet weiterhin die Flutter-Tests
- [x] 2.2 Grundgerüst der Ausgabe-Tests (Vitest über `dist/`) und `html-validate`-Lauf in `npm test` einbinden; `./do web test` baut und testet; prüfen: `./do web test` endet mit Exit 0 und Zusammenfassung, ein absichtlich toter Link lässt ihn fehlschlagen
- [x] 2.3 `website/README.md` mit Struktur, Befehlen und Ablauf für neue Inhalte/Sprachen; prüfen: dokumentierte Befehle laufen wie beschrieben

## 3. Layout, Sprachen und SEO

- [x] 3.1 Basis-Layout mit `<html lang>`, Titel, Beschreibung, `canonical`, hreflang (12 + `x-default`), Open Graph/Twitter-Card, Kopfzeile mit Logo, Sprachauswahl (reine Links), Fußzeile mit Impressum/Datenschutz/Nutzungsbedingungen; selbst gehostete Schrift (Latein), Systemschrift für ja/ko/zh-Hans; prüfen: Tests für canonical, hreflang-Reziprozität, `x-default`, Fußzeilen-Links und „keine externen Ressourcen“ grün
- [x] 3.2 i18n-Dateien `website/src/i18n/<sprache>.json` (en als Referenz) mit Test auf Schlüsselgleichheit; Build bricht bei fehlender Sprache/Seite ab; prüfen: Test schlägt bei entferntem Schlüssel fehl, sonst grün
- [x] 3.3 Sitemaps je Domain (`sitemap-de.xml`, `sitemap-org.xml` mit `xhtml:link`-Alternativen) und `robots-de.txt`/`robots-org.txt` erzeugen; prüfen: Tests auf gültiges XML, nur eigene Domain, alle Alternativen, Sitemap-Verweis in robots
- [x] 3.4 404-Seiten je Sprache mit `noindex` und Link zur Startseite; prüfen: Seitenmatrix-Test enthält 404 je Sprache

## 4. Startseite und Bilder

- [x] 4.1 Logo/Icon (04A) als SVG/PNG und Favicons/Apple-Touch-Icon für die Website ableiten; prüfen: Dateien in `dist/`, Verweise im Kopf auflösbar
- [x] 4.2 Screenshots im Demo-Modus aus einem Release-Build ohne `ADMOB_BANNER_*` (kein Werbebanner) in allen 12 App-Sprachen aufnehmen (mindestens Übersicht und Diagramm) und unter `website/src/assets/screenshots/<sprache>/` ablegen; prüfen: Sichtkontrolle – kein Banner, Sprache stimmt
- [x] 4.3 Startseite (Nutzen, Funktionen, Datenschutzversprechen, Free/Premium, FAQ, Store-Bereich mit „demnächst verfügbar“ bei leerem Link) in Deutsch und Englisch umsetzen, responsiv, ohne Client-JS, Bilder per `<Image>` mit Alt-Text und Abmessungen; prüfen: Tests für Store-Hinweis bei leerem Link, Alt-Texte vorhanden; Sichtkontrolle in `./do web dev` mobil und Desktop
- [x] 4.4 JSON-LD (`MobileApplication`, `Organization`, `FAQPage` passend zu den sichtbaren FAQ) auf den Startseiten; prüfen: Test parst JSON-LD, keine Bewertungsangaben; Stichprobe im Rich-Results-Test nach Deployment (Aufgabe 8.3)
- [x] 4.5 Open-Graph-Bilder (1200×630) je Sprache; prüfen: `og:image` jeder Startseite verweist auf existierende Datei der richtigen Sprache
- [x] 4.6 Startseitentexte und Metadaten in die übrigen zehn Sprachen übersetzen (Terminologie aus `app/lib/l10n/app_<sprache>.arb`); prüfen: Seitenmatrix-Test und Test „Titel/Beschreibung je Sprache eindeutig und nicht leer“ grün

## 5. Rechtstexte

- [x] 5.1 Datenschutzerklärung Deutsch aus `app/docs/PRIVACY.md` (App-Datenflüsse, Google Mobile Ads/UMP/ATT nur Free, RevenueCat, lokale Speicherung/Löschung) plus Abschnitt Website (IONOS-Server-Logs, keine Cookies, kein Tracking), mit Stand-Datum; in `app/docs/PRIVACY.md` Hinweis ergänzen, dass Änderungen in die Website-Rechtstexte gehören; prüfen: Pflichtbegriff-Test für de grün, inhaltlicher Abgleich mit PRIVACY.md (Tabelle „Datenflüsse“ Zeile für Zeile)
- [x] 5.2 Nutzungsbedingungen Deutsch (Leistung, Free/Premium-Einmalkauf über die Stores, Demo-Modus, Haftung, keine Gewähr für Daten der Drittquellen, anwendbares Recht) und Impressum Deutsch aus `wishspark/legal/impressum.de.md`; prüfen: Seiten unter `/nutzungsbedingungen/` und `/impressum/` im Build, Stand-Datum vorhanden
- [x] 5.3 Rechtstexte in die übrigen elf Sprachen übersetzen, jeweils mit Übersetzungshinweis und Link auf die deutsche Fassung; prüfen: Tests für Pflichtbegriffe je Sprache und Übersetzungshinweis auf allen Nicht-de-Rechtsseiten grün

## 6. Server-Konfiguration und `app-ads.txt`

- [x] 6.1 `.htaccess` (Host-Rewrite `.de` → `de/`, `.org` → `en/` bzw. Sprachpräfix, 301-Matrix inkl. HTTP/`www.`, `/de/` und `/en/` auf `.org`/`.de` korrigieren, `sitemap.xml`/`robots.txt` je Host, `ErrorDocument` je Host/Präfix, Cache-Header, Sicherheits-Header inkl. CSP, MIME für txt; HTTPS-Weiterleitung nur für die kanonischen Hosts ohne `X-Forwarded-Proto: https`) als Teil der Build-Ausgabe; prüfen: Datei in `dist/`, Prüfung erfolgt in 7.1
- [x] 6.2 `app-ads.txt` mit der Publisher-Zeile des AdMob-Kontos der RevenueWatch-App (gegen AdMob-Konto abgleichen, Ausgangspunkt `pub-7706294681173059`); prüfen: Test auf Datei und Zeilenformat grün

## 7. Auslieferung

- [x] 7.1 `./do web deploy local`: test → build → Container `httpd:2.4` (rewrite, headers, `AllowOverride All`) → Smoke-Tests per `curl -H "Host: …"` für die komplette Weiterleitungs-/Statusmatrix der Spec (200, 301-Ziele, 404 je Sprache, `sitemap.xml`/`robots.txt` je Host, `app-ads.txt`, Cache-Header) → Adresse und Stopp-Befehl ausgeben; prüfen: `./do web deploy local` läuft grün, eine absichtlich falsche Regel lässt ihn fehlschlagen
- [x] 7.2 `./do web deploy prod [--dry-run]` mit `website/deploy.env` (Vorlage `deploy.env.example`), Pflichtwert-Prüfung, Schutzprüfung für `DEPLOY_PATH`, test → build → rsync `--delete --chmod=D755,F644`, danach Startseiten beider Domains abfragen; prüfen: ohne `deploy.env` Abbruch mit Hinweis, mit `--dry-run` keine Übertragung (Ausgabe der Änderungen)
- [x] 7.3 `.github/workflows/website-ci.yml` (Pfadfilter `website/**` und Workflow-Datei; `npm ci`, Build, `npm test`); prüfen: Workflow-Lauf auf GitHub grün
- [x] 7.4 Hilfe-Text von `./do` und `website/README.md` um `deploy local`/`deploy prod` ergänzen; prüfen: `./do --help` zeigt alle Web-Befehle

## 8. Livegang und Abnahme

- [x] 8.1 Inhaber legt Subdomains `revenuewatch.smartdeer.de` und `revenuewatch.smartdeer.org` bei IONOS an (Ziel: Ordner `revenuewatch/`) und aktiviert SSL für beide; prüfen: `curl -I https://…` beider Domains liefert ein gültiges Zertifikat
- [x] 8.2 Erstes Deployment mit `./do web deploy prod --dry-run`, dann `./do web deploy prod`; prüfen: Abschlussprüfung des Skripts meldet 200 für beide Startseiten
- [x] 8.3 Live-Abnahme: Weiterleitungsmatrix per `curl` gegen beide Domains, Sitemaps in der Google Search Console einreichen, Rich-Results-Test einer Startseite, Lighthouse (SEO und Barrierefreiheit ≥ 95) mobil; Ergebnisse in `website/README.md` (Abschnitt „Abnahme“) festhalten
- [x] 8.4 Change `app-store-release` nachziehen: in `design.md` „z. B. GitHub Pages“ durch diese Website ersetzen, `PRIVACY_URL`/`TERMS_URL` (`https://revenuewatch.smartdeer.org/privacy/`, `/terms/`) und Entwickler-Website in `app/docs/SETUP.md` eintragen; prüfen: Links in einer App mit diesen Werten öffnen die Seiten

## Workflow follow-up

- Store-Links in `website/src/site.config.ts` eintragen und neu deployen, sobald die App in den Stores ist (Teil von `app-store-release`).
- Change nach Abnahme archivieren.
