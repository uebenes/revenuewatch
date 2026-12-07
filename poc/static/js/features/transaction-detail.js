import {
  $,
  txNode
} from '../core/dom.js';
import {
  txMoney,
  txStamp,
  txStatus,
  txCoverage,
  modelCaption
} from '../core/format.js';
import {
  txStoreLabel,
  txBadge,
  txDefinitions
} from './transaction-ui.js';
/** Own the accessible modal, its focus lifecycle and detail request. */
export function createTransactionDetail({
  api
}) {
  const cachedRead = api.read;
  let txDetailRequest = 0,
    txDetailController = null,
    txReturnFocus = null;

  function txDetailSection(title) {
    const el = txNode('section', 'drawer-section');
    el.append(txNode('h3', '', title));
    $('tx-detail').append(el);
    return el
  }
  async function openTransaction(id) {
    const request = ++txDetailRequest;
    txDetailController?.abort();
    txDetailController = new AbortController();
    txReturnFocus = document.activeElement;
    $('tx-backdrop').hidden = false;
    document.querySelector('.main').inert = true;
    document.querySelector('.sidebar').inert = true;
    document.body.style.overflow = 'hidden';
    $('tx-drawer').scrollTop = 0;
    $('tx-close').focus();
    $('tx-detail').replaceChildren(txNode('p', '', 'Kaufdetails werden geladen …'));
    try {
      const d = await cachedRead('/api/transactions/' + encodeURIComponent(id), txDetailController
        .signal);
      if (!d?.item || d.item.id !== id) throw new Error('Ungültige Detailantwort');
      if (request !== txDetailRequest) return;
      const r = d.item,
        original = r.original_currency_revenue || {},
        subscription = r.subscription || {},
        event = r.event;
      const root = $('tx-detail');
      root.replaceChildren(txNode('p', 'tx-amount', txMoney(r.amount, r.currency)), txNode('p',
        '', r.product || 'Produkt nicht angegeben'));
      const main = txDetailSection('Der Kauf');
      txDefinitions(main, [
        ['Kaufzeitpunkt', txStamp(r.purchased_at)],
        ['Store', txStoreLabel(r.store)],
        ['Ereignis', txBadge(event?.type || r.type, r.status)],
        ['Land · ISO', r.country || 'Nicht angegeben'],
        ['Zahlungsstatus', txStatus(r.status)],
        ['Kunden-ID', r.customer_id],
        ['Transaktions-ID', r.transaction_id],
        ['Abo-ID', r.subscription_id],
        ['Ablauf laut Kauf', txStamp(r.expiration_at)],
        ['Effektiver Ablauf', txStamp(r.effective_expiration_at)],
        ['Periodentyp', event?.period_type],
        ['Verlängerungsnummer', event?.renewal_number]
      ]);
      const financial = txDetailSection('Originalbeträge · laut Quelle');
      financial.append(txNode('p', '', 'Originalwährung · keine Umrechnung.'));
      txDefinitions(financial, [
        ['Währung', original.currency],
        ['Brutto', txMoney(original.gross, original.currency)],
        ['Steuer', txMoney(original.tax, original.currency)],
        ['Store-Provision', txMoney(original.commission, original.currency)],
        ['Erlös · Proceeds', txMoney(original.proceeds, original.currency)]
      ]);
      const model = txDetailSection('Netto-Modell · separat');
      model.append(txNode('p', 'tx-amount', txMoney(r.net_model_eur, 'EUR')), txNode('p', '',
        modelCaption(d.net_model) + ' · keine Auszahlung.'));
      const current = txDetailSection('Abo · aktueller Zustand');
      current.append(txNode('p', '', 'Heutiger Stand.'));
      txDefinitions(current, [
        ['Aktueller Status', subscription.status],
        ['Auto-Verlängerung', subscription.auto_renewal_status],
        ['Aktueller Zugriff', subscription.gives_access === true ? 'Ja' : subscription
          .gives_access === false ? 'Nein' : 'Nicht angegeben'
        ],
        ['Aktuelle Periode endet', txStamp(subscription.current_period_ends_at)]
      ]);
      const source = txDetailSection('Herkunft & Indexstand');
      txDefinitions(source, [
        ['Quelle', d.source || r.source],
        ['Detail aktualisiert', txStamp(d.updated_at)],
        ['Letzter Indexstand', txStamp(d.coverage?.updated_at)]
      ]);
      source.append(txNode('p', 'note-block', txCoverage(d.coverage)));
    } catch (error) {
      if (request !== txDetailRequest || error.name === 'AbortError') return;
      const root = $('tx-detail');
      root.replaceChildren(txNode('p', '', 'Kaufdetails konnten nicht geladen werden. ' + error
        .message));
      const retry = txNode('button', 'btn', 'Erneut versuchen');
      retry.addEventListener('click', () => {
        const focus = txReturnFocus;
        openTransaction(id);
        txReturnFocus = focus
      });
      root.append(retry)
    }
  }

  function closeTransaction() {
    ++txDetailRequest;
    txDetailController?.abort();
    $('tx-backdrop').hidden = true;
    document.querySelector('.main').inert = false;
    document.querySelector('.sidebar').inert = false;
    document.body.style.overflow = '';
    if (txReturnFocus?.isConnected) txReturnFocus.focus();
    else document.querySelector('[data-view="transactions"]').focus()
  }
  $('tx-close').addEventListener('click', closeTransaction);
  $('tx-backdrop').addEventListener('click', e => {
    if (e.target === $('tx-backdrop')) closeTransaction()
  });
  document.addEventListener('keydown', e => {
    if ($('tx-backdrop').hidden) return;
    if (e.key === 'Escape') {
      e.preventDefault();
      closeTransaction()
    } else if (e.key === 'Tab') {
      const nodes = [...$('tx-drawer').querySelectorAll(
          'button:not(:disabled),[href],input,select,[tabindex="0"]')].filter(el => el
          .getClientRects().length),
        first = nodes[0],
        last = nodes[nodes.length - 1];
      if (e.shiftKey && (document.activeElement === first || !$('tx-drawer').contains(document
          .activeElement))) {
        e.preventDefault();
        last.focus()
      } else if (!e.shiftKey && (document.activeElement === last || !$('tx-drawer').contains(
          document.activeElement))) {
        e.preventDefault();
        first.focus()
      }
    }
  });
  return {
    open: openTransaction,
    close() {
      if (!$('tx-backdrop').hidden) closeTransaction();
    },
    invalidate() {
      ++txDetailRequest;
      txDetailController?.abort();
      $('tx-detail').replaceChildren();
      if (!$('tx-backdrop').hidden) closeTransaction();
    }
  };
}
