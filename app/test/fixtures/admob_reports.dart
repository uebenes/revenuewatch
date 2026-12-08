/// Synthetische AdMob-Antworten (keine echten Daten).
library;

import 'dart:convert';

Map<String, Object?> reportRow(
  String date,
  String app,
  String platform, {
  int micros = 1000000,
  int imp = 100,
  int req = 200,
  int matched = 150,
  int clicks = 2,
  String name = 'Fixture App',
}) => {
  'row': {
    'dimensionValues': {
      'DATE': {'value': date},
      'APP': {'value': app, 'displayLabel': name},
      'PLATFORM': {'value': platform},
    },
    'metricValues': {
      'ESTIMATED_EARNINGS': {'microsValue': '$micros'},
      'IMPRESSIONS': {'integerValue': '$imp'},
      'AD_REQUESTS': {'integerValue': '$req'},
      'MATCHED_REQUESTS': {'integerValue': '$matched'},
      'CLICKS': {'integerValue': '$clicks'},
    },
  },
};

String reportJson(List<Map<String, Object?>> rows, {String currency = 'EUR'}) => jsonEncode([
  {
    'header': {
      'dateRange': {
        'startDate': {'year': 2026, 'month': 8, 'day': 1},
        'endDate': {'year': 2026, 'month': 8, 'day': 3},
      },
      'localizationSettings': {'currencyCode': currency, 'languageCode': 'en-US'},
    },
  },
  ...rows,
  {
    'footer': {'matchingRowCount': rows.length},
  },
]);

const androidApp = 'ca-app-pub-1111111111111111~1111111111';
const iosApp = 'ca-app-pub-1111111111111111~2222222222';
