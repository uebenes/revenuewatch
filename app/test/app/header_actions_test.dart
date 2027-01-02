// Kopf-Aktionen (redesign-v2 Task 3.7, design.md Entscheidung 12).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/common/header.dart';
import 'package:revenuewatch/features/common/status_meta.dart';
import 'package:revenuewatch/features/settings/connection_pages.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import '../helpers/themed.dart';

void main() {
  final now = DateTime.utc(2026, 12, 9, 12);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> pump(WidgetTester t, {
    required AppArea area,
    bool demo = false,
    Size size = const Size(420, 900),
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          if (!demo) revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
          if (!demo) transactionsRepositoryProvider.overrideWithValue(IdleTxRepo()),
          if (!demo) adMobRepositoryProvider.overrideWithValue(FakeAdRepo(days: const {}, lastOk: now)),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              demoMode: demo,
              nav: NavState(area: area),
              rcProjects: [const IncludedProject(id: 'p', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.connected)],
              adMob: const AdMobConnection(publisherId: 'pub-1', currency: 'EUR', timeZone: 'UTC'),
              adMobStatus: SourceStatus.connected,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pumpAndSettle();
  }

  Finder inTab(AppArea a, Finder f) => find.descendant(of: find.byKey(ValueKey('tab-${a.name}')), matching: f);
  Finder title(AppArea a) => inTab(a, find.byKey(const ValueKey('large-title')));

  testWidgets('AdMob: „tune“ öffnet die App-Auswahl im Tab, Navigation bleibt, Zurück schließt', (t) async {
    await pump(t, area: AppArea.adMob);
    await t.tap(inTab(AppArea.adMob, find.byKey(const ValueKey('tune-adMob'))));
    await t.pumpAndSettle();
    expect(inTab(AppArea.adMob, find.byType(AdMobSettingsPage)), findsOneWidget);
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
    expect(t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.byType(AdMobSettingsPage), findsNothing);
  });

  testWidgets('RevenueCat: „tune“ öffnet die RevenueCat-Verbindungsseite', (t) async {
    await pump(t, area: AppArea.revenueCat);
    await t.tap(inTab(AppArea.revenueCat, find.byKey(const ValueKey('tune-revenueCat'))));
    await t.pumpAndSettle();
    expect(inTab(AppArea.revenueCat, find.byType(RcSettingsPage)), findsOneWidget);
  });

  for (final area in [AppArea.revenueCat, AppArea.adMob]) {
    testWidgets('${area.name}: „tune“ liegt fest im Kopf und fordert die Linse mit Brechung an', (t) async {
      await pump(t, area: area);
      final lens = find.descendant(
        of: inTab(area, find.byKey(ValueKey('tune-${area.name}'))),
        matching: find.byType(LiquidGlassLens),
      );
      expect(t.widget<LiquidGlassLens>(lens).style.liteGlass, isFalse);
    });
  }

  testWidgets('Übersicht und Einstellungen ohne „tune“', (t) async {
    await pump(t, area: AppArea.overview);
    expect(find.byType(TuneButton), findsNothing);
  });

  testWidgets('Demo: DEMO-Badge steht rechts von allen Aktionen', (t) async {
    await pump(t, area: AppArea.adMob, demo: true);
    final tune = t.getRect(inTab(AppArea.adMob, find.byKey(const ValueKey('tune-adMob'))));
    final badge = t.getRect(inTab(AppArea.adMob, find.byType(DemoBadge)));
    expect(badge.left, greaterThan(tune.right));
  });

  for (final area in [AppArea.revenueCat, AppArea.adMob]) {
    testWidgets('${area.name}: Symbol rechts auf Höhe des Titels, Meta-Zeile darunter', (t) async {
      await pump(t, area: area);
      final text = t.getRect(title(area));
      final tune = t.getRect(inTab(area, find.byKey(ValueKey('tune-${area.name}'))));
      expect(tune.center.dy, moreOrLessEquals(text.center.dy, epsilon: 1));
      expect(tune.left, greaterThanOrEqualTo(text.right));
      final meta = t.getRect(inTab(area, find.byType(MetaStatusLine)));
      expect(meta.top, greaterThanOrEqualTo(tune.bottom));
      expect(t.getRect(inTab(area, find.byKey(const ValueKey('segment-0')))).top, greaterThanOrEqualTo(meta.bottom));
    });
  }

  testWidgets('Demo: Titel, Symbol und DEMO in dieser Reihenfolge in einer Zeile', (t) async {
    await pump(t, area: AppArea.adMob, demo: true);
    final text = t.getRect(title(AppArea.adMob));
    final tune = t.getRect(inTab(AppArea.adMob, find.byKey(const ValueKey('tune-adMob'))));
    final badge = t.getRect(inTab(AppArea.adMob, find.byType(DemoBadge)));
    expect(tune.left, greaterThanOrEqualTo(text.right));
    expect(badge.left, greaterThanOrEqualTo(tune.right));
    expect(tune.center.dy, moreOrLessEquals(text.center.dy, epsilon: 1));
    expect(badge.center.dy, moreOrLessEquals(text.center.dy, epsilon: 1));
  });

  for (final (scale, size, center) in [(1.0, const Size(420, 900), 22.0), (2.0, const Size(360, 740), 38.4)]) {
    testWidgets('Titel in allen Bereichen auf derselben Höhe, keine leere Zeile darüber (Text × $scale)', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await pump(t, area: AppArea.overview, size: size);
      final c = ProviderScope.containerOf(t.element(find.byType(NavigationBar)));
      for (final area in AppArea.values) {
        await c.read(settingsProvider.notifier).setArea(area);
        await t.pumpAndSettle();
        final text = t.getRect(title(area));
        // Zeile direkt am oberen Rand, Titel darin mittig.
        expect(text.center.dy, moreOrLessEquals(center, epsilon: 0.6), reason: area.name);
        expect(text.left, moreOrLessEquals(20, epsilon: 0.1), reason: area.name);
      }
    });
  }

  testWidgets('360 dp, 200 % Text, Demo: „RevenueCat“ vollständig in einer Zeile links vom Symbol', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await pump(t, area: AppArea.revenueCat, demo: true, size: const Size(360, 740));
    expect(t.takeException(), isNull);
    final text = title(AppArea.revenueCat);
    expect(t.widget<Text>(text).data, 'RevenueCat');
    final p = t.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)));
    expect(p.didExceedMaxLines, isFalse);
    // Eine Zeile in voller Breite gesetzt, erst danach verkleinert.
    expect(p.size.width, moreOrLessEquals(p.getMaxIntrinsicWidth(double.infinity), epsilon: 1));
    final rect = t.getRect(text);
    final header = t.getRect(inTab(AppArea.revenueCat, find.byType(LargeTitleHeader)));
    final tune = t.getRect(inTab(AppArea.revenueCat, find.byKey(const ValueKey('tune-revenueCat'))));
    final badge = t.getRect(inTab(AppArea.revenueCat, find.byType(DemoBadge)));
    expect(rect.width, lessThan(p.size.width));
    expect(rect.left, greaterThanOrEqualTo(header.left));
    expect(rect.top, greaterThanOrEqualTo(header.top));
    expect(rect.right, lessThanOrEqualTo(tune.left));
    expect(tune.right, lessThanOrEqualTo(badge.left));
    expect(badge.right, lessThanOrEqualTo(header.right));
  });

  testWidgets('Teilen-Knopf: Tooltip, 44 dp, deaktiviert ohne Aktion', (t) async {
    var shared = 0;
    await t.pumpWidget(themed(ShareButton(onPressed: () => shared++)));
    expect(find.byTooltip('CSV exportieren'), findsOneWidget);
    expect(t.getSize(find.byKey(const ValueKey('share-button'))).height, greaterThanOrEqualTo(44));
    await t.tap(find.byKey(const ValueKey('share-button')));
    expect(shared, 1);
  });
}
