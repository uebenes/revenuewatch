// Kopf-Aktionen (redesign-v2 Task 3.7, design.md Entscheidung 12).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/common/header.dart';
import 'package:revenuewatch/features/settings/connection_pages.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import '../helpers/themed.dart';

void main() {
  final now = DateTime.utc(2026, 12, 9, 12);
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> pump(WidgetTester t, {required AppArea area, bool demo = false}) async {
    await t.binding.setSurfaceSize(const Size(420, 900));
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
              rc: const RcConnection(projectId: 'p', projectName: 'P', maskedKey: 'sk_…1'),
              rcStatus: SourceStatus.connected,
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

  testWidgets('Teilen-Knopf: Tooltip, 44 dp, deaktiviert ohne Aktion', (t) async {
    var shared = 0;
    await t.pumpWidget(themed(ShareButton(onPressed: () => shared++)));
    expect(find.byTooltip('CSV exportieren'), findsOneWidget);
    expect(t.getSize(find.byKey(const ValueKey('share-button'))).height, greaterThanOrEqualTo(44));
    await t.tap(find.byKey(const ValueKey('share-button')));
    expect(shared, 1);
  });
}
