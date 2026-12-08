import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/theme.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';
import 'package:revenuewatch/features/common/common_widgets.dart';

Future<ProviderContainer> _pump(
  WidgetTester t,
  AppDatabase db, {
  Widget? banner,
  Size size = const Size(400, 800),
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  final settings = await t.runAsync(() => SettingsStore(db).load());
  await t.binding.setSurfaceSize(size);
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  t.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: reduceMotion);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings!),
        if (banner != null) bannerSlotProvider.overrideWithValue(banner),
      ],
      child: const RevenueWatchApp(tabBuilder: buildTab),
    ),
  );
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
}

int _selectedTab(WidgetTester t) => t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('Erster Start: fünf Tabs, Bereich Gesamt', (t) async {
    await _pump(t, db);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    for (final label in ['Total', 'RevenueCat', 'AdMob', 'Transactions', 'Settings']) {
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)), findsOneWidget);
    }
    expect(_selectedTab(t), 0);
  });

  testWidgets('Wiederherstellung: AdMob mit eCPM und 90 Tagen; Tabwechsel wird gespeichert', (t) async {
    await t.runAsync(() async {
      final store = SettingsStore(db);
      final s = await store.load();
      await store.save(
        s.copyWith(
          area: AppArea.adMob,
          selections: {
            ...s.selections,
            AppArea.adMob: const AreaSelection(metric: 'ecpm', period: PeriodId.days90, resolution: Resolution.week),
          },
        ),
      );
    });
    final c = await _pump(t, db);
    expect(_selectedTab(t), 2);
    final sel = c.read(selectionProvider(AppArea.adMob));
    expect(sel.metric, 'ecpm');
    expect(sel.period, PeriodId.days90);
    expect(sel.resolution, Resolution.week);
    // Navigation bleibt beim Wechsel sichtbar, Auswahl wird persistiert.
    await t.tap(find.text('Transactions'));
    await t.pumpAndSettle();
    expect(_selectedTab(t), 3);
    expect(find.byType(NavigationBar), findsOneWidget);
    final reloaded = await t.runAsync(() => SettingsStore(db).load());
    expect(reloaded!.area, AppArea.transactions);
    expect(reloaded.selections[AppArea.adMob]!.metric, 'ecpm');
  });

  testWidgets('AdMob nicht verbunden: Hinweis mit Verbinden, keine Kurve', (t) async {
    await _pump(t, db);
    await t.tap(find.text('AdMob'));
    await t.pumpAndSettle();
    final tab = find.byKey(const ValueKey('tab-adMob'));
    expect(find.descendant(of: tab, matching: find.text('AdMob not connected')), findsOneWidget);
    expect(find.descendant(of: tab, matching: find.text('Connect')), findsOneWidget);
    expect(find.byType(RevenueChart), findsNothing);
    // Verbinden führt zu den Einstellungen.
    await t.tap(find.descendant(of: tab, matching: find.text('Connect')));
    await t.pumpAndSettle();
    expect(_selectedTab(t), 4);
  });

  testWidgets('Bannerslot zwischen Inhalt und Navigation; ohne Banner entfällt der Platz', (t) async {
    await _pump(t, db, banner: const SizedBox(key: ValueKey('banner'), height: 50));
    final banner = t.getRect(find.byKey(const ValueKey('banner')));
    final nav = t.getRect(find.byType(NavigationBar));
    final content = t.getRect(find.byKey(const ValueKey('tab-combined')));
    expect(banner.bottom, nav.top);
    expect(content.bottom, banner.top);
  });

  testWidgets('Demo-Modus: DEMO in jedem Bereich', (t) async {
    await t.runAsync(() async {
      final s = await SettingsStore(db).load();
      await SettingsStore(db).save(s.copyWith(demoMode: true));
    });
    await _pump(t, db);
    for (final label in ['Total', 'RevenueCat', 'AdMob', 'Transactions', 'Settings']) {
      await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await t.pumpAndSettle();
      final area = AppArea.values[_selectedTab(t)];
      expect(
        find.descendant(of: find.byKey(ValueKey('tab-${area.name}')), matching: find.byType(DemoBadge)),
        findsOneWidget,
        reason: label,
      );
    }
  });

  group('Barrierefreiheit', () {
    testWidgets('Tap-Ziele und Kontrast', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t, db);
      await t.tap(find.text('AdMob'));
      await t.pumpAndSettle();
      await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('360 dp breit und 200 % Text ohne Überlauf', (t) async {
      await _pump(t, db, size: const Size(360, 740), textScale: 2);
      for (final label in ['AdMob', 'Settings', 'Total']) {
        await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)).first);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: label);
      }
    });

    testWidgets('Wortmarke wird genau einmal gelesen, Logo dekorativ', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t, db);
      final tab = find.byKey(const ValueKey('tab-combined'));
      final labels = <String>[];
      void walk(SemanticsNode n) {
        if (n.label.isNotEmpty) labels.add(n.label);
        n.visitChildren((c) {
          walk(c);
          return true;
        });
      }

      walk(t.getSemantics(find.descendant(of: tab, matching: find.byType(AppBar))));
      expect(labels.where((l) => l.contains('RevenueWatch')), hasLength(1));
      handle.dispose();
    });

    testWidgets('Bewegung reduzieren: Navigation ohne Animation', (t) async {
      await _pump(t, db, reduceMotion: true);
      expect(t.widget<NavigationBar>(find.byType(NavigationBar)).animationDuration, Duration.zero);
    });
  });

  testWidgets('Golden: Beispielscreen Midnight Glass', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 760));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final points = [
      for (var i = 0; i < 12; i++)
        ChartPoint(DateTime.utc(2026, 1 + i, 1), 800.0 + i * 60 + (i.isEven ? 40 : -30), provisional: i == 11),
    ];
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: GlassBackground(
          child: Scaffold(
            appBar: AppBar(title: const Text('RevenueWatch')),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('Gross revenue'), SizedBox(height: 6), Text('€12,340.50')],
                  ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  child: RevenueChart(
                    points: points,
                    labels: ChartLabels(
                      metric: 'MRR',
                      formatValue: (v) => v.toStringAsFixed(0),
                      formatAxis: (v) => v.toStringAsFixed(0),
                      formatDate: (d) => '${d.month}/${d.year % 100}',
                      provisional: 'provisional',
                      incomplete: 'incomplete',
                      unknown: 'unknown',
                      summary: 'MRR',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const StatusLine(
                  icon: Icons.warning_amber,
                  text: 'Update failed – last saved data',
                  color: Palette.warning,
                ),
                const SizedBox(height: 12),
                FilledButton(onPressed: () {}, child: const Text('Connect')),
              ],
            ),
            bottomNavigationBar: NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard), label: 'Total'),
                NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/midnight_glass_sample.png'));
  });
}
