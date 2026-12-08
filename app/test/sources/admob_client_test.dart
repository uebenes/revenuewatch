import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/sources/admob/admob_client.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_http.dart';

void main() {
  late FakeAdapter http;
  late FakeClock clock;
  AdMobClient client() => AdMobClient(token: () async => 'ya29.fixture-token', dio: fakeDio(http), clock: clock);
  final range = DateRange(DateTime.utc(2026, 8, 1), DateTime.utc(2026, 8, 3));

  setUp(() {
    http = FakeAdapter();
    clock = FakeClock();
  });

  test('Bericht: Header/Row/Footer, Micros und Ganzzahlen', () async {
    http.path(
      'networkReport:generate',
      FakeReply(
        200,
        reportJson([
          reportRow('20260801', androidApp, 'Android', micros: 1500000, name: 'Deer'),
          reportRow('20260801', iosApp, 'iOS', micros: 500000),
        ]),
      ),
    );
    final r = await client().networkReport(publisherId: 'pub-123', range: range, currency: 'EUR');
    expect(r.rows, hasLength(2));
    expect(r.rows.first.earningsMicros, 1500000);
    expect(r.rows.first.impressions, 100);
    expect(r.rows.first.platform, 'ANDROID');
    expect(r.rows.first.appName, 'Deer');
    expect(r.rows.first.date, DateTime.utc(2026, 8, 1));
    expect(r.currencyMismatch, isFalse);
    final req = http.requests.single;
    expect(req.method, 'POST');
    expect(req.uri.toString(), 'https://admob.googleapis.com/v1/accounts/pub-123/networkReport:generate');
    final spec = (req.data as Map)['reportSpec'] as Map;
    expect(spec['dimensions'], ['DATE', 'APP', 'PLATFORM']);
    expect(spec['metrics'], ['ESTIMATED_EARNINGS', 'IMPRESSIONS', 'AD_REQUESTS', 'MATCHED_REQUESTS', 'CLICKS']);
    expect((spec['localizationSettings'] as Map)['currencyCode'], 'EUR');
    expect(req.headers['Authorization'], 'Bearer ya29.fixture-token');
  });

  test('abweichende Antwortwährung wird erkannt', () async {
    http.path(
      'networkReport:generate',
      FakeReply(200, reportJson([reportRow('20260801', androidApp, 'Android')], currency: 'USD')),
    );
    final r = await client().networkReport(publisherId: 'pub-123', range: range, currency: 'EUR');
    expect(r.currency, 'USD');
    expect(r.currencyMismatch, isTrue);
  });

  test('leerer Bericht ist gültig und leer', () async {
    http.path('networkReport:generate', FakeReply(200, reportJson([])));
    final r = await client().networkReport(publisherId: 'pub-123', range: range, currency: 'EUR');
    expect(r.rows, isEmpty);
  });

  test('Streaming-Parser über Chunk-Grenzen und Strings mit Klammern', () async {
    final text = reportJson([reportRow('20260802', androidApp, 'Android', name: 'Weird {name} "x"')]);
    final chunks = [
      for (var i = 0; i < text.length; i += 7) utf8.encode(text.substring(i, (i + 7).clamp(0, text.length))),
    ];
    final r = await parseNetworkReportStream(Stream.fromIterable(chunks), requestedCurrency: 'EUR');
    expect(r.rows.single.appName, 'Weird {name} "x"');
  });

  test('Konten: Antwortschlüssel `account`', () async {
    http.path(
      '/v1/accounts',
      const FakeReply(200, {
        'account': [
          {
            'name': 'accounts/pub-123',
            'publisherId': 'pub-123',
            'reportingTimeZone': 'America/Los_Angeles',
            'currencyCode': 'EUR',
          },
        ],
      }),
    );
    final a = await client().listAccounts();
    expect(a.single.reportingTimeZone, 'America/Los_Angeles');
    expect(a.single.currencyCode, 'EUR');
  });

  test('403 und 429', () async {
    http.path(
      'networkReport:generate',
      const FakeReply(403, {
        'error': {'message': 'denied'},
      }),
    );
    await expectLater(
      client().networkReport(publisherId: 'pub-123', range: range, currency: 'EUR'),
      throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.forbidden)),
    );
    http = FakeAdapter()..path('networkReport:generate', const FakeReply(429, {}, {'retry-after': '5'}));
    await expectLater(
      client().networkReport(publisherId: 'pub-123', range: range, currency: 'EUR'),
      throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.rateLimit)),
    );
    expect(http.requests, hasLength(4));
  });

  test('ungültige Publisher-ID wird nicht angefragt', () async {
    await expectLater(
      client().networkReport(publisherId: '../x', range: range, currency: 'EUR'),
      throwsA(isA<SourceException>()),
    );
    expect(http.requests, isEmpty);
  });
  group('Token-Erneuerung', tokenRenewalTests);
}

void tokenRenewalTests() {
  late FakeAdapter http;
  setUp(() => http = FakeAdapter());

  test('401: Token verwerfen, still erneuern, einmal wiederholen', () async {
    var issued = 0;
    final rejected = <String>[];
    final client = AdMobClient(
      token: () async => 'token-${++issued}',
      onTokenRejected: (t) async => rejected.add(t),
      dio: fakeDio(http),
      clock: FakeClock(),
    );
    http.sequence('/v1/accounts', [
      const FakeReply(401, {'error': 'expired'}),
      const FakeReply(200, {
        'account': [
          {'publisherId': 'pub-1', 'currencyCode': 'EUR', 'reportingTimeZone': 'Europe/Berlin'},
        ],
      }),
    ]);
    final accounts = await client.listAccounts();
    expect(accounts.single.publisherId, 'pub-1');
    expect(rejected, ['token-1']);
    expect([for (final r in http.requests) r.headers['Authorization']], ['Bearer token-1', 'Bearer token-2']);
  });

  test('401 auch mit frischem Token: Widerruf (auth), keine weiteren Versuche', () async {
    var rejectedCount = 0;
    final client = AdMobClient(
      token: () async => 'token',
      onTokenRejected: (_) async => rejectedCount++,
      dio: fakeDio(http),
      clock: FakeClock(),
    );
    http.path('/v1/accounts', const FakeReply(401, {'error': 'invalid_grant'}));
    await expectLater(
      client.listAccounts(),
      throwsA(isA<SourceException>().having((e) => e.kind, 'kind', ErrorKind.auth)),
    );
    expect(rejectedCount, 1);
    expect(http.requests, hasLength(2));
  });
}
