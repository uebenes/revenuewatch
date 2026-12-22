import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/background/background_sync.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_rc_project.dart';
import '../helpers/fake_repos.dart';

/// Merkt sich die angeforderten Phasen und Fristen; alles andere wird nicht gebraucht.
class FakeTxRepo implements TransactionsRepository {
  final calls = <(bool payers, bool scan, DateTime? deadline)>[];
  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
  }) async {
    calls.add((payers, scan, deadline));
    return const TxSyncResult(TxSyncOutcome.completed);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _AuthFailRcRepo extends FakeRcRepo {
  _AuthFailRcRepo(super.now);
  @override
  Future<void> fetchOverview() async =>
      throw const SourceException(ErrorKind.auth, source: DataSource.revenueCat, status: 401);
}

void main() {
  final now = DateTime.utc(2026, 8, 15, 12);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  const connected = AppSettings(
    rc: RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1'),
    rcStatus: SourceStatus.connected,
    adMob: AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'UTC'),
    adMobStatus: SourceStatus.connected,
  );

  test('Lauf: RC-Übersicht, neue AdMob-Tage, Zahler und Vervollständigung mit Frist', () async {
    await SettingsStore(db).save(connected);
    final rc = FakeRcRepo(now);
    final tx = FakeTxRepo();
    final ad = FakeAdRepo(days: const {});
    final r = await runBackgroundSync(
      db: db,
      overrides: [
        clockProvider.overrideWithValue(FakeClock(now)),
        revenueCatRepositoryProvider.overrideWithValue(rc),
        transactionsRepositoryProvider.overrideWithValue(tx),
        adMobRepositoryProvider.overrideWithValue(ad),
      ],
      budget: const Duration(seconds: 25),
    );
    expect(r.done, ['rc-overview', 'admob-recent', 'tx']);
    expect(await rc.cachedOverview(), isNotNull);
    // Zahler bis zur halben Restzeit, danach Vervollständigung bis kurz vor Budgetende.
    expect(tx.calls, [
      (true, false, now.add(const Duration(seconds: 11))),
      (false, true, now.add(const Duration(seconds: 22))),
    ]);
    expect(ad.refreshes, 1);
  });

  test('Kurzer Hintergrundlauf unter iOS: Fenster bleiben erledigt, der nächste Lauf setzt fort', () async {
    await SettingsStore(db).save(connected);
    // 600 Zahler: rund 25 Preview-Abfragen bei 60 pro Minute (1 s Abstand),
    // mehr als in ein Budget von 25 s passt.
    final project = FakeProject(600, payers: {for (var i = 0; i < 600; i++) i})..audienceFromPayers(perDay: 2);
    final http = FakeAdapter()..handler = project.handle;
    final clock = FakeClock(now);
    final repo = RealTransactionsRepository(
      db: db,
      project: 'proj',
      syncFactory: () async => TxSync(
        db: db,
        client: RevenueCatClient(
          apiKey: 'sk_x1234567890',
          projectId: 'proj',
          dio: fakeDio(http),
          clock: clock,
          chartLimiter: RateLimiter(clock: clock),
          audienceLimiter: RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock),
        ),
        project: 'proj',
        reportCurrency: 'EUR',
        owner: 'bg',
        clock: clock,
      ),
    );
    Future<BackgroundRunReport> background() => runBackgroundSync(
      db: db,
      overrides: [
        clockProvider.overrideWithValue(clock),
        revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
        transactionsRepositoryProvider.overrideWithValue(repo),
        adMobRepositoryProvider.overrideWithValue(FakeAdRepo(days: const {})),
      ],
      budget: const Duration(seconds: 25),
    );
    final sync = await repo.syncFactory();

    final start = clock.now();
    final first = await background();
    expect(first.done, contains('tx'));
    expect(clock.now().difference(start), lessThanOrEqualTo(const Duration(seconds: 25)));
    final cp = (await sync.savedAudienceCheckpoint())!;
    expect(cp.found, greaterThan(0));
    // Jeder aufgezählte Zahler ist bearbeitet oder steht im Checkpoint.
    expect(cp.checked + cp.pending.length, cp.found);
    expect(cp.open, isNotEmpty);
    final previewsFirst = project.previews.map((c) => c.toString()).toList();

    var runs = 1;
    while (await sync.savedAudienceCheckpoint() != null && runs < 10) {
      clock.advance(const Duration(hours: 1));
      await background();
      runs++;
    }
    expect(runs, greaterThan(1));
    expect(await sync.savedAudienceCheckpoint(), isNull);
    expect((await sync.coverage()).complete, isTrue);
    // Kein Fenster des ersten Laufs wurde erneut abgefragt.
    final later = project.previews.skip(previewsFirst.length).map((c) => c.toString()).toSet();
    expect(later.intersection(previewsFirst.toSet()), isEmpty);
    expect((await sync.knownPayers()).length, 600);
  });

  test('abgeschaltet oder Demo: keine Abrufe', () async {
    await SettingsStore(db).save(connected.copyWith(backgroundSync: false));
    final rc = FakeRcRepo(now);
    final r = await runBackgroundSync(db: db, overrides: [revenueCatRepositoryProvider.overrideWithValue(rc)]);
    expect(r.skipped, ['disabled']);
    expect(await rc.cachedOverview(), isNull);

    await SettingsStore(db).save(connected.copyWith(demoMode: true));
    expect((await runBackgroundSync(db: db)).skipped, ['demo']);
  });

  test('Autorisierungsfehler im Hintergrund: Lauf ausgelassen, Status unverändert', () async {
    await SettingsStore(db).save(connected);
    final tx = FakeTxRepo();
    final r = await runBackgroundSync(
      db: db,
      overrides: [
        revenueCatRepositoryProvider.overrideWithValue(_AuthFailRcRepo(now)),
        transactionsRepositoryProvider.overrideWithValue(tx),
        adMobRepositoryProvider.overrideWithValue(FakeAdRepo(days: const {})),
      ],
    );
    expect(r.skipped, ['rc-overview:auth']);
    expect(r.done, ['admob-recent', 'tx']);
    expect((await SettingsStore(db).load()).rcStatus, SourceStatus.connected);
  });

  test('Zeitbudget: hängender Abruf wird abgebrochen', () async {
    await SettingsStore(db).save(connected);
    final r = await runBackgroundSync(
      db: db,
      budget: const Duration(milliseconds: 50),
      overrides: [
        revenueCatRepositoryProvider.overrideWithValue(_SlowRcRepo(now)),
        transactionsRepositoryProvider.overrideWithValue(FakeTxRepo()),
        adMobRepositoryProvider.overrideWithValue(FakeAdRepo(days: const {})),
      ],
    );
    expect(r.timedOut, isTrue);
  });
}

class _SlowRcRepo extends FakeRcRepo {
  _SlowRcRepo(super.now);
  @override
  Future<void> fetchOverview() => Future<void>.delayed(const Duration(seconds: 2));
}
