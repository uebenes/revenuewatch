// Summen und Ladeplan über mehrere Projekte (multi-project-revenuecat 5.2–5.4).
import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/load_plan.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_kpis.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/domain/rc_projects.dart';
import 'package:revenuewatch/domain/rc_today.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/repositories/rc_loader.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_charts.dart';
import '../helpers/fake_http.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late Map<String, RateLimiter> limiters;
  final now = DateTime.utc(2026, 8, 15, 12);
  final july = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 31));

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock(now);
    limiters = {};
  });
  tearDown(() => db.close());

  RevenueCatRepository repo(Map<String, SourceStatus> projects) => MultiProjectRevenueCatRepository.of([
    for (final e in projects.entries)
      RealRevenueCatRepository(
        db: db,
        project: e.key,
        included: IncludedProject(id: e.key, name: e.key.toUpperCase(), status: e.value),
        currency: 'EUR',
        clock: clock,
        client: () async => RevenueCatClient(
          apiKey: 'sk_${e.key}',
          projectId: e.key,
          dio: fakeDio(http),
          clock: FakeClock(),
          maxRetries: 0,
          chartLimiter: limiters.putIfAbsent(e.key, () => RateLimiter(clock: FakeClock())),
        ),
      ),
  ]);
  const both = {'a': SourceStatus.connected, 'b': SourceStatus.connected};

  Map<String, Object?> chart(double value, {String measure = 'Revenue', DateTime? day}) => chartFixture(
    [measure],
    [
      {'cohort': (day ?? DateTime.utc(2026, 7, 1)).millisecondsSinceEpoch ~/ 1000, 'measure': 0, 'value': value},
    ],
  );
  void series(String project, double value) => http.path('/projects/$project/charts/', FakeReply(200, chart(value)));

  test('Detailseite über drei Projekte: je Projekt Zeitraum, dann Vorperiode', () async {
    for (final p in ['a', 'b', 'c']) {
      series(p, 1);
    }
    final r = repo({...both, 'c': SourceStatus.connected});
    final plan = detailPlan(RcMetric.gross, PeriodId.lastMonth, Resolution.day, now);
    expect(plan, hasLength(2));
    await runRcPlan(r, plan, now: now);
    expect(http.requests, hasLength(6));
    final sent = [...http.requests];
    for (final p in ['a', 'b', 'c']) {
      final starts = [
        for (final q in http.requests)
          if (q.uri.path.contains('/projects/$p/')) q.uri.queryParameters['start_date'],
      ];
      expect(starts, [isoDate(plan[0].range.start), isoDate(plan[1].range.start)], reason: p);
    }
    // Auch wenn nur für die Vorperiode ein (veralteter) Stand gespeichert ist.
    clock.advance(const Duration(hours: 1));
    final mrr = detailPlan(RcMetric.mrr, PeriodId.lastMonth, Resolution.day, now);
    http.path('/projects/a/charts/', FakeReply(200, chart(1, measure: 'MRR')));
    await r.fetchSeries(RcMetric.mrr, mrr[1].range, Resolution.day, project: 'a');
    http.requests.clear();
    clock.advance(const Duration(hours: 1));
    await runRcPlan(r, mrr, now: clock.now());
    expect(
      [
        for (final q in http.requests)
          if (q.uri.path.contains('/projects/a/')) q.uri.queryParameters['start_date'],
      ],
      [isoDate(mrr[0].range.start), isoDate(mrr[1].range.start)],
    );
    expect(limiters.keys, {'a', 'b', 'c'});
    for (final q in sent) {
      final p = q.uri.pathSegments[q.uri.pathSegments.indexOf('projects') + 1];
      expect(q.headers['Authorization'], 'Bearer sk_$p');
    }
  });

  test('Ein wartendes Projekt hält die anderen nicht auf', () async {
    series('a', 1);
    series('b', 2);
    final gate = Completer<void>();
    http.hold = (o) => o.uri.path.contains('/projects/a/') ? gate.future : null;
    final r = repo(both);
    final run = runRcPlan(r, detailPlan(RcMetric.gross, PeriodId.lastMonth, Resolution.day, now), now: now);
    await pumpEventQueue();
    // Auch a selbst wartet nicht auf seine erste Antwort.
    expect(http.requests.where((q) => q.uri.path.contains('/projects/a/')), hasLength(2));
    expect(http.requests.where((q) => q.uri.path.contains('/projects/b/')), hasLength(2));
    gate.complete();
    await run;
    expect(http.requests, hasLength(4));
  });

  test('Zwei Projekte unterschiedlich schnell: Reihe erst nach dem letzten Projekt gemeldet', () async {
    series('a', 1);
    series('b', 2);
    final gate = Completer<void>();
    final plan = [
      RcFetch(RcMetric.gross, july, Resolution.day),
      RcFetch(RcMetric.gross, july.previous(), Resolution.day),
    ];
    http.hold = (o) => o.uri.path.contains('/projects/b/') && o.uri.queryParameters['start_date'] == '2026-07-01'
        ? gate.future
        : null;
    final ready = <RcFetchOutcome>[];
    final run = runRcPlan(repo(both), plan, now: now, onResult: ready.add);
    await pumpEventQueue(times: 200);
    expect(ready.map((o) => o.fetch), [plan[1]]);
    gate.complete();
    await run;
    expect(ready.last.fetch, plan[0]);
    expect(ready.last.snapshot!.points.single, SeriesPoint(july.start, 3));
  });

  group('Letzter Stand nach Tageswechsel', () {
    final nextDay = now.add(const Duration(days: 1));
    DateRange window(DateTime at) => kpiDayWindow(at);
    RcFetch fetch(DateTime at) => RcFetch(RcMetric.gross, window(at), Resolution.day);

    /// Tageswerte bis gestern (aus Sicht der Uhr).
    void daily(String project, double value) => http.on(
      (u) => u.path.contains('/projects/$project/charts/'),
      FakeReply(
        200,
        chartFixture(
          ['Revenue'],
          [
            for (final d in daysIn(DateRange(DateTime.utc(2026, 5, 1), DateTime.utc(2026, 8, 15))))
              {'cohort': d.millisecondsSinceEpoch ~/ 1000, 'measure': 0, 'value': value},
          ],
        ),
      ),
    );
    Future<RcSeriesSnapshot?> card(RevenueCatRepository r, {bool settled = false}) =>
        r.latestSeries(RcMetric.gross, window(nextDay), Resolution.day, settled: settled);

    setUp(() {
      daily('a', 10);
      daily('b', 5);
    });

    test('Beide Stände von gestern: gemeinsamer Zeitraum, vollständige Summe', () async {
      final r = repo(both);
      await runRcPlan(r, [fetch(now)], now: now);
      expect(await r.cachedSeries(RcMetric.gross, window(nextDay), Resolution.day), isNull);
      final s = (await card(r))!;
      expect(s.range, window(now));
      expect(s.points, hasLength(90));
      expect(s.points.every((p) => p.value == 15 && p.missing.isEmpty), isTrue);
    });

    test('Nur ein Projekt schon neu geladen: beim Laden weiter der gemeinsame Stand', () async {
      final r = repo(both);
      await runRcPlan(r, [fetch(now)], now: now);
      await r.fetchSeries(RcMetric.gross, window(nextDay), Resolution.day, project: 'a');
      final s = (await card(r))!;
      expect(s.range, window(now));
      expect(s.points.every((p) => p.missing.isEmpty), isTrue);
    });

    test('Ein Projekt fällt nach dem Tageswechsel aus: neuer Zeitraum, sein Stand von gestern zählt', () async {
      final r = repo(both);
      await runRcPlan(r, [fetch(now)], now: now);
      clock.advance(const Duration(days: 1));
      daily('a', 20);
      http.path('/projects/b/charts/', const FakeReply(500));
      final out = (await runRcPlan(r, [fetch(nextDay)], now: nextDay, fallback: true)).single;
      expect(out.error, isNull);
      expect(out.errors.keys, ['b']);
      final s = out.snapshot!;
      expect(s.range, window(nextDay));
      expect(s.byProject['b'], isNotNull);
      expect(s.points.last, SeriesPoint(DateTime.utc(2026, 8, 15), 20, missing: const ['b']));
      expect(s.points[s.points.length - 2], SeriesPoint(DateTime.utc(2026, 8, 14), 25));
      expect(s.points, hasLength(90));
      final k = kpiFigure(RcKpi.gross, series: {RcMetric.gross: s.points}, today: nextDay);
      expect(k.value, 28 * 20 + 27 * 5);
      expect(k.missing, ['b']);
    });

    test('Alle Projekte fallen aus: der gemeinsame Stand bleibt, mit Fehler', () async {
      final r = repo(both);
      await runRcPlan(r, [fetch(now)], now: now);
      clock.advance(const Duration(days: 1));
      http.path('/charts/', const FakeReply(500));
      final out = (await runRcPlan(r, [fetch(nextDay)], now: nextDay, fallback: true)).single;
      expect(out.error, isNotNull);
      expect(out.snapshot!.range, window(now));
      expect(out.snapshot!.points.every((p) => p.missing.isEmpty), isTrue);
    });

    test('Kein gemeinsamer Zeitraum: je Projekt der jüngste Stand als Teilsumme', () async {
      final r = repo(both);
      await r.fetchSeries(RcMetric.gross, window(now), Resolution.day, project: 'b');
      await r.fetchSeries(RcMetric.gross, window(nextDay), Resolution.day, project: 'a');
      final s = (await card(r))!;
      expect(s.range, window(nextDay));
      expect(s.points.last.missing, ['b']);
      expect(s.points[s.points.length - 2].value, 15);
    });

    test('Projekt ohne gültigen Key zieht die übrigen nicht zurück', () async {
      await runRcPlan(repo(both), [fetch(now)], now: now);
      final r = repo({'a': SourceStatus.connected, 'b': SourceStatus.reauthRequired});
      await r.fetchSeries(RcMetric.gross, window(nextDay), Resolution.day, project: 'a');
      final s = (await card(r))!;
      expect(s.range, window(nextDay));
      expect(s.points.last.missing, ['b']);
    });

    test('Ohne fallback (Detailseiten) kein Rückgriff auf ältere Zeiträume', () async {
      final r = repo(both);
      await runRcPlan(r, [fetch(now)], now: now);
      final out = await runRcPlan(r, [fetch(nextDay)], now: nextDay, allowFetch: false);
      expect(out.single.snapshot, isNull);
    });
  });

  test('Projekte ohne gültigen Key werden nicht abgerufen, ihr Stand zählt weiter', () async {
    series('a', 10);
    series('b', 5);
    await repo(both).fetchSeries(RcMetric.gross, july, Resolution.day);
    http.requests.clear();
    clock.advance(const Duration(days: 1));
    final r = repo({'a': SourceStatus.connected, 'b': SourceStatus.reauthRequired});
    final out = await runRcPlan(r, [RcFetch(RcMetric.gross, july, Resolution.day)], now: clock.now());
    expect(http.requests.map((q) => q.uri.path), everyElement(contains('/projects/a/')));
    expect(out.single.error, isNull);
    expect(out.single.snapshot!.points.single, SeriesPoint(july.start, 15));
  });

  test('Ein Projekt fällt aus: gespeicherter Stand zählt, Fehler nur an diesem Projekt', () async {
    series('a', 10);
    series('b', 5);
    final r = repo(both);
    final plan = [RcFetch(RcMetric.gross, july, Resolution.day)];
    await runRcPlan(r, plan, now: now);
    final first = clock.now();
    clock.advance(const Duration(hours: 5));
    series('a', 20);
    http.path('/projects/b/charts/', const FakeReply(500));
    final out = (await runRcPlan(r, plan, now: clock.now())).single;
    expect(out.error, isNull);
    expect(out.errors.keys, ['b']);
    expect(out.snapshot!.points.single, SeriesPoint(july.start, 25));
    expect(out.snapshot!.fetchedAt, first);
  });

  test('Projekt ohne gespeicherten Stand fällt aus: Teilsumme', () async {
    series('a', 10);
    http.path('/projects/b/charts/', const FakeReply(500));
    final r = repo(both);
    final plan = [RcFetch(RcMetric.gross, july, Resolution.day)];
    final out = (await runRcPlan(r, plan, now: now)).single;
    expect(out.error, isNull);
    expect(out.snapshot!.points.single, SeriesPoint(july.start, 10, missing: const ['b']));
    http.path('/projects/a/charts/', const FakeReply(500));
    final all = (await runRcPlan(r, plan, now: now, force: true)).single;
    expect(all.error, isA<SourceException>());
    expect(all.errors.keys, unorderedEquals(['a', 'b']));
  });

  test('Nicht summierbare Kennzahlen gibt es nur je Projekt', () async {
    http.path('/charts/', FakeReply(200, churnFixture));
    final r = repo(both);
    final all = RcFetch(RcMetric.churn, july, Resolution.day);
    expect((await runRcPlan(r, [all], now: now)).single.snapshot, isNull);
    expect(http.requests, isEmpty);
    final one = RcFetch(RcMetric.churn, july, Resolution.day, project: 'b');
    expect((await runRcPlan(r, [one], now: now)).single.snapshot!.points.single.value, 4.2);
    expect(http.requests.single.uri.path, contains('/projects/b/'));
  });

  test('Umsatz-Karte mit zwei Projekten: Summe beider Fenster und Delta', () async {
    Map<String, Object?> days(double cur, double prev) => chartFixture(
      ['Revenue'],
      [
        for (var i = 1; i <= 56; i++)
          {
            'cohort': DateTime.utc(2026, 8, 15).subtract(Duration(days: i)).millisecondsSinceEpoch ~/ 1000,
            'measure': 0,
            'value': i <= 28 ? cur : prev,
          },
      ],
    );
    http.path('/projects/a/charts/', FakeReply(200, days(30, 20)));
    http.path('/projects/b/charts/', FakeReply(200, days(10, 20)));
    final r = repo(both);
    final fetch = kpiPlan(now).firstWhere((f) => f.metric == RcMetric.gross);
    final s = (await runRcPlan(r, [fetch], now: now)).single.snapshot!;
    final k = kpiFigure(RcKpi.gross, series: {RcMetric.gross: s.points}, today: now);
    expect(k.value, closeTo(40 * 28, 1e-6));
    expect(k.previous, closeTo(40 * 28, 1e-6));
    expect(k.delta, isNotNull);
    expect(k.missing, isEmpty);
  });

  test('Übersicht: Summe der Projekte, Stand ist der älteste', () async {
    http.path('/metrics/overview', FakeReply(200, overviewFixture));
    final r = repo(both);
    await r.fetchOverview(project: 'a');
    final first = clock.now();
    clock.advance(const Duration(minutes: 5));
    await r.fetchOverview(project: 'b');
    final o = (await r.cachedOverview())!;
    expect(o.mrr, 2 * 1150.5);
    expect(o.activeSubscriptions, 420);
    expect(o.fetchedAt, first);
    expect(o.byProject.keys, ['a', 'b']);
  });

  group('Heute-Wert', () {
    final today = DateTime.utc(2026, 8, 15);
    void todayOf(String p, double v) => http.path('/projects/$p/charts/', FakeReply(200, chart(v, day: today)));

    test('Zwei Projekte: Summe und Zählung je Projekt', () async {
      todayOf('a', 12.5);
      todayOf('b', 7.5);
      final r = repo(both);
      final counts = await r.fetchToday();
      expect(counts.map((c) => c.project), unorderedEquals(['a', 'b']));
      final t = (await r.cachedToday())!;
      expect((t.value, t.source, t.missing.length), (20, RcTodaySource.api, 0));
    });

    test('Wert eines Projekts fehlt: Teilsumme, unbekannt ist nicht 0', () async {
      todayOf('a', 12.5);
      http.path('/projects/b/charts/', const FakeReply(500));
      final r = repo(both);
      await expectLater(r.fetchToday(), throwsA(isA<SourceException>()));
      final t = (await r.cachedToday())!;
      expect(t.value, 12.5);
      expect(t.missing, ['b']);
    });

    test('Key eines Projekts ungültig: Heute-Anteil fehlt, der Index dient nicht als Ersatz', () async {
      todayOf('a', 12.5);
      await db
          .into(db.rcTransactions)
          .insert(
            RcTransactionsCompanion.insert(
              project: 'b',
              store: 'app_store',
              transactionId: 't',
              publicId: 'h',
              customerRef: 'c',
              purchasedAt: '2026-08-15T08:00:00.000Z',
              date: '2026-08-15',
              type: 'renewal',
              amountReport: const Value(5),
              reportCurrency: const Value('EUR'),
              currency: const Value('EUR'),
              status: 'paid',
              updatedAt: '2026-08-15T08:00:00.000Z',
            ),
          );
      final r = repo({'a': SourceStatus.connected, 'b': SourceStatus.reauthRequired});
      await r.fetchToday();
      final t = (await r.cachedToday())!;
      expect((t.value, t.missing.single), (12.5, 'b'));
      expect(http.requests.every((q) => q.uri.path.contains('/projects/a/')), isTrue);
    });

    test('Ein Projekt noch nicht geprüft: Summe ohne Vergleichswert, ganzer Vorwochentag bleibt', () async {
      todayOf('a', 12.5);
      todayOf('b', 7.5);
      Future<void> state(String project, {required bool complete}) async {
        for (final m in ['full', 'quick']) {
          await db
              .into(db.rcSyncState)
              .insertOnConflictUpdate(
                RcSyncStateCompanion.insert(
                  project: project,
                  mode: m,
                  coverageComplete: Value(complete),
                  lastOk: Value(now.millisecondsSinceEpoch),
                ),
              );
        }
      }

      for (final p in ['a', 'b']) {
        await db
            .into(db.rcChartPoints)
            .insert(
              RcChartPointsCompanion.insert(
                project: p,
                chart: 'gross',
                resolution: 'day',
                currency: 'EUR',
                date: '2026-08-08',
                value: const Value(24),
                fetchedAt: 0,
              ),
            );
      }
      await state('a', complete: true);
      await state('b', complete: false);
      final r = repo(both);
      await r.fetchToday();
      var t = (await r.cachedToday())!;
      expect((t.value, t.previous, t.delta, t.previousDay), (20, null, null, 48));
      await state('b', complete: true);
      t = (await r.cachedToday())!;
      expect(t.previous, isNotNull);
      expect(t.delta, isNotNull);
    });

    test('Rückfall auf den Index nur für das Projekt ohne API-Wert', () async {
      todayOf('a', 12.5);
      http.path('/projects/b/charts/', FakeReply(200, chartFixture(['Revenue'], const [])));
      for (final m in ['full', 'quick']) {
        await db
            .into(db.rcSyncState)
            .insert(
              RcSyncStateCompanion.insert(
                project: 'b',
                mode: m,
                coverageComplete: const Value(true),
                lastOk: Value(now.millisecondsSinceEpoch),
              ),
            );
      }
      await db
          .into(db.rcTransactions)
          .insert(
            RcTransactionsCompanion.insert(
              project: 'b',
              store: 'app_store',
              transactionId: 't',
              publicId: 'h',
              customerRef: 'c',
              purchasedAt: '2026-08-15T08:00:00.000Z',
              date: '2026-08-15',
              type: 'renewal',
              amountReport: const Value(5),
              reportCurrency: const Value('EUR'),
              currency: const Value('EUR'),
              status: 'paid',
              updatedAt: '2026-08-15T08:00:00.000Z',
            ),
          );
      final r = repo(both);
      await r.fetchToday();
      final t = (await r.cachedToday())!;
      expect(t.value, 17.5);
      expect(t.missing, isEmpty);
      expect(t.source, RcTodaySource.transactionIndex);
    });
  });
}
