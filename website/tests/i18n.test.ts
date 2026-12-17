import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { shapeDiff } from '../src/i18n/index.ts';
import { LANGUAGES } from '../src/lib/urls.ts';

const load = (dir: string) => JSON.parse(readFileSync(new URL(`../src/i18n/${dir}.json`, import.meta.url), 'utf8'));
const en = load('en');

describe('Übersetzungen', () => {
  it.each(LANGUAGES.map((l) => [l.dir]))('%s.json hat dieselben Schlüssel wie en.json', (dir) => {
    expect(shapeDiff(en, load(dir))).toEqual([]);
  });

  it.each(LANGUAGES.filter((l) => l.dir !== 'en').map((l) => [l.dir]))('%s.json ist übersetzt', (dir) => {
    const data = load(dir);
    expect(data.home.title).not.toBe(en.home.title);
    expect(data.home.lead).not.toBe(en.home.lead);
    expect(data.home.faq[0].a).not.toBe(en.home.faq[0].a);
  });

  it('erkennt fehlende und zusätzliche Schlüssel', () => {
    expect(shapeDiff({ a: 'x', b: 'y' }, { a: 'x' })).toEqual(['.b: fehlt']);
    expect(shapeDiff({ a: 'x' }, { a: 'x', z: 'q' })).toEqual(['.z: unbekannt']);
    expect(shapeDiff({ a: ['x', 'y'] }, { a: ['x'] })).toEqual(['.a: 1 statt 2 Einträge']);
    expect(shapeDiff({ a: 'x' }, { a: '' })).toEqual(['.a: Text fehlt']);
  });
});
