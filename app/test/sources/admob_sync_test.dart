import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/sources/admob/admob_client.dart';
import 'package:revenuewatch/sources/admob/admob_sync.dart';

import '../fixtures/admob_reports.dart';
import '../helpers/fake_http.dart';

/// Simuliertes AdMob-Konto: Tageswerte ab [firstDay], je Tag eine Android-Zeile.
class FakeAccount {
  FakeAccount(this.firstDay);
  final DateTime firstDay;
  final Map<DateTime, int> override = {};
  bool fail = false;
  int status = 200;
  bool empty = false;

  FakeReply? handle(RequestOptions o) {
    if (!o.uri.path.contains('networkReport')) return null;
    if (status != 200) return FakeReply(status, const {});
    final spec = (o.data as Map)['reportSpec'] as Map;
    final range = spec['dateRange'] as Map;
    DateTime p(Object? m) {
      final d = m! as Map;
      return DateTime.utc(d['year']! as int, d['month']! as int, d['day']! as int);
    }

    final rows = <Map<String, Object?>>[];
    if (!empty) {
      for (final d in daysIn(DateRange(p(range['startDate']), p(range['endDate'])))) {
        if (d.isBefore(firstDay)) continue;
        rows.add(reportRow(isoDate(d).replaceAll('-', ''), androidApp, 'Android', micros: override[d] ?? 1000000));
      }
    }
    return FakeReply(200, reportJson(rows));
  }
}

