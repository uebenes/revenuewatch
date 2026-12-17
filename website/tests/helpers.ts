import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parse, type HTMLElement } from 'node-html-parser';
import { distFileForPath, distFileForUrl, language, type Domain } from '../src/lib/urls.ts';
import { site } from '../src/site.config.ts';

export const DIST = fileURLToPath(new URL('../dist/', import.meta.url));

if (!existsSync(join(DIST, 'en', 'index.html'))) {
  throw new Error('dist/ fehlt – vor den Tests bauen (./do web test bzw. npm run build)');
}

export function distFiles(dir = DIST): string[] {
  return readdirSync(dir).flatMap((name) => {
    const full = join(dir, name);
    return statSync(full).isDirectory() ? distFiles(full) : [relative(DIST, full).split('\\').join('/')];
  });
}

export const htmlFiles = () => distFiles().filter((f) => f.endsWith('.html'));

const cache = new Map<string, HTMLElement>();
export function html(file: string): HTMLElement {
  let doc = cache.get(file);
  if (!doc) {
    doc = parse(readFileSync(join(DIST, file), 'utf8'));
    cache.set(file, doc);
  }
  return doc;
}

export const read = (file: string) => readFileSync(join(DIST, file), 'utf8');
export const exists = (file: string) => existsSync(join(DIST, file));

/** Sprachverzeichnis einer HTML-Datei (de/…, fr/…). */
export const dirOf = (file: string) => file.split('/')[0]!;

const OWN_HOSTS = Object.values(site.domains).map((d) => new URL(d).host);

/**
 * Löst einen Verweis von einer Seite der Sprache `dir` in eine Datei in dist/ auf.
 * Gibt `external` für fremde Adressen zurück, null für nicht auflösbare.
 */
export function resolveRef(ref: string, dir: string): string | 'external' | null {
  if (/^(mailto:|tel:|data:)/.test(ref)) return 'external';
  if (/^https?:\/\//.test(ref)) {
    const u = new URL(ref);
    if (!OWN_HOSTS.includes(u.host)) return 'external';
    return resolvePath(u.pathname, (Object.keys(site.domains) as Domain[]).find((d) => new URL(site.domains[d]).host === u.host)!, ref);
  }
  if (ref.startsWith('#')) return 'external';
  if (!ref.startsWith('/')) return null;
  return resolvePath(ref.split('#')[0]!.split('?')[0]!, language(dir).domain, ref);
}

function resolvePath(pathname: string, domain: Domain, original: string): string | null {
  // Dateien im Wurzelverzeichnis (Assets, app-ads.txt) liefert der Server direkt aus.
  const root = pathname.replace(/^\//, '');
  if (root && exists(root) && !statSync(join(DIST, root)).isDirectory()) return root;
  const file = original.startsWith('http') ? distFileForUrl(original.split('#')[0]!) : distFileForPath(pathname, domain);
  return file && exists(file) ? file : null;
}
