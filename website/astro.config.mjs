// @ts-check
import { defineConfig } from 'astro/config';
import { writeHtaccess } from './src/lib/htaccess-integration.ts';

// Statische Ausgabe: jede Sprache liegt unter dist/<sprache>/…, die .htaccess
// bildet die beiden Domains darauf ab (siehe src/lib/htaccess.ts).
export default defineConfig({
  site: 'https://revenuewatch.smartdeer.org',
  output: 'static',
  trailingSlash: 'always',
  build: { format: 'directory', inlineStylesheets: 'never' },
  compressHTML: true,
  devToolbar: { enabled: false },
  integrations: [writeHtaccess()],
});
