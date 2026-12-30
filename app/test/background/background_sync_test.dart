import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/background/background_sync.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/admob/admob_auth.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_google_sign_in.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_rc_project.dart';
import '../helpers/fake_repos.dart';
import '../helpers/fakes.dart';
import '../helpers/settings_store.dart';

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
    Set<String>? projects,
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
  Future<void> fetchOverview({String? project, void Function()? onQueued}) async =>
      throw const SourceException(ErrorKind.auth, source: DataSource.revenueCat, status: 401);
}

void main() {
  final now = DateTime.utc(2026, 8, 15, 12);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  const connected = AppSettings(
    rcProjects: [IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.connected)],
    adMob: AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'UTC'),
    adMobStatus: SourceStatus.connected,
  );

  test('Lauf: RC-Übersicht, neue AdMob-Tage, Zahler und Vervollständigung mit Frist', () async {
    await saveWithProjects(db, connected);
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
    await saveWithProjects(db, connected);
    // 600 Zahler: rund 25 Preview-Abfragen bei 60 pro Minute (1 s Abstand),
    // mehr als in ein Budget von 25 s passt.
    final project = FakeProject(600, payers: {for (var i = 0; i < 600; i++) i})..audienceFromPayers(perDay: 2);
    final http = FakeAdapter()..handler = project.handle;
    final clock = FakeClock(now);
    final repo = RealTransactionsRepository(
      db: db,
      projects: const [IncludedProject(id: 'proj', name: 'P')],
      syncFactory: (_) async => TxSync(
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
    final sync = await repo.syncFactory('proj');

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
    // Kein erledigtes Fenster des ersten Laufs wurde erneut abgefragt (die
    // heutigen Käufe fragt jeder Lauf ab). Vorausabfragen, deren Fenster bei
    // Fristende noch offen war, wiederholen sich.
    final later = {
      for (final c in project.previews.skip(previewsFirst.length))
        if (c.first['field'] == 'firstPurchaseAt') c.toString(),
    };
    final stillOpen = {
      for (final w in cp.open) [for (final c in w.conditions) c.toJson()].toString(),
    };
    expect(stillOpen.intersection(previewsFirst.toSet()).length, lessThan(previewsAhead));
    expect(later.intersection(previewsFirst.toSet()).difference(stillOpen), isEmpty);
    expect((await sync.knownPayers()).length, 600);
  });

  test('abgeschaltet oder Demo: keine Abrufe', () async {
    await saveWithProjects(db, connected.copyWith(backgroundSync: false));
    final rc = FakeRcRepo(now);
    final r = await runBackgroundSync(db: db, overrides: [revenueCatRepositoryProvider.overrideWithValue(rc)]);
    expect(r.skipped, ['disabled']);
    expect(await rc.cachedOverview(), isNull);

    await saveWithProjects(db, connected.copyWith(demoMode: true));
    expect((await runBackgroundSync(db: db)).skipped, ['demo']);
  });

  test('Autorisierungsfehler im Hintergrund: Lauf ausgelassen, Status unverändert', () async {
    await saveWithProjects(db, connected);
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

  test('AdMob-Token abgelaufen (invalid_grant): nur AdMob ausgelassen, Transaktionen laufen weiter', () async {
    GoogleSignInPlatform.instance = FakeGoogleSignInPlatform()..error = iosInvalidGrant();
    await saveWithProjects(db, connected);
    final r = await runBackgroundSync(
      db: db,
      overrides: [
        clockProvider.overrideWithValue(FakeClock(now)),
        networkClientFactoryProvider.overrideWithValue(FakeFactory(FakeAdapter())),
        adMobAuthProvider.overrideWithValue(GoogleAdMobAuth(clientId: 'ios-client')),
        revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
        transactionsRepositoryProvider.overrideWithValue(FakeTxRepo()),
      ],
    );
    expect(r.skipped, ['admob-recent:auth']);
    expect(r.done, ['rc-overview', 'tx']);
    expect((await SettingsStore(db).load()).adMobStatus, SourceStatus.connected);
  });

  test('Zeitbudget: hängender Abruf wird abgebrochen', () async {
    await saveWithProjects(db, connected);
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

  group('Mehrere Projekte', () {
    late FakeAdapter http;
    late FakeClock clock;
    late Map<String, FakeProject> fakes;
    late AppSettings settings;

    setUp(() async {
      clock = FakeClock(now);
      fakes = {for (final id in ['a', 'b']) id: FakeProject(200, id: id)..audienceFromPayers(perDay: 2)};
      http = FakeAdapter()..handler = (o) => fakes[o.uri.pathSegments[2]]!.handle(o);
      settings = AppSettings(rcProjects: [for (final id in ['a', 'b']) IncludedProject(id: id, name: id)]);
      await saveWithProjects(db, settings);
    });

    RealTransactionsRepository repo() => RealTransactionsRepository(
      db: db,
      projects: settings.rcProjects,
      syncFactory: (id) async => TxSync(
        db: db,
        client: RevenueCatClient(
          apiKey: 'sk_$id',
          projectId: id,
          dio: fakeDio(http),
          clock: clock,
          chartLimiter: RateLimiter(clock: clock),
          audienceLimiter: RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock),
        ),
        project: id,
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
        transactionsRepositoryProvider.overrideWithValue(repo()),
      ],
      budget: const Duration(seconds: 25),
    );

    Future<TxCoverage> coverage(String id) => offlineTxSync(db, id, 'EUR').coverage();

    test('Budget reicht nicht für alle Projekte: der nächste Lauf beginnt beim ältesten Stand', () async {
      // Projekt a ist fertig, b war noch nie dran.
      await repo().sync(projects: {'a'});
      expect((await coverage('a')).complete, isTrue);
      clock.advance(const Duration(hours: 7));
      http.requests.clear();
      await background();
      final scans = [for (final q in http.requests) if (q.uri.path.contains('/audiences/')) q.uri.pathSegments[2]];
      expect(scans.first, 'b');
      var runs = 1;
      while (!(await coverage('b')).complete && runs++ < 15) {
        clock.advance(const Duration(hours: 1));
        await background();
      }
      expect((await coverage('b')).complete, isTrue);
    });

    test('Heutige Käufe aller Projekte zuerst, auch wenn das Budget für die Zahler nicht reicht', () async {
      await repo().sync();
      clock.advance(const Duration(hours: 1));
      for (final f in fakes.values) {
        f
          ..checked.clear()
          ..renewedAt[7] = clock.now()
          ..audience[7]!.lastPurchase = clock.now();
      }
      final started = clock.now();
      await background();
      for (final f in fakes.values) {
        expect(f.checked.first, 'c7');
      }
      expect(clock.now().difference(started), lessThan(const Duration(seconds: 25)));
    });

    test('Zahler mehrerer Projekte: gemeinsam höchstens die Hälfte des Budgets', () async {
      final tx = FakeTxRepo();
      final start = clock.now();
      await runBackgroundSync(
        db: db,
        overrides: [
          clockProvider.overrideWithValue(clock),
          revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
          transactionsRepositoryProvider.overrideWithValue(tx),
        ],
        budget: const Duration(seconds: 25),
      );
      // Ein Aufruf mit einer Frist für alle Projekte, nicht eine Frist je Projekt.
      expect(tx.calls.where((c) => c.$1), hasLength(1));
      expect(tx.calls.first.$3!.difference(start), lessThanOrEqualTo(const Duration(milliseconds: 12500)));
    });
  });
}

class _SlowRcRepo extends FakeRcRepo {
  _SlowRcRepo(super.now);
  @override
  Future<void> fetchOverview({String? project, void Function()? onQueued}) => Future<void>.delayed(const Duration(seconds: 2));
}
