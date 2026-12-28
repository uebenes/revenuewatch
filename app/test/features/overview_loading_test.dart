// Heute zuerst laden, Aktualisierung bei Rückkehr (data-sync).
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/features/transactions/tx_sync_controller.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../fixtures/rc_charts.dart';
import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import '../helpers/overview_harness.dart';

/// Meldet während des Syncs Fortschritt, solange [gate] offen ist.
class _ProgressTxRepo extends IdleTxRepo {
  void Function(TxSyncProgress)? report;
  final gate = Completer<void>();

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    Object? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  }) async {
    report = onProgress;
    await gate.future;
    return const TxSyncResult(TxSyncOutcome.completed);
  }
}

void main() {
  late AppDatabase db;
  late FakeClock clock;
  final now = DateTime.utc(2026, 8, 15, 12);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock(now);
  });
  tearDown(() => db.close());

  FakeRcRepo rcRepo() => FakeRcRepo(now)..clock = clock.now;
  FakeAdRepo adRepo({DateTime? lastOk}) {
    final ad = FakeAdRepo(
      days: adDaysOf(to: DateTime.utc(2026, 8, 15)),
      lastOk: lastOk ?? clock.now(),
    );
    ad.onRefresh = () async => ad.lastOk = clock.now();
    return ad;
  }

  Future<void> background(WidgetTester t, Duration d) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.advance(d);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settleOverview(t);
  }

  group('Heute zuerst laden', () {
    testWidgets('Tagesreihe ist langsam: Heute erscheint mit der eigenen Antwort', (t) async {
      final slow = Completer<void>();
      final rc = rcRepo()..holdSeries = slow.future;
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: adRepo());
      expect(rc.log, ['today', 'series']);
      expect(inKey('today-rc', find.text('€12.50')), findsOneWidget);
      expect(textOf(t, 'today-total'), '€13.50');
      expect(textOf(t, 'period-value', within: 'period-lastMonth'), '€31.00'); // nur AdMob
      slow.complete();
      await settleOverview(t);
      expect(textOf(t, 'period-value', within: 'period-lastMonth'), '€341.00');
    });

    testWidgets('RevenueCat-Heute ist langsam: AdMob und Tagesreihe warten nicht', (t) async {
      final slow = Completer<void>();
      final rc = rcRepo()..holdToday = slow.future;
      final ad = adRepo(lastOk: now.subtract(const Duration(hours: 1)));
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad);
      expect(ad.refreshes, greaterThan(0));
      expect(textOf(t, 'period-value', within: 'period-lastMonth'), '€341.00');
      // Platzhalter statt einer Summe nur aus AdMob.
      expect(inKey('today-rc', find.text('Loading …')), findsOneWidget);
      expect(inKey('today-ad', find.text('€1.00')), findsOneWidget);
      expect(textOf(t, 'today-total'), 'Loading …');
      slow.complete();
      await settleOverview(t);
      expect(textOf(t, 'today-total'), '€13.50');
    });

    testWidgets('AdMob schlägt fehl: neuer RevenueCat-Wert und letzter AdMob-Wert', (t) async {
      final ad = adRepo(lastOk: now.subtract(const Duration(hours: 1)))
        ..onRefresh = () async => throw const SourceException(ErrorKind.network, source: DataSource.adMob);
      await pumpOverview(t, db: db, clock: clock, rc: rcRepo(), ad: ad);
      expect(inKey('today-rc', find.text('€12.50')), findsOneWidget);
      expect(inKey('today-ad', find.text('€1.00')), findsOneWidget);
      expect(textOf(t, 'today-total'), '€13.50');
    });

    testWidgets('App-Start: je Projekt ist Heute die erste Chart-Anfrage', (t) async {
      final http = FakeAdapter();
      http.handler = (o) {
        final q = o.uri.queryParameters;
        final day = DateTime.parse('${q['start_date']}T00:00:00Z').millisecondsSinceEpoch ~/ 1000;
        return FakeReply(
          200,
          chartFixture(
            ['Revenue'],
            [
              {'cohort': day, 'measure': 0, 'value': 5},
            ],
          ),
        );
      };
      const projects = [
        IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1'),
        IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2'),
      ];
      final repo = MultiProjectRevenueCatRepository.of([
        for (final p in projects)
          RealRevenueCatRepository(
            db: db,
            project: p.id,
            included: p,
            currency: 'EUR',
            clock: clock,
            client: () async => RevenueCatClient(
              apiKey: 'sk_${p.id}',
              projectId: p.id,
              dio: fakeDio(http),
              clock: FakeClock(),
              chartLimiter: RateLimiter(clock: FakeClock()),
            ),
          ),
      ]);
      await pumpOverview(t, db: db, clock: clock, rc: repo);
      final charts = http.requests.where((r) => r.uri.path.contains('/charts/')).toList();
      for (final p in projects) {
        final own = charts.where((r) => r.uri.path.contains('/projects/${p.id}/')).toList();
        expect(own.map((r) => r.uri.queryParameters['start_date'] == '2026-08-15'), [true, false], reason: p.id);
      }
      expect(charts, hasLength(4));
      expect(http.requests.where((r) => r.uri.path.contains('/metrics/')), isEmpty);
    });

    testWidgets('Zwei Projekte, eines langsam: Platzhalter statt Teilsumme, dann die Summe', (t) async {
      final slow = Completer<void>();
      final a = FakeRcPart(now, const IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1'));
      final b = FakeRcPart(now, const IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2'))
        ..holdToday = slow.future;
      await pumpOverview(t, db: db, clock: clock, rc: MultiProjectRevenueCatRepository.of([a, b]));
      expect(inKey('today-rc', find.text('Loading …')), findsOneWidget);
      expect(find.byKey(const ValueKey('today-partial')), findsNothing);
      slow.complete();
      await settleOverview(t);
      expect(inKey('today-rc', find.text('€25.00')), findsOneWidget);
    });

    testWidgets('Zwei Projekte mit altem Stand: Jeder neue Wert erscheint sofort', (t) async {
      final a = FakeRcPart(now, const IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1'))..clock = clock.now;
      final b = FakeRcPart(now, const IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2'))..clock = clock.now;
      await pumpOverview(t, db: db, clock: clock, rc: MultiProjectRevenueCatRepository.of([a, b]));
      final slow = Completer<void>();
      a.todayValue = 20;
      b
        ..todayValue = 30
        ..holdToday = slow.future;
      await background(t, const Duration(minutes: 5));
      expect(inKey('today-rc', find.text('€32.50')), findsOneWidget);
      slow.complete();
      await settleOverview(t);
      expect(inKey('today-rc', find.text('€50.00')), findsOneWidget);
    });

    testWidgets('Heute-Wert nach fünf Minuten: neu abgerufen, die Tagesreihe nicht', (t) async {
      final rc = rcRepo();
      final ad = adRepo();
      final c = await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad);
      final adBefore = ad.refreshes;
      await c.read(settingsProvider.notifier).setArea(AppArea.settings);
      await settleOverview(t);
      clock.advance(const Duration(minutes: 5));
      await c.read(settingsProvider.notifier).setArea(AppArea.overview);
      await settleOverview(t);
      expect(rc.log, ['today', 'series', 'today']);
      expect(ad.refreshes, adBefore);
    });

    testWidgets('Start in einem anderen Bereich: Die Übersicht ruft erst beim Öffnen ab', (t) async {
      final rc = rcRepo();
      final c = await pumpOverview(
        t,
        db: db,
        clock: clock,
        rc: rc,
        nav: const NavState(area: AppArea.settings),
      );
      expect(rc.log, isEmpty);
      await c.read(settingsProvider.notifier).setArea(AppArea.overview);
      await settleOverview(t);
      expect(rc.log, ['today', 'series']);
    });
  });

  group('Aktualisierung bei Rückkehr', () {
    testWidgets('App nach einer Stunde wieder öffnen: letzter Stand sofort, dann neu', (t) async {
      final rc = rcRepo();
      final ad = adRepo();
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad);
      final slow = Completer<void>();
      rc
        ..todayValue = 20
        ..holdToday = slow.future;
      await background(t, const Duration(hours: 1));
      expect(inKey('today-rc', find.text('€12.50')), findsOneWidget);
      expect(rc.todayFetches, 2);
      expect(ad.refreshes, greaterThan(0));
      slow.complete();
      await settleOverview(t);
      expect(inKey('today-rc', find.text('€20.00')), findsOneWidget);
    });

    testWidgets('Kurz gewechselt: nach einer Minute keine Anfrage', (t) async {
      final rc = rcRepo();
      final ad = adRepo();
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad);
      final (n, refreshes) = (rc.log.length, ad.refreshes);
      await background(t, const Duration(minutes: 1));
      expect(rc.log, hasLength(n));
      expect(ad.refreshes, refreshes);
    });

    testWidgets('Rückkehr während eines laufenden Abrufs: nichts doppelt', (t) async {
      final slow = Completer<void>();
      final rc = rcRepo()..holdSeries = slow.future;
      await pumpOverview(t, db: db, clock: clock, rc: rc);
      await background(t, const Duration(seconds: 30));
      expect(rc.log, ['today', 'series']);
      slow.complete();
      await settleOverview(t);
      expect(rc.log, ['today', 'series']);
    });

    testWidgets('Wieder online: Heute-Werte ohne Zutun', (t) async {
      final net = FakeConnectivity(online: false);
      final rc = rcRepo();
      final ad = adRepo(lastOk: now.subtract(const Duration(hours: 2)));
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad, connectivity: net);
      expect(rc.log, isEmpty);
      // Vor der ersten Antwort der Verbindungsprüfung gilt „online“; danach nicht mehr.
      ad.lastOk = now.subtract(const Duration(hours: 2));
      final refreshes = ad.refreshes;
      await background(t, const Duration(minutes: 1));
      expect((rc.log.length, ad.refreshes), (0, refreshes));
      net.set(true);
      await settleOverview(t);
      expect(inKey('today-rc', find.text('€12.50')), findsOneWidget);
      expect(ad.refreshes, greaterThan(refreshes));
    });

    testWidgets('Tageswechsel im Hintergrund: Karten für den neuen Tag', (t) async {
      final rc = rcRepo()..valueOf = (_, d, _) => d == DateTime.utc(2026, 8, 15) ? 77 : 10;
      await pumpOverview(t, db: db, clock: clock, rc: rc);
      expect(textOf(t, 'period-value', within: 'period-yesterday'), '€10.00');
      rc.todayValue = 3;
      await background(t, const Duration(hours: 13));
      expect(textOf(t, 'period-value', within: 'period-yesterday'), '€77.00');
      expect(inKey('today-rc', find.text('€3.00')), findsOneWidget);
    });

    testWidgets('Neulesen nach Sync gebündelt, nach App-Auswahl und Backfill-Schritt sofort; ohne Abruf', (t) async {
      final rc = rcRepo();
      final tx = _ProgressTxRepo();
      final ad = adRepo();
      final c = await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad, tx: tx);
      expect(c.read(txSyncControllerProvider).running, isTrue);
      expect(find.byKey(const ValueKey('today-rc-delta')), findsNothing);
      final (n, refreshes) = (rc.log.length, ad.refreshes);

      // Historie vollständig: Der Vergleich erscheint, ohne neu zu öffnen.
      rc.indexCompleted(previous: 10);
      for (var i = 0; i < 5; i++) {
        tx.report!(const TxSyncProgress(phase: TxSyncPhase.payers, done: 0, total: 1));
      }
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const ValueKey('today-rc-delta')), findsNothing);
      await t.pump(const Duration(milliseconds: 600));
      await settleOverview(t);
      expect(textOf(t, 'today-rc-delta'), '▲ 25%');

      final today = DateTime.utc(2026, 8, 15);
      ad.days[today] = const AdCounts(earningsMicros: 4000000);
      c.read(dataVersionProvider.notifier).bump();
      await settleOverview(t);
      expect(inKey('today-ad', find.text('€4.00')), findsOneWidget);

      ad.days[today] = const AdCounts(earningsMicros: 5000000);
      c.read(backfillProgressProvider.notifier).set(50);
      await t.pump(const Duration(milliseconds: 50));
      await t.pump(const Duration(milliseconds: 50));
      expect(inKey('today-ad', find.text('€5.00')), findsOneWidget);
      c.read(backfillProgressProvider.notifier).set(null);
      await settleOverview(t);
      expect(rc.log, hasLength(n));
      expect(ad.refreshes, refreshes);
      tx.gate.complete();
      await settleOverview(t);
    });
  });
}
