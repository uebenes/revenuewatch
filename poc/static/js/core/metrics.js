/** Stable API metric IDs and preference values. */
export const metricLists = {
  revenuecat: [
    ['gross', 'Bruttoumsatz', 'EUR'],
    ['net', 'Netto-Modell', 'EUR'],
    ['new_users', 'Neue Nutzer', 'count'],
    ['active_customers', 'Aktive Kunden · 28 Tage', 'count'],
    ['mrr', 'MRR', 'EUR'],
    ['subscriptions', 'Aktive Abos', 'count'],
    ['churn_rate', 'Churn-Rate', 'percent'],
    ['revenue_per_user', '30-Tage-ARPU', 'EUR']
  ],
  admob: [
    ['revenue', 'Werbeeinnahmen', 'EUR'],
    ['ecpm', 'eCPM', 'EUR'],
    ['impressions', 'Impressionen', 'count'],
    ['requests', 'Anfragen', 'count'],
    ['match_rate', 'Match-Rate', 'percent'],
    ['show_rate', 'Show-Rate', 'percent'],
    ['ctr', 'CTR', 'percent'],
    ['android_revenue', 'Android-Umsatz', 'EUR'],
    ['ios_revenue', 'iOS-Umsatz', 'EUR']
  ]
};
export const tabs = ['admob', 'revenuecat', 'transactions', 'settings'],
  periods = ['last_month', 'month', '30d', '90d', 'shared', ...Array.from({
    length: 24
  }, (_, i) => (i + 1) + 'm')];
export function effectiveAggregation(state) {
  return state.rcMetric === 'active_customers' ? 'd' : state.rcAggregation;
}
export function chartParams(provider, state) {
  return provider === 'admob' ?
    {
      months: state.adMonths,
      metric: state.adMetric
    } :
    {
      period: state.rcPeriod,
      aggregation: effectiveAggregation(state),
      metric: state.rcMetric
    };
}
