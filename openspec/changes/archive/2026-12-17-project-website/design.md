# Design

## Context

- Siehe proposal.md (Why). Anforderungen: `specs/project-website/spec.md`, `specs/website-deployment/spec.md`.
- `website/` ist leer. Das `./do` im Wurzelverzeichnis steuert bisher nur die Flutter-App (`test`, `install`, `run`, `build`).
- Vorbild für Ablauf und Hosting ist `../wishspark`: `./do test|build|deploy local|deploy prod [--dry-run]`, `deploy.env` (nicht eingecheckt) mit `DEPLOY_HOST/USER/PORT/PATH/SSH_KEY`, rsync über SSH auf den IONOS-Webspace (Apache mit `.htaccess`), lokales Abbild per Docker. Sprache nach Domain (`.org` → Englisch). Rechtstexte als Markdown je Sprache (`legal/*.de.md`), Impressum der SmartDeer GmbH.
- Die Website läuft auf demselben IONOS-Webspace wie wishspark in einem eigenen Ordner; beide Subdomains zeigen auf diesen Ordner. Die Subdomains legt der Inhaber an.
- App-Sprachen laut `app/docs/LOCALIZATION.md`: de, en, fr, es, pt_BR, it, nl, pl, tr, ja, ko, zh_Hans (`pt`/`zh` sind nur generierte Kopien).
- Inhalte der Datenschutzerklärung: `app/docs/PRIVACY.md`.
- AdMob-Crawler prüft `app-ads.txt` am Host der Entwickler-Website aus dem Store-Eintrag und geht dabei bis zu einer Subdomain-Ebene (AdMob-Hilfe „Set up an app-ads.txt file“, geprüft am 2026-12-17). `revenuewatch.smartdeer.org` als Entwickler-Website ist also zulässig, wenn die Datei dort liegt.

## Goals / Non-Goals

**Goals:**
- Reine statische Ausgabe ohne PHP, Datenbank und Client-JavaScript; der Webspace liefert nur Dateien und `.htaccess` aus.
- Ein Einstieg für alles: `./do web …` mit demselben Ablauf wie bei wishspark.
- SEO-sauber trotz zwei Domains: keine doppelten Inhalte, eine kanonische Adresse je Sprachfassung.
- Rechtstexte widerspruchsfrei zu `app/docs/PRIVACY.md` und zu den Store-Angaben.

**Non-Goals:**
- Kein CMS, kein Kontaktformular, keine Besucherstatistik, kein Cookie-Banner (nicht nötig, da nichts gesetzt wird).
- Keine Änderung an der App. `PRIVACY_URL`/`TERMS_URL` bleiben einzelne Adressen (die englischen `.org`-Seiten mit Sprachauswahl). Sprachabhängige Links in der App wären eine eigene Change.
- Kein Blog bzw. keine Changelog-Seiten in dieser Change.

## Decisions

### Astro als statischer Generator
Astro im Modus `output: 'static'` erzeugt reines HTML, hat i18n-Routing, Markdown/Content Collections für die Rechtstexte und optimiert Bilder beim Build. Für etwa 12 × 5 Seiten ist ein Generator nötig, weil Kopf- und Fußzeile, hreflang und Sitemap sonst von Hand gepflegt werden müssten.
- Alternative eigenes Python-Script: keine Node-Abhängigkeit, aber Routing, Markdown, Sitemap und Bildverarbeitung müssten selbst gebaut werden.
- Alternative React/Vite wie `smartdeer-landing-page`: SPA mit Client-Rendering, schlechter für SEO und für die Anforderung „ohne JavaScript“.
- Alternative PHP wie wishspark: braucht eine Laufzeit, obwohl nichts dynamisch ist.

### Eine Build-Ausgabe für beide Domains, Aufteilung per `.htaccess`
Astro baut alle Sprachen in eine Struktur `dist/<sprache>/…` (auch `de/` und `en/`). Die `.htaccess` bildet die Domains darauf ab:

