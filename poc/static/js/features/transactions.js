import {
  $,
  text,
  txNode
} from '../core/dom.js';
import {
  valid,
  number,
  txMoney,
  txCoverage,
  txStamp,
  txDay,
  txStore,
  txType,
  txStatus
} from '../core/format.js';
import {
  txBadge,
  txStoreLabel
} from './transaction-ui.js';
import {
  createTransactionDetail
} from './transaction-detail.js';
/** Independent paged transaction index; no provider resync or synthetic amounts. */
export function createTransactions({
  state,
  api
}) {
  const cachedRead = api.read;
  const detail = createTransactionDetail({
    api
  });
  const openTransaction = detail.open;
  // Transaction state is independent of the dashboard's reporting period and amount mode.
  const tx = {
    period: 'recent',
    q: '',
    store: 'all',
    type: 'all',
    country: 'all',
    items: [],
    groups: new Map(),
    data: null,
    page: 0,
    busy: false,
    loaded: false,
    request: 0,
    controller: null,
    failedMore: false
  };

  function txOptions(id, values, label) {
    const el = $(id),
      current = tx[id.slice(3)];
    const all = el.options[0].textContent;
    el.replaceChildren(new Option(all, 'all'));
    const options = [...new Set([...(Array.isArray(values) ? values : []), ...(current !== 'all' ? [
      current
    ] : [])])];
    options.forEach(v => el.add(new Option(label(v), v)));
    el.value = current
  }
  for (let i = 1; i <= 24; i++) $('tx-months').append(new Option('Letzte ' + i + ' ' + (i === 1 ?
    'Monat' : 'Monate'), i + 'm'));

  function renderTransactions() {
    const d = tx.data,
      list = $('tx-list');
    list.replaceChildren();
    if (!d) return;
    text('tx-sum', txMoney(d.summary?.amount_eur, 'EUR'));
    text('tx-count', number(d.summary?.count) + ' indexierte, gefilterte Käufe' + (d.summary
      ?.other_currencies ? ' · weitere Währungen enthalten' : ''));
    text('tx-coverage', txCoverage(d.coverage));
    text('tx-sync', 'Letzter Indexstand: ' + txStamp(d.coverage?.updated_at));
    text('tx-message', '');
    const byDay = new Map();
    tx.items.forEach(row => {
      const day = row.purchased_at && !Number.isNaN(Date.parse(row.purchased_at)) ? new Date(row
        .purchased_at).toISOString().slice(0, 10) : row.date;
      const rows = byDay.get(day) || [];
      rows.push(row);
      byDay.set(day, rows)
    });
    [...byDay.keys()].sort((a, b) => String(b).localeCompare(String(a))).forEach(day => {
      const section = txNode('section', 'tx-day'),
        head = txNode('div', 'tx-day-head'),
        group = tx.groups.get(day);
      head.append(txNode('h2', '', txDay(day) + ' · UTC'));
      head.append(txNode('p', '', group ? number(group.count) + ' indexiert · ' + txMoney(group
          .amount_eur, 'EUR') + (group.other_currencies ? ' + weitere Währungen' : '') :
        'Keine indexierte Tagessumme geliefert'));
      section.append(head);
      const rows = txNode('div', 'tx-rows');
      byDay.get(day).sort((a, b) => String(b.purchased_at).localeCompare(String(a
        .purchased_at))).forEach(row => {
        const button = txNode('button', 'tx-row');
        button.type = 'button';
        button.setAttribute('aria-haspopup', 'dialog');
        const product = txNode('span');
        product.append(txNode('strong', '', row.product || 'Produkt nicht angegeben'),
          txNode('small', '', row.customer_id || 'Kunde nicht angegeben'));
        const context = txNode('span', 'tx-context');
        const storeLine = txNode('small');
        storeLine.append(txStoreLabel(row.store, row.country || 'Land unbekannt'));
        context.append(txBadge(row.type, row.status), storeLine);
        const price = txNode('span', 'tx-price', txMoney(row.amount, row.currency));
        price.append(txNode('small', '', txStatus(row.status) + ' · Details →'));
        button.append(product, context, price);
        button.addEventListener('click', () => openTransaction(row.id));
        rows.append(button)
      });
      section.append(rows);
      list.append(section)
    });
    $('tx-empty').hidden = tx.items.length !== 0;
    $('tx-more').hidden = !d.has_more;
    text('tx-page-info', number(tx.items.length) + ' von ' + number(d.total) +
      ' indexierten Treffern geladen');
    txOptions('tx-store', d.filters?.stores, txStore);
    txOptions('tx-type', d.filters?.types, txType);
    txOptions('tx-country', d.filters?.countries, v => v);
  }
  async function loadTransactions(more = false, force = false) {
    if (state.view !== 'transactions') return;
    if (more && tx.busy) return;
    clearTimeout(txSearchTimer);
    const request = ++tx.request;
    tx.controller?.abort();
    tx.controller = new AbortController();
    tx.busy = true;
    tx.failedMore = more;
    tx.loaded = false;
    if (!more) {
      tx.items = [];
      tx.groups.clear();
      tx.page = 0;
      tx.data = null;
      $('tx-list').replaceChildren();
      text('tx-sum', '—');
      text('tx-count', 'Indexierte, gefilterte Käufe');
      text('tx-coverage', 'Die Abdeckung des Kaufindex wird geprüft.');
      text('tx-sync', 'Letzter Indexstand: wird geprüft');
      text('tx-message', '');
      text('tx-page-info', '');
      $('tx-more').hidden = true
    }
    text('tx-period-label', $('tx-period').selectedOptions[0].textContent + ' · UTC');
    $('tx-error').hidden = true;
    $('tx-empty').hidden = true;
    $('tx-loading').hidden = false;
    $('tx-list').setAttribute('aria-busy', 'true');
    $('tx-more').disabled = true;
    $('tx-reload').disabled = true;
    const page = more ? tx.page + 1 : 1,
      params = new URLSearchParams({
        period: tx.period,
        page: String(page),
        limit: '25',
        q: tx.q,
        store: tx.store,
        type: tx.type,
        country: tx.country
      });
    try {
      const d = await cachedRead('/api/transactions?' + params, tx.controller.signal, force);
      if (!d || !Array.isArray(d.items) || !Array.isArray(d.groups) || !Number.isInteger(d
        .total) || d.page !== page || typeof d.has_more !== 'boolean' || !d.summary || !d.coverage
        ) throw new Error('Ungültige Transaktionsantwort');
      if (request !== tx.request) return;
      const items = new Map(tx.items.map(row => [row.id, row]));
      d.items.forEach(row => items.set(row.id, row));
      tx.items = [...items.values()];
      d.groups.forEach(group => tx.groups.set(group.date, group));
      tx.data = d;
      tx.page = d.page;
      tx.loaded = true;
      renderTransactions();
    } catch (error) {
      if (request !== tx.request || error.name === 'AbortError') return;
      text('tx-error-text', (more ?
        'Weitere Käufe konnten nicht geladen werden. Die bisherige Seite bleibt sichtbar. ' :
        'Käufe konnten nicht geladen werden. Keine Ersatzwerte. ') + error.message);
      $('tx-error').hidden = false;
      if (!more) {
        text('tx-coverage', 'Indexabdeckung konnte nicht geprüft werden.');
        text('tx-sync', 'Letzter Indexstand: nicht verfügbar')
      }
    } finally {
      if (request === tx.request) {
        tx.busy = false;
        $('tx-loading').hidden = true;
        $('tx-list').setAttribute('aria-busy', 'false');
        $('tx-more').disabled = false;
        $('tx-reload').disabled = false
      }
    }
  }
  let txSearchTimer = null;
  ['period', 'store', 'type', 'country'].forEach(key => $('tx-' + key).addEventListener('change',
    e => {
      tx[key] = e.target.value;
      tx.q = $('tx-q').value.trim();
      loadTransactions()
    }));
  $('tx-q').addEventListener('input', e => {
    tx.q = e.target.value.trim();
    clearTimeout(txSearchTimer);
    tx.controller?.abort();
    ++tx.request;
    tx.busy = false;
    tx.loaded = false;
    $('tx-list').replaceChildren();
    tx.items = [];
    tx.data = null;
    tx.groups.clear();
    text('tx-sum', '—');
    text('tx-count', 'Indexierte, gefilterte Käufe');
    text('tx-page-info', '');
    text('tx-coverage', 'Die Abdeckung dieser Suche wird geprüft.');
    text('tx-message', '');
    $('tx-empty').hidden = true;
    $('tx-error').hidden = true;
    $('tx-more').hidden = true;
    $('tx-loading').hidden = false;
    txSearchTimer = setTimeout(() => loadTransactions(), 350)
  });
  $('tx-reload').addEventListener('click', () => {
    api.invalidate('/api/transactions');
    loadTransactions(false, true)
  });
  $('tx-retry').addEventListener('click', () => loadTransactions(tx.failedMore));
  $('tx-more').addEventListener('click', () => loadTransactions(true));

  function suspend() {
    clearTimeout(txSearchTimer);
    tx.controller?.abort();
    ++tx.request;
    tx.busy = false;
    detail.close();
  }

  function invalidate() {
    suspend();
    detail.invalidate();
    tx.loaded = false;
    tx.data = null;
    tx.items = [];
    tx.groups.clear();
    tx.page = 0;
    $('tx-list').replaceChildren();
  }
  return {
    enter() {
      if (!tx.loaded) loadTransactions();
      else renderTransactions();
    },
    suspend,
    invalidate
  };
}
