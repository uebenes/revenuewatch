// Ladeumfang je Ansicht (redesign-v2 Task 4.7, data-sync „Nur benötigte Daten laden“).
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/load_plan.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/repositories/rc_loader.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_charts.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

void main() {
  final today = DateTime.utc(2026, 12, 9, 14);

  test('Übersicht: nur eine Brutto-Tagesreihe, keine Churn-/ARPU-Reihen, deckt alle Karten ab', () {
    final plan = overviewPlan(today);
    expect(plan, hasLength(1));
    final f = plan.single;
    expect(f.metric, RcMetric.gross);
    expect(f.resolution, Resolution.day);
    expect(f.filter, RcFilterSelection.none);
    // „Letztes Jahr“ ggü. vorletztem Jahr ab 1. Januar 2024, bis gestern (nie heute).
    expect(f.range, DateRange(DateTime.utc(2024, 1, 1), DateTime.utc(2026, 12, 8)));
  });

  test('Übersicht am 1. Januar: die beiden abgeschlossenen Vorjahre', () {
    final f = overviewPlan(DateTime.utc(2027, 1, 1, 9)).single;
    expect(f.range, DateRange(DateTime.utc(2025, 1, 1), DateTime.utc(2026, 12, 31)));
  });

  test('12-Monats-Verlauf: abgeschlossene Monate, immer in der geladenen Reihe', () {
    expect(overviewMonthsRange(today), DateRange(DateTime.utc(2025, 12, 1), DateTime.utc(2026, 11, 30)));
    expect(
      overviewMonthsRange(DateTime.utc(2027, 1, 1, 9)),
      DateRange(DateTime.utc(2026, 1, 1), DateTime.utc(2026, 12, 31)),
    );
    for (var m = 1; m <= 12; m++) {
      for (final day in [DateTime.utc(2027, m, 1), DateTime.utc(2027, m + 1, 0)]) {
        final months = overviewMonthsRange(day);
        final loaded = overviewPlan(day).single.range;
        expect(loaded.contains(months.start) && loaded.contains(months.end), isTrue, reason: '$day');
      }
    }
  });

  test('Kennzahlkarten: sieben Reihen, gemeinsames 90-Tage-Fenster, 28 Tage, 12 Monate', () {
    final plan = kpiPlan(today);
    expect(plan.map((f) => f.metric).toSet(), {
      RcMetric.gross,
      RcMetric.mrr,
      RcMetric.subscriptions,
      RcMetric.newCustomers,
      RcMetric.activeCustomers,
      RcMetric.churn,
      RcMetric.arpu,
    });
    expect(plan, hasLength(7));
    final window = kpiDayWindow(today);
    expect(window.days, 90);
    for (final m in [RcMetric.gross, RcMetric.mrr, RcMetric.subscriptions, RcMetric.newCustomers]) {
      expect(plan.firstWhere((f) => f.metric == m).range, window);
    }
    expect(plan.firstWhere((f) => f.metric == RcMetric.activeCustomers).range.days, 28);
    expect(plan.firstWhere((f) => f.metric == RcMetric.churn).resolution, Resolution.month);
  });

  test('Detailseite: nur die gewählte Kennzahl samt Vorperiode, mit Filter', () {
    const filter = RcFilterSelection({RcFilterDimension.country: 'DE'});
    final plan = detailPlan(RcMetric.mrr, PeriodId.days30, Resolution.day, today, filter: filter);
    expect(plan.map((f) => f.metric).toSet(), {RcMetric.mrr});
    expect(plan, hasLength(2));
    expect(plan.last.range, plan.first.range.previous());
    expect(plan.every((f) => f.filter == filter), isTrue);
    expect(detailPlan(RcMetric.mrr, PeriodId.lastMonth, Resolution.day, today, compare: false), hasLength(1));
  });

  test('Kennzahl wechseln: nur MRR wird abgerufen, Karten nicht erneut', () async {
    final repo = FakeRcRepo(today);
    await runRcPlan(repo, kpiPlan(today), now: today);
    final before = repo.fetches.length;
    await runRcPlan(repo, detailPlan(RcMetric.gross, PeriodId.days30, Resolution.day, today), now: today);
    repo.fetches.clear();
    await runRcPlan(repo, detailPlan(RcMetric.mrr, PeriodId.days30, Resolution.day, today), now: today);
    expect(before, 7);
    expect(repo.fetches.map((f) => f.$1).toSet(), {RcMetric.mrr});
    expect(repo.fetches, hasLength(2));
    // Karten sind frisch: erneutes Ausführen ruft nichts ab.
    repo.fetches.clear();
    await runRcPlan(repo, kpiPlan(today), now: today);
    expect(repo.fetches, isEmpty);
  });

  test('Ausfall einer Reihe: eigener Fehler, die übrigen laden', () async {
    final repo = FakeRcRepo(today)..failingMetrics.add(RcMetric.churn);
    final out = await runRcPlan(repo, kpiPlan(today), now: today);
    expect(out.where((o) => o.error != null).map((o) => o.fetch.metric), [RcMetric.churn]);
    expect(out.where((o) => o.snapshot != null), hasLength(6));
  });

  test('onResult meldet jede Reihe, sobald sie fertig ist; eine langsame hält die übrigen nicht auf', () async {
    final repo = FakeRcRepo(today);
    final slow = Completer<void>();
    repo.holdMetric[RcMetric.arpu] = slow.future;
    final ready = <RcMetric>[];
    final run = runRcPlan(repo, kpiPlan(today), now: today, onResult: (o) => ready.add(o.fetch.metric));
    await pumpEventQueue();
    expect(ready, hasLength(6));
    expect(ready, isNot(contains(RcMetric.arpu)));
    slow.complete();
    final out = await run;
    expect(ready.last, RcMetric.arpu);
    expect(out.map((o) => o.fetch), kpiPlan(today)); // Ergebnis in Planreihenfolge
  });

  test('RevenueCat-Übersicht mit leerem Cache: 7 Anfragen sofort und gleichzeitig, in Kartenreihenfolge', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final http = FakeAdapter();
    final clock = FakeClock(today);
    final limiterClock = FakeClock(today);
    final gate = Completer<void>();
    http.hold = (_) => gate.future;
    http.handler = (o) {
      final chart = o.uri.pathSegments.last;
      final f = switch (chart) {
        'revenue' => revenueFixture,
        'mrr' => mrrFixture,
        'actives' => activesFixture,
        'customers_new' => newCustomersFixture,
        'customers_active' => activeCustomersFixture,
        'churn' => churnFixture,
        _ => arpuFixture,
      };
      return FakeReply(200, f);
    };
    final repo = RealRevenueCatRepository(
      db: db,
      project: 'proj',
      currency: 'EUR',
      clock: clock,
      client: () async => RevenueCatClient(
        apiKey: 'sk_test',
        projectId: 'proj',
        dio: fakeDio(http),
        clock: limiterClock,
        chartLimiter: RateLimiter(clock: limiterClock),
      ),
    );
    final run = runRcPlan(repo, kpiPlan(today), now: today);
    await pumpEventQueue(times: 200);
    // Noch keine Antwort, aber alle Anfragen sind unterwegs.
    expect(http.requests.map((r) => r.uri.pathSegments.last), [
      'mrr', 'revenue', 'actives', 'customers_new', 'customers_active', 'churn', 'ltv_per_customer', //
    ]);
    gate.complete();
    final out = await run;
    expect(out.every((o) => o.error == null), isTrue);
    expect(http.requests, hasLength(7));
    expect(http.requests.every((r) => r.uri.path.contains('/charts/')), isTrue);
    expect(limiterClock.sleeps, isEmpty);
  });
}
