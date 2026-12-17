# RevenueWatch – Website

Statische Projekt-Website (Astro) mit Startseite, Datenschutzerklärung, Nutzungsbedingungen und
Impressum in den zwölf Sprachen der App. Kein Backend, kein Client-JavaScript, keine Cookies, keine
Ressourcen von Dritten.

| Domain | Inhalt |
|---|---|
| `https://revenuewatch.smartdeer.de/` | Deutsch (kanonisch), Slugs `datenschutz/`, `nutzungsbedingungen/`, `impressum/` |
| `https://revenuewatch.smartdeer.org/` | Englisch ohne Präfix (`x-default`), Slugs `privacy/`, `terms/`, `imprint/` |
| `https://revenuewatch.smartdeer.org/<sprache>/` | `fr`, `es`, `pt-br`, `it`, `nl`, `pl`, `tr`, `ja`, `ko`, `zh-hans` |

Beide Subdomains zeigen bei IONOS auf denselben Ordner `revenuewatch/`. Die `.htaccess` aus dem Build
ordnet Host und Pfad den Sprachordnern zu und leitet falsche Kombinationen per 301 um (`/de/…` auf
`.org` → `.de`, `/en/…` → ohne Präfix, Sprachpräfixe auf `.de` → `.org`, HTTP → HTTPS, `www.` → ohne).

## Befehle

Alle Befehle laufen über das `do`-Skript im Repo-Wurzelverzeichnis. Voraussetzung ist Node ≥ 22.23.4
(Vorgabe von Astro 7). `npm ci` läuft automatisch, wenn `node_modules` fehlt oder älter ist als
`package-lock.json`.

| Befehl | Wirkung |
|---|---|
| `./do web dev` | Entwicklungsserver mit Neuladen. Sprachen unter `/de/`, `/en/`, `/fr/` … (Build-Pfade, ohne Domain-Zuordnung) |
| `./do web build` | baut nach `website/dist/` (inkl. `.htaccess`, Sitemaps, `robots`, `app-ads.txt`) |
| `./do web test` | baut und prüft: Unit-Tests, Ausgabe-Tests über `dist/`, `html-validate` |
| `./do web deploy local` | test + build, startet Apache (`httpd:2.4`) in Docker unter `http://localhost:8090` (`RW_WEB_PORT`) und prüft die komplette Weiterleitungs-/Statusmatrix beider Domains (`scripts/smoke.mjs`) |
| `./do web deploy prod --dry-run` | test + build, zeigt per `rsync --dry-run`, was übertragen bzw. gelöscht würde |
| `./do web deploy prod` | test + build, überträgt `dist/` per rsync/SSH (`--delete`) und ruft danach beide Startseiten ab |

Im lokalen Container antwortet `localhost` wie `.org` und liefert zusätzlich `/de/` und `/en/` aus.
Bestimmte Domains lassen sich per Host-Header prüfen:

```bash
curl -I -H 'Host: revenuewatch.smartdeer.de' -H 'X-Forwarded-Proto: https' http://localhost:8090/datenschutz/
```

`X-Forwarded-Proto: https` ersetzt dabei TLS; ohne den Header leitet der Container wie live auf HTTPS um.

### Deployment-Zugang

```bash
cp website/deploy.env.example website/deploy.env   # dann Werte eintragen
```

`deploy.env` ist in `.gitignore` und darf nie eingecheckt werden. Pflichtwerte: `DEPLOY_HOST`,
`DEPLOY_USER`, `DEPLOY_PATH` (`revenuewatch`, relativ zum SSH-Startverzeichnis). Optional:
`DEPLOY_PORT`, `DEPLOY_SSH_KEY`. Ohne Schlüssel fragt SSH nach dem Passwort. Das Skript verweigert leere
oder gefährliche Ziele (`/`, `.`, `..`, `~`, Pfade mit `..`, fremde Projektordner), weil `rsync --delete`
den Zielordner exakt auf `dist/` abgleicht.

## Struktur

```
website/
  astro.config.mjs          statische Ausgabe, trailingSlash: always, .htaccess-Integration
  src/site.config.ts        Domains, Herausgeber, Store-Links, app-ads.txt, Stand der Rechtstexte
  src/lib/urls.ts           Sprachliste, Slugs, kanonische URLs, hreflang-Alternativen (einzige Quelle)
  src/lib/htaccess.ts       erzeugt dist/.htaccess (Rewrites, 301-Matrix, ErrorDocument, Header, CSP)
  src/lib/seo-files.ts      Sitemaps, robots.txt, app-ads.txt
  src/lib/jsonld.ts         JSON-LD (MobileApplication, Organization, FAQPage)
  src/i18n/<sprache>.json   alle Texte der Startseite, Navigation, Fußzeile, 404 (en = Referenz)
  src/content/legal/<seite>/<sprache>.md
                            Rechtstexte (privacy, terms, imprint); de ist verbindlich
  src/assets/icon.svg       App-Icon (Quelle für Favicons und OG-Bilder)
  src/assets/screenshots/<sprache>/{overview,chart}.png
                            App-Screenshots (Demo-Modus, ohne Werbebanner)
  src/pages/                Routen: [lang]/[...slug] (Start + Rechtstexte), [lang]/404, Sitemaps, robots
  public/                   Favicons und og/<sprache>.png (von scripts/make-images.mjs erzeugt, eingecheckt)
  scripts/make-images.mjs   erzeugt Favicons und Open-Graph-Bilder
  scripts/hardbreaks.py     setzt harte Zeilenumbrüche in mehrzeiligen Markdown-Absätzen (Adressblöcke)
  scripts/smoke.mjs         prüft einen laufenden Apache (--local <url> oder --live)
  tests/                    Vitest: URL-Matrix, i18n-Vollständigkeit, Ausgabe in dist/
  docker/Dockerfile         Apache wie bei IONOS (rewrite, headers, AllowOverride All)
```

