/**
 * Rechtstexte als Markdown: src/content/legal/<seite>/<dir>.md mit Frontmatter
 * `title` und `description`. Fehlt eine Sprachfassung, bricht der Build ab.
 */
import type { MarkdownInstance } from 'astro';
import { LEGAL_PAGES, LANGUAGES, type LegalPage } from './urls.ts';

interface LegalFrontmatter {
  title: string;
  description: string;
}

const docs = import.meta.glob<MarkdownInstance<LegalFrontmatter>>('../content/legal/*/*.md', { eager: true });

export function legalDoc(page: LegalPage, dir: string): MarkdownInstance<LegalFrontmatter> {
  const doc = docs[`../content/legal/${page}/${dir}.md`];
  if (!doc) throw new Error(`Rechtstext fehlt: src/content/legal/${page}/${dir}.md`);
  const { title, description } = doc.frontmatter;
  if (!title?.trim() || !description?.trim()) throw new Error(`Frontmatter title/description fehlt: ${page}/${dir}.md`);
  return doc;
}

/** Prüft beim Build, dass alle Rechtstexte in allen Sprachen vorliegen. */
export function assertLegalComplete(): void {
  for (const page of LEGAL_PAGES) for (const l of LANGUAGES) legalDoc(page, l.dir);
}
