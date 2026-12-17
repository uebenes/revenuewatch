# Proposal

## Why

RevenueWatch braucht vor dem Store-Release eine öffentliche Website: Die Change `app-store-release` verlangt Datenschutzerklärung und Nutzungsbedingungen unter einer HTTPS-Adresse (App, Store-Einträge, Google-Consent-Screen), AdMob prüft `app-ads.txt` unter der Entwickler-Website des Store-Eintrags, und die App soll über Suchmaschinen in allen App-Sprachen auffindbar sein. Bisher gibt es dafür nur ein leeres Verzeichnis `website/`.

## What Changes

- Statische, mehrsprachige Website unter `website/` (Astro, Ausgabe reines HTML ohne Client-JavaScript) in allen zwölf App-Sprachen: Startseite (Produktvorstellung, Funktionen, FAQ, Store-Links), Datenschutzerklärung, Nutzungsbedingungen, Impressum, 404-Seite.
- Domainaufteilung: Deutsch kanonisch auf `revenuewatch.smartdeer.de`, Englisch (x-default) und die übrigen zehn Sprachen auf `revenuewatch.smartdeer.org`; falsche Kombinationen leiten per 301 auf die kanonische Adresse um (`.htaccess`).
- SEO: `canonical`, gegenseitige `hreflang`-Verweise, Sitemap mit Sprachalternativen, `robots.txt`, Open Graph/Twitter-Cards, strukturierte Daten (`MobileApplication`, `Organization`), sprechende Titel und Beschreibungen je Sprache.
- Rechtstexte: Datenschutzerklärung beschreibt die tatsächlichen Datenflüsse aus `app/docs/PRIVACY.md` (kein Backend, Finanzdaten bleiben auf dem Gerät, Google Mobile Ads/UMP/ATT nur in der Free-Version, RevenueCat für den Premium-Kauf) sowie die Website selbst (keine Cookies, kein Tracking, nur Server-Logs des Hosters). Deutsche Fassung ist verbindlich.
- `app-ads.txt` für AdMob unter `revenuewatch.smartdeer.org`.
- Das bestehende `./do` wird um `./do web …` erweitert: `dev`, `test`, `build`, `deploy local` (Docker-Apache mit `.htaccess`), `deploy prod [--dry-run]` (rsync/SSH auf den IONOS-Webspace, eigener Ordner, wie bei wishspark).
- Tests über die gebaute Seite (Seitenvollständigkeit je Sprache, hreflang/canonical, Sitemap, HTML-Validität, interne Links) und über die Weiterleitungen im lokalen Container; GitHub-Workflow für die Website.

## Capabilities

### New Capabilities
- `project-website`: Öffentliche, mehrsprachige Produkt-Website von RevenueWatch – Seiten und Inhalte, Sprach- und Domainaufteilung, Rechtstexte, Suchmaschinenoptimierung und `app-ads.txt`.
- `website-deployment`: Bauen, Testen und Ausliefern der Website über `./do web …` – lokale Vorschau, Prüfungen vor jeder Auslieferung und Übertragung auf den Webspace.

### Modified Capabilities
<!-- keine: Die App-Specs bleiben unverändert; die URLs gehen wie vorgesehen über PRIVACY_URL/TERMS_URL in den Build. -->

## Impact

- Neu: `website/` (Astro-Projekt, Inhalte, Tests), `website/deploy.env.example`, `.github/workflows/website-ci.yml`.
- Geändert: `./do` (neuer Befehl `web`, App-Befehle unverändert), `.gitignore` (`website/node_modules`, `website/dist`, `website/deploy.env`).
- Abhängigkeiten: Node.js (≥ 22.23.4, Vorgabe von Astro 7) und npm für den Build, Docker für `deploy local`, rsync/SSH für `deploy prod`.
- Externe Systeme: IONOS-Webspace (eigener Ordner, Subdomains `revenuewatch.smartdeer.de` und `revenuewatch.smartdeer.org` legt der Inhaber an), AdMob (`app-ads.txt`).
- Bezug zu `app-store-release`: Aufgabe 2.1 nutzt diese Website statt GitHub Pages; `PRIVACY_URL`/`TERMS_URL` und die Entwickler-Website der Store-Einträge zeigen auf `revenuewatch.smartdeer.org`.