```
Host revenuewatch.smartdeer.de   /            -> intern dist/de/
                                 /<andere>/   -> 301 https://revenuewatch.smartdeer.org/<andere>/
Host revenuewatch.smartdeer.org  /            -> intern dist/en/
                                 /<sprache>/  -> intern dist/<sprache>/  (fr, es, pt-br, it, nl, pl, tr, ja, ko, zh-hans)
                                 /de/…        -> 301 https://revenuewatch.smartdeer.de/…
                                 /en/…        -> 301 https://revenuewatch.smartdeer.org/…
HTTP, www.                       -> 301 auf HTTPS ohne www
```

Ein interner Rewrite statt zweier Build-Ausgaben hält das Deployment bei einem Ordner und einem rsync. Die kanonischen URLs (Präfix `de/` und `en/` entfallen) erzeugt ein zentrales Modul, das Links, `canonical`, `hreflang`, Sitemaps und Sprachauswahl gemeinsam nutzen, damit sie nicht auseinanderlaufen.
- Alternative zwei Builds bzw. zwei Ordner: einfachere `.htaccess`, aber doppelte Pflege der Subdomain-Ziele und doppelte Assets.

### Pfade und Slugs
Deutsch mit deutschen Slugs (`/datenschutz/`, `/nutzungsbedingungen/`, `/impressum/`), alle anderen Sprachen mit englischen Slugs (`/privacy/`, `/terms/`, `/imprint/`). Präfixe in Kleinbuchstaben (`pt-br`, `zh-hans`); `hreflang`-Codes `pt-BR`, `zh-Hans`. Lokalisierte Slugs in zehn weiteren Sprachen (u. a. ja, ko, zh) bringen kaum SEO-Nutzen, aber Kodierungsprobleme in URLs.

### Inhalte und Übersetzungen
- UI- und Startseitentexte je Sprache in `website/src/i18n/<sprache>.json` mit Englisch als Referenz für die Schlüssel. Ein Test prüft, dass alle Sprachen dieselben Schlüssel haben (wie `tool/check_arb.dart` in der App).
- Rechtstexte als Markdown in `website/src/content/legal/<seite>/<sprache>.md` mit Frontmatter (`title`, `description`, `updated`). Fehlt eine Datei, bricht der Build ab.
- Deutsch ist die verbindliche Fassung. Alle Rechtstexte entstehen zuerst auf Deutsch aus `app/docs/PRIVACY.md` und dem Impressum aus `wishspark/legal/impressum.de.md`, danach werden sie übersetzt. Die Terminologie folgt den App-Texten in `app/lib/l10n/app_<sprache>.arb` (z. B. Premium, Demo-Modus).
- Store-Links, App-Store-ID und Kontaktadresse stehen zentral in `website/src/site.config.ts`. Ein leerer Store-Link ergibt den Hinweis „demnächst verfügbar“.

### Bilder und Screenshots
- Logo und Icon aus dem App-Icon (04A, `app/lib/core/logo.dart`) als SVG bzw. PNG. Das Open-Graph-Bild (1200×630) gibt es je Sprache, weil der Slogan im Bild steht. Es wird beim Build erzeugt oder einmalig erstellt und eingecheckt.
- App-Screenshots kommen aus dem **Demo-Modus** der App und zeigen **keinen Werbebanner**. Dafür wird ein Release-Build ohne `ADMOB_BANNER_*` aufgenommen (laut `app/docs/SETUP.md` zeigen solche Builds keine Werbung). Debug-Builds zeigen immer Test-Banner und sind deshalb ungeeignet. Je Sprache werden die Screenshots in der jeweiligen App-Sprache aufgenommen, mindestens Übersicht und Diagramm. Für alle anderen Bilder gilt: Astro `<Image>` mit WebP/AVIF, feste Abmessungen und `loading="lazy"` unterhalb des sichtbaren Bereichs.
- Schrift selbst gehostet (z. B. Inter als woff2, Teilmengen für Latein). Für ja, ko und zh-Hans wird die Systemschrift verwendet, weil CJK-Webfonts mehrere MB groß wären.

