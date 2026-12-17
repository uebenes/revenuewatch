/** Inhalte von sitemap-<domain>.xml, robots-<domain>.txt und app-ads.txt. */
import { site } from '../site.config.ts';
import { alternates, canonicalUrl, LANGUAGES, PAGES, type Domain } from './urls.ts';

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;');

export function sitemap(domain: Domain): string {
  const urls = LANGUAGES.filter((l) => l.domain === domain).flatMap((l) =>
    PAGES.map((page) => {
      const links = alternates(page)
        .map((a) => `    <xhtml:link rel="alternate" hreflang="${a.hreflang}" href="${esc(a.href)}"/>`)
        .join('\n');
      return `  <url>\n    <loc>${esc(canonicalUrl(page, l.dir))}</loc>\n${links}\n  </url>`;
    }),
  );
  return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
${urls.join('\n')}
</urlset>
`;
}

export function robots(domain: Domain): string {
  return `User-agent: *\nAllow: /\n\nSitemap: ${site.domains[domain]}/sitemap.xml\n`;
}

export function appAds(): string {
  return `${site.appAds.join('\n')}\n`;
}
