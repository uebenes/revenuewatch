/** UTC dates, source currencies, and null-safe presentation. No data transformations. */
export const valid = n => typeof n === 'number' && Number.isFinite(n);
export const number = v => valid(v) ? v.toLocaleString('de-DE') : '—';
export const escapeHTML = v => String(v ?? '').replace(/[&<>"']/g, c => ({
  '&': '&amp;',
  '<': '&lt;',
  '>': '&gt;',
  '"': '&quot;',
  "'": '&#39;'
} [c]));
export function date(v, long = false) {
  if (!v) return '—';
  const d = new Date(/^\d{4}-\d{2}-\d{2}$/.test(v) ? v + 'T12:00:00Z' : v);
  return Number.isNaN(d.getTime()) ? '—' : d.toLocaleDateString('de-DE', long ? {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    timeZone: 'UTC'
  } : {
    day: '2-digit',
    month: '2-digit',
    timeZone: 'UTC'
  })
}
export const range = p => p?.start && p?.end ? date(p.start, true) + ' – ' + date(p.end, true) :
  'Zeitraum nicht angegeben';
export const aggregationLabel = a => ({
  d: 'Tageswerte',
  w: 'Wochenwerte',
  m: 'Monatswerte'
})[a] || 'Werte';
export function metricValue(v, u) {
  if (!valid(v)) return '—';
  return new Intl.NumberFormat('de-DE', u === 'EUR' ? {
    style: 'currency',
    currency: 'EUR'
  } : {
    maximumFractionDigits: 2
  }).format(v) + (u === 'percent' ? ' %' : '')
}
export function coverageEnd(v) {
  if (!v || Number.isNaN(Date.parse(v))) return '—';
  return new Date(v + 'T12:00:00Z').toLocaleDateString('de-DE', {
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC'
  })
}
export const txStore = v => ({
  app_store: 'App Store',
  play_store: 'Google Play'
})[v] || v || 'Store unbekannt';
export const txType = v => ({
  INITIAL_PURCHASE: 'Erstkauf',
  RENEWAL: 'Verlängerung',
  NON_RENEWING_PURCHASE: 'Einmalkauf',
  PRODUCT_CHANGE: 'Produktwechsel',
  REFUND: 'Erstattung',
  UNKNOWN: 'Unbekannt'
})[v] || v || 'Unbekannt';
export const txStatus = v => ({
  paid: 'Bezahlt',
  refunded: 'Erstattet',
  unknown: 'Status unbekannt'
})[v] || v || 'Status unbekannt';
export function txMoney(v, c) {
  if (!valid(v)) return '—';
  if (!c) return number(v) + ' · Währung unbekannt';
  try {
    return new Intl.NumberFormat('de-DE', {
      style: 'currency',
      currency: c
    }).format(v)
  } catch (e) {
    return number(v) + ' ' + c
  }
}
export function txStamp(v) {
  if (!v || Number.isNaN(Date.parse(v))) return 'nicht bekannt';
  return new Date(v).toLocaleString('de-DE', {
    dateStyle: 'medium',
    timeStyle: 'medium',
    timeZone: 'UTC'
  }) + ' UTC'
}
export function txDay(v) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(v || '') || Number.isNaN(Date.parse(v)))
  return 'Kauftag unbekannt';
  return new Date(v + 'T12:00:00Z').toLocaleDateString('de-DE', {
    weekday: 'short',
    day: '2-digit',
    month: 'long',
    year: 'numeric',
    timeZone: 'UTC'
  })
}
export function txCoverage(c) {
  if (!c) return 'Keine Angaben zur Indexabdeckung.';
  return (valid(c.indexed_customers) && valid(c.known_customers) ? 'Kunden ' + number(c
    .indexed_customers) + '/' + number(c.known_customers) : 'Abdeckung unbekannt') + ' · ' + (c
    .complete === true ? 'vollständig laut Quelle' : 'unvollständig') + ' · kein Echtzeitfeed' + (
    c.sync_running ? ' · Sync läuft' : '')
}
export function modelCaption(model) {
  return model && valid(model.vat_percent) && valid(model.store_fee_percent) ? 'MwSt. ' + number(
    model.vat_percent) + ' % · Store ' + number(model.store_fee_percent) + ' %' : 'Netto-Modell'
}
