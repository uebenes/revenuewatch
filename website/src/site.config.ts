/**
 * Zentrale Konfiguration der Website. Werte, die sich mit dem Store-Release
 * ändern (Store-Links), stehen nur hier.
 */
export const site = {
  name: 'RevenueWatch',
  /** Kanonische Domains (ohne abschließenden Schrägstrich). */
  domains: {
    de: 'https://revenuewatch.smartdeer.de',
    org: 'https://revenuewatch.smartdeer.org',
  },
  publisher: {
    name: 'SmartDeer GmbH',
    url: 'https://smartdeer.de',
    email: 'info@smartdeer.org',
  },
  /** Store-Links; leer = „demnächst verfügbar“. */
  stores: {
    appStore: '',
    googlePlay: '',
  },
  /** Zeilen der app-ads.txt (AdMob-Publisher-Konto der App). */
  appAds: ['google.com, pub-7706294681173059, DIRECT, f08c47fec0942fa0'],
  /** Stand der Rechtstexte (ISO-Datum), gilt für alle Sprachfassungen. */
  legalUpdated: '2026-12-22',
} as const;
