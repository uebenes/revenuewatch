import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../helpers/fake_http.dart';

void main() {
  late FakeAdapter http;
  late FakeClock clock;
  RevenueCatClient client({String? project = 'proj'}) => RevenueCatClient(
    apiKey: 'sk_unitTestKey123456',
    projectId: project,
    dio: fakeDio(http),
    clock: clock,
    chartLimiter: RateLimiter(clock: clock),
  );

  setUp(() {
    http = FakeAdapter();
    clock = FakeClock();
  });

  group('Pfadprüfung (PoC test_secure_pagination)', () {
    test('gültige Pfade', () {
      for (final valid in [
        '/projects/proj/customers?limit=100',
        '/v2/projects/proj/customers?after=abc',
        'https://api.revenuecat.com/v2/projects/proj/customers?after=abc',
      ]) {
        expect(safeRevenueCatPath(valid, projectId: 'proj'), startsWith('/projects/proj/'));
      }
      expect(safeRevenueCatPath('/projects'), '/projects');
    });
    test('ungültige Pfade', () {
      for (final invalid in [
        'https://evil.test/v2/projects/proj/customers',
        '//evil.test/projects/proj/customers',
        'http://api.revenuecat.com/v2/projects/proj/customers',
        '/projects/other/customers',
        '/projects/proj/../customers',
        'https://user:pw@evil.test/v2/projects/proj/customers',
        'https://user@api.revenuecat.com/v2/projects/proj/customers',
        '/customers',
        '/projects/proj/x#frag',
      ]) {
        expect(
          () => safeRevenueCatPath(invalid, projectId: 'proj'),
          throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.unsafeRequest)),
          reason: invalid,
        );
      }
    });
  });

  test('fremder next_page-Host: Paginierung bricht ab, Key geht nicht an fremden Host', () async {
    http.path(
      '/projects/proj/customers',
      const FakeReply(200, {
        'items': [
          {'id': 'a'},
        ],
        'next_page': 'https://evil.test/v2/projects/proj/customers?after=a',
      }),
    );
    await expectLater(client().pages('/projects/proj/customers'), throwsA(isA<SourceException>()));
    expect(http.requests, hasLength(1));
    expect(http.requests.every((r) => r.uri.host == 'api.revenuecat.com'), isTrue);
  });

  test('Paginierungsschleife wird erkannt', () async {
    http.path(
      '/projects/proj/customers',
      const FakeReply(200, {'items': <Object>[], 'next_page': '/projects/proj/customers'}),
    );
    await expectLater(client().pages('/projects/proj/customers'), throwsA(isA<SourceException>()));
    expect(http.requests, hasLength(1));
  });

  test('keine Weiterleitungen, Bearer nur an api.revenuecat.com', () async {
    http.path(
      '/projects',
      const FakeReply(200, {
        'items': [
          {'id': 'p1', 'name': 'One'},
        ],
      }),
    );
    final projects = await client(project: null).listProjects();
    expect(projects.single.name, 'One');
    final r = http.requests.single;
    expect(r.followRedirects, isFalse);
    expect(r.uri.scheme, 'https');
    expect(r.headers['Authorization'], 'Bearer sk_unitTestKey123456');
  });

  test('429 mit Retry-After: wartet mindestens 10 s und wiederholt', () async {
    http.sequence('/charts/revenue', [
      const FakeReply(429, {'message': 'slow down'}, {'retry-after': '10'}),
      const FakeReply(200, {'values': <Object>[]}),
    ]);
    final result = await client().chart(
      'revenue',
      start: '2026-07-01',
      end: '2026-07-31',
      resolution: 0,
      currency: 'EUR',
    );
    expect(result['values'], isEmpty);
    expect(http.requests, hasLength(2));
    expect(clock.sleeps.any((d) => d >= const Duration(seconds: 10)), isTrue);
  });

  test('429 dauerhaft: höchstens drei Wiederholungen, dann rateLimit', () async {
    http.path('/charts/mrr', const FakeReply(429, {}, {'retry-after': '1'}));
    await expectLater(
      client().chart('mrr', start: '2026-07-01', end: '2026-07-31', resolution: 0, currency: 'EUR'),
      throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.rateLimit)),
    );
    expect(http.requests, hasLength(4));
  });

  test('401 ohne Wiederholung, Fehler ohne Key und Antworttext', () async {
    http.path('/projects', const FakeReply(401, {'message': 'Invalid API key sk_unitTestKey123456'}));
    try {
      await client(project: null).listProjects();
      fail('erwartet Fehler');
    } on SourceException catch (e) {
      expect(e.kind, ErrorKind.auth);
      expect(e.status, 401);
      expect(e.toString(), isNot(contains('sk_')));
      expect(e.toString(), isNot(contains('Invalid')));
    }
    expect(http.requests, hasLength(1));
  });

  test('fremdes Projekt wird nicht angefragt', () async {
    await expectLater(client().get('/projects/other/metrics/overview'), throwsA(isA<SourceException>()));
    expect(http.requests, isEmpty);
  });

  test('Kunden-Endpunkte: Verbrauch wird gezählt, aber nicht angehalten; nach 429 kein Platz', () async {
    final clock = FakeClock();
    final usage = RateLimiter(maxPerWindow: 3, clock: clock);
    final http = FakeAdapter()
      ..handler = (o) => const FakeReply(200, {'items': <Object>[]});
    final c = RevenueCatClient(
      apiKey: 'sk_x1234567890',
      projectId: 'p',
      dio: fakeDio(http),
      clock: clock,
      customerUsage: usage,
      maxRetries: 0,
    );
    for (var i = 0; i < 4; i++) {
      expect(c.customerRoom(1), i < 3);
      await c.get('/projects/p/customers/a/subscriptions');
    }
    expect(clock.sleeps, isEmpty);
    clock.advance(const Duration(minutes: 1));
    expect(c.customerRoom(3), isTrue);
    expect(c.customerRoom(4), isFalse);
    usage.blockFor(const Duration(seconds: 5));
    expect(c.customerRoom(1), isFalse);
    clock.advance(const Duration(seconds: 6));
    expect(c.customerRoom(1), isTrue);
  });

  test('Chart-Limiter: 25 Anfragen ohne Wartezeit, die 26. erst nach Ablauf der Minute', () async {
    final start = clock.now();
    final limiter = RateLimiter(clock: clock);
    for (var i = 0; i < 25; i++) {
      await limiter.acquire();
    }
    expect(clock.sleeps, isEmpty);
    expect(clock.now(), start);
    await limiter.acquire();
    expect(clock.now().difference(start), const Duration(minutes: 1));
  });

  test('Chart-Limiter hält nach 429 alle weiteren Anfragen an', () async {
    final start = clock.now();
    final limiter = RateLimiter(clock: clock);
    await limiter.acquire();
    limiter.blockFor(const Duration(seconds: 10));
    await limiter.acquire();
    expect(clock.now().difference(start), const Duration(seconds: 10));
  });

  test('Prozessweite Limiter für Charts und Audiences ohne Mindestabstand', () {
    final charts = RevenueCatClient.chartLimiterFor('limits');
    expect((charts.maxPerWindow, charts.window, charts.minGap), (25, const Duration(minutes: 1), Duration.zero));
    final audiences = RevenueCatClient.audienceLimiterFor('limits');
    expect((audiences.maxPerWindow, audiences.minGap), (60, Duration.zero));
  });

  test('Key-Format: SDK-Keys abweisen', () {
    expect(checkRevenueCatKeyFormat('appl_abcdefghijkl'), KeyFormatProblem.publicSdkKey);
    expect(checkRevenueCatKeyFormat('goog_abcdefghijkl'), KeyFormatProblem.publicSdkKey);
    expect(checkRevenueCatKeyFormat(''), KeyFormatProblem.empty);
    expect(checkRevenueCatKeyFormat('hello world'), KeyFormatProblem.notSecret);
    expect(checkRevenueCatKeyFormat('  sk_abcdefghijklmnop  '), isNull);
  });

  test('Developer-Key: eigene Erklärung', () {
    expect(checkRevenueCatKeyFormat('dk_abcdefghijklmnop'), KeyFormatProblem.developerKey);
  });

  test('Projektliste mit und ohne Icon', () async {
    http.path(
      '/projects',
      const FakeReply(200, {
        'items': [
          {'id': 'a', 'name': 'Alpha', 'icon_url': 'https://i/a', 'icon_url_large': 'https://i/A'},
          {'id': 'b', 'name': 'Beta', 'icon_url': null},
          {'id': 'c'},
        ],
      }),
    );
    final list = await client(project: null).listProjects();
    expect(list.map((p) => (p.id, p.name, p.iconUrl, p.iconUrlLarge)), [
      ('a', 'Alpha', 'https://i/a', 'https://i/A'),
      ('b', 'Beta', null, null),
      ('c', 'c', null, null),
    ]);
  });

  test('Limiter prozessweit je Projekt: gleiches Projekt geteilt, verschiedene getrennt', () {
    expect(RevenueCatClient.chartLimiterFor('a'), same(RevenueCatClient.chartLimiterFor('a')));
    expect(RevenueCatClient.chartLimiterFor('a'), isNot(same(RevenueCatClient.chartLimiterFor('b'))));
    expect(RevenueCatClient.audienceLimiterFor('a'), same(RevenueCatClient.audienceLimiterFor('a')));
    expect(RevenueCatClient.audienceLimiterFor('a'), isNot(same(RevenueCatClient.audienceLimiterFor('b'))));
    expect(RevenueCatClient.audienceLimiterFor('a'), isNot(same(RevenueCatClient.chartLimiterFor('a'))));
  });

  test('Abruf für ein anderes Projekt: unsafeRequest ohne Anfrage', () async {
    await expectLater(
      client(project: 'a').get('/projects/b/customers'),
      throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.unsafeRequest)),
    );
    expect(http.requests, isEmpty);
  });
}
