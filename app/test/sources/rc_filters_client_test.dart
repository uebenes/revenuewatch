// Client: realtime, filters, options (redesign-v2 Task 4.2) mit den Fixtures aus 1.2.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_options.dart';
import '../helpers/fake_http.dart';

void main() {
  late FakeAdapter http;
  late FakeClock clock;
  RevenueCatClient client() => RevenueCatClient(
    apiKey: 'sk_unitTestKey123456',
    projectId: 'proj',
    dio: fakeDio(http),
    clock: clock,
    chartLimiter: RateLimiter(clock: clock),
  );

  setUp(() {
    http = FakeAdapter();
    clock = FakeClock();
  });

  test('chart setzt realtime=true ausdrücklich, ohne Filter kein filters-Parameter', () async {
    http.path('/charts/revenue', const FakeReply(200, {'values': <Object>[]}));
    await client().chart('revenue', start: '2026-12-09', end: '2026-12-09', resolution: 0, currency: 'EUR');
    final q = http.requests.single.uri.queryParameters;
    expect(q['realtime'], 'true');
    expect(q.containsKey('filters'), isFalse);
  });

  test('chart sendet filters als JSON-Array [{name, values}]', () async {
    http.path('/charts/mrr', const FakeReply(200, {'values': <Object>[]}));
    final options = RcChartFilterOptions.fromJson(mrrOptionsFixture);
    final filters = const RcFilterSelection({RcFilterDimension.country: 'DE', RcFilterDimension.store: 'app_store'})
        .toApi(options);
    await client().chart(
      'mrr',
      start: '2026-11-01',
      end: '2026-11-30',
      resolution: 0,
      currency: 'EUR',
      filters: filters,
    );
    final sent = jsonDecode(http.requests.single.uri.queryParameters['filters']!) as List;
    expect(sent, [
      {
        'name': 'store',
        'values': ['app_store'],
      },
      {
        'name': 'first_country',
        'values': ['DE'],
      },
    ]);
  });

  test('options ruft /charts/{name}/options im gewählten Projekt ab, über den Limiter', () async {
    http.path('/charts/revenue/options', FakeReply(200, revenueOptionsFixture));
    final c = client();
    final json = await c.options('revenue');
    expect(http.requests.single.uri.path, '/v2/projects/proj/charts/revenue/options');
    expect(json['object'], 'chart_options');
  });

  group('Options → Dimensionen (Entscheidung 6)', () {
    test('Umsatz: store, country, product_id; doppelte Filter-IDs werden zusammengeführt', () {
      final o = RcChartFilterOptions.fromJson(revenueOptionsFixture);
      expect(o.dimensions[RcFilterDimension.store]!.filterId, 'store');
      expect(o.dimensions[RcFilterDimension.country]!.filterId, 'country');
      expect(o.dimensions[RcFilterDimension.product]!.filterId, 'product_id');
      expect(o.dimensions[RcFilterDimension.product]!.values, const [
        RcFilterValue('prod0000000001', 'demo.monthly'),
        RcFilterValue('prod0000000002', 'demo.annual'),
      ]);
    });

    test('MRR: Land über first_country', () {
      final o = RcChartFilterOptions.fromJson(mrrOptionsFixture);
      expect(o.dimensions[RcFilterDimension.country]!.filterId, 'first_country');
    });

    test('Neue Kunden: nur Land (country hat Vorrang), Store und Produkt nicht unterstützt', () {
      final o = RcChartFilterOptions.fromJson(customersNewOptionsFixture);
      expect(o.supports(RcFilterDimension.store), isFalse);
      expect(o.supports(RcFilterDimension.product), isFalse);
      expect(o.dimensions[RcFilterDimension.country]!.filterId, 'country');
    });

    test('nicht unterstützte Dimension oder unbekannter Wert wird nie gesendet', () {
      final o = RcChartFilterOptions.fromJson(customersNewOptionsFixture);
      expect(const RcFilterSelection({RcFilterDimension.store: 'app_store'}).toApi(o), isNull);
      expect(const RcFilterSelection({RcFilterDimension.country: 'XX'}).toApi(o), isNull);
    });

    test('kaputte Antwort → keine Filter', () {
      expect(RcChartFilterOptions.fromJson(const {'filters': 'x'}).dimensions, isEmpty);
      expect(RcChartFilterOptions.fromJson(const {}).dimensions, isEmpty);
    });
  });

  test('Filterschlüssel ist kanonisch (Reihenfolge egal), ungefiltert = leer', () {
    expect(rcFilterKey(null), '');
    final a = rcFilterKey([
      {
        'name': 'store',
        'values': ['b', 'a'],
      },
      {
        'name': 'country',
        'values': ['DE'],
      },
    ]);
    final b = rcFilterKey([
      {
        'name': 'country',
        'values': ['DE'],
      },
      {
        'name': 'store',
        'values': ['a', 'b'],
      },
    ]);
    expect(a, b);
    expect(a, isNotEmpty);
  });
}
