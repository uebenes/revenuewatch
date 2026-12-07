import {
  txNode
} from '../core/dom.js';
import {
  txStore,
  txType
} from '../core/format.js';
/** Shared list/drawer badges and known-store local icons. */
export function txStoreLabel(store, country = null) {
  const label = txNode('span', 'store-label'),
    platform = ({
      app_store: 'apple',
      play_store: 'android'
    })[store];
  if (platform) {
    const icon = document.createElement('img');
    icon.src = '/assets/platform/' + platform + '.svg';
    icon.alt = '';
    icon.setAttribute('aria-hidden', 'true');
    icon.className = 'platform-icon platform-' + platform;
    icon.width = 18;
    icon.height = 18;
    label.append(icon)
  }
  label.append(document.createTextNode(txStore(store) + (country ? ' · ' + country : '')));
  return label
}
export function txBadge(type, status) {
  const tone = status === 'refunded' ? 'refund' : ({
    INITIAL_PURCHASE: 'initial',
    RENEWAL: 'renewal',
    NON_RENEWING_PURCHASE: 'one-time',
    PRODUCT_CHANGE: 'change',
    REFUND: 'refund'
  })[type] || 'unknown';
  return txNode('strong', 'event-pill event-' + tone, status === 'refunded' ? 'Erstattung · ' +
    txType(type) : txType(type))
}
export function txDefinitions(root, entries) {
  const dl = txNode('dl', 'definition');
  entries.forEach(([key, value]) => {
    const dd = txNode('dd');
    if (value instanceof Node) dd.append(value);
    else dd.textContent = value ?? '—';
    dl.append(txNode('dt', '', key), dd)
  });
  root.append(dl)
}
