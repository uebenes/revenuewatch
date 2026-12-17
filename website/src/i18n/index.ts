/**
 * Texte je Sprache aus src/i18n/<dir>.json. Englisch ist die Referenz:
 * alle Sprachen MÜSSEN dieselben Schlüssel (und Listenlängen) haben.
 */
import en from './en.json';
import { LANGUAGES } from '../lib/urls.ts';

export type Messages = typeof en;

const files = import.meta.glob<Messages>('./*.json', { eager: true, import: 'default' });

/** Liefert Abweichungen der Struktur von `ref` als Pfadliste. */
export function shapeDiff(ref: unknown, other: unknown, path = ''): string[] {
  if (Array.isArray(ref)) {
    if (!Array.isArray(other)) return [`${path}: Liste erwartet`];
    if (ref.length !== other.length) return [`${path}: ${other.length} statt ${ref.length} Einträge`];
    return ref.flatMap((r, i) => shapeDiff(r, other[i], `${path}[${i}]`));
  }
  if (ref && typeof ref === 'object') {
    if (!other || typeof other !== 'object' || Array.isArray(other)) return [`${path}: Objekt erwartet`];
    const o = other as Record<string, unknown>;
    const r = ref as Record<string, unknown>;
    const missing = Object.keys(r).filter((k) => !(k in o)).map((k) => `${path}.${k}: fehlt`);
    const extra = Object.keys(o).filter((k) => !(k in r)).map((k) => `${path}.${k}: unbekannt`);
    return [...missing, ...extra, ...Object.keys(r).filter((k) => k in o).flatMap((k) => shapeDiff(r[k], o[k], `${path}.${k}`))];
  }
  if (typeof other !== 'string' || other.trim() === '') return [`${path}: Text fehlt`];
  return [];
}

const messages = new Map<string, Messages>();
for (const lang of LANGUAGES) {
  const data = files[`./${lang.dir}.json`];
  if (!data) throw new Error(`Übersetzung fehlt: src/i18n/${lang.dir}.json`);
  const diff = shapeDiff(en, data);
  if (diff.length) throw new Error(`src/i18n/${lang.dir}.json weicht von en.json ab:\n  ${diff.join('\n  ')}`);
  messages.set(lang.dir, data);
}

export function t(dir: string): Messages {
  const m = messages.get(dir);
  if (!m) throw new Error(`Unbekannte Sprache: ${dir}`);
  return m;
}

/** Ersetzt {name}-Platzhalter. */
export function fill(text: string, values: Record<string, string>): string {
  return text.replace(/\{(\w+)\}/g, (_, k: string) => values[k] ?? `{${k}}`);
}
