/**
 * Erzeugt Favicons und Open-Graph-Bilder unter public/ (Ergebnis wird eingecheckt):
 *   node scripts/make-images.mjs
 * Quelle: src/assets/icon.svg, Texte aus src/i18n/<dir>.json, Screenshot
 * src/assets/screenshots/<dir>/overview.png. Schriften kommen aus dem System
 * (fontconfig): Ubuntu Sans bzw. DejaVu Sans für Latein, WenQuanYi Zen Hei für CJK.
 */
import { copyFileSync, mkdirSync, readFileSync } from 'node:fs';
import sharp from 'sharp';

const root = new URL('../', import.meta.url);
const path = (p) => new URL(p, root).pathname;
const LANGS = ['de', 'en', 'fr', 'es', 'pt-br', 'it', 'nl', 'pl', 'tr', 'ja', 'ko', 'zh-hans'];
const CJK = new Set(['ja', 'ko', 'zh-hans']);

const icon = readFileSync(path('src/assets/icon.svg'));
mkdirSync(path('public/og'), { recursive: true });

// Favicons: SVG unverändert, PNG-Varianten in festen Größen.
copyFileSync(path('src/assets/icon.svg'), path('public/favicon.svg'));
await sharp(icon, { density: 300 }).resize(32, 32).png().toFile(path('public/favicon-32.png'));
await sharp(icon, { density: 300 }).resize(180, 180).png().toFile(path('public/apple-touch-icon.png'));

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** Einfacher Zeilenumbruch nach geschätzter Breite (CJK zeichenweise). */
function wrap(text, maxWidth, size, cjk) {
  const unit = (ch) => (/[　-鿿가-힯＀-￯]/.test(ch) ? 1 : 0.56) * size;
  const width = (s) => [...s].reduce((w, ch) => w + unit(ch), 0);
  const tokens = cjk ? [...text] : text.split(/(\s+)/);
  const lines = [''];
  for (const tok of tokens) {
    const candidate = lines[lines.length - 1] + tok;
    if (width(candidate) > maxWidth && lines[lines.length - 1].trim()) lines.push(tok.trimStart());
    else lines[lines.length - 1] = candidate;
  }
  return lines.map((l) => l.trim()).filter(Boolean);
}

for (const dir of LANGS) {
  const m = JSON.parse(readFileSync(path(`src/i18n/${dir}.json`), 'utf8'));
  const cjk = CJK.has(dir);
  const font = cjk ? "'WenQuanYi Zen Hei', sans-serif" : "'Ubuntu Sans', 'DejaVu Sans', sans-serif";
  let size = 64;
  let lines = wrap(m.home.title, 640, size, cjk);
  while (lines.length > 3 && size > 44) {
    size -= 4;
    lines = wrap(m.home.title, 640, size, cjk);
  }
  const title = lines
    .map((l, i) => `<text x="72" y="${300 + i * size * 1.15}" font-size="${size}" font-weight="700" fill="#f4f4f6">${esc(l)}</text>`)
    .join('');
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630">
  <defs>
    <radialGradient id="a" cx="85%" cy="0%" r="70%"><stop offset="0" stop-color="#7c6cf2" stop-opacity=".45"/><stop offset="1" stop-color="#7c6cf2" stop-opacity="0"/></radialGradient>
    <radialGradient id="b" cx="0%" cy="100%" r="60%"><stop offset="0" stop-color="#fbbf24" stop-opacity=".22"/><stop offset="1" stop-color="#fbbf24" stop-opacity="0"/></radialGradient>
  </defs>
  <rect width="1200" height="630" fill="#0a0a0c"/><rect width="1200" height="630" fill="url(#a)"/><rect width="1200" height="630" fill="url(#b)"/>
  <g font-family="${font}">
    <text x="176" y="148" font-size="44" font-weight="700" fill="#f4f4f6" font-family="'Ubuntu Sans', 'DejaVu Sans', sans-serif">RevenueWatch</text>
    ${title}
    <text x="72" y="560" font-size="30" font-weight="600" fill="#a394ff" font-family="'Ubuntu Sans', 'DejaVu Sans', sans-serif">RevenueCat<tspan fill="#b4b4bd">&#160;+&#160;</tspan><tspan fill="#fbbf24">AdMob</tspan></text>
  </g>
</svg>`;
  const logo = await sharp(icon, { density: 200 }).resize(84, 84).png().toBuffer();
  const logoMask = Buffer.from('<svg width="84" height="84"><rect width="84" height="84" rx="20" fill="#fff"/></svg>');
  const logoRounded = await sharp(logo).composite([{ input: logoMask, blend: 'dest-in' }]).png().toBuffer();
  const shotH = 560;
  const shot = await sharp(path(`src/assets/screenshots/${dir}/overview.png`)).resize({ height: shotH }).png().toBuffer();
  const { width: shotW } = await sharp(shot).metadata();
  const shotMask = Buffer.from(`<svg width="${shotW}" height="${shotH}"><rect width="${shotW}" height="${shotH}" rx="28" fill="#fff"/></svg>`);
  const shotRounded = await sharp(shot).composite([{ input: shotMask, blend: 'dest-in' }]).png().toBuffer();
  await sharp(Buffer.from(svg))
    .composite([
      { input: logoRounded, left: 72, top: 82 },
      { input: shotRounded, left: 1200 - shotW - 90, top: 70 },
    ])
    .png({ compressionLevel: 9 })
    .toFile(path(`public/og/${dir}.png`));
  console.log(`public/og/${dir}.png`);
}
