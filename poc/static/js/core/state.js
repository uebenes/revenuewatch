import {
  metricLists,
  tabs,
  periods
} from './metrics.js';
/** Keep v2 selections and migrate the previous dashboard preferences. */
export function loadState(storage) {
  let saved = {},
    old = {},
    oldMonths = 24;
  try {
    saved = JSON.parse(storage.getItem('moneta.tabs.v2') || '{}') || {};
    old = JSON.parse(storage.getItem('moneta.preferences') || '{}') || {};
    oldMonths = Number(storage.getItem('moneta.admob.months')) || 24
  } catch (e) {}
  const state = {
    view: tabs.includes(saved.view) ? saved.view : old.view === 'transactions' ? 'transactions' :
      ['data', 'sources'].includes(old.view) ? 'settings' : old.view === 'overview' && old
      .source === 'rc' ? 'revenuecat' : 'admob',
    rcPeriod: periods.includes(saved.rcPeriod || old.period) ? saved.rcPeriod || old.period :
      '12m',
    rcAggregation: ['d', 'w', 'm'].includes(saved.rcAggregation || old.aggregation) ? saved
      .rcAggregation || old.aggregation : 'm',
    adMonths: Number.isInteger(saved.adMonths) && saved.adMonths >= 1 && saved.adMonths <= 24 ?
      saved.adMonths : oldMonths >= 1 && oldMonths <= 24 ? oldMonths : 24,
    rcMetric: metricLists.revenuecat.some(m => m[0] === saved.rcMetric) ? saved.rcMetric :
      'gross',
    adMetric: metricLists.admob.some(m => m[0] === saved.adMetric) ? saved.adMetric : 'revenue'
  };
  return state;
}
export function persistState(state, storage) {
  try {
    storage.setItem('moneta.tabs.v2', JSON.stringify(state));
  } catch (_) {
    /* Storage can be disabled. */ }
}