### SEO-Bausteine
Eine gemeinsame Layout-Komponente setzt `<html lang>`, Titel, Beschreibung, `canonical`, `hreflang` (12 Sprachen + `x-default` → `.org/`), Open Graph und Twitter-Card. JSON-LD (`MobileApplication`, `Organization`, auf der Startseite zusätzlich `FAQPage`, passend zu den sichtbaren FAQ) kommt nur auf die Startseiten. Die Sitemaps erzeugt ein eigener Build-Endpunkt je Domain (`sitemap-de.xml`, `sitemap-org.xml`), weil `@astrojs/sitemap` nur eine Domain kennt. Die `.htaccess` liefert sie je Host als `/sitemap.xml` aus, ebenso `robots.txt` (Varianten `robots-de.txt` und `robots-org.txt`). Die 404-Seiten liegen je Sprache vor und werden über `ErrorDocument` je Host bzw. Präfix gewählt.

### `.htaccess`: Cache und Sicherheit
HTML wird mit `no-cache` ausgeliefert. Gehashte Assets unter `/_astro/` bekommen `max-age=31536000, immutable`. Dazu kommen Sicherheits-Header (`Content-Security-Policy` ohne externe Quellen, `X-Content-Type-Options`, `Referrer-Policy`, `Strict-Transport-Security`) und `AddType`/`AddCharset` für `app-ads.txt` und `robots.txt`.

### `./do web …`
Das bestehende `./do` bekommt einen Zweig `web` mit eigener Funktionsgruppe. Die App-Funktionen bleiben unangetastet.

```
./do web dev                  npm run dev (Astro-Dev-Server)
./do web test                 npm ci falls nötig -> build -> Tests über dist/
./do web build                npm ci falls nötig -> astro build -> website/dist/
./do web deploy local         test -> build -> Docker httpd/php:apache mit .htaccess
                              -> Smoke-Tests per curl -H "Host: …" -> Adresse ausgeben
./do web deploy prod [-n]     website/deploy.env laden -> test -> build
                              -> rsync -az --delete --chmod=D755,F644 dist/ host:path/
                              -> curl beider Startseiten
```

- Node läuft lokal (Version in `website/.nvmrc`, ≥ 22.23.4 wegen Astro 7). Unter WSL wird das Linux-Node verwendet. Weil das Repo unter `/mnt/d` liegt, kann `npm ci` dort langsam sein. Das ist akzeptiert, Docker als Ausweichlösung ist nicht nötig.
- `deploy.env` liegt in `website/` (Vorlage `deploy.env.example`), mit denselben Schlüsseln wie bei wishspark. `DEPLOY_PATH` ist der eigene Ordner, z. B. `revenuewatch`. rsync löscht nur im Zielordner, deshalb gibt es eine Schutzprüfung: `DEPLOY_PATH` darf nicht leer oder `/` sein und nicht dem wishspark-Ordner entsprechen.
- `deploy local` verwendet `httpd:2.4` mit `mod_rewrite` und `mod_headers` und dieselbe `.htaccess`. Die Smoke-Tests prüfen die Weiterleitungsmatrix aus der Spec über den `Host`-Header. Lokal läuft kein TLS: Die HTTPS-Weiterleitung greift nur für die beiden kanonischen Hosts und entfällt, wenn `X-Forwarded-Proto: https` gesetzt ist. Die Smoke-Tests senden diesen Header, außer beim Test der HTTP-Weiterleitung. Andere Hosts wie `localhost` verhalten sich wie `.org`, liefern aber zusätzlich `/de/` und `/en/` direkt aus, damit man lokal im Browser alle Sprachen ansehen kann. Eine Umgebungsvariable im Container scheidet aus, weil `SetEnv` erst nach den `.htaccess`-Rewrites wirkt.

### Tests
Vitest-Tests lesen `website/dist/` (HTML-Parsing mit `node-html-parser`):
- Seitenmatrix: 12 Sprachen × (Start, Datenschutz, Nutzungsbedingungen, Impressum, 404)
- `canonical`, hreflang-Reziprozität, `x-default`, `<html lang>`, Titel und Beschreibung nicht leer und je Sprache eindeutig
- interne Links und Asset-Verweise auflösbar, keine externen Ressourcen in `src`/`href` von `script`, `link` und `img`
- Sitemaps (gültiges XML, nur eigene Domain), `robots.txt`, `app-ads.txt`, JSON-LD parsebar
- Pflichtbegriffe der Datenschutzerklärung je Sprache (Google Mobile Ads, RevenueCat, UMP bzw. ATT) und Übersetzungshinweis auf Nicht-de-Rechtsseiten
- Schlüsselgleichheit der i18n-Dateien

