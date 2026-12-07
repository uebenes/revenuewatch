import test from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createOverview} from '../features/overview.js';
import {createTransactions} from '../features/transactions.js';
import {createSettings} from '../features/settings.js';
import {loadState} from '../core/state.js';

// A deliberately small wiring harness, not a browser/layout substitute.
class Element {
  constructor() {
    this.listeners = new Map();
    this.options = [{textContent: 'Alle', value: 'all'}];
    this.dataset = {};
    this.hidden = true;
  }
  addEventListener(name, callback) { this.listeners.set(name, callback); }
  add(option) { this.options.push(option); }
  append() {}
  replaceChildren() {}
  setAttribute(name, value) { this[name] = value; }
  emit(name, event = {}) { return this.listeners.get(name)?.(event); }
}
function harness() {
  const html = readFileSync(new URL('../../index.html', import.meta.url), 'utf8');
  const elements = new Map([...html.matchAll(/\bid="([^"]+)"/g)].map(match => [match[1], new Element()]));
  const aggregations = ['d', 'w', 'm'].map(aggregation => Object.assign(new Element(), {dataset: {aggregation}}));
  globalThis.document = {
    getElementById(id) { assert.ok(elements.has(id), 'Missing HTML element: ' + id); return elements.get(id); },
    querySelectorAll: selector => selector === '[data-aggregation]' ? aggregations : [],
    addEventListener() {}
  };
  globalThis.Option = class { constructor(text, value) { this.textContent = text; this.value = value; } };
  const calls = [];
  const state = loadState(null);
  const api = {
    request: (...args) => { calls.push(args); },
    read: assert.fail,
    invalidate() {},
    saveNetModel: assert.fail
  };
  const transactions = createTransactions({state, api});
  const settings = createSettings({state, api, onModelSaved: transactions.invalidate});
  const overview = createOverview({state, api, persist() {}});
  return {elements, aggregations, calls, state, transactions, settings, overview};
}

test('feature construction performs no requests; active AdMob needs only one selected metric', () => {
  const {calls, overview} = harness();
  assert.equal(calls.length, 0);
  overview.enter('admob');
  assert.equal(calls.length, 1);
  assert.equal(calls[0][1], '/api/admob-analytics?months=24&metric=revenue');
});

test('RevenueCat summary and selected metric remain separate; metric changes do not reload summary', () => {
  const {calls, state, elements, overview} = harness();
  state.view = 'revenuecat';
  overview.enter('revenuecat');
  assert.equal(calls.length, 2);
  assert.match(calls[0][1], /^\/api\/revenuecat-overview\?period=12m$/);
  assert.equal(calls[1][1], '/api/analytics?period=12m&aggregation=m&metric=gross');
  elements.get('revenuecat-metric').emit('change', {target: {value: 'churn_rate'}});
  assert.equal(calls.length, 3);
  assert.equal(calls[2][1], '/api/analytics?period=12m&aggregation=m&metric=churn_rate');
});

test('active-customer override disables weekly/monthly and retains previous selection even on daily click', () => {
  const {calls, state, elements, aggregations, overview} = harness();
  state.view = 'revenuecat';
  state.rcAggregation = 'w';
  state.rcMetric = 'active_customers';
  overview.enter('revenuecat');
  assert.match(calls.at(-1)[1], /aggregation=d&metric=active_customers$/);
  assert.equal(aggregations[1].disabled, true);
  assert.equal(aggregations[2].disabled, true);
  aggregations[0].emit('click');
  assert.equal(state.rcAggregation, 'w');
  assert.match(elements.get('revenuecat-export').href, /aggregation=d&metric=active_customers$/);
  elements.get('revenuecat-metric').emit('change', {target: {value: 'gross'}});
  assert.match(calls.at(-1)[1], /aggregation=w&metric=gross$/);
  assert.equal(aggregations[1].disabled, false);
});

test('Settings reads local configuration only and unavailable analytics uses visible error state', () => {
  const {state, calls, settings, elements, overview} = harness();
  state.view = 'settings';
  settings.enter();
  assert.equal(calls.length, 1);
  assert.equal(calls[0][1], '/api/settings');
  state.view = 'admob';
  overview.enter('admob');
  const onFailure = calls.at(-1)[3];
  onFailure(new Error('HTTP 503'));
  assert.equal(elements.get('admob-chart-status').textContent, 'Nicht verfügbar · HTTP 503');
  assert.equal(elements.get('admob-chart')['aria-busy'], 'false');
});