Jede Sprache wird nach `dist/<sprache>/…` gebaut; `dist/de/` enthält die deutschen Slugs, `dist/en/`
die englischen. Erst die `.htaccess` bildet die Domains darauf ab.

## Inhalte ändern

**Texte der Startseite:** in allen zwölf `src/i18n/<sprache>.json` ändern. Die Schlüsselstruktur muss
überall gleich sein (Test `i18n`, der Build bricht sonst ab). Danach `npm run images` in `website/`, falls
sich `home.title` geändert hat (der Titel steht im Open-Graph-Bild), und die Bilder unter `public/og/`
mit einchecken.

**Rechtstexte:**

1. Zuerst `src/content/legal/<seite>/de.md` ändern (verbindliche Fassung), dann alle Übersetzungen.
   Fachbegriffe der App-Oberfläche (z. B. „Alle lokalen Daten löschen“, „Werbe-Datenschutzoptionen“)
   aus `app/lib/l10n/app_<sprache>.arb` übernehmen.
2. Frontmatter-Werte `title` und `description` in Anführungszeichen (Doppelpunkte im Text).
3. `python3 scripts/hardbreaks.py src/content/legal/*/*.md` ausführen (mehrzeilige Absätze wie
   Adressen behalten so ihre Zeilenumbrüche; das Skript ist idempotent).
4. `legalUpdated` in `src/site.config.ts` auf das neue Datum setzen.
5. `./do web test`. Die Tests prüfen u. a. Pflichtbegriffe der Datenschutzerklärung je Sprache,
   Impressumsangaben, Übersetzungshinweis und Link auf die deutsche Fassung.

Datenflüsse der App sind in `app/docs/PRIVACY.md` beschrieben; Änderungen dort gehören immer auch in
die Datenschutzerklärung hier.

**Store-Links:** sobald die App in den Stores ist, `stores.appStore`/`stores.googlePlay` in
`src/site.config.ts` eintragen. Leere Links erscheinen als „demnächst verfügbar“.

**Screenshots:** im Android-Emulator mit einem Release-Build **ohne** `ADMOB_BANNER_*` (kein
Werbebanner) im Demo-Modus aufnehmen, je Sprache Übersicht und AdMob-Diagramm, als
`src/assets/screenshots/<sprache>/overview.png` und `chart.png` (Breite 720 px genügt; Astro erzeugt
die WebP-Varianten). Danach `npm run images` (die OG-Bilder enthalten den Übersichts-Screenshot).

## Neue Sprache

1. Sprache in `LANGUAGES` in `src/lib/urls.ts` ergänzen (`dir`, `hreflang`, Name in der eigenen
   Sprache, `ogLocale`, `domain: 'org'`, `root: false`). Für Schriften ohne Wortabstände (wie ja,
   zh-hans) zusätzlich die CJK-Liste in `src/layouts/Base.astro` und die Regeln in
   `src/styles/global.css` prüfen.
2. `src/i18n/<dir>.json` als Übersetzung von `en.json` anlegen.
3. `src/content/legal/{privacy,terms,imprint}/<dir>.md` anlegen; in `terms` auf `/<dir>/privacy/` verlinken.
4. Screenshots nach `src/assets/screenshots/<dir>/`, die Sprache in `LANGS` von
   `scripts/make-images.mjs` aufnehmen, `npm run images`.
5. `./do web test`. Die Tests leiten die erwartete Seitenmatrix, hreflang und Sitemaps aus
   `LANGUAGES` ab; die `.htaccess` übernimmt das neue Präfix automatisch.

## Abnahme

Lokal (`./do web deploy local`, 17.12.2026): 355 Tests und `html-validate` grün; Smoke-Test 85/85
(200 für alle 48 Seiten, 301-Matrix inkl. HTTP/`www.`, 404 je Sprache mit passender Sprache und
`noindex`, `sitemap.xml`/`robots.txt` je Host, `app-ads.txt` als `text/plain`, Sicherheits- und
Cache-Header).

Live (nach dem ersten Deployment ergänzen):

- [ ] `node scripts/smoke.mjs --live` grün (prüft zusätzlich HSTS)
- [ ] Zertifikate beider Subdomains gültig
- [ ] Sitemaps in der Google Search Console eingereicht (`.de` und `.org` als eigene Properties)
- [ ] Rich-Results-Test einer Startseite (`MobileApplication`, `FAQPage`) ohne Fehler
- [ ] Lighthouse mobil: SEO und Barrierefreiheit ≥ 95
