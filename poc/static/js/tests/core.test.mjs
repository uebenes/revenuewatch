import test from 'node:test';
import assert from 'node:assert/strict';
import {createAPI} from '../core/api.js';
import {loadState, persistState} from '../core/state.js';
import {chartParams, effectiveAggregation, metricLists} from '../core/metrics.js';
import {date, metricValue, txMoney, escapeHTML, modelCaption} from '../core/format.js';

const response = data => ({ok: true, json: async () => data});
const memoryStorage = values => ({
  getItem: key => values[key] ?? null,
  setItem: (key, value) => { values[key] = value; }
});

test('cache uses URL-specific JSON for five minutes and supports forced reload', async () => {
  let time = 0;
  let calls = 0;
  const api = createAPI({now: () => time, fetcher: async () => response({sequence: ++calls})});
  const signal = new AbortController().signal;
  assert.equal((await api.read('/summary', signal)).sequence, 1);
  time = 299999;
  assert.equal((await api.read('/summary', signal)).sequence, 1);
  time = 300000;
  assert.equal((await api.read('/summary', signal)).sequence, 2);
  assert.equal((await api.read('/summary', signal, true)).sequence, 3);
  await api.read('/details', signal);
  api.invalidate('/summary');
  assert.equal((await api.read('/details', signal)).sequence, 4);
  assert.equal((await api.read('/summary', signal)).sequence, 5);
});

test('replacing a slot suppresses obsolete responses even when transport ignores abort', async () => {
  const pending = [];
  const seen = [];
  const api = createAPI({fetcher: () => new Promise(resolve => pending.push(resolve))});
  const old = api.request('chart', '/old', data => seen.push(data), assert.fail);
  const fresh = api.request('chart', '/fresh', data => seen.push(data), assert.fail);
  pending[1](response('fresh'));
  await fresh;
  pending[0](response('old'));
  await old;
  assert.deepEqual(seen, ['fresh']);
});

test('tab cancellation guards all slots and does not report abort as an error', async () => {
  let resolve;
  const api = createAPI({fetcher: () => new Promise(done => { resolve = done; })});
  const request = api.request('settings', '/settings', assert.fail, assert.fail);
  api.cancelAll();
  resolve(response({}));
  await request;
});

test('invalidation prevents older pending net responses from repopulating the cache', async () => {
  let resolve;
  let calls = 0;
  const api = createAPI({fetcher: () => {
    calls++;
    if (calls === 1) return new Promise(done => { resolve = done; });
    return Promise.resolve(response('current'));
  }});
  const pending = api.read('/api/transactions/id');
  api.invalidate();
  resolve(response('previous-model'));
  await pending;
  assert.equal(await api.read('/api/transactions/id'), 'current');
  assert.equal(calls, 2);
});

test('request failures and invalid response consumers reach the visible error path', async () => {
  const failures = [];
  const api = createAPI({fetcher: async () => ({ok: false, status: 503})});
  await api.request('chart', '/unavailable', assert.fail, error => failures.push(error.message));
  assert.deepEqual(failures, ['HTTP 503']);
  const malformed = createAPI({fetcher: async () => response(null)});
  await malformed.request('chart', '/invalid', () => { throw new Error('Invalid'); }, error => failures.push(error.message));
  assert.equal(failures[1], 'Invalid');
});

test('settings POST sends explicit percentages, same-origin credentials, and server errors', async () => {
  let sent;
  const api = createAPI({fetcher: async (url, options) => {
    sent = {url, ...options};
    return response({net_model: {vat_percent: 19, store_fee_percent: 15}});
  }});
  await api.saveNetModel({vat_percent: 19, store_fee_percent: 15});
  assert.equal(sent.url, '/api/settings/net-model');
  assert.equal(sent.method, 'POST');
  assert.equal(sent.credentials, 'same-origin');
  assert.deepEqual(JSON.parse(sent.body), {vat_percent: 19, store_fee_percent: 15});
  const failure = createAPI({fetcher: async () => ({ok: false, json: async () => ({error: 'Rejected'})})});
  await assert.rejects(failure.saveNetModel({}), /Rejected/);
});

test('v2 preferences round trip without losing provider-specific selections', () => {
  const stored = {view: 'revenuecat', rcPeriod: '24m', rcAggregation: 'w', rcMetric: 'active_customers', adMonths: 7, adMetric: 'ctr'};
  const values = {'moneta.tabs.v2': JSON.stringify(stored)};
  const storage = memoryStorage(values);
  const state = loadState(storage);
  assert.deepEqual(state, stored);
  persistState(state, storage);
  assert.deepEqual(JSON.parse(values['moneta.tabs.v2']), stored);
  assert.equal(effectiveAggregation(state), 'd');
  assert.equal(state.rcAggregation, 'w');
  state.rcMetric = 'gross';
  assert.equal(effectiveAggregation(state), 'w');
});

test('legacy preferences migrate and corrupt/unavailable storage falls back safely', () => {
  const state = loadState(memoryStorage({'moneta.preferences': JSON.stringify({view: 'overview', source: 'rc', period: '3m', aggregation: 'd'})}));
  assert.equal(state.view, 'revenuecat');
  assert.equal(state.rcPeriod, '3m');
  assert.equal(loadState(memoryStorage({'moneta.tabs.v2': '{invalid'})).view, 'admob');
  assert.equal(loadState(null).rcMetric, 'gross');
  assert.doesNotThrow(() => persistState(state, null));
});

test('every selected metric sends one stable ID; active customers forces daily only', () => {
  const state = {rcPeriod: '24m', rcAggregation: 'm', adMonths: 24};
  for (const [id] of metricLists.revenuecat) {
    state.rcMetric = id;
    const params = chartParams('revenuecat', state);
    assert.equal(params.metric, id);
    assert.equal(params.aggregation, id === 'active_customers' ? 'd' : 'm');
    assert.equal(params.period, '24m');
  }
  for (const [id] of metricLists.admob) {
    state.adMetric = id;
    assert.deepEqual(chartParams('admob', state), {months: 24, metric: id});
  }
});

test('UTC dates, unknown values, currency and percentage units stay distinct', () => {
  assert.equal(date('2026-01-01'), '01.01.');
  assert.equal(date('invalid'), '—');
  assert.equal(metricValue(null, 'EUR'), '—');
  assert.equal(metricValue(2.5, 'percent'), '2,5 %');
  assert.equal(metricValue(2, 'count'), '2');
  assert.match(txMoney(3, 'USD'), /\$/);
  assert.match(txMoney(3, null), /Währung unbekannt/);
  assert.equal(escapeHTML('<script>'), '&lt;script&gt;');
  assert.match(modelCaption({vat_percent: 19, store_fee_percent: 15}), /19 % · Store 15 %/);
});
