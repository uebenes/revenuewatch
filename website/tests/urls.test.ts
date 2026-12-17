import { describe, expect, it } from 'vitest';
import { alternates, canonicalUrl, distFileForUrl, href, LANGUAGES, PAGES } from '../src/lib/urls.ts';

describe('kanonische Adressen', () => {
  it.each([
    ['home', 'de', 'https://revenuewatch.smartdeer.de/'],
    ['privacy', 'de', 'https://revenuewatch.smartdeer.de/datenschutz/'],
    ['terms', 'de', 'https://revenuewatch.smartdeer.de/nutzungsbedingungen/'],
    ['imprint', 'de', 'https://revenuewatch.smartdeer.de/impressum/'],
    ['home', 'en', 'https://revenuewatch.smartdeer.org/'],
    ['privacy', 'en', 'https://revenuewatch.smartdeer.org/privacy/'],
    ['terms', 'en', 'https://revenuewatch.smartdeer.org/terms/'],
    ['home', 'fr', 'https://revenuewatch.smartdeer.org/fr/'],
    ['privacy', 'ja', 'https://revenuewatch.smartdeer.org/ja/privacy/'],
    ['imprint', 'pt-br', 'https://revenuewatch.smartdeer.org/pt-br/imprint/'],
    ['terms', 'zh-hans', 'https://revenuewatch.smartdeer.org/zh-hans/terms/'],
  ] as const)('%s/%s → %s', (page, dir, url) => {
    expect(canonicalUrl(page, dir)).toBe(url);
  });

  it('zwölf Sprachen', () => {
    expect(LANGUAGES.map((l) => l.dir)).toEqual(['de', 'en', 'fr', 'es', 'pt-br', 'it', 'nl', 'pl', 'tr', 'ja', 'ko', 'zh-hans']);
  });

  it('jede kanonische URL zeigt auf die Build-Datei derselben Sprache', () => {
    for (const l of LANGUAGES) {
      for (const p of PAGES) {
        const file = distFileForUrl(canonicalUrl(p, l.dir));
        expect(file?.startsWith(`${l.dir}/`), `${p}/${l.dir}: ${file}`).toBe(true);
        expect(file?.endsWith('index.html')).toBe(true);
      }
    }
  });
});

describe('Links', () => {
  it('gleiche Domain relativ, andere Domain absolut', () => {
    expect(href('privacy', 'fr', 'en')).toBe('/fr/privacy/');
    expect(href('privacy', 'de', 'en')).toBe('https://revenuewatch.smartdeer.de/datenschutz/');
    expect(href('home', 'en', 'de')).toBe('https://revenuewatch.smartdeer.org/');
    expect(href('imprint', 'de', 'de')).toBe('/impressum/');
  });

  it('Dev-Server nutzt Build-Pfade', () => {
    expect(href('privacy', 'de', 'en', true)).toBe('/de/datenschutz/');
    expect(href('home', 'en', 'de', true)).toBe('/en/');
  });
});

describe('hreflang', () => {
  it('alle Sprachen plus x-default auf Englisch', () => {
    const alt = alternates('terms');
    expect(alt).toHaveLength(13);
    expect(alt.at(-1)).toEqual({ hreflang: 'x-default', href: 'https://revenuewatch.smartdeer.org/terms/' });
    expect(alt.find((a) => a.hreflang === 'zh-Hans')?.href).toBe('https://revenuewatch.smartdeer.org/zh-hans/terms/');
  });
});
