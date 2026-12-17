#!/usr/bin/env node
/**
 * Smoke-Test gegen einen laufenden Apache mit der gebauten Seite.
 *
 *   node scripts/smoke.mjs --local http://localhost:8090   Docker-Container (./do web deploy local)
 *   node scripts/smoke.mjs --live                          echte Domains (nach ./do web deploy prod)
 *
 * Lokal gehen alle Anfragen an die angegebene Adresse; der Host-Header wählt die
 * Domain, und "X-Forwarded-Proto: https" ersetzt TLS (wie in .htaccess vorgesehen).
 * Geprüft werden Statuscodes, Weiterleitungsziele, 404-Seiten je Sprache,
 * sitemap.xml/robots.txt je Domain, app-ads.txt und die Sicherheits-/Cache-Header.
 */
import http from 'node:http';
import https from 'node:https';
import { canonicalPath, LANGUAGES, LEGAL_PAGES, origin, PAGES } from '../src/lib/urls.ts';
import { site } from '../src/site.config.ts';

const args = process.argv.slice(2);
const mode = args[0];
if (!['--local', '--live'].includes(mode) || (mode === '--local' && !args[1])) {
  console.error('Aufruf: node scripts/smoke.mjs --local <url> | --live');
  process.exit(2);
}
const LIVE = mode === '--live';
const target = LIVE ? null : new URL(args[1]);

const DE = new URL(site.domains.de).host;
const ORG = new URL(site.domains.org).host;

/** Eine Anfrage ohne Weiterleitungen zu folgen. */
function request(host, path, { https: secure = true, method = 'GET' } = {}) {
  return new Promise((resolve, reject) => {
    const headers = { 'User-Agent': 'revenuewatch-smoke' };
    let lib, opts;
    if (LIVE) {
      lib = secure ? https : http;
      opts = { host, path, method, headers };
    } else {
      lib = target.protocol === 'https:' ? https : http;
      headers.Host = host;
      if (secure) headers['X-Forwarded-Proto'] = 'https';
      opts = { host: target.hostname, port: target.port, path, method, headers };
    }
    const req = lib.request(opts, (res) => {
      const chunks = [];
      res.on('data', (c) => chunks.push(c));
      res.on('end', () => resolve({ status: res.statusCode, headers: res.headers, body: Buffer.concat(chunks).toString('utf8') }));
    });
    req.setTimeout(20000, () => req.destroy(new Error('Zeitüberschreitung')));
    req.on('error', reject);
    req.end();
  });
}

let failed = 0;
let passed = 0;
async function check(name, fn) {
  try {
    await fn();
    passed++;
  } catch (e) {
    failed++;
    console.log(`  \x1b[1;31m✖\x1b[0m ${name}: ${e.message}`);
  }
}
function expect(cond, msg) {
  if (!cond) throw new Error(msg);
}

const hostOf = (dir) => new URL(origin(dir)).host;
const langOf = (html) => html.match(/<html[^>]*\slang="([^"]+)"/)?.[1];

async function expectOk(host, path, lang) {
  const r = await request(host, path);
  expect(r.status === 200, `Status ${r.status} statt 200`);
  expect(/text\/html/.test(r.headers['content-type'] ?? ''), `Content-Type ${r.headers['content-type']}`);
  if (lang) expect(langOf(r.body) === lang, `lang="${langOf(r.body)}" statt "${lang}"`);
  return r;
}

async function expectRedirect(host, path, location, opts) {
  const r = await request(host, path, opts);
  expect(r.status === 301, `Status ${r.status} statt 301`);
  expect(r.headers.location === location, `Location ${r.headers.location} statt ${location}`);
}

// 1. Alle Seiten aller Sprachen antworten auf ihrer kanonischen Adresse.
for (const l of LANGUAGES) {
  for (const page of PAGES) {
    const path = canonicalPath(page, l.dir);
    await check(`200 ${hostOf(l.dir)}${path}`, () => expectOk(hostOf(l.dir), path, l.hreflang));
  }
}

// 2. Weiterleitungen auf die kanonische Domain/Adresse.
const redirects = [
  [DE, '/fr/privacy/', `https://${ORG}/fr/privacy/`],
  [DE, '/ja/', `https://${ORG}/ja/`],
  [DE, '/en/', `https://${ORG}/`],
  [DE, '/en/terms/', `https://${ORG}/terms/`],
  [DE, '/de/datenschutz/', `https://${DE}/datenschutz/`],
  [DE, '/de/', `https://${DE}/`],
  [ORG, '/de/datenschutz/', `https://${DE}/datenschutz/`],
  [ORG, '/de/', `https://${DE}/`],
  [ORG, '/en/terms/', `https://${ORG}/terms/`],
  [ORG, '/en/', `https://${ORG}/`],
  [ORG, '/privacy', `https://${ORG}/privacy/`],
  [ORG, '/fr/privacy', `https://${ORG}/fr/privacy/`],
  [DE, '/impressum', `https://${DE}/impressum/`],
];
for (const [host, path, loc] of redirects) {
  await check(`301 ${host}${path} → ${loc}`, () => expectRedirect(host, path, loc));
}
for (const host of [DE, ORG]) {
  await check(`301 http://${host}/ → https`, () => expectRedirect(host, '/', `https://${host}/`, { https: false }));
}
if (!LIVE) {
  // www-Subdomains haben live ggf. kein DNS/Zertifikat; die Regel selbst wird lokal geprüft.
  for (const host of [DE, ORG]) {
    await check(`301 www.${host}/x → https://${host}/x`, () =>
      expectRedirect(`www.${host}`, '/impressum/', `https://${host}/impressum/`),
    );
  }
}

