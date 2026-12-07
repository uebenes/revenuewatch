/** Composition root: shared services, lazy view lifecycle and keyboard navigation. */
import {
  $
} from './js/core/dom.js';
import {
  tabs
} from './js/core/metrics.js';
import {
  loadState,
  persistState
} from './js/core/state.js';
import {
  createAPI
} from './js/core/api.js';
import {
  createOverview
} from './js/features/overview.js';
import {
  createTransactions
} from './js/features/transactions.js';
import {
  createSettings
} from './js/features/settings.js';

// Storage access itself may throw in private/blocked browsing contexts.
let storage;
try {
  storage = window.localStorage;
} catch (_) {
  storage = null;
}
const state = loadState(storage);
const api = createAPI();
const persist = () => persistState(state, storage);
const overview = createOverview({
  state,
  api,
  persist
});
const transactions = createTransactions({
  state,
  api
});
const settings = createSettings({
  state,
  api,
  onModelSaved: transactions.invalidate
});

function view(next) {
  if (!tabs.includes(next)) return;
  api.cancelAll();
  transactions.suspend();
  overview.suspend();
  state.view = next;
  persist();
  document.querySelectorAll('[data-view]').forEach(button => {
    const active = button.dataset.view === next;
    button.classList.toggle('active', active);
    button.setAttribute('aria-selected', String(active));
    button.tabIndex = active ? 0 : -1;
  });
  document.querySelectorAll('.view').forEach(panel => {
    panel.hidden = panel.id !== next;
  });
  overview.syncControls();
  if (next === 'admob' || next === 'revenuecat') overview.enter(next);
  else if (next === 'transactions') transactions.enter();
  else settings.enter();
}
for (const button of document.querySelectorAll('[data-view]')) {
  button.addEventListener('click', () => view(button.dataset.view));
  button.addEventListener('keydown', event => {
    const index = tabs.indexOf(button.dataset.view);
    let next;
    if (event.key === 'ArrowRight') next = (index + 1) % tabs.length;
    else if (event.key === 'ArrowLeft') next = (index + tabs.length - 1) % tabs.length;
    else if (event.key === 'Home') next = 0;
    else if (event.key === 'End') next = tabs.length - 1;
    else return;
    event.preventDefault();
    view(tabs[next]);
    $('tab-' + tabs[next]).focus();
  });
}
view(state.view);
