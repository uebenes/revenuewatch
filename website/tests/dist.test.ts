/**
 * Prüfungen über die gebaute Website in dist/ (vorher `npm run build`).
 */
import { describe, expect, it } from 'vitest';
import { parse } from 'node-html-parser';
import { alternates, BINDING_LANGUAGE, buildPath, canonicalUrl, LANGUAGES, LEGAL_PAGES, PAGES, PREFIXED_DIRS, type Page } from '../src/lib/urls.ts';
import { site } from '../src/site.config.ts';
import { dirOf, distFiles, exists, html, htmlFiles, read, resolveRef } from './helpers.ts';

const fileOf = (page: Page, dir: string) => `${buildPath(page, dir).slice(1)}index.html`;
const meta = (file: string, sel: string) => html(file).querySelector(sel)?.getAttribute('content') ?? '';
const contentPages = LANGUAGES.flatMap((l) => PAGES.map((page) => ({ page, dir: l.dir, file: fileOf(page, l.dir) })));

describe('Seitenmatrix', () => {
  it.each(contentPages.map((p) => [p.file]))('%s existiert', (file) => {
    expect(exists(file)).toBe(true);
  });

  it.each(LANGUAGES.map((l) => [l.dir]))('404-Seite für %s mit noindex und Link zur Startseite', (dir) => {
    const file = `${dir}/404/index.html`;
    expect(exists(file)).toBe(true);
    const doc = html(file);
    expect(doc.querySelector('meta[name="robots"]')?.getAttribute('content')).toBe('noindex');
    expect(doc.querySelector('link[rel="canonical"]')).toBeNull();
    const back = doc.querySelector('.not-found a')?.getAttribute('href');
    expect(resolveRef(back!, dir)).toBe(`${dir}/index.html`);
  });

  it('keine unerwarteten HTML-Seiten', () => {
    expect(htmlFiles().length).toBe(LANGUAGES.length * (PAGES.length + 1));
  });
});

describe('Metadaten', () => {
  it.each(contentPages.map((p) => [p.file, p]))('%s', (file, { page, dir }) => {
    const doc = html(file);
    const lang = LANGUAGES.find((l) => l.dir === dir)!;
    expect(doc.querySelector('html')?.getAttribute('lang')).toBe(lang.hreflang);
    expect(doc.querySelector('title')?.text.trim()).not.toBe('');
    expect(meta(file, 'meta[name="description"]').length).toBeGreaterThan(50);
    expect(doc.querySelector('link[rel="canonical"]')?.getAttribute('href')).toBe(canonicalUrl(page, dir));
    expect(meta(file, 'meta[property="og:url"]')).toBe(canonicalUrl(page, dir));
    expect(meta(file, 'meta[property="og:locale"]')).toBe(lang.ogLocale);
    expect(meta(file, 'meta[name="twitter:card"]')).toBe('summary_large_image');
    const alt = doc.querySelectorAll('link[rel="alternate"][hreflang]').map((l) => ({
      hreflang: l.getAttribute('hreflang'),
      href: l.getAttribute('href'),
    }));
    expect(alt).toEqual(alternates(page));
  });

  it('hreflang ist gegenseitig und zeigt auf kanonische Adressen', () => {
    for (const { file, page, dir } of contentPages) {
      const self = canonicalUrl(page, dir);
      for (const a of html(file).querySelectorAll('link[rel="alternate"][hreflang]')) {
        const target = resolveRef(a.getAttribute('href')!, dir);
        expect(target, `${file} → ${a.getAttribute('href')}`).toBeTruthy();
        const back = html(target!).querySelectorAll('link[rel="alternate"]').map((l) => l.getAttribute('href'));
        expect(back, `${target} verweist nicht zurück auf ${self}`).toContain(self);
        expect(html(target!).querySelector('link[rel="canonical"]')?.getAttribute('href')).toBe(a.getAttribute('href'));
      }
    }
  });

  it('Titel und Beschreibungen sind je Sprache eindeutig und übersetzt', () => {
    for (const l of LANGUAGES) {
      const titles = PAGES.map((p) => html(fileOf(p, l.dir)).querySelector('title')!.text);
      expect(new Set(titles).size, `${l.dir}: doppelte Titel`).toBe(PAGES.length);
      if (l.dir === 'en') continue;
      for (const p of PAGES) {
        const file = fileOf(p, l.dir);
        const en = fileOf(p, 'en');
        expect(meta(file, 'meta[name="description"]'), `${file}: Beschreibung nicht übersetzt`).not.toBe(meta(en, 'meta[name="description"]'));
      }
    }
  });

  it.each(LANGUAGES.map((l) => [l.dir]))('Open-Graph-Bild für %s existiert', (dir) => {
    const url = meta(fileOf('home', dir), 'meta[property="og:image"]');
    expect(url).toMatch(new RegExp(`/og/${dir}\\.png$`));
    expect(resolveRef(url, dir)).toBe(`og/${dir}.png`);
  });
});

