// Layoutprüfung (redesign-v2 Task 9.3): 360 dp Breite und größte
// Systemschrift (in der App auf 200 % begrenzt) in Deutsch und
// Niederländisch – Tabs, Karten, Chips, Sheets ohne Überlauf.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/features/customers/customer_detail_page.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';

import '../helpers/fake_http.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 3; i++) {
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
  }
  await t.pumpAndSettle();
}

/// Scrollt die sichtbare Liste bis zum Ende, damit alle Elemente gebaut werden.
Future<void> _scrollThrough(WidgetTester t) async {
  final lists = find.byType(Scrollable).hitTestable();
  if (lists.evaluate().isEmpty) return;
  for (var i = 0; i < 8; i++) {
    await t.drag(lists.first, const Offset(0, -500), warnIfMissed: false);
    await t.pumpAndSettle();
  }
}

void main() {
  for (final tag in ['de', 'nl']) {
    testWidgets('360 dp, 200 % Text, $tag: alle Bereiche ohne Überlauf', (t) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await t.binding.setSurfaceSize(const Size(360, 740));
      t.platformDispatcher.textScaleFactorTestValue = 3; // App begrenzt auf 200 %
      addTearDown(t.platformDispatcher.clearAllTestValues);
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 12, 9, 14))),
            initialSettingsProvider.overrideWithValue(AppSettings(localeTag: tag, demoMode: true)),
          ],
          child: const RevenueWatchApp(tabBuilder: buildTab),
        ),
      );
      await _settle(t);
      final c = ProviderScope.containerOf(t.element(find.byType(NavigationBar)));
      Future<void> go(NavState nav) async {
        await c.read(settingsProvider.notifier).setNav((_) => nav);
        await _settle(t);
        expect(t.takeException(), isNull, reason: '$nav');
        await _scrollThrough(t);
        expect(t.takeException(), isNull, reason: '$nav (gescrollt)');
      }

      await go(const NavState());
      await go(const NavState(area: AppArea.revenueCat));
      await go(const NavState(area: AppArea.revenueCat, rcView: RcView.transactions));
      await go(const NavState(area: AppArea.adMob));
      await go(const NavState(area: AppArea.adMob, adView: AdView.analysis));
      await go(const NavState(area: AppArea.settings));

      // RC-Detailseite einer Kennzahlkarte.
      await go(const NavState(area: AppArea.revenueCat));
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('kpi-mrr')),
        -400,
        scrollable: find
            .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .hitTestable()
            .first,
      );
      await t.drag(
        find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable().first,
        const Offset(0, 200),
      );
      await t.pumpAndSettle();
      // Große Karte: oberen Teil antippen (die Mitte liegt evtl. unter der Navigation).
      await t.tapAt(t.getRect(find.byKey(const ValueKey('kpi-mrr'))).topCenter + const Offset(0, 24));
      await _settle(t);
      expect(find.byType(RcDetailPage), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'RC-Detail');
      await _scrollThrough(t);
      expect(t.takeException(), isNull, reason: 'RC-Detail (gescrollt)');
      Navigator.of(t.element(find.byType(RcDetailPage))).pop();
      await _settle(t);

      // Kunden-Seite und Kundendetail (customer-lifecycle-view 5.6).
      await go(const NavState(area: AppArea.revenueCat));
      final down = find
          .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
          .hitTestable()
          .first;
      await t.scrollUntilVisible(find.byKey(const ValueKey('rc-customers')), -400, scrollable: down);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('rc-customers')));
      await _settle(t);
      expect(find.byType(CustomersPage), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'Kunden');
      // Auswahl-Sheet des Zustandsfilters.
      final custScroll = find
          .descendant(of: find.byKey(const ValueKey('cust-list')), matching: find.byType(Scrollable))
          .first;
      await t.scrollUntilVisible(find.byKey(const ValueKey('cust-filter-state')), 300, scrollable: custScroll);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('cust-filter-state')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: 'Kunden-Sheet');
      await t.tap(find.byKey(const ValueKey('cust-option-cancelled')));
      await _settle(t);
      await _scrollThrough(t);
      expect(t.takeException(), isNull, reason: 'Kunden (gescrollt)');
      final firstCustomer = find.byWidgetPredicate(
        (w) => w is InkWell && w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('cust-'),
      );
      await t.scrollUntilVisible(firstCustomer.first, -400, scrollable: custScroll);
      await t.pumpAndSettle();
      await t.tapAt(t.getRect(firstCustomer.hitTestable().first).topCenter + const Offset(0, 16));
      await _settle(t);
      expect(find.byType(CustomerDetailPage), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'Kundendetail');
      await _scrollThrough(t);
      expect(t.takeException(), isNull, reason: 'Kundendetail (gescrollt)');
      Navigator.of(t.element(find.byType(CustomerDetailPage))).pop();
      await _settle(t);
      Navigator.of(t.element(find.byType(CustomersPage))).pop();
      await _settle(t);

      // AdMob-Detail-Sheet.
      await go(const NavState(area: AppArea.adMob));
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('ad-today')),
        -400,
        scrollable: find
            .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .hitTestable()
            .first,
      );
      await t.drag(
        find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable().first,
        const Offset(0, 200),
      );
      await t.pumpAndSettle();
      // Große Karte: oberen Teil antippen (die Mitte liegt evtl. unter der Navigation).
      await t.tapAt(t.getRect(find.byKey(const ValueKey('ad-today'))).topCenter + const Offset(0, 24));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('ad-sheet')), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'AdMob-Sheet');
    });
  }
}