Dazu kommt `html-validate` über alle HTML-Dateien. Die Weiterleitungen werden nicht in Vitest getestet, sondern in `deploy local`, weil sie Apache brauchen.

### CI
`.github/workflows/website-ci.yml` mit Pfadfilter `website/**`: `npm ci`, `npm run build`, `npm test`. Die App-CI bleibt unverändert.

## Risks / Trade-offs

- [IONOS-Apache verhält sich bei `RewriteRule` in `.htaccess` anders als der lokale `httpd` (RewriteBase, `ErrorDocument` mit Host-Bedingungen)] → lokal mit `RewriteBase /` testen. Nach dem ersten echten Deployment prüft `deploy prod` beide Startseiten, und eine manuelle Abnahme der Weiterleitungsmatrix mit `curl` gegen die Live-Domains ist eine eigene Aufgabe.
- [HTTPS/Zertifikate für beide Subdomains sind bei IONOS nicht automatisch aktiv] → vor dem ersten Deployment prüfen bzw. vom Inhaber aktivieren lassen (Aufgabe). Ohne Zertifikat würde die HTTPS-Weiterleitung Fehler erzeugen.
- [Maschinelle Übersetzungen der Rechtstexte sind ungenau] → Deutsch ist verbindlich, Übersetzungen tragen einen Hinweis. Die muttersprachliche Prüfung läuft gemeinsam mit der App-Prüfung in `app-store-release`.
- [Datenschutzerklärung und Store-Angaben laufen auseinander] → `app/docs/PRIVACY.md` bleibt die Quelle, die Website-Tests prüfen Pflichtbegriffe. Ändert sich PRIVACY.md, müssen die Rechtstexte nachgezogen werden (Hinweis in PRIVACY.md).
- [Lange Wege unter WSL (`/mnt/d`) machen `npm ci` und Builds langsam] → `node_modules` wird nur bei geänderter Lock-Datei neu installiert.
- [`app-ads.txt` zeigt auf das falsche Publisher-Konto] → Publisher-ID mit dem AdMob-Konto der RevenueWatch-App abgleichen (Aufgabe). Bis dahin dient der Eintrag aus `smartdeer-landing-page/public/app-ads.txt` als Ausgangspunkt (`pub-7706294681173059`).

## Migration Plan

1. Subdomains bei IONOS anlegen, beide auf den Ordner `revenuewatch/` zeigen lassen, SSL für beide aktivieren (Inhaber).
2. `website/deploy.env` anlegen, `./do web deploy prod --dry-run`, dann `./do web deploy prod`.
3. Weiterleitungsmatrix live mit `curl` prüfen, beide Sitemaps in der Google Search Console einreichen (Domain-Properties für beide Subdomains).
4. In `app-store-release`: `PRIVACY_URL=https://revenuewatch.smartdeer.org/privacy/`, `TERMS_URL=https://revenuewatch.smartdeer.org/terms/`, Entwickler-Website `https://revenuewatch.smartdeer.org` in beiden Stores. Der Hinweis „z. B. GitHub Pages“ im dortigen Design wird ersetzt.

Rollback: Ein erneuter Deploy eines früheren Git-Stands (`git checkout <rev> -- website && ./do web deploy prod`). Es gibt keinen Serverzustand außerhalb der Dateien.

## Open Questions

- Endgültige Store-Links bzw. App-Store-ID: Sie kommen erst mit dem Store-Release in `site.config.ts`. Bis dahin wird „demnächst verfügbar“ angezeigt.
- Ob die Google Search Console für beide Subdomains als eigene Property angelegt wird oder über eine Domain-Property für `smartdeer.de` bzw. `smartdeer.org` läuft. Das ändert nichts an der Website.
