import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/logo.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/features/charts/revenue_chart.dart';
import 'package:revenuewatch/features/common/common_widgets.dart';
import 'package:revenuewatch/features/common/glass.dart';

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

  testWidgets('Erster Start: vier Tabs, Bereich Übersicht', (t) async {
    await _pump(t, db);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    for (final label in ['Overview', 'RevenueCat', 'AdMob', 'Settings']) {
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
          nav: s.nav.copyWith(
            area: AppArea.adMob,
            adAnalysis: const AdAnalysisSelection(metric: 'ecpm', period: PeriodId.days90, resolution: Resolution.week),
          ),
        ),
      );
    });
    final c = await _pump(t, db);
    expect(_selectedTab(t), 2);
    final sel = c.read(settingsProvider).nav.adAnalysis;
    expect(sel.metric, 'ecpm');
    expect(sel.period, PeriodId.days90);
    expect(sel.resolution, Resolution.week);
    // Navigation bleibt beim Wechsel sichtbar, Auswahl wird persistiert.
    await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Settings')));
    await t.pumpAndSettle();
    expect(_selectedTab(t), 3);
    expect(find.byType(NavigationBar), findsOneWidget);
    final reloaded = await t.runAsync(() => SettingsStore(db).load());
    expect(reloaded!.area, AppArea.settings);
    expect(reloaded.nav.adAnalysis.metric, 'ecpm');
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
    expect(_selectedTab(t), 3);
  });

  testWidgets('Dock: Banner direkt über der Navigation, Inhalt reicht darunter; ohne Banner entfällt der Platz', (
    t,
  ) async {
    await _pump(t, db, banner: const SizedBox(key: ValueKey('banner'), height: 50));
    final banner = t.getRect(find.byKey(const ValueKey('banner')));
    final nav = t.getRect(find.byKey(const ValueKey('nav-wrap')));
    final dock = t.getRect(find.byKey(const ValueKey('shell-dock')));
    final content = t.getRect(find.byKey(const ValueKey('tab-overview')));
    expect(banner.bottom, nav.top);
    expect(dock.top, banner.top);
    // Inhalt bis zum unteren Rand; die Dock-Höhe kommt als unterer Abstand an.
    expect(content.bottom, 800);
    final ctx = t.element(find.byKey(const ValueKey('tab-overview')));
    expect(MediaQuery.paddingOf(ctx).bottom, dock.height);
  });

  testWidgets('Navigation: Inhalt scrollt darunter und bleibt bis zum Ende erreichbar', (t) async {
    final c = await _pump(t, db);
    // Ohne Banner: Dock nur noch die Navigation.
    expect(
      t.getRect(find.byKey(const ValueKey('shell-dock'))).height,
      t.getRect(find.byKey(const ValueKey('nav-wrap'))).height,
    );

    await c.read(settingsProvider.notifier).setArea(AppArea.settings);
    await t.pumpAndSettle();
    final tab = find.byKey(const ValueKey('tab-settings'));
    final list = find.descendant(of: tab, matching: find.byType(Scrollable)).first;
    // Viewport der Liste reicht unter die Navigation.
    expect(t.getRect(list).bottom, 800);
    // Ganz nach unten: der letzte Eintrag endet oberhalb des Docks.
    await t.drag(list, const Offset(0, -5000));
    await t.pumpAndSettle();
    final tiles = find.descendant(of: tab, matching: find.byType(ListTile)).hitTestable();
    final last = t.getRect(tiles.last);
    expect(last.bottom, lessThanOrEqualTo(t.getRect(find.byKey(const ValueKey('shell-dock'))).top));
  });

  testWidgets('Navigation: so breit wie die Beschriftungen, mittig statt randvoll', (t) async {
    await _pump(t, db, size: const Size(900, 800));
    final pill = t.getRect(find.byKey(const ValueKey('nav-pill')));
    expect(pill.width, lessThan(900 - 32));
    expect(pill.center.dx, closeTo(450, 0.5));
    // Jede Beschriftung passt in ihr Ziel.
    for (final label in ['Overview', 'RevenueCat', 'AdMob', 'Settings']) {
      final text = find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
      expect(t.getRect(text).width, lessThanOrEqualTo(pill.width / 4), reason: label);
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('Navigation: Beschriftungen und Symbole liegen auf der kräftigen Kern-Tönung', (t) async {
    for (final scale in [1.0, 2.0]) {
      // Breit genug, dass die Beschriftungen in der breiten Testschrift einzeilig bleiben.
      await _pump(t, db, size: const Size(620, 800), textScale: scale);
      final glass = find.ancestor(of: find.byType(NavigationBar), matching: find.byType(GlassLens));
      final core = t.widget<GlassLens>(glass).coreInsets.deflateRect(t.getRect(glass));
      final content = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byWidgetPredicate((w) => w is Text || w is Icon),
      );
      for (final e in content.evaluate()) {
        final r = t.getRect(find.byElementPredicate((x) => x == e));
        expect(core.top, lessThanOrEqualTo(r.top), reason: '${e.widget} × $scale');
        expect(core.bottom, greaterThanOrEqualTo(r.bottom), reason: '${e.widget} × $scale');
        expect(core.left, lessThanOrEqualTo(r.left), reason: '${e.widget} × $scale');
        expect(core.right, greaterThanOrEqualTo(r.right), reason: '${e.widget} × $scale');
      }
    }
  });

  testWidgets('Demo-Modus: DEMO in jedem Bereich', (t) async {
    await t.runAsync(() async {
      final s = await SettingsStore(db).load();
      await SettingsStore(db).save(s.copyWith(demoMode: true));
    });
    await _pump(t, db);
    for (final label in ['Overview', 'RevenueCat', 'AdMob', 'Settings']) {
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
      for (final label in ['AdMob', 'Settings', 'Overview']) {
        await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)).first);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: label);
      }
    });

    testWidgets('Kopf eines Bereichs: großer Titel als Überschrift, kein Logo', (t) async {
      final handle = t.ensureSemantics();
      await _pump(t, db);
      await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('AdMob')));
      await t.pumpAndSettle();
      final tab = find.byKey(const ValueKey('tab-adMob'));
      final title = find.descendant(of: tab, matching: find.byKey(const ValueKey('large-title')));
      expect(t.widget<Text>(title).data, 'AdMob');
      expect(t.getSemantics(title).flagsCollection.isHeader, isTrue);
      expect(find.descendant(of: tab, matching: find.byType(LogoMark)), findsNothing);
      expect(find.descendant(of: tab, matching: find.byType(Wordmark)), findsNothing);
      handle.dispose();
    });

    testWidgets('Bewegung reduzieren: Navigation ohne Animation', (t) async {
      await _pump(t, db, reduceMotion: true);
      expect(t.widget<NavigationBar>(find.byType(NavigationBar)).animationDuration, Duration.zero);
    });
  });
}
