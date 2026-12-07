import {
  $,
  text
} from '../core/dom.js';
import {
  valid,
  number,
  escapeHTML,
  range,
  aggregationLabel,
  metricValue,
  coverageEnd,
  modelCaption
} from '../core/format.js';
import {
  metricLists,
  periods,
  effectiveAggregation,
  chartParams
} from '../core/metrics.js';
import {
  drawAnalyticsChart,
  disposeChart
} from '../charts/chart.js';
/** Lazy provider cards and the single selected chart. */
export function createOverview({
  state,
  api,
  persist
}) {
  const requestJSON = api.request;

  function cards(provider, entries) {
    $(provider + '-summary').innerHTML = entries.map(([label, value, unit]) =>
        '<article class="metric"><div class="label">' + escapeHTML(label) +
        '</div><div class="value">' + escapeHTML(metricValue(value, unit)) + '</div></article>')
      .join('')
  }

  function emptyCards(provider) {
    cards(provider, provider === 'admob' ? [
      ['Werbeeinnahmen', null, 'EUR'],
      ['eCPM', null, 'EUR'],
      ['Impressionen', null, 'count']
    ] : [
      ['Brutto', null, 'EUR'],
      ['Netto-Modell', null, 'EUR'],
      ['MRR', null, 'EUR'],
      ['Aktive Abos', null, 'count'],
      ['Transaktionen', null, 'count'],
      ['Aktive Kunden · 28 Tage', null, 'count']
    ])
  }

  function syncControls() {
    $('revenuecat-period').value = state.rcPeriod;
    $('admob-period').value = String(state.adMonths);
    $('revenuecat-metric').value = state.rcMetric;
    $('admob-metric').value = state.adMetric;
    document.querySelectorAll('[data-aggregation]').forEach(b => {
      const active = state.rcMetric === 'active_customers';
      b.disabled = active && b.dataset.aggregation !== 'd';
      b.setAttribute('aria-pressed', String(b.dataset.aggregation === (active ? 'd' : state
        .rcAggregation)))
    });
    $('admob-export').href = '/api/admob-export.csv?' + new URLSearchParams({
      months: state.adMonths
    });
    $('revenuecat-export').href = '/api/analytics-export.csv?' + new URLSearchParams({
      period: state.rcPeriod,
      aggregation: effectiveAggregation(state),
      metric: state.rcMetric
    });
  }

  function loadSummary(force = false) {
    if (state.view !== 'revenuecat') return;
    emptyCards('revenuecat');
    text('revenuecat-summary-status', 'Lädt …');
    requestJSON('rc-summary', '/api/revenuecat-overview?' + new URLSearchParams({
        period: state.rcPeriod
      }), d => {
        if (!d?.revenuecat) throw new Error('Ungültige Übersicht');
        const r = d.revenuecat,
          ok = r.status === 'live';
        cards('revenuecat', [
          ['Brutto', ok ? r.gross : null, 'EUR'],
          ['Netto-Modell', ok ? r.net : null, 'EUR'],
          ['MRR', ok ? r.mrr : null, 'EUR'],
          ['Aktive Abos', ok ? r.active_subscriptions : null, 'count'],
          ['Transaktionen', ok ? r.transactions : null, 'count'],
          ['Aktive Kunden · 28 Tage', r.active_customers_status === 'live' ? r
            .active_customers : null, 'count'
          ]
        ]);
        text('revenuecat-summary-status', ok ? range(d.period) : r.message || 'Nicht verfügbar');
        text('revenuecat-coverage', d.period?.label || 'EUR · Abonnements')
      }, e => text('revenuecat-summary-status', 'Übersicht nicht verfügbar · ' + e.message),
      force)
  }

  function loadChart(provider, force = false) {
    if (state.view !== provider) return;
    syncControls();
    const ad = provider === 'admob',
      metricId = ad ? state.adMetric : state.rcMetric,
      base = metricLists[provider].find(m => m[0] === metricId),
      chart = $(provider + '-chart');
    disposeChart(chart);
    chart.replaceChildren();
    chart.setAttribute('aria-busy', 'true');
    text(provider + '-chart-title', base[1]);
    text(provider + '-unit', base[2] === 'count' ? 'Anzahl' : base[2] === 'percent' ? '%' : 'EUR');
    text(provider + '-chart-status', 'Lädt …');
    text(provider + '-chart-context', '');
    const accents = {
      gross: 'mint',
      net: 'mint',
      revenue: 'mint',
      mrr: 'violet',
      subscriptions: 'blue',
      new_users: 'blue',
      active_customers: 'blue',
      impressions: 'blue',
      requests: 'blue',
      ecpm: 'violet',
      churn_rate: 'peach',
      revenue_per_user: 'violet',
      android_revenue: 'mint',
      ios_revenue: 'violet',
      match_rate: 'peach',
      show_rate: 'peach',
      ctr: 'peach'
    };
    $(provider + '-card').dataset.accent = accents[metricId] || 'mint';
    if (ad) {
      emptyCards(provider);
      text(provider + '-summary-status', 'Lädt …')
    }
    const activeCustomers = !ad && metricId === 'active_customers',
      aggregation = activeCustomers ? 'd' : state.rcAggregation;
    const params = chartParams(provider, state);
    requestJSON(provider + '-chart', (ad ? '/api/admob-analytics?' : '/api/analytics?') +
      new URLSearchParams(params), d => {
        if (!d || !Array.isArray(d.metrics)) throw new Error(d?.message || 'Ungültige Zeitreihe');
        const metric = d.metrics.find(m => m.id === metricId);
        if (!metric) throw new Error('Kennzahl nicht geliefert');
        if (!d.period || d.aggregation !== (ad ? 'm' : aggregation)) throw new Error(
          'Ungültiger Zeitraum');
        if (ad) {
          const s = d.summary || {};
          cards(provider, [
            ['Werbeeinnahmen', s.revenue, 'EUR'],
            ['eCPM', s.ecpm, 'EUR'],
            ['Impressionen', s.impressions, 'count']
          ]);
          text(provider + '-coverage', 'Monatsimport · bis ' + coverageEnd(d.coverage?.end || d
            .period?.end));
          text(provider + '-summary-status', range(d.period))
        }
        text(provider + '-chart-title', metricId === 'net' ? 'Netto-Modell' : metricId ===
          'revenue_per_user' ? '30-Tage-ARPU' : metric.label || base[1]);
        text(provider + '-chart-context', range(d.period) + ' · ' + aggregationLabel(d
          .aggregation) + (activeCustomers ? ' · letzte 28 Tage' : metricId ===
          'revenue_per_user' ? ' · Neukundenkohorten' : metricId === 'net' ? ' · ' +
          modelCaption(d.net_model) : ''));
        drawAnalyticsChart(chart, {
          ...metric,
          label: metricId === 'revenue_per_user' ? '30-Tage-ARPU' : metric.label
        }, d);
        chart.setAttribute('aria-busy', 'false');
        text(provider + '-chart-status', (metric.status === 'error' ? metric.message ||
          'Nicht verfügbar' : valid(metric.incomplete_points) && metric.incomplete_points >
          0 ? number(metric.incomplete_points) + ' unvollständig · ausgeschlossen' : ''));
      }, e => {
        chart.replaceChildren();
        chart.setAttribute('aria-busy', 'false');
        text(provider + '-chart-status', 'Nicht verfügbar · ' + e.message);
        if (ad) text(provider + '-summary-status', 'Nicht verfügbar')
      }, force)
  }
  for (const provider of ['admob', 'revenuecat']) {
    metricLists[provider].forEach(([id, label]) => $(provider + '-metric').add(new Option(label,
      id)));
    if (provider === 'admob') {
      for (let i = 1; i <= 24; i++) $('admob-period').add(new Option(i === 1 ? '1 Importmonat' : i +
        ' Importmonate', String(i)))
    } else {
      for (const p of periods) $('revenuecat-period').add(new Option(({
        last_month: 'Letzter Monat',
        month: 'Dieser Monat',
        '30d': 'Letzte 30 Tage',
        '90d': 'Letzte 90 Tage',
        shared: 'Gemeinsamer Archivmonat'
      })[p] || p.slice(0, -1) + ' Kalendermonate', p))
    }
    $(provider + '-period').addEventListener('change', e => {
      if (provider === 'admob') state.adMonths = Number(e.target.value);
      else state.rcPeriod = e.target.value;
      persist();
      if (provider === 'revenuecat') loadSummary();
      loadChart(provider)
    });
    $(provider + '-metric').addEventListener('change', e => {
      state[provider === 'admob' ? 'adMetric' : 'rcMetric'] = e.target.value;
      persist();
      loadChart(provider)
    });
    $(provider + '-retry').addEventListener('click', () => {
      if (provider === 'revenuecat') loadSummary(true);
      loadChart(provider, true)
    })
  }
  document.querySelectorAll('[data-aggregation]').forEach(b => b.addEventListener('click', () => {
    if (state.rcMetric === 'active_customers') return;
    state.rcAggregation = b.dataset.aggregation;
    persist();
    loadChart('revenuecat')
  }));

  function suspend() {
    for (const provider of ['admob', 'revenuecat']) {
      const chart = $(provider + '-chart');
      disposeChart(chart);
      chart.replaceChildren();
    }
  }
  return {
    syncControls,
    suspend,
    enter(provider) {
      syncControls();
      if (provider === 'revenuecat') loadSummary();
      loadChart(provider);
    }
  };
}
