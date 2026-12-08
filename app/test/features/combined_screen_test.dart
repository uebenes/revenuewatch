import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());
  final now = DateTime.utc(2026, 8, 15, 12);

  /// AdMob: 1 € je Tag im Juli und Juni (Vorperiode vollständig).
  Map<DateTime, AdCounts> adDays({bool previous = true}) => {
    for (final d in daysIn(
      DateRange(DateTime.utc(previous ? 2026 : 2026, previous ? 6 : 7, 1), DateTime.utc(2026, 7, 31)),
    ))
      d: const AdCounts(earningsMicros: 1000000),
  };

  Future<ProviderContainer> pump(
    WidgetTester t, {
    FakeRcRepo? rc,
    FakeAdRepo? ad,
    Resolution resolution = Resolution.day,
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 1800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(rc),
          adMobRepositoryProvider.overrideWithValue(ad),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              rc: rc == null ? null : const RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1'),
              rcStatus: rc == null ? SourceStatus.none : SourceStatus.connected,
              adMob: ad == null ? null : AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: ad.timeZone),
              adMobStatus: ad == null ? SourceStatus.none : SourceStatus.connected,
              selections: {
                ...defaultSelections,
                AppArea.combined: AreaSelection(metric: 'total', period: PeriodId.lastMonth, resolution: resolution),
              },
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pumpAndSettle();
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  testWidgets('Beide Quellen: gestapelt, Kacheln, Vorperiode, gemischte Basis', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );
    final chart = t.widget<RevenueChart>(find.byType(RevenueChart));
    expect(chart.stacked, isTrue);
    expect(chart.points.first.value, 10);
    expect(chart.points.first.secondary, 1);
    expect(find.text('€341.00'), findsOneWidget); // 31 × (10 + 1)
    expect(find.text('€310.00'), findsOneWidget);
    expect(find.text('€31.00'), findsOneWidget);
    expect(find.text('9.1%'), findsOneWidget);
    // Juni: 30 × 11 = 330 → +3,3 %
    expect(
      find.descendant(of: find.byKey(const ValueKey('tile-change')), matching: find.text('+3.3%')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('mixed-basis')), findsOneWidget);
    expect(find.byKey(const ValueKey('tz-hint')), findsNothing); // UTC
  });

  testWidgets('Netto ändert nur den Abo-Anteil', (t) async {
    final c = await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );
    await t.tap(find.text('Net model'));
    await t.pumpAndSettle();
    expect(c.read(settingsProvider).combinedNet, isTrue);
    final chart = t.widget<RevenueChart>(find.byType(RevenueChart));
    expect(chart.points.first.value, closeTo(10 / 1.19 * 0.85, 1e-9));
    expect(chart.points.first.secondary, 1);
    expect(find.text('€31.00'), findsOneWidget);
  });

  testWidgets('Fehlende AdMob-Vorperiode: Veränderung nicht verfügbar; Zeitzonenhinweis', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(previous: false), timeZone: 'America/Los_Angeles', lastOk: now),
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('tile-change')), matching: find.text('not available')),
      findsOneWidget,
    );
    expect(find.text('AdMob days in America/Los_Angeles, RevenueCat days in UTC'), findsOneWidget);
  });

  testWidgets('Nur RevenueCat: Abo-Anteil, Hinweis AdMob verbinden', (t) async {
    await pump(t, rc: FakeRcRepo(now));
    expect(t.widget<RevenueChart>(find.byType(RevenueChart)).stacked, isFalse);
    expect(find.text('Connect AdMob to include ad revenue'), findsOneWidget);
    expect(find.text('€310.00'), findsWidgets);
  });

  testWidgets('Währungsabweichung: keine Summe, Hinweis', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), currency: 'USD', lastOk: now),
    );
    expect(find.textContaining('no total is formed'), findsOneWidget);
    expect(t.widget<RevenueChart>(find.byType(RevenueChart)).points.every((p) => p.incomplete), isTrue);
  });
}