describe('Links und Ressourcen', () => {
  it('alle internen Verweise sind auflösbar', () => {
    const broken: string[] = [];
    for (const file of htmlFiles()) {
      const dir = dirOf(file);
      const doc = html(file);
      const refs = [
        ...doc.querySelectorAll('a[href]').map((e) => e.getAttribute('href')!),
        ...doc.querySelectorAll('link[href]').map((e) => e.getAttribute('href')!),
        ...doc.querySelectorAll('img[src]').map((e) => e.getAttribute('src')!),
        ...doc.querySelectorAll('img[srcset], source[srcset]').flatMap((e) =>
          e.getAttribute('srcset')!.split(',').map((s) => s.trim().split(/\s+/)[0]!),
        ),
        ...doc.querySelectorAll('meta[property="og:image"], meta[name="twitter:image"]').map((e) => e.getAttribute('content')!),
      ];
      for (const ref of refs) if (resolveRef(ref, dir) === null) broken.push(`${file}: ${ref}`);
    }
    expect(broken).toEqual([]);
  });

  it('keine Ressourcen von Drittanbietern', () => {
    const external: string[] = [];
    for (const file of htmlFiles()) {
      const doc = html(file);
      const refs = [
        ...doc.querySelectorAll('script[src]').map((e) => e.getAttribute('src')!),
        ...doc.querySelectorAll('link[href]:not([rel="alternate"]):not([rel="canonical"])').map((e) => e.getAttribute('href')!),
        ...doc.querySelectorAll('img[src], iframe[src], video[src], audio[src], source[src]').map((e) => e.getAttribute('src')!),
      ];
      for (const ref of refs) if (resolveRef(ref, dirOf(file)) === 'external') external.push(`${file}: ${ref}`);
      expect(doc.querySelectorAll('script:not([type="application/ld+json"])'), `${file}: Client-JavaScript`).toHaveLength(0);
      expect(doc.querySelectorAll('[style]'), `${file}: Inline-Style (CSP)`).toHaveLength(0);
      expect(doc.querySelectorAll('style'), `${file}: <style> (CSP)`).toHaveLength(0);
    }
    for (const css of distFiles().filter((f) => f.endsWith('.css'))) {
      expect(read(css), `${css}: externe URL`).not.toMatch(/url\(\s*['"]?https?:/);
      expect(read(css)).not.toMatch(/@import/);
    }
    expect(external).toEqual([]);
  });

  it('Bilder haben Alternativtext und Abmessungen', () => {
    for (const file of htmlFiles()) {
      for (const img of html(file).querySelectorAll('img')) {
        expect(img.hasAttribute('alt'), `${file}: img ohne alt`).toBe(true);
        expect(img.getAttribute('width') && img.getAttribute('height'), `${file}: img ohne Abmessungen`).toBeTruthy();
      }
    }
  });

  it.each(contentPages.map((p) => [p.file, p.dir]))('Fußzeile von %s verlinkt die Rechtsseiten', (file, dir) => {
    const links = html(file).querySelectorAll('.footer-links a').map((a) => resolveRef(a.getAttribute('href')!, dir));
    expect(links).toEqual(['imprint', 'privacy', 'terms'].map((p) => fileOf(p as Page, dir)));
  });

  it.each(contentPages.map((p) => [p.file, p.page, p.dir]))('Sprachauswahl auf %s führt zur selben Seite', (file, page, dir) => {
    const links = html(file).querySelectorAll('.lang-picker a');
    expect(links).toHaveLength(LANGUAGES.length);
    links.forEach((a, i) => {
      const target = LANGUAGES[i]!;
      expect(resolveRef(a.getAttribute('href')!, dir)).toBe(fileOf(page, target.dir));
      expect(a.getAttribute('hreflang')).toBe(target.hreflang);
    });
  });
});

describe('Startseite', () => {
  it.each(LANGUAGES.map((l) => [l.dir]))('%s: Store-Hinweis bei fehlendem Link', (dir) => {
    const doc = html(fileOf('home', dir));
    for (const [id, url] of [['app-store', site.stores.appStore], ['google-play', site.stores.googlePlay]] as const) {
      const el = doc.querySelectorAll(`[data-store="${id}"]`);
      expect(el.length).toBeGreaterThan(0);
      for (const e of el) {
        if (url) expect(e.getAttribute('href')).toBe(url);
        else {
          expect(e.tagName).toBe('SPAN');
          expect(e.querySelector('small')?.text.trim()).not.toBe('');
        }
      }
    }
  });

  it.each(LANGUAGES.map((l) => [l.dir]))('%s: Screenshots vorhanden', (dir) => {
    const imgs = html(fileOf('home', dir)).querySelectorAll('.phones img');
    expect(imgs.length).toBe(2);
  });

  it.each(LANGUAGES.map((l) => [l.dir]))('%s: strukturierte Daten', (dir) => {
    const doc = html(fileOf('home', dir));
    const data = doc.querySelectorAll('script[type="application/ld+json"]').map((s) => JSON.parse(s.text));
    const app = data.find((d) => d['@type'] === 'MobileApplication');
    expect(app).toBeTruthy();
    expect(app.name).toBe('RevenueWatch');
    expect(app.operatingSystem).toContain('Android');
    expect(app.offers.price).toBe('0');
    expect(app.publisher['@type']).toBe('Organization');
    expect(JSON.stringify(data)).not.toMatch(/aggregateRating|review/i);
    const faq = data.find((d) => d['@type'] === 'FAQPage');
    expect(faq.mainEntity).toHaveLength(doc.querySelectorAll('.faq details').length);
  });
});

describe('Rechtstexte', () => {
  const legal = LANGUAGES.flatMap((l) => LEGAL_PAGES.map((page) => ({ page, dir: l.dir, file: fileOf(page, l.dir) })));

  it.each(legal.map((p) => [p.file, p]))('%s: Stand-Datum und Übersetzungshinweis', (file, { page, dir }) => {
    const doc = html(file);
    expect(doc.querySelector('time[datetime]')?.getAttribute('datetime')).toBe(site.legalUpdated);
    const note = doc.querySelector('.translation-note a');
    if (dir === BINDING_LANGUAGE) expect(note).toBeNull();
    else expect(resolveRef(note!.getAttribute('href')!, dir)).toBe(fileOf(page, BINDING_LANGUAGE));
  });

  it.each(LANGUAGES.map((l) => [l.dir]))('%s: Datenschutzerklärung nennt Werbung, Einwilligung und RevenueCat', (dir) => {
    const text = html(fileOf('privacy', dir)).querySelector('.prose')!.text;
    for (const term of ['Google Mobile Ads', 'UMP', 'App Tracking Transparency', 'RevenueCat', 'IONOS', 'admob.readonly', 'info@smartdeer.org']) {
      expect(text, `${dir}: „${term}“ fehlt`).toContain(term);
    }
  });

  it('Rechtstexte sind übersetzt (nicht identisch mit Englisch)', () => {
    for (const l of LANGUAGES.filter((x) => x.dir !== 'en')) {
      for (const page of LEGAL_PAGES) {
        const a = html(fileOf(page, l.dir)).querySelector('.prose')!.text;
        const b = html(fileOf(page, 'en')).querySelector('.prose')!.text;
        expect(a, `${page}/${l.dir}`).not.toBe(b);
      }
    }
  });

  it('Impressum enthält die Anbieterangaben', () => {
    for (const l of LANGUAGES) {
      const text = html(fileOf('imprint', l.dir)).querySelector('.prose')!.text;
      for (const term of ['SmartDeer GmbH', 'Liesel-Bach-Str. 30', '71034 Böblingen', 'HRB 791233', 'DE363600687']) {
        expect(text, `${l.dir}: ${term}`).toContain(term);
      }
    }
  });
});

describe('Dateien für Crawler und Server', () => {
  it.each([['de'], ['org']] as const)('sitemap-%s.xml', (domain) => {
    const xml = parse(read(`sitemap-${domain}.xml`));
    const urls = xml.querySelectorAll('url');
    const langs = LANGUAGES.filter((l) => l.domain === domain);
    expect(urls).toHaveLength(langs.length * PAGES.length);
    for (const u of urls) {
      const loc = u.querySelector('loc')!.text;
      expect(new URL(loc).origin).toBe(site.domains[domain]);
      const links = u.querySelectorAll('xhtml\\:link');
      expect(links).toHaveLength(LANGUAGES.length + 1);
      expect(links.map((l) => l.getAttribute('href'))).toContain(loc);
    }
  });

  it.each([['de'], ['org']] as const)('robots-%s.txt', (domain) => {
    const txt = read(`robots-${domain}.txt`);
    expect(txt).toMatch(/^User-agent: \*$/m);
    expect(txt).not.toMatch(/^Disallow: \/\s*$/m);
    expect(txt).toContain(`Sitemap: ${site.domains[domain]}/sitemap.xml`);
  });

  it('app-ads.txt', () => {
    const lines = read('app-ads.txt').trim().split('\n');
    expect(lines.length).toBeGreaterThan(0);
    for (const line of lines) expect(line).toMatch(/^[a-z0-9.-]+, [\w-]+, (DIRECT|RESELLER)(, [0-9a-f]+)?$/);
    expect(lines[0]).toMatch(/^google\.com, pub-\d{16}, DIRECT, f08c47fec0942fa0$/);
  });

  it('.htaccess deckt alle Sprachpräfixe ab', () => {
    const conf = read('.htaccess');
    for (const dir of PREFIXED_DIRS) {
      expect(conf).toContain(`ErrorDocument 404 /${dir}/404/index.html`);
    }
    expect(conf).toContain(`^(${PREFIXED_DIRS.join('|')})`);
    expect(conf).toContain('Content-Security-Policy');
  });

  it('Favicons', () => {
    for (const f of ['favicon.svg', 'favicon-32.png', 'apple-touch-icon.png']) expect(exists(f), f).toBe(true);
  });
});
