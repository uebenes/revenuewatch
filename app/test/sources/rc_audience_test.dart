import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/sources/revenuecat/audience.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_audience.dart';
import '../helpers/fake_http.dart';

void main() {
  test('Parser übernimmt nur erlaubte Felder, E-Mail wird verworfen', () {
    final p = parseAudiencePreview(
      audiencePreviewReply([
        audienceMember('u1', email: fixtureEmail, totalSpent: 79.988),
        audienceMember('u2', status: 'expired', totalSpent: null),
      ], total: 2),
    );
    expect(p.totalCustomers, 2);
    expect(p.complete, isTrue);
    expect(p.members.map((m) => m.appUserId), ['u1', 'u2']);
    expect(p.members.first.totalSpent, 79.988);
    expect(p.members.first.currency, 'EUR');
    expect(p.members.first.firstSeenAt, 1766318820000);
    expect(p.members.last.status, 'expired');
    expect(p.members.last.totalSpent, isNull);
    final dump = [
      for (final m in p.members) [m.appUserId, m.status, m.totalSpent, m.currency, m.firstSeenAt, m.lastSeenAt],
    ];
    expect(jsonEncode(dump), isNot(contains(fixtureEmail)));
  });

  test('abgeschnittenes oder geschätztes Sample ist nicht vollständig', () {
    expect(parseAudiencePreview(audiencePreviewReply([audienceMember('a')], total: 180)).complete, isFalse);
    expect(parseAudiencePreview(audiencePreviewReply([audienceMember('a')], approx: true)).complete, isFalse);
  });

  test('unvollständige Antworten werden abgelehnt', () {
    final invalid = isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.invalidResponse);
    final ok = audiencePreviewReply([audienceMember('a')]);
    for (final bad in <Map<String, Object?>>[
      {...ok}..remove('stats'),
      {...ok}..remove('customer_sample'),
      {
        ...ok,
        'stats': {'is_approximate': false},
      },
      {
        ...ok,
        'customer_sample': [
          {'status': 'active'},
        ],
      },
      {...ok, 'customer_sample': 'x'},
    ]) {
      expect(() => parseAudiencePreview(bad), throwsA(invalid));
    }
  });

  test('firstPurchaseAt between: Tagesformat als JSON-String', () {
    final c = AudienceCondition.firstPurchaseBetween(DateTime.utc(2026, 1, 2, 23), DateTime.utc(2026, 12, 23));
    expect(c.toJson(), {'field': 'firstPurchaseAt', 'operator': 'between', 'value': '{"from":"2026-01-02","to":"2026-12-23"}'});
  });

  group('Client', () {
    late FakeAdapter http;
    late FakeClock clock;
    late RateLimiter chartLimiter;
    RevenueCatClient client() => RevenueCatClient(
      apiKey: 'sk_unitTestKey123456',
      projectId: 'proj',
      dio: fakeDio(http),
      clock: clock,
      chartLimiter: chartLimiter,
      audienceLimiter: RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock),
    );

    setUp(() {
      http = FakeAdapter();
      clock = FakeClock();
      chartLimiter = RateLimiter(clock: clock);
    });

    test('POST an die Preview mit Regeln im Body', () async {
      http.path('/audiences/actions/preview', FakeReply(200, audiencePreviewReply([audienceMember('a')])));
      final p = await client().audiencePreview([
        AudienceCondition.firstPurchaseBetween(DateTime.utc(2026), DateTime.utc(2026, 2)),
      ]);
      expect(p.members.single.appUserId, 'a');
      final r = http.requests.single;
      expect(r.method, 'POST');
      expect(r.uri.toString(), 'https://api.revenuecat.com/v2/projects/proj/audiences/actions/preview');
      expect(r.headers['Authorization'], 'Bearer sk_unitTestKey123456');
      final body = r.data as Map;
      expect(((body['rules'] as Map)['groups'] as List).single, {
        'conditions': [
          {'field': 'firstPurchaseAt', 'operator': 'between', 'value': '{"from":"2026-01-01","to":"2026-02-01"}'},
        ],
      });
    });

    test('429 mit Retry-After: wartet und wiederholt', () async {
      http.sequence('/audiences/', [
        const FakeReply(429, {'backoff_ms': 10000}, {'retry-after': '10'}),
        FakeReply(200, audiencePreviewReply([])),
      ]);
      final p = await client().audiencePreview(const []);
      expect(p.totalCustomers, 0);
      expect(http.requests, hasLength(2));
      expect(clock.sleeps.any((d) => d >= const Duration(seconds: 10)), isTrue);
    });

    test('5xx wird wiederholt', () async {
      http.sequence('/audiences/', [const FakeReply(503), FakeReply(200, audiencePreviewReply([]))]);
      await client().audiencePreview(const []);
      expect(http.requests, hasLength(2));
    });

    test('403 ohne Wiederholung als forbidden', () async {
      http.path('/audiences/', const FakeReply(403, {'type': 'authorization_error'}));
      await expectLater(
        client().audiencePreview(const []),
        throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.forbidden)),
      );
      expect(http.requests, hasLength(1));
    });

    test('Pfad eines fremden Projekts wird abgelehnt', () async {
      await expectLater(
        client().post('/projects/other/audiences/actions/preview', const {}),
        throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.unsafeRequest)),
      );
      expect(http.requests, isEmpty);
    });

    test('Audience-Limiter: höchstens 60 pro Minute, Charts werden nicht gebremst', () async {
      http.path('/audiences/', FakeReply(200, audiencePreviewReply([])));
      http.path('/metrics/overview', const FakeReply(200, {'metrics': <Object>[]}));
      final c = client();
      final start = clock.now();
      final times = <DateTime>[];
      for (var i = 0; i < 61; i++) {
        await c.audiencePreview(const []);
        times.add(clock.now());
      }
      expect(times[59].difference(start), lessThan(const Duration(minutes: 1)));
      expect(times[60].difference(start), greaterThanOrEqualTo(const Duration(minutes: 1)));
      // Charts-Limiter ist unabhängig: die erste Charts-Anfrage wartet nicht.
      final before = clock.now();
      await c.overview(currency: 'EUR');
      expect(clock.now(), before);
    });

    test('jedes Fenster von 60 s enthält höchstens 60 Audience-Anfragen', () async {
      final limiter = RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock);
      final times = <DateTime>[];
      for (var i = 0; i < 150; i++) {
        await limiter.acquire();
        times.add(clock.now());
      }
      for (var i = 0; i + 60 < times.length; i++) {
        expect(times[i + 60].difference(times[i]), greaterThanOrEqualTo(const Duration(minutes: 1)));
      }
    });
  });
}