// 3. Unbekannte Adressen liefern 404 mit der Seite der passenden Sprache.
const notFound = [
  [DE, '/gibt-es-nicht/', 'de'],
  [ORG, '/does-not-exist/', 'en'],
  ...LANGUAGES.filter((l) => !l.root).map((l) => [ORG, `/${l.dir}/does-not-exist/`, l.hreflang]),
];
for (const [host, path, lang] of notFound) {
  await check(`404 ${host}${path} (${lang})`, async () => {
    const r = await request(host, path);
    expect(r.status === 404, `Status ${r.status} statt 404`);
    expect(langOf(r.body) === lang, `lang="${langOf(r.body)}" statt "${lang}"`);
    expect(/noindex/.test(r.body), 'noindex fehlt');
  });
}

// 4. sitemap.xml, robots.txt, app-ads.txt
for (const [domain, host] of [['de', DE], ['org', ORG]]) {
  const other = domain === 'de' ? ORG : DE;
  await check(`sitemap.xml ${host}`, async () => {
    const r = await request(host, '/sitemap.xml');
    expect(r.status === 200, `Status ${r.status}`);
    expect(/xml/.test(r.headers['content-type'] ?? ''), `Content-Type ${r.headers['content-type']}`);
    expect(r.body.includes(`<loc>https://${host}/</loc>`), 'eigene Startseite fehlt');
    expect(!r.body.includes(`<loc>https://${other}/`), 'enthält Adressen der anderen Domain als <loc>');
  });
  await check(`robots.txt ${host}`, async () => {
    const r = await request(host, '/robots.txt');
    expect(r.status === 200, `Status ${r.status}`);
    expect(/text\/plain/.test(r.headers['content-type'] ?? ''), `Content-Type ${r.headers['content-type']}`);
    expect(r.body.includes(`Sitemap: https://${host}/sitemap.xml`), 'Sitemap-Zeile fehlt');
  });
  await check(`app-ads.txt ${host}`, async () => {
    const r = await request(host, '/app-ads.txt');
    expect(r.status === 200, `Status ${r.status}`);
    expect(/text\/plain/.test(r.headers['content-type'] ?? ''), `Content-Type ${r.headers['content-type']}`);
    for (const line of site.appAds) expect(r.body.includes(line), `Zeile fehlt: ${line}`);
  });
}

// 5. Sicherheits- und Cache-Header
await check('Header der HTML-Seiten', async () => {
  const r = await request(ORG, '/');
  const h = r.headers;
  expect(/script-src 'none'/.test(h['content-security-policy'] ?? ''), 'CSP fehlt');
  expect(h['x-content-type-options'] === 'nosniff', 'X-Content-Type-Options fehlt');
  expect(h['x-frame-options'] === 'DENY', 'X-Frame-Options fehlt');
  expect(!!h['referrer-policy'], 'Referrer-Policy fehlt');
  expect(/no-cache/.test(h['cache-control'] ?? ''), `Cache-Control ${h['cache-control']}`);
  if (LIVE) expect(/max-age=\d+/.test(h['strict-transport-security'] ?? ''), 'HSTS fehlt');
});
await check('Cache-Header der Assets', async () => {
  const home = await request(ORG, '/');
  const asset = home.body.match(/(?:href|src)="(\/_astro\/[^"]+)"/)?.[1];
  expect(asset, 'kein /_astro/-Asset auf der Startseite gefunden');
  const r = await request(ORG, asset);
  expect(r.status === 200, `Status ${r.status} für ${asset}`);
  expect(/immutable/.test(r.headers['cache-control'] ?? ''), `Cache-Control ${r.headers['cache-control']}`);
});

const where = LIVE ? 'live' : target.origin;
if (failed) {
  console.log(`\x1b[1;31m✖ Smoke-Test (${where}): ${failed} fehlgeschlagen, ${passed} bestanden\x1b[0m`);
  process.exit(1);
}
console.log(`\x1b[1;32m✔ Smoke-Test (${where}): ${passed} Prüfungen bestanden\x1b[0m`);
