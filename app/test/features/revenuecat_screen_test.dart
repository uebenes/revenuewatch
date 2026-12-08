import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/net_model.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';
import 'package:revenuewatch/features/revenuecat/revenuecat_screen.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ProviderContainer> pump(
    WidgetTester t,
    FakeRcRepo repo, {
    required DateTime now,
    AreaSelection selection = const AreaSelection(
      metric: 'gross',
      period: PeriodId.months12,
      resolution: Resolution.month,
    ),
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 1400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(repo),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              area: AppArea.revenueCat,
              rc: const RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1'),
              rcStatus: SourceStatus.connected,
              selections: {...defaultSelections, AppArea.revenueCat: selection},
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  Future<void> chooseMetric(WidgetTester t, String label) async {
    await t.tap(find.byKey(const ValueKey('metric-select')));
    await t.pumpAndSettle();
    await t.tap(find.text(label).last);
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
  }

  SegmentedButton<Resolution> resolutionButton(WidgetTester t) =>
      t.widget<SegmentedButton<Resolution>>(find.byKey(const ValueKey('resolution-select')));

  testWidgets('Kacheln aus Übersicht und Brutto im Zeitraum, Kurve mit 12 Monatspunkten', (t) async {
    final now = DateTime.utc(2026, 8, 15, 12);
    final repo = FakeRcRepo(now);
    await pump(t, repo, now: now);
    expect(find.text('€529.38'), findsOneWidget);
    expect(find.text('68'), findsOneWidget);
    expect(find.text('1,103'), findsOneWidget);
    expect(find.text('€120.00'), findsOneWidget); // 12 × 10 Brutto
    expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(12));
    expect(find.text('Aug 1, 2025 – Jul 31, 2026'), findsOneWidget);
    expect(find.text('1 incomplete period excluded'), findsOneWidget);
    expect(
      repo.fetches.where((f) => f.$1 == RcMetric.gross && f.$2 == periodRange(PeriodId.months12, now)).single.$3,
      Resolution.month,
    );
  });

  testWidgets('Aktive Kunden: 28 Tage, nur Tag, danach wieder Monat', (t) async {
    final now = DateTime.utc(2026, 8, 15, 12);
    final repo = FakeRcRepo(now);
    final c = await pump(t, repo, now: now);
    await chooseMetric(t, 'Active customers');
    final last = repo.fetches.last;
    expect(last.$1, RcMetric.activeCustomers);
    expect(last.$2, last28Days(now));
    expect(last.$3, Resolution.day);
    expect(find.text('28-day window'), findsOneWidget);
    expect(resolutionButton(t).selected, {Resolution.day});
    expect(resolutionButton(t).segments.where((s) => s.enabled).map((s) => s.value), [Resolution.day]);
    expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points, hasLength(28));
    // Gespeicherte Auflösung bleibt Monat.
    expect(c.read(selectionProvider(AppArea.revenueCat)).resolution, Resolution.month);
    await chooseMetric(t, 'MRR');
    expect(resolutionButton(t).selected, {Resolution.month});
    expect(repo.fetches.last.$3, Resolution.month);
    expect(repo.fetches.last.$2, periodRange(PeriodId.months12, now));
  });

  testWidgets('Monatserster: laufender Monat nicht wählbar', (t) async {
    final now = DateTime.utc(2026, 9, 1, 8);
    await pump(t, FakeRcRepo(now), now: now);
    final chip = t.widget<ChoiceChip>(find.byKey(const ValueKey('period-currentMonth')));
    expect(chip.onSelected, isNull);
    expect(t.widget<ChoiceChip>(find.byKey(const ValueKey('period-days30'))).onSelected, isNotNull);
  });

  testWidgets('Kurvenfehler entfernt die Kacheln nicht; Wiederholen', (t) async {
    final now = DateTime.utc(2026, 8, 15, 12);
    final repo = FakeRcRepo(now)..failSeries = true;
    await pump(t, repo, now: now);
    expect(find.text('€529.38'), findsOneWidget);
    expect(find.byKey(const ValueKey('chart-error')), findsOneWidget);
    repo.failSeries = false;
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chart-error')), findsNothing);
    expect(find.byType(RevenueChart), findsOneWidget);
    expect(find.text('€529.38'), findsOneWidget);
  });

  testWidgets('Netto-Modell: Kurve aus Brutto mit Modell-Kennzeichnung', (t) async {
    final now = DateTime.utc(2026, 8, 15, 12);
    final repo = FakeRcRepo(now);
    await pump(
      t,
      repo,
      now: now,
      selection: const AreaSelection(metric: 'net', period: PeriodId.lastMonth, resolution: Resolution.day),
    );
    final pts = t.widget<RevenueChart>(find.byType(RevenueChart)).points;
    expect(pts.first.value, closeTo(10 / 1.19 * 0.85, 1e-9));
    expect(find.text('Model · VAT 19 % · store fee 15 %'), findsWidgets);
  });

  test('Kurvenpunkte: fehlende Buckets sind Lücken', () {
    final range = DateRange(DateTime.utc(2026, 7, 1), DateTime.utc(2026, 7, 3));
    final pts = rcChartPoints([SeriesPoint(DateTime.utc(2026, 7, 1), 5)], range, Resolution.day);
    expect(pts.map((p) => p.value), [5, null, null]);
  });

  testWidgets('Netto-Modell ändern aktualisiert Kachel, Kurve und Kennzeichnung ohne API-Aufruf', (t) async {
    final now = DateTime.utc(2026, 8, 15, 12);
    final repo = FakeRcRepo(now);
    final c = await pump(
      t,
      repo,
      now: now,
      selection: const AreaSelection(metric: 'net', period: PeriodId.months12, resolution: Resolution.month),
    );
    expect(find.text('€85.71'), findsWidgets); // 120 / 1,19 × 0,85
    expect(find.text('Model · VAT 19 % · store fee 15 %'), findsWidgets);
    final before = repo.fetches.length;
    await c.read(settingsProvider.notifier).setNetModel(const NetModel(vatPercent: 0, storeFeePercent: 30));
    await t.pumpAndSettle();
    expect(find.text('€84.00'), findsWidgets);
    expect(find.text('Model · VAT 0 % · store fee 30 %'), findsWidgets);
    final last = t.widget<RevenueChart>(find.byType(RevenueChart)).points.last.value;
    expect(last, closeTo(7, 1e-9)); // 10 × 0,7
    expect(repo.fetches.length, before);
  });
}
