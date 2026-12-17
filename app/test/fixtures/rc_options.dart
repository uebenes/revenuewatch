/// Anonymisierte, gekürzte Antworten von `GET /charts/{name}/options` und eines
/// Echtzeit-Abrufs für heute, nach der Live-Prüfung vom 2026-12-09 (siehe
/// docs/VERIFICATION.md, redesign-v2 1.1/1.2). Struktur echt, Werte synthetisch.
library;

import 'rc_charts.dart' show ts;

Map<String, Object?> _filter(String id, String name, List<List<String>> options) => {
  'object': 'chart_filter_option',
  'id': id,
  'display_name': name,
  'group_display_name': 'default',
  'options': [
    for (final o in options) {'id': o[0], 'display_name': o[1]},
  ],
};

const _resolutions = [
  {'id': '0', 'display_name': 'day'},
  {'id': '1', 'display_name': 'week'},
  {'id': '2', 'display_name': 'month'},
  {'id': '3', 'display_name': 'quarter'},
  {'id': '4', 'display_name': 'year'},
];

final _store = _filter('store', 'Store', [
  ['app_store', 'App Store'],
  ['play_store', 'Play Store'],
  ['stripe', 'Stripe'],
]);
final _product = _filter('product_id', 'Product', [
  ['prod0000000001', 'demo.monthly'],
  ['prod0000000002', 'demo.annual'],
]);
const _countries = [
  ['unknown', 'Unknown'],
  ['DE', 'Germany'],
  ['US', 'United States'],
];

Map<String, Object?> _options(List<Map<String, Object?>> filters) => {
  'object': 'chart_options',
  'resolutions': _resolutions,
  'segments': const <Object>[],
  'filters': filters,
  'user_selectors': const <String, Object?>{},
};

final revenueOptionsFixture = _options([
  _store,
  _filter('platform', 'Platform', [
    ['Android', 'Android'],
    ['iOS', 'iOS'],
  ]),
  _product,
  _filter('offering_identifier', 'Offering', [
    ['default', 'Default'],
  ]),
  _filter('country', 'Country', _countries),
  _filter('offering_identifier', 'Offering', [
    ['No offering', 'No offering'],
  ]),
]);

final mrrOptionsFixture = _options([_store, _product, _filter('first_country', 'First Country', _countries)]);

final customersNewOptionsFixture = _options([
  _filter('platform', 'Platform', [
    ['Android', 'Android'],
  ]),
  _filter('country', 'Country', _countries),
  _filter('first_country', 'First Country', _countries),
]);

/// `charts/revenue` mit `realtime=true`, start = end = heute: ein unvollständiger Punkt.
Map<String, Object?> revenueTodayFixture(DateTime todayUtc, double value) => {
  'object': 'chart_data',
  'resolution': 'day',
  'measures': [
    {'display_name': 'Revenue', 'unit': r'$'},
    {'display_name': 'Transactions', 'unit': '#'},
  ],
  'values': [
    {'cohort': ts(todayUtc.year, todayUtc.month, todayUtc.day), 'measure': 0, 'value': value, 'incomplete': true},
    {'cohort': ts(todayUtc.year, todayUtc.month, todayUtc.day), 'measure': 1, 'value': 1.0, 'incomplete': true},
  ],
  'unsupported_params': null,
};
