/**
 * Erzeugt die .htaccess für den Apache-Webspace aus der Sprachliste.
 * Beide Subdomains zeigen auf dasselbe Verzeichnis; die Regeln bilden sie auf
 * dist/de/ bzw. dist/en/ und dist/<sprache>/ ab und leiten falsche
 * Kombinationen per 301 auf die kanonische Adresse um.
 *
 * Unbekannte Hosts (z. B. localhost im lokalen Container) verhalten sich wie
 * die .org-Domain, liefern aber zusätzlich /de/ und /en/ direkt aus.
 */
import { site } from '../site.config.ts';
import { LANGUAGES, PREFIXED_DIRS } from './urls.ts';

const hostOf = (url: string) => new URL(url).host;
const re = (s: string) => s.replace(/[.]/g, '\\.');

export function htaccess(): string {
  const de = hostOf(site.domains.de);
  const org = hostOf(site.domains.org);
  const deHost = `^${re(de)}$`;
  const orgHost = `^${re(org)}$`;
  const prefixed = PREFIXED_DIRS.join('|');
  const errorDocs = LANGUAGES.filter((l) => !l.root)
    .map((l) => `<ElseIf "%{REQUEST_URI} =~ m#^/${l.dir}/#">\n  ErrorDocument 404 /${l.dir}/404/index.html\n</ElseIf>`)
    .join('\n');

  return `# Erzeugt von src/lib/htaccess.ts – nicht von Hand ändern.
Options -Indexes -MultiViews
DirectoryIndex index.html
AddDefaultCharset utf-8
AddType text/plain .txt
AddType application/xml .xml
AddType image/svg+xml .svg
AddType font/woff2 .woff2
AddType application/manifest+json .webmanifest

RewriteEngine On
RewriteBase /

# Interne Umleitungen (nach Rewrite oder ErrorDocument) nicht erneut bearbeiten.
RewriteCond %{ENV:REDIRECT_STATUS} .
RewriteRule ^ - [L]

# www. und HTTP → kanonischer HTTPS-Host
RewriteCond %{HTTP_HOST} ^www\\.(${re(de)}|${re(org)})$ [NC]
RewriteRule ^(.*)$ https://%1/$1 [R=301,L]
RewriteCond %{HTTPS} !=on
RewriteCond %{HTTP:X-Forwarded-Proto} !=https
RewriteCond %{HTTP_HOST} ^(${re(de)}|${re(org)})$ [NC]
RewriteRule ^(.*)$ https://%1/$1 [R=301,L]

# .de: nur Deutsch – andere Sprachen auf .org, /de/… ohne Präfix
RewriteCond %{HTTP_HOST} ${deHost} [NC]
RewriteRule ^(${prefixed})(/.*)?$ https://${org}/$1$2 [R=301,L]
RewriteCond %{HTTP_HOST} ${deHost} [NC]
RewriteRule ^en(?:/(.*))?$ https://${org}/$1 [R=301,L]
RewriteCond %{HTTP_HOST} ${deHost} [NC]
RewriteRule ^de(?:/(.*))?$ https://${de}/$1 [R=301,L]

# .org: Deutsch auf .de, /en/… ohne Präfix
RewriteCond %{HTTP_HOST} ${orgHost} [NC]
RewriteRule ^de(?:/(.*))?$ https://${de}/$1 [R=301,L]
RewriteCond %{HTTP_HOST} ${orgHost} [NC]
RewriteRule ^en(?:/(.*))?$ https://${org}/$1 [R=301,L]

# Seiten immer mit abschließendem Schrägstrich
RewriteCond %{REQUEST_URI} !/$
RewriteCond %{REQUEST_URI} !\\.[A-Za-z0-9]+$
RewriteCond %{HTTP_HOST} ^(${re(de)}|${re(org)})$ [NC]
RewriteRule ^(.*)$ https://%1/$1/ [R=301,L]
RewriteCond %{REQUEST_URI} !/$
RewriteCond %{REQUEST_URI} !\\.[A-Za-z0-9]+$
RewriteRule ^(.*)$ /$1/ [R=301,L]

# Sitemap und robots.txt je Domain
RewriteCond %{HTTP_HOST} ${deHost} [NC]
RewriteRule ^sitemap\\.xml$ sitemap-de.xml [L]
RewriteCond %{HTTP_HOST} ${deHost} [NC]
RewriteRule ^robots\\.txt$ robots-de.txt [L]
RewriteRule ^sitemap\\.xml$ sitemap-org.xml [L]
RewriteRule ^robots\\.txt$ robots-org.txt [L]

# .de → dist/de/
RewriteCond %{HTTP_HOST} ${deHost} [NC]
RewriteCond %{REQUEST_FILENAME} !-f
RewriteRule ^(.*)$ de/$1 [L]

# .org und andere Hosts → dist/en/ bzw. dist/<sprache>/
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond $1 !^(?:${prefixed}|de|en)(?:/|$)
RewriteRule ^(.*)$ en/$1 [L]

# Fehlerseite in der Sprache des Pfads bzw. der Domain
<If "%{REQUEST_URI} =~ m#^/de/#">
  ErrorDocument 404 /de/404/index.html
</If>
${errorDocs}
<Else>
  ErrorDocument 404 /en/404/index.html
</Else>

<IfModule mod_headers.c>
  Header always set X-Content-Type-Options "nosniff"
  Header always set Referrer-Policy "strict-origin-when-cross-origin"
  Header always set X-Frame-Options "DENY"
  Header always set Permissions-Policy "interest-cohort=(), browsing-topics=()"
  Header always set Content-Security-Policy "default-src 'self'; script-src 'none'; style-src 'self'; img-src 'self' data:; font-src 'self'; object-src 'none'; base-uri 'self'; form-action 'none'; frame-ancestors 'none'"
  Header always set Strict-Transport-Security "max-age=31536000" "expr=%{HTTPS} == 'on'"
  <If "%{REQUEST_URI} =~ m#^/_astro/#">
    Header set Cache-Control "public, max-age=31536000, immutable"
  </If>
  <ElseIf "%{REQUEST_URI} =~ m#\\.(?:png|jpe?g|webp|avif|svg|ico|woff2)$#">
    Header set Cache-Control "public, max-age=604800"
  </ElseIf>
  <Else>
    Header set Cache-Control "no-cache"
  </Else>
</IfModule>
`;
}
