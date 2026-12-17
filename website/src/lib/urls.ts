/**
 * Sprachen, Seiten und kanonische Adressen. Alle Links, canonical, hreflang,
 * Sitemaps, Sprachauswahl und .htaccess beziehen ihre Adressen von hier.
 *
 * Build-Ausgabe: dist/<dir>/<slug>/index.html für jede Sprache.
 * Kanonisch:     de  → https://revenuewatch.smartdeer.de/<slug>/
 *                en  → https://revenuewatch.smartdeer.org/<slug>/
 *                sonst https://revenuewatch.smartdeer.org/<dir>/<slug>/
 */
import { site } from '../site.config.ts';

export type Domain = keyof typeof site.domains;

export interface Language {
  /** Verzeichnis in dist/ und URL-Präfix auf .org (außer en). */
  dir: string;
  /** Wert für hreflang und <html lang>. */
  hreflang: string;
  /** Name der Sprache in ihrer eigenen Sprache. */
  name: string;
  /** og:locale */
  ogLocale: string;
  domain: Domain;
  /** true: Sprache liegt ohne Präfix im Wurzelverzeichnis ihrer Domain. */
  root: boolean;
}

export const LANGUAGES: readonly Language[] = [
  { dir: 'de', hreflang: 'de', name: 'Deutsch', ogLocale: 'de_DE', domain: 'de', root: true },
  { dir: 'en', hreflang: 'en', name: 'English', ogLocale: 'en_US', domain: 'org', root: true },
  { dir: 'fr', hreflang: 'fr', name: 'Français', ogLocale: 'fr_FR', domain: 'org', root: false },
  { dir: 'es', hreflang: 'es', name: 'Español', ogLocale: 'es_ES', domain: 'org', root: false },
  { dir: 'pt-br', hreflang: 'pt-BR', name: 'Português (Brasil)', ogLocale: 'pt_BR', domain: 'org', root: false },
  { dir: 'it', hreflang: 'it', name: 'Italiano', ogLocale: 'it_IT', domain: 'org', root: false },
  { dir: 'nl', hreflang: 'nl', name: 'Nederlands', ogLocale: 'nl_NL', domain: 'org', root: false },
  { dir: 'pl', hreflang: 'pl', name: 'Polski', ogLocale: 'pl_PL', domain: 'org', root: false },
  { dir: 'tr', hreflang: 'tr', name: 'Türkçe', ogLocale: 'tr_TR', domain: 'org', root: false },
  { dir: 'ja', hreflang: 'ja', name: '日本語', ogLocale: 'ja_JP', domain: 'org', root: false },
  { dir: 'ko', hreflang: 'ko', name: '한국어', ogLocale: 'ko_KR', domain: 'org', root: false },
  { dir: 'zh-hans', hreflang: 'zh-Hans', name: '简体中文', ogLocale: 'zh_CN', domain: 'org', root: false },
];

export const DEFAULT_LANGUAGE = 'en';
export const BINDING_LANGUAGE = 'de';

/** Sprachen mit Präfix auf .org (für .htaccess-Regeln). */
export const PREFIXED_DIRS = LANGUAGES.filter((l) => !l.root).map((l) => l.dir);

export const PAGES = ['home', 'privacy', 'terms', 'imprint'] as const;
export type Page = (typeof PAGES)[number];
export const LEGAL_PAGES = ['privacy', 'terms', 'imprint'] as const satisfies readonly Page[];
export type LegalPage = (typeof LEGAL_PAGES)[number];

const GERMAN_SLUGS: Record<Page, string> = {
  home: '',
  privacy: 'datenschutz',
  terms: 'nutzungsbedingungen',
  imprint: 'impressum',
};
const SLUGS: Record<Page, string> = { home: '', privacy: 'privacy', terms: 'terms', imprint: 'imprint' };

export function language(dir: string): Language {
  const lang = LANGUAGES.find((l) => l.dir === dir);
  if (!lang) throw new Error(`Unbekannte Sprache: ${dir}`);
  return lang;
}

export function slug(page: Page, dir: string): string {
  return (dir === 'de' ? GERMAN_SLUGS : SLUGS)[page];
}

/** Pfad auf der kanonischen Domain, immer mit / am Anfang und Ende. */
export function canonicalPath(page: Page, dir: string): string {
  const lang = language(dir);
  const parts = [lang.root ? '' : lang.dir, slug(page, dir)].filter(Boolean);
  return parts.length ? `/${parts.join('/')}/` : '/';
}

export function origin(dir: string): string {
  return site.domains[language(dir).domain];
}

export function canonicalUrl(page: Page, dir: string): string {
  return origin(dir) + canonicalPath(page, dir);
}

/** Pfad der Seite innerhalb von dist/ bzw. im Astro-Dev-Server. */
export function buildPath(page: Page, dir: string): string {
  const s = slug(page, dir);
  return s ? `/${dir}/${s}/` : `/${dir}/`;
}

/**
 * Link-Ziel für eine Seite, aufgerufen von einer Seite der Sprache `fromDir`.
 * Gleiche Domain → Pfad, andere Domain → absolute URL. Im Dev-Server gibt es
 * keine Domains, dort zeigen alle Links auf die Build-Pfade.
 */
export function href(page: Page, dir: string, fromDir: string, dev = false): string {
  if (dev) return buildPath(page, dir);
  return language(dir).domain === language(fromDir).domain ? canonicalPath(page, dir) : canonicalUrl(page, dir);
}

export interface Alternate {
  hreflang: string;
  href: string;
}

/** hreflang-Verweise einer Seite: alle Sprachen plus x-default (Englisch). */
export function alternates(page: Page): Alternate[] {
  return [
    ...LANGUAGES.map((l) => ({ hreflang: l.hreflang, href: canonicalUrl(page, l.dir) })),
    { hreflang: 'x-default', href: canonicalUrl(page, DEFAULT_LANGUAGE) },
  ];
}

/**
 * Bildet eine kanonische URL auf die Datei in dist/ ab (für Tests und Prüfungen).
 * Gibt null zurück, wenn die URL zu keiner der Domains gehört.
 */
export function distFileForUrl(url: string): string | null {
  const u = new URL(url);
  const domain = (Object.keys(site.domains) as Domain[]).find((d) => new URL(site.domains[d]).host === u.host);
  if (!domain) return null;
  return distFileForPath(u.pathname, domain);
}

export function distFileForPath(pathname: string, domain: Domain): string {
  const segments = pathname.split('/').filter(Boolean);
  let rel: string[];
  if (domain === 'de') rel = ['de', ...segments];
  else if (segments.length && PREFIXED_DIRS.includes(segments[0]!)) rel = segments;
  else rel = ['en', ...segments];
  const last = rel[rel.length - 1] ?? '';
  return /\.[a-z0-9]+$/i.test(last) ? rel.join('/') : [...rel, 'index.html'].join('/');
}
