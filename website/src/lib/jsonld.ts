/** Strukturierte Daten (schema.org) für die Startseiten. */
import { language } from './urls.ts';
import { site } from '../site.config.ts';
import { t } from '../i18n/index.ts';

export function homeJsonLd(dir: string, image: string, url: string): object[] {
  const m = t(dir);
  const lang = language(dir).hreflang;
  const organization = {
    '@type': 'Organization',
    name: site.publisher.name,
    url: site.publisher.url,
    email: site.publisher.email,
  };
  const sameAs = [site.stores.appStore, site.stores.googlePlay].filter(Boolean);
  return [
    {
      '@context': 'https://schema.org',
      '@type': 'MobileApplication',
      name: site.name,
      url,
      description: m.meta.homeDescription,
      image,
      inLanguage: lang,
      operatingSystem: 'iOS, Android',
      applicationCategory: 'BusinessApplication',
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'EUR' },
      publisher: organization,
      ...(sameAs.length ? { sameAs } : {}),
    },
    {
      '@context': 'https://schema.org',
      '@type': 'FAQPage',
      inLanguage: lang,
      mainEntity: m.home.faq.map((f) => ({
        '@type': 'Question',
        name: f.q,
        acceptedAnswer: { '@type': 'Answer', text: f.a },
      })),
    },
  ];
}
