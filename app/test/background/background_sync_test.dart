import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/background/background_sync.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

/// Merkt sich die angeforderten Sync-Modi; alles andere wird nicht gebraucht.
class FakeTxRepo implements TransactionsRepository {
  final modes = <TxSyncMode>[];
  @override
  Future<TxSyncResult> sync(TxSyncMode mode, {CancelToken? cancel, void Function(TxSyncProgress)? onProgress}) async {
    modes.add(mode);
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

  test('Lauf: RC-Übersicht, Quick-Sync (nie Full-Sync), neue AdMob-Tage', () async {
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
    );
    expect(r.done, ['rc-overview', 'tx-quick', 'admob-recent']);
    expect(await rc.cachedOverview(), isNotNull);
    expect(tx.modes, [TxSyncMode.quick]);
    expect(ad.refreshes, 1);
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
    expect(r.done, ['tx-quick', 'admob-recent']);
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
