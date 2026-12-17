// Shell mit vier Tabs und verschachteltem Navigator je Tab (redesign-v2 Task 3.4).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/shell.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/transactions/transactions_screen.dart';

/// Testinhalt: lange Liste je Tab, Eintrag öffnet eine Detailseite im Tab.
Widget _listTab(BuildContext context, AppArea area) => Scaffold(
  backgroundColor: Colors.transparent,
  body: ListView.builder(
    key: ValueKey('list-${area.name}'),
    itemCount: 60,
    itemBuilder: (context, i) => ListTile(
      key: ValueKey('item-${area.name}-$i'),
      title: Text('${area.name} $i'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text('detail $i')),
            body: Text('detail-body $i', key: const ValueKey('detail')),
          ),
        ),
      ),
    ),
  ),
);

int _selectedTab(WidgetTester t) => t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ProviderContainer> pump(
    WidgetTester t, {
    TabBuilder tabBuilder = _listTab,
    AppSettings settings = const AppSettings(),
    bool banner = true,
  }) async {
    await t.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(settings),
          if (banner) bannerSlotProvider.overrideWithValue(const SizedBox(key: ValueKey('banner'), height: 50)),
        ],
        child: RevenueWatchApp(tabBuilder: tabBuilder),
      ),
    );
    await t.pumpAndSettle();
    return ProviderScope.containerOf(t.element(find.byType(RevenueWatchApp)));
  }

  Finder inTab(AppArea a, Finder f) => find.descendant(of: find.byKey(ValueKey('tab-${a.name}')), matching: f);
  Future<void> tapTab(WidgetTester t, String label) async {
    await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await t.pumpAndSettle();
  }

  testWidgets('Tabwechsel: vier Ziele, Navigation bleibt, Auswahl gespeichert', (t) async {
    final c = await pump(t);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(_selectedTab(t), 0);
    for (final (i, label) in ['RevenueCat', 'AdMob', 'Settings', 'Overview'].indexed) {
      await tapTab(t, label);
      expect(_selectedTab(t), (i + 1) % 4);
      expect(find.byType(NavigationBar), findsOneWidget);
    }
    await tapTab(t, 'AdMob');
    expect(c.read(settingsProvider).area, AppArea.adMob);
    final stored = await t.runAsync(() => SettingsStore(db).load());
    expect(stored!.area, AppArea.adMob);
  });

  testWidgets('Zurück aus Detailseite erhält Scrollposition; Banner und Navigation bleiben sichtbar', (t) async {
    await pump(
      t,
      settings: const AppSettings(nav: NavState(area: AppArea.revenueCat)),
    );
    final list = inTab(AppArea.revenueCat, find.byType(Scrollable));
    await t.drag(list.first, const Offset(0, -900));
    await t.pumpAndSettle();
    final offset = t.state<ScrollableState>(list.first).position.pixels;
    expect(offset, greaterThan(500));

    final item = inTab(AppArea.revenueCat, find.byType(ListTile)).hitTestable().first;
    await t.tap(item);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail')), findsOneWidget);
    // Detailseite im Tab: Navigation und Banner bleiben, Tab bleibt markiert.
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
    expect(find.byKey(const ValueKey('banner')), findsOneWidget);
    expect(_selectedTab(t), 1);
    final banner = t.getRect(find.byKey(const ValueKey('banner')));
    final nav = t.getRect(find.byKey(const ValueKey('nav-wrap')));
    expect(banner.bottom, nav.top);

    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail')), findsNothing);
    expect(t.state<ScrollableState>(list.first).position.pixels, offset);
  });

  testWidgets('Systemzurück schließt die Detailseite im aktiven Tab', (t) async {
    await pump(
      t,
      settings: const AppSettings(nav: NavState(area: AppArea.adMob)),
    );
    await t.tap(inTab(AppArea.adMob, find.byKey(const ValueKey('item-adMob-2'))));
    await t.pumpAndSettle();
    expect(find.text('detail-body 2'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('detail-body 2'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Detailseite bleibt beim Tabwechsel erhalten; erneutes Antippen führt zur Startseite', (t) async {
    await pump(
      t,
      settings: const AppSettings(nav: NavState(area: AppArea.revenueCat)),
    );
    await t.tap(inTab(AppArea.revenueCat, find.byKey(const ValueKey('item-revenueCat-1'))));
    await t.pumpAndSettle();
    await tapTab(t, 'AdMob');
    expect(find.text('detail-body 1').hitTestable(), findsNothing);
    await tapTab(t, 'RevenueCat');
    expect(find.text('detail-body 1').hitTestable(), findsOneWidget);
    await tapTab(t, 'RevenueCat');
    expect(find.text('detail-body 1'), findsNothing);
    expect(inTab(AppArea.revenueCat, find.byKey(const ValueKey('item-revenueCat-0'))).hitTestable(), findsOneWidget);
  });

  testWidgets('Unteransicht Transaktionen wird nach Tabwechsel und Neustart wiederhergestellt', (t) async {
    final c = await pump(t, tabBuilder: buildTab, settings: const AppSettings(demoMode: true), banner: false);
    await tapTab(t, 'RevenueCat');
    await t.tap(inTab(AppArea.revenueCat, find.byKey(const ValueKey('segment-1'))));
    await t.pumpAndSettle();
    expect(c.read(settingsProvider).nav.rcView, RcView.transactions);
    expect(inTab(AppArea.revenueCat, find.byType(TransactionsScreen)).hitTestable(), findsOneWidget);
    // RevenueCat bleibt markiert.
    expect(_selectedTab(t), 1);

    await tapTab(t, 'AdMob');
    await tapTab(t, 'RevenueCat');
    expect(inTab(AppArea.revenueCat, find.byType(TransactionsScreen)).hitTestable(), findsOneWidget);

    final stored = (await t.runAsync(() => SettingsStore(db).load()))!;
    expect(stored.area, AppArea.revenueCat);
    expect(stored.nav.rcView, RcView.transactions);
    await t.pumpWidget(const SizedBox());
    await pump(t, tabBuilder: buildTab, settings: stored, banner: false);
    expect(_selectedTab(t), 1);
    expect(inTab(AppArea.revenueCat, find.byType(TransactionsScreen)).hitTestable(), findsOneWidget);
  });
}
