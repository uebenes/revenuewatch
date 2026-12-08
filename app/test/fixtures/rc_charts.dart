/// Synthetische Fixture-Antworten der RevenueCat-Charts-API (keine echten Daten).
library;

int ts(int y, int m, int d) => DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ 1000;

Map<String, Object?> chartFixture(List<String> measures, List<Map<String, Object?>> values, {List<Object>? segments}) =>
    {
      'object': 'chart_data',
      'measures': [
        for (final m in measures) {'display_name': m, 'unit': '#'},
      ],
      'values': values,
      'segments': ?segments,
    };

final revenueFixture = chartFixture(
  ['Revenue', 'Transactions'],
  [
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'value': 119.0},
    {'cohort': ts(2026, 7, 1), 'measure': 1, 'value': 3},
    {'cohort': ts(2026, 7, 2), 'measure': 0, 'value': 59.5},
    {'cohort': ts(2026, 7, 3), 'measure': 0, 'value': 10.0, 'incomplete': true},
  ],
);

final segmentedRevenueFixture = chartFixture(
  ['Revenue'],
  [
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'segment': 0, 'value': 100.0},
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'segment': 1, 'value': 60.0},
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'segment': 2, 'value': 40.0},
  ],
  segments: [
    {'display_name': 'Total', 'is_total': true},
    {'display_name': 'App Store'},
    {'display_name': 'Play Store'},
  ],
);

final mrrFixture = chartFixture(
  ['MRR'],
  [
    {'cohort': ts(2026, 5, 1), 'measure': 0, 'value': 1000.0},
    {'cohort': ts(2026, 6, 1), 'measure': 0, 'value': 1100.0},
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'value': 1150.0},
  ],
);

final activesFixture = chartFixture(
  ['Actives', 'Actives Movement'],
  [
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'value': 210},
    {'cohort': ts(2026, 7, 1), 'measure': 1, 'value': 4},
  ],
);

final newCustomersFixture = chartFixture(
  ['New Customers'],
  [
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'value': 40},
    {'cohort': ts(2026, 7, 2), 'measure': 0, 'value': 35},
  ],
);

final activeCustomersFixture = chartFixture(
  ['Active Customers'],
  [
    for (var d = 18; d <= 31; d++) {'cohort': ts(2026, 7, d), 'measure': 0, 'value': 500 + d},
  ],
);

final churnFixture = chartFixture(
  ['Not Churn', 'Churn Rate'],
  [
    {'cohort': ts(2026, 7, 1), 'measure': 0, 'value': 99},
    {'cohort': ts(2026, 7, 1), 'measure': 1, 'value': 4.2},
    {'cohort': ts(2026, 7, 2), 'measure': 1, 'value': 8, 'incomplete': true},
  ],
);

final arpuFixture = chartFixture(
  ['Realized LTV (30 days) / Customer', 'Customers'],
  [
    {'cohort': ts(2026, 5, 1), 'measure': 0, 'value': 1.25},
    {'cohort': ts(2026, 7, 20), 'measure': 0, 'value': 0.4},
  ],
);

final overviewFixture = <String, Object?>{
  'object': 'overview_metrics',
  'metrics': [
    {'id': 'active_trials', 'value': 12, 'period': 'P0D'},
    {'id': 'active_subscriptions', 'value': 210, 'period': 'P0D'},
    {'id': 'mrr', 'value': 1150.5, 'period': 'P0D', 'unit': r'$'},
    {'id': 'revenue', 'value': 2300.0, 'period': 'P28D'},
    {'id': 'active_users', 'value': 987, 'period': 'P28D'},
  ],
};
