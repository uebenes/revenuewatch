import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_charts.dart';
import '../helpers/fake_http.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  final range = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31));
  final clock = FakeClock(DateTime.utc(2026, 8, 15, 12));

  RealRevenueCatRepository repo({String currency = 'EUR'}) => RealRevenueCatRepository(
    db: db,
    project: 'proj',
    currency: currency,
    clock: clock,
    client: () async => RevenueCatClient(
      apiKey: 'sk_test',
      projectId: 'proj',
      dio: fakeDio(http),
      clock: FakeClock(),
      chartLimiter: RateLimiter(clock: FakeClock()),
    ),
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
  });
  tearDown(() => db.close());

  final fixtures = {
    RcMetric.gross: ('revenue', revenueFixture, [119.0, 59.5]),
    RcMetric.net: ('revenue', revenueFixture, [119.0, 59.5]),
    RcMetric.newCustomers: ('customers_new', newCustomersFixture, null),
    RcMetric.activeCustomers: ('customers_active', activeCustomersFixture, null),
    RcMetric.mrr: ('mrr', mrrFixture, null),
    RcMetric.subscriptions: ('actives', activesFixture, null),
    RcMetric.churn: ('churn', churnFixture, [4.2]),
    RcMetric.arpu: ('ltv_per_customer', arpuFixture, <double>[]), // Mai außerhalb, Juli unreif
  };

  for (final e in fixtures.entries) {
    test('${e.key.name}: Abruf der Chart ${e.value.$1}, Persistenz, Cache-Lesen', () async {
      http.path('/charts/${e.value.$1}', FakeReply(200, e.value.$2));
      final r = repo();
      expect(await r.cachedSeries(e.key, range, Resolution.day), isNull);
      await r.fetchSeries(e.key, range, Resolution.day);
      final s = (await r.cachedSeries(e.key, range, Resolution.day))!;
      expect(s.currency, 'EUR');
      final expected = extractRcPoints(
        e.value.$2,
        rcMetricDefs[e.key]!.measure,
        range,
        cohortMaturity: rcMetricDefs[e.key]!.cohortMaturity,
        today: clock.now(),
      );
      expect(s.points.map((p) => p.value), expected.points.map((p) => p.value));
      expect(s.excluded, expected.excluded);
      if (e.value.$3 != null) expect(s.points.map((p) => p.value), e.value.$3);
      final q = http.requests.single.uri.queryParameters;
      expect(q['resolution'], '0'); // native Tagesauflösung
      expect(q['currency'], 'EUR');
    });
  }

  test('Netto teilt den Brutto-Abruf; erneuter Abruf ersetzt, addiert nie', () async {
    http.path('/charts/revenue', FakeReply(200, revenueFixture));
    final r = repo();
    await r.fetchSeries(RcMetric.gross, range, Resolution.day);
    await r.fetchSeries(RcMetric.gross, range, Resolution.day);
    expect((await r.cachedSeries(RcMetric.net, range, Resolution.day))!.points.map((p) => p.value), [119.0, 59.5]);
  });

  test('Native Wochen-/Monatsauflösung wird angefordert', () async {
    http.path('/charts/churn', FakeReply(200, churnFixture));
    await repo().fetchSeries(RcMetric.churn, range, Resolution.week);
    await repo().fetchSeries(RcMetric.churn, range, Resolution.month);
    expect(http.requests.map((r) => r.uri.queryParameters['resolution']), ['1', '2']);
  });

  test('Negative Churn-Rate von RevenueCat bleibt unverändert', () async {
    http.path(
      '/charts/churn',
      FakeReply(
        200,
        chartFixture(
          ['Churn Rate'],
          [
            {'cohort': ts(2026, 7, 4), 'measure': 0, 'value': -2.0},
          ],
        ),
      ),
    );
    await repo().fetchSeries(RcMetric.churn, range, Resolution.day);
    expect((await repo().cachedSeries(RcMetric.churn, range, Resolution.day))!.points.single.value, -2.0);
  });

  test('Cache je Währung getrennt', () async {
    http.path('/charts/revenue', FakeReply(200, revenueFixture));
    await repo().fetchSeries(RcMetric.gross, range, Resolution.day);
    expect(await repo(currency: 'USD').cachedSeries(RcMetric.gross, range, Resolution.day), isNull);
  });

  test('Kacheln aus /metrics/overview, unabhängig von der Kurve gecacht', () async {
    http.path('/metrics/overview', FakeReply(200, overviewFixture));
    http.path('/charts/mrr', const FakeReply(500));
    final r = repo();
    await r.fetchOverview();
    await expectLater(r.fetchSeries(RcMetric.mrr, range, Resolution.day), throwsA(isA<SourceException>()));
    final o = (await r.cachedOverview())!;
    expect(o.mrr, 1150.5);
    expect(o.activeSubscriptions, 210);
    expect(o.activeCustomers28d, 987);
    expect(o.fetchedAt, clock.now());
    expect(await r.cachedSeries(RcMetric.mrr, range, Resolution.day), isNull);
  });

  test('Fehlgeschlagener Kurvenabruf behält den letzten Stand', () async {
    http.sequence('/charts/revenue', [FakeReply(200, revenueFixture), const FakeReply(401)]);
    final r = repo();
    await r.fetchSeries(RcMetric.gross, range, Resolution.day);
    await expectLater(r.fetchSeries(RcMetric.gross, range, Resolution.day), throwsA(isA<SourceException>()));
    expect((await r.cachedSeries(RcMetric.gross, range, Resolution.day))!.points, hasLength(2));
  });
}