FakeReply appsReply(List<(String, String, String)> apps) => FakeReply(200, {
  'apps': [
    for (final (id, platform, name) in apps)
      {
        'name': 'accounts/pub-1/apps/x',
        'appId': id,
        'platform': platform,
        'manualAppInfo': {'displayName': '$name (manuell)'},
        'linkedAppInfo': {'appStoreId': 'com.example', 'displayName': name},
        'appApprovalState': 'APPROVED',
      },
  ],
});

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late FakeAccount account;
  late AdMobSync sync;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock(DateTime.utc(2026, 8, 15, 12));
    account = FakeAccount(DateTime.utc(2025, 12, 10));
    http.handler = account.handle;
    http.path('/apps', appsReply([(androidApp, 'ANDROID', 'Puzzle Pro')]));
    sync = AdMobSync(
      db: db,
      client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
      publisherId: 'pub-1',
      currency: 'EUR',
      clock: clock,
    );
    await db
        .into(db.admobSyncState)
        .insert(AdmobSyncStateCompanion.insert(publisher: 'pub-1', timezone: const Value('UTC')));
  });
  tearDown(() => db.close());

  Future<List<AdmobDailyData>> rows() => db.select(db.admobDaily).get();

  test('Wiederholter Abruf erzeugt keine Dubletten, Korrektur wird übernommen', () async {
    await sync.refreshRecent();
    expect(await rows(), hasLength(7));
    account.override[DateTime.utc(2026, 8, 12)] = 4200000;
    await sync.refreshRecent();
    final all = await rows();
    expect(all, hasLength(7));
    expect(all.firstWhere((r) => r.date == '2026-08-12').earningsMicros, 4200000);
  });

  test('Vorläufig: heute und Korrekturfrist; ältere Tage endgültig', () async {
    await sync.refreshRecent();
    await sync.backfillStep();
    final all = await rows();
    expect(all.firstWhere((r) => r.date == '2026-08-15').provisional, isTrue);
    expect(all.firstWhere((r) => r.date == '2026-08-09').provisional, isTrue);
    expect(all.firstWhere((r) => r.date == '2026-08-08').provisional, isFalse);
    expect((await sync.state())!.lastCompleteDay, '2026-08-14');
  });

  test('Leerer Bericht löscht nichts', () async {
    await sync.refreshRecent();
    account.empty = true;
    await sync.refreshRecent();
    expect(await rows(), hasLength(7));
  });

  test('429 behält Daten, speichert Fehlerklasse, kein Teilstand', () async {
    await sync.refreshRecent();
    account.status = 429;
    await expectLater(sync.refreshRecent(), throwsA(isA<SourceException>()));
    expect(await rows(), hasLength(7));
    final s = (await sync.state())!;
    expect(s.lastError, 'rateLimit');
    expect(s.lastOk, isNotNull);
    expect(s.lastErrorAt! >= s.lastOk!, isTrue);
  });

  test('Backfill: Unterbrechung und Fortsetzen am Cursor, junges Konto', () async {
    await sync.refreshRecent();
    // Zwei Monatsblöcke, dann „App geschlossen“.
    expect(await sync.backfillStep(), isTrue);
    expect((await sync.state())!.backfillCursor, '2026-08-01');
    expect(await sync.backfillStep(), isTrue);
    expect((await sync.state())!.backfillCursor, '2026-07-01');

    // Neuer Sync-Lauf (neue Instanz) setzt fort.
    final resumed = AdMobSync(
      db: db,
      client: AdMobClient(token: () async => 't', dio: fakeDio(http), clock: clock),
      publisherId: 'pub-1',
      currency: 'EUR',
      clock: clock,
    );
    final before = http.requests.length;
    var steps = 0;
    while (await resumed.backfillStep()) {
      steps++;
    }
    final firstAfterResume = http.requests[before].data as Map;
    final end = ((firstAfterResume['reportSpec'] as Map)['dateRange'] as Map)['endDate'] as Map;
    expect(end, {'year': 2026, 'month': 6, 'day': 30});
    expect(steps, greaterThan(0));

    final s = (await sync.state())!;
    expect(s.backfillDone, isTrue);
    expect(s.oldestData, '2025-12-10');
    // Vor dem ersten Datentag: nicht abgedeckt = „keine Daten verfügbar“.
    final coverage = await db.select(db.admobCoverage).get();
    expect(coverage.any((c) => c.date == '2025-12-09'), isFalse);
    expect(coverage.any((c) => c.date == '2025-12-10'), isTrue);
    // Kein Abruf älter als 24 Monate.
    for (final r in http.requests.where((r) => r.uri.path.contains('networkReport'))) {
      final start = ((((r.data as Map)['reportSpec'] as Map)['dateRange'] as Map)['startDate'] as Map);
      expect(DateTime.utc(start['year']! as int, start['month']! as int).isBefore(DateTime.utc(2024, 8)), isFalse);
    }
  });

  test('Apps aus dem Bericht; neue App nach Erstauswahl nicht automatisch ausgewählt', () async {
    await sync.refreshRecent();
    expect((await db.select(db.admobApps).get()).single.selected, isTrue);
    http.handler = (o) => o.uri.path.contains('networkReport')
        ? FakeReply(200, reportJson([reportRow('20260815', iosApp, 'iOS', name: 'New iOS')]))
        : null;
    await sync.refreshRecent();
    final ios = (await db.select(db.admobApps).get()).firstWhere((a) => a.appId == iosApp);
    expect(ios.selected, isFalse);
    expect(ios.acknowledged, isFalse);
    expect(ios.platform, 'IOS');
  });

  test('Heute in Konto-Zeitzone', () {
    // 2026-08-15 03:00 UTC ist in Los Angeles noch der 14.08.
    expect(todayInZone('America/Los_Angeles', DateTime.utc(2026, 8, 15, 3)), DateTime.utc(2026, 8, 14));
    expect(todayInZone('Europe/Berlin', DateTime.utc(2026, 8, 14, 23)), DateTime.utc(2026, 8, 15));
    expect(todayInZone('Invalid/Zone', DateTime.utc(2026, 8, 14, 23)), DateTime.utc(2026, 8, 14));
  });

  group('App-Liste (accounts.apps.list)', () {
    test('Erstverbindung: alle Apps mit Store-Namen ausgewählt, Scope admob.readonly', () async {
      http.path('/apps', appsReply([(androidApp, 'ANDROID', 'Puzzle Pro'), (iosApp, 'IOS', 'Puzzle iOS')]));
      await sync.refreshRecent();
      final apps = await db.select(db.admobApps).get();
      expect(apps.map((a) => (a.appId, a.name, a.platform, a.selected, a.acknowledged)), {
        (androidApp, 'Puzzle Pro', 'Android', true, true),
        (iosApp, 'Puzzle iOS', 'iOS', true, true),
      });
      expect(adMobScope, 'https://www.googleapis.com/auth/admob.readonly');
      final req = http.requests.firstWhere((r) => r.uri.path.endsWith('/apps'));
      expect(req.uri.path, '/v1/accounts/pub-1/apps');
    });

    test('Später hinzugekommene App: nicht ausgewählt, Hinweis offen', () async {
      await sync.refreshRecent();
      http.path('/apps', appsReply([(androidApp, 'ANDROID', 'Puzzle Pro'), (iosApp, 'IOS', 'Neu')]));
      await sync.refreshRecent();
      final neu = await (db.select(db.admobApps)..where((t) => t.appId.equals(iosApp))).getSingle();
      expect(neu.selected, isFalse);
      expect(neu.acknowledged, isFalse);
      expect(neu.name, 'Neu');
    });

    test('Name aus manualAppInfo, wenn nicht verknüpft; Pagination ohne Endlosschleife', () async {
      final h = FakeAdapter();
      h.sequence('/apps', [
        const FakeReply(200, {
          'apps': [
            {
              'appId': 'ca-app-pub-1~1',
              'platform': 'ANDROID',
              'manualAppInfo': {'displayName': 'Manuell'},
            },
          ],
          'nextPageToken': 'p2',
        }),
        const FakeReply(200, {
          'apps': [
            {'appId': 'ca-app-pub-1~2', 'platform': 'IOS'},
          ],
          'nextPageToken': 'p2',
        }),
      ]);
      final client = AdMobClient(token: () async => 't', dio: fakeDio(h), clock: clock);
      final apps = await client.listApps('pub-1');
      expect(apps.map((a) => (a.appId, a.name, a.platform)), [
        ('ca-app-pub-1~1', 'Manuell', 'Android'),
        ('ca-app-pub-1~2', 'ca-app-pub-1~2', 'iOS'),
      ]);
      expect(() => client.listApps('pub-1/../x'), throwsA(isA<SourceException>()));
    });

    test('403 beim App-Abruf (Scope fehlt) wird als Fehler gespeichert', () async {
      http.path('/apps', const FakeReply(403, {}));
      await expectLater(sync.refreshRecent(), throwsA(isA<SourceException>()));
      expect((await sync.state())!.lastError, isNotNull);
    });
  });
}
