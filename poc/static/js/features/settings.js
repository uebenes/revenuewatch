import {
  $,
  text
} from '../core/dom.js';
import {
  valid,
  number,
  escapeHTML,
  coverageEnd,
  txCoverage
} from '../core/format.js';
/** Local settings read plus explicitly submitted server-persisted net assumptions. */
export function createSettings({
  state,
  api,
  onModelSaved
}) {
  const requestJSON = api.request;

  function loadSettings(force = false) {
    if (state.view !== 'settings') return;
    text('settings-status', 'Lädt …');
    $('net-fields').disabled = true;
    $('settings-data').replaceChildren();
    requestJSON('settings', '/api/settings', d => {
      if (!d?.security || !d.revenuecat || !d.admob) throw new Error('Ungültige Einstellungen');
      fillNetModel(d.net_model);
      const entries = [
        ['RevenueCat', d.revenuecat.configured ? 'Konfiguriert · nur lesend' :
          'Nicht konfiguriert'
        ],
        ['AdMob', d.admob.status === 'historical' ? 'Monatsimport · bis ' + coverageEnd(d
          .admob.coverage?.end) : 'Nicht verfügbar'],
        ['Transaktionen', txCoverage(d.transactions?.coverage || d.transactions)],
        ['Zugriff', (d.security.lan_only ? 'Privates LAN' :
          'Laut Server nicht LAN-begrenzt') + ' · ' + (d.security.password_required ?
            'Passwort erforderlich' : 'ohne Passwort')
        ],
        ['Währung', d.currency || 'Nicht angegeben']
      ];
      $('settings-data').innerHTML = '<dl class="definition">' + entries.map(([k, v]) =>
        '<dt>' + escapeHTML(k) + '</dt><dd>' + escapeHTML(v) + '</dd>').join('') + '</dl>';
      text('settings-status', '')
    }, e => text('settings-status', 'Nicht verfügbar · ' + e.message), force)
  }

  function netPreview() {
    const vat = $('net-vat').valueAsNumber,
      fee = $('net-fee').valueAsNumber;
    text('net-formula', valid(vat) && valid(fee) ? 'Brutto ÷ (1 + ' + number(vat) + ' %) × (1 − ' +
      number(fee) + ' %)' : '')
  }

  function fillNetModel(model) {
    if (!model || !valid(model.vat_percent) || !valid(model.store_fee_percent)) throw new Error(
      'Netto-Einstellungen fehlen');
    $('net-vat').value = String(model.vat_percent);
    $('net-fee').value = String(model.store_fee_percent);
    $('net-fields').disabled = false;
    netPreview()
  }
  ['net-vat', 'net-fee'].forEach(id => $(id).addEventListener('input', () => {
    netPreview();
    text('net-status', 'Noch nicht gespeichert')
  }));
  $('net-form').addEventListener('submit', async e => {
    e.preventDefault();
    if (!$('net-form').reportValidity()) return;
    $('net-save').disabled = true;
    text('net-status', 'Speichert …');
    try {
      const data = await api.saveNetModel({
        vat_percent: $('net-vat').valueAsNumber,
        store_fee_percent: $('net-fee').valueAsNumber
      });
      fillNetModel(data.net_model);
      api.invalidate();
      onModelSaved();
      text('net-status', 'Gespeichert');
    } catch (error) {
      text('net-status', 'Nicht gespeichert · ' + error.message)
    } finally {
      $('net-save').disabled = false
    }
  });
  $('settings-reload').addEventListener('click', () => loadSettings(true));
  return {
    enter: loadSettings
  };
}
