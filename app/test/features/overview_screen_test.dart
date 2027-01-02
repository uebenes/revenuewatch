// Übersicht (redesign-v2 Tasks 6.1–6.4).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/charts/stacked_bars.dart';
import 'package:revenuewatch/features/common/cards.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());
  final now = DateTime.utc(2026, 8, 15, 12);

  /// AdMob: 1 € je Tag von [from] bis heute.
  Map<DateTime, AdCounts> adDays({DateTime? from, Set<DateTime> skip = const {}}) => {
    for (final d in daysIn(DateRange(from ?? DateTime.utc(2025, 1, 1), DateTime.utc(2026, 8, 15))))
      if (!skip.contains(d)) d: const AdCounts(earningsMicros: 1000000),
  };

  Future<ProviderContainer> pump(
    WidgetTester t, {
    RevenueCatRepository? rc,
    FakeAdRepo? ad,
    String adCurrency = 'EUR',
  }) async {
    await t.binding.setSurfaceSize(const Size(420, 3200));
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
              rcProjects: rc?.projects ?? const [],
              adMob: ad == null
                  ? null
                  : AdMobConnection(publisherId: 'pub-1', currency: adCurrency, timeZone: ad.timeZone),
              adMobStatus: ad == null ? SourceStatus.none : SourceStatus.connected,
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

  Finder inKey(String key, Finder f) => find.descendant(of: find.byKey(ValueKey(key)), matching: f);
  Finder note(String period) => inKey('period-$period', find.byKey(const ValueKey('period-note')));
  Finder bars(String chart) => inKey(chart, find.byKey(const ValueKey('stacked-bars')));

  /// Liest den Balken [fromEnd] (0 = letzter) des Verlaufs [chart] ab.
  Future<String> readBar(WidgetTester t, String chart, {int fromEnd = 0}) async {
    await t.ensureVisible(bars(chart));
    // Gebündeltes Neulesen abwarten: Es entfernt eine laufende Markierung.
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    final box = t.getRect(bars(chart));
    final n = t.widget<StackedBarChart>(find.byKey(ValueKey(chart))).bars.length;
    final x = box.left + BarGeometry(n, box.size).x(n - 1 - fromEnd);
    final g = await t.startGesture(Offset(x, box.center.dy));
    await t.pump(const Duration(milliseconds: 500));
    final text = t.widget<Text>(inKey(chart, find.byKey(const ValueKey('chart-readout')))).data!;
    await g.up();
    await t.pump();
    return text;
  }

  String value(WidgetTester t, String period) =>
      t.widget<Text>(inKey('period-$period', find.byKey(const ValueKey('period-value')))).data!;

  testWidgets('Beide Quellen: Heute mit Split, Stand, vorläufig; Karten mit Split und Delta', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );
    // Keine Auswahl von Zeitraum, Auflösung oder Kennzahl.
    expect(find.byKey(const ValueKey('period-selector')), findsNothing);
    expect(t.widget<Text>(find.byKey(const ValueKey('today-total'))).data, '€13.50');
    expect(inKey('today-rc', find.text('€12.50')), findsOneWidget);
    expect(inKey('today-ad', find.text('€1.00')), findsOneWidget);
    expect(find.byKey(const ValueKey('today-asof')), findsOneWidget);
    expect(find.byKey(const ValueKey('today-provisional')), findsOneWidget);
    expect(find.byKey(const ValueKey('today-tz')), findsNothing);
    expect(find.byKey(const ValueKey('today-ad-asof')), findsOneWidget);
    // Ohne Vergleichswert von RevenueCat weder Delta am Anteil noch an der Summe.
    expect(find.byKey(const ValueKey('today-delta')), findsNothing);
    expect(inKey('today-card', find.byKey(const ValueKey('today-rc-delta'))), findsNothing);
    expect(inKey('today-card', find.byKey(const ValueKey('delta'))), findsNothing);
    expect(inKey('today-card', find.byKey(const ValueKey('split-bar'))), findsOneWidget);

    // Letzter Monat (Juli): 31 × 10 € + 31 × 1 € = 341 €, gleich wie Juni → Delta.
    expect(value(t, 'lastMonth'), '€341.00');
    expect(inKey('period-lastMonth', find.text('€310.00')), findsOneWidget);
    expect(inKey('period-lastMonth', find.text('€31.00')), findsOneWidget);
    expect(inKey('period-yesterday', find.byKey(const ValueKey('delta'))), findsOneWidget);
    expect(find.byKey(const ValueKey('period-thisYear')), findsOneWidget);
    // Letztes Jahr als letzte Karte: 365 × 11 €; AdMob reicht nicht bis 2024 zurück.
    expect(t.widgetList<PeriodCard>(find.byType(PeriodCard)).last.key, const ValueKey('period-lastYear'));
    expect(value(t, 'lastYear'), '€4,015.00');
    expect(t.widget<Text>(note('lastYear')).data, 'Comparison not available');
    expect(find.byKey(const ValueKey('not-connected-adMob')), findsNothing);

    // Info-Sheet: gemischte Basis.
    await t.tap(find.byKey(const ValueKey('today-info')));
    await t.pumpAndSettle();
    expect(find.textContaining('Mixed basis'), findsWidgets);
    expect(find.textContaining('AdMob days in'), findsNothing);
    expect(find.text('RevenueCat share: Gross'), findsOneWidget);
  });

  testWidgets('RC-Delta in % am RevenueCat-Anteil, wenn verfügbar', (t) async {
    final rc = FakeRcRepo(now)..todayPrevious = 10;
    await pump(
      t,
      rc: rc,
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );
    expect(t.widget<Text>(find.byKey(const ValueKey('today-rc-delta'))).data, '▲ 25%');
  });

  testWidgets('Nur RevenueCat: nur Abo-Anteil, Hinweis AdMob verbinden', (t) async {
    await pump(t, rc: FakeRcRepo(now));
    expect(t.widget<Text>(find.byKey(const ValueKey('today-total'))).data, '€12.50');
    expect(find.byKey(const ValueKey('today-ad')), findsNothing);
    expect(find.byKey(const ValueKey('not-connected-adMob')), findsOneWidget);
    expect(value(t, 'lastMonth'), '€310.00');
    expect(find.byKey(const ValueKey('split-bar')), findsNothing);
  });

  testWidgets('AdMob-Zeitzone ≠ UTC: Kurzhinweis und Hinweis im Info-Sheet', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now, timeZone: 'America/Los_Angeles'),
    );
    expect(find.byKey(const ValueKey('today-tz')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('today-info')));
    await t.pumpAndSettle();
    expect(find.text('AdMob days in America/Los_Angeles, RevenueCat days in UTC'), findsOneWidget);
  });

  testWidgets('AdMob-Historie zu kurz: Wert, aber „Vergleich nicht verfügbar“', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(
        days: adDays(from: DateTime.utc(2026, 7, 1)),
        lastOk: now,
      ),
    );
    expect(value(t, 'lastMonth'), '€341.00');
    expect(t.widget<Text>(note('lastMonth')).data, 'Comparison not available');
    expect(inKey('period-lastMonth', find.byKey(const ValueKey('delta'))), findsNothing);
    expect(t.widget<Text>(note('thisYear')).data, 'incomplete');
  });

  testWidgets('Lücke in den letzten 7 Tagen: unvollständig, kein Delta', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(
        days: adDays(skip: {DateTime.utc(2026, 8, 10)}),
        lastOk: now,
      ),
    );
    expect(t.widget<Text>(note('days7')).data, 'incomplete');
    expect(value(t, 'days7'), '€76.00');
    expect(inKey('period-days7', find.byKey(const ValueKey('delta'))), findsNothing);
    expect(inKey('period-yesterday', find.byKey(const ValueKey('delta'))), findsOneWidget);
  });

  testWidgets('Währungsabweichung: keine Summe, Hinweis im Info-Sheet', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now, currency: 'USD'),
      adCurrency: 'USD',
    );
    expect(t.widget<Text>(find.byKey(const ValueKey('today-total'))).data, 'not available');
    expect(value(t, 'yesterday'), 'not available');
    await t.tap(find.byKey(const ValueKey('today-info')));
    await t.pumpAndSettle();
    expect(find.textContaining('USD'), findsWidgets);
  });

  testWidgets('30 Tage: Long-Press liest Datum, Gesamt und beide Anteile; Lücke unvollständig', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(
        days: adDays(skip: {DateTime.utc(2026, 8, 14)}),
        lastOk: now,
      ),
    );
    final chart = find.byKey(const ValueKey('overview-bars'));
    final state = t.state<StackedBarChartState>(chart);
    expect(t.widget<StackedBarChart>(chart).bars, hasLength(30));
    final box = t.getRect(bars('overview-bars'));
    // Letzter Balken (14.8., AdMob fehlt).
    final g = await t.startGesture(Offset(box.right - 56 - 2, box.center.dy));
    await t.pump(const Duration(milliseconds: 500));
    expect(state.selectedIndex, 29);
    var text = t.widget<Text>(find.byKey(const ValueKey('chart-readout'))).data!;
    expect(text, contains('Aug 14'));
    expect(text, contains('RevenueCat €10.00'));
    expect(text, contains('AdMob unknown'));
    expect(text, contains('incomplete'));
    await g.moveBy(Offset(-(box.width - 56) / 30, 0));
    await t.pump();
    expect(state.selectedIndex, 28);
    text = t.widget<Text>(find.byKey(const ValueKey('chart-readout'))).data!;
    expect(text, contains('€11.00'));
    expect(text, isNot(contains('incomplete')));
    await g.up();
    await t.pump();
    expect(state.selectedIndex, isNull);
  });

  testWidgets('30 Tage: vertikales Ziehen scrollt, ohne abzulesen', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 800));
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );
    await t.binding.setSurfaceSize(const Size(420, 800));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(bars('overview-bars'), 300);
    final before = t.getTopLeft(bars('overview-bars'));
    await t.drag(bars('overview-bars'), const Offset(0, -150));
    await t.pumpAndSettle();
    expect(t.getTopLeft(bars('overview-bars')).dy, lessThan(before.dy));
    expect(t.state<StackedBarChartState>(find.byKey(const ValueKey('overview-bars'))).selectedIndex, isNull);
  });

  group('12 Monate', () {
    testWidgets('unter den 30 Tagen; Monat mit Jahr, Summe und Anteilen; gleich der Karte „Letzter Monat“', (t) async {
      await pump(
        t,
        rc: FakeRcRepo(now),
        ad: FakeAdRepo(days: adDays(), lastOk: now),
      );
      expect(find.text('LAST 12 MONTHS'), findsOneWidget);
      expect(t.getTopLeft(bars('overview-month-bars')).dy, greaterThan(t.getBottomLeft(bars('overview-bars')).dy));
      final months = t.widget<StackedBarChart>(find.byKey(const ValueKey('overview-month-bars'))).bars;
      expect(months.map((b) => b.date), [for (var m = 8; m < 20; m++) DateTime.utc(2025, m, 1)]);
      expect(await readBar(t, 'overview-month-bars'), 'Jul 2026 · €341.00 · RevenueCat €310.00 · AdMob €31.00');
      expect(value(t, 'lastMonth'), '€341.00');
      expect(find.byKey(const ValueKey('chart-readout')), findsNothing); // Loslassen entfernt die Markierung
      expect(find.byKey(const ValueKey('overview-month-bars-currency')), findsNothing);
    });

    testWidgets('AdMob beginnt mitten im Juni: Juni Teilsumme, Mai unbekannt', (t) async {
      await pump(
        t,
        rc: FakeRcRepo(now),
        ad: FakeAdRepo(
          days: adDays(from: DateTime.utc(2026, 6, 10)),
          lastOk: now,
        ),
      );
      expect(
        await readBar(t, 'overview-month-bars', fromEnd: 1),
        'Jun 2026 · €321.00 · RevenueCat €300.00 · AdMob €21.00 · incomplete',
      );
      expect(
        await readBar(t, 'overview-month-bars', fromEnd: 2),
        'May 2026 · €310.00 · RevenueCat €310.00 · AdMob unknown · incomplete',
      );
    });

    testWidgets('Nur RevenueCat: kein AdMob in Werten und Legende, vollständig', (t) async {
      await pump(t, rc: FakeRcRepo(now));
      expect(await readBar(t, 'overview-month-bars'), 'Jul 2026 · €310.00 · RevenueCat €310.00');
      expect(inKey('overview-list', find.text('RevenueCat')), findsWidgets);
      expect(inKey('overview-list', find.text('AdMob')), findsNothing);
    });

    testWidgets('Umstellen auf Netto wirkt sofort und ohne Abruf', (t) async {
      final rc = FakeRcRepo(now);
      final ad = FakeAdRepo(days: adDays(), lastOk: now);
      final c = await pump(t, rc: rc, ad: ad);
      final before = (rc.fetches.length, ad.refreshes);
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(overviewBasis: RcBasis.net));
      await t.pumpAndSettle();
      final net = c.read(settingsProvider).netModel.apply(310)!;
      final july = t.widget<StackedBarChart>(find.byKey(const ValueKey('overview-month-bars'))).bars.last;
      expect(net, lessThan(310));
      expect(july.rc, closeTo(net, 1e-6));
      expect(july.ad, 31);
      expect((rc.fetches.length, ad.refreshes), before);
    });
  });

  testWidgets('Andere Währung: kein gemeinsamer Stapel, AdMob in eigener Währung, Hinweis unter beiden', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now, currency: 'USD'),
      adCurrency: 'USD',
    );
    for (final chart in ['overview-bars', 'overview-month-bars']) {
      final all = t.widget<StackedBarChart>(find.byKey(ValueKey(chart))).bars;
      expect(all.every((b) => b.stackTop == b.rc), isTrue, reason: chart);
      expect(t.widget<Text>(find.byKey(ValueKey('$chart-currency'))).data, contains('USD'));
    }
    expect(await readBar(t, 'overview-month-bars'), r'Jul 2026 · unknown · RevenueCat €310.00 · AdMob $31.00');
  });

  test('Achse: runde Obergrenze', () {
    expect(niceAxisMax(163.36), 200);
    expect(niceAxisMax(41), 50);
    expect(niceAxisMax(9), 10);
    expect(niceAxisMax(0), 1);
  });

  testWidgets('Kein Teilen-Button, auch wenn Daten da sind', (t) async {
    await pump(
      t,
      rc: FakeRcRepo(now),
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );
    expect(find.byType(StackedBarChart, skipOffstage: false), findsNWidgets(2));
    expect(find.byKey(const ValueKey('share-button'), skipOffstage: false), findsNothing);
  });

  group('Mehrere Projekte', () {
    late FakeRcPart a;
    late FakeRcPart b;
    setUp(() {
      a = FakeRcPart(now, const IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1'));
      b = FakeRcPart(now, const IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2'));
    });
    Future<void> both(WidgetTester t) async => pump(
      t,
      rc: MultiProjectRevenueCatRepository.of([a, b]),
      ad: FakeAdRepo(days: adDays(), lastOk: now),
    );

    testWidgets('Zwei Projekte: Heute und Karten als Summe, keine Kennzeichnung', (t) async {
      await both(t);
      expect(inKey('today-rc', find.text('€25.00')), findsOneWidget);
      expect(find.byKey(const ValueKey('today-partial')), findsNothing);
      expect(value(t, 'lastMonth'), '€651.00'); // 31 × (20 + 1)
    });

    testWidgets('Zeitraumkarte mit fehlendem Projekt: Teilsumme, Delta trotzdem', (t) async {
      final gap = DateTime.utc(2026, 7, 10);
      b.valueOf = (_, d, _) => d == gap ? null : 10;
      await both(t);
      expect(value(t, 'lastMonth'), '€641.00');
      expect(t.widget<Text>(note('lastMonth')).data, contains('without project Beta'));
      expect(inKey('period-lastMonth', find.byKey(const ValueKey('delta'))), findsOneWidget);
    });

    testWidgets('Heute-Wert eines Projekts fehlt: Teilsumme nennt es', (t) async {
      b.failToday = true;
      await both(t);
      expect(inKey('today-rc', find.text('€12.50')), findsOneWidget);
      expect(t.widget<Text>(find.byKey(const ValueKey('today-partial'))).data, contains('without project Beta'));
    });

    testWidgets('Monat im Verlauf ablesen: Teilsumme nennt das fehlende Projekt einmal', (t) async {
      final gaps = {DateTime.utc(2026, 7, 10), DateTime.utc(2026, 7, 11)};
      b.valueOf = (_, d, _) => gaps.contains(d) ? null : 10;
      await both(t);
      expect(
        await readBar(t, 'overview-month-bars'),
        'Jul 2026 · €631.00 · RevenueCat €600.00 · AdMob €31.00 · incomplete · without project Beta',
      );
    });

    testWidgets('Tag im Verlauf ablesen: Teilsumme mit fehlendem Projekt', (t) async {
      final gap = DateTime.utc(2026, 8, 14);
      b.valueOf = (_, d, _) => d == gap ? null : 10;
      await both(t);
      final box = t.getRect(bars('overview-bars'));
      final g = await t.startGesture(Offset(box.right - 56 - 2, box.center.dy));
      await t.pump(const Duration(milliseconds: 500));
      final readout = t.widget<Text>(find.byKey(const ValueKey('chart-readout'))).data!;
      expect(readout, contains('RevenueCat €10.00'));
      expect(readout, contains('without project Beta'));
      await g.up();
      await t.pump();
    });
  });
}
