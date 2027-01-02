// Layoutprüfung (redesign-v2 Task 9.3): 360 dp Breite und größte
// Systemschrift (in der App auf 200 % begrenzt) in Deutsch und
// Niederländisch – Tabs, Karten, Chips, Sheets ohne Überlauf.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/features/common/header.dart';
import 'package:revenuewatch/features/customers/customer_detail_page.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';
import 'package:revenuewatch/features/settings/connection_pages.dart';
import 'package:revenuewatch/l10n/generated/app_localizations.dart';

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
  testWidgets('360 dp, 200 % Text: ausgeschriebene Namen für MRR und ARR in allen Sprachen vollständig', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await t.binding.setSurfaceSize(const Size(360, 6000)); // alle Karten gebaut
    t.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 12, 9, 14))),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(demoMode: true, nav: NavState(area: AppArea.revenueCat)),
          ),
        ],
        // Nur der geprüfte Bereich; die übrigen prüfen die Tests unten.
        child: RevenueWatchApp(
          tabBuilder: (context, area) => area == AppArea.revenueCat ? buildTab(context, area) : const SizedBox.shrink(),
        ),
      ),
    );
    await _settle(t);
    final c = ProviderScope.containerOf(t.element(find.byType(NavigationBar)));

    /// Der Text steht vollständig da: umgebrochen, nicht gekürzt.
    void full(Finder f, String reason) {
      final p = t.renderObject<RenderParagraph>(find.descendant(of: f, matching: find.byType(RichText)));
      expect(p.didExceedMaxLines, isFalse, reason: reason);
      expect(p.size.width, lessThanOrEqualTo(360), reason: reason);
    }

    for (final locale
        in AppLocalizations.supportedLocales
            .where((l) => l.languageCode != 'pt' && l.languageCode != 'zh')
            .map((l) => l.toLanguageTag())
            .followedBy(['pt-BR', 'zh-Hans'])) {
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(localeTag: () => locale));
      await _settle(t);
      final l = AppLocalizations.of(t.element(find.byKey(const ValueKey('kpi-mrr'))));
      for (final (key, name) in [('kpi-mrr', l.metricMrr), ('kpi-arr', l.metricArr)]) {
        final card = find.byKey(ValueKey(key));
        full(find.descendant(of: card, matching: find.text(name)), '$locale $key');
        full(find.descendant(of: card, matching: find.text(l.kpiCurrentGross)), '$locale $key Fenster');
        await t.tapAt(t.getRect(card).topCenter + const Offset(0, 24));
        await _settle(t);
        full(find.descendant(of: find.byType(DetailHeader), matching: find.text(name)), '$locale $key Detailseite');
        expect(t.takeException(), isNull, reason: '$locale $key');
        Navigator.of(t.element(find.byType(RcDetailPage))).pop();
        await _settle(t);
      }
    }
  });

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
      // Übersicht in beiden Umsatzbasen: Detail-Sheets und Info-Sheet.
      for (final basis in RcBasis.values) {
        await c.read(settingsProvider.notifier).update((s) => s.copyWith(overviewBasis: basis));
        await go(const NavState());
        final list = find
            .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
            .hitTestable()
            .first;
        await t.scrollUntilVisible(find.byKey(const ValueKey('overview-month-bars')), 300, scrollable: list);
        expect(t.takeException(), isNull, reason: '12 Monate ${basis.name}');
        for (final (key, sheet) in [
          ('today-card', 'overview-sheet'),
          ('today-info', null),
          ('period-yesterday', 'overview-sheet'),
          ('period-thisYear', 'overview-sheet'),
          ('period-lastYear', 'overview-sheet'),
        ]) {
          await t.scrollUntilVisible(find.byKey(ValueKey(key)), key.startsWith('today') ? -300 : 200, scrollable: list);
          await Scrollable.ensureVisible(t.element(find.byKey(ValueKey(key))), alignment: 0);
          await t.pumpAndSettle();
          // Große Karte: Der obere Rand soll unter der Kopfzeile sichtbar sein.
          await t.drag(list, const Offset(0, 200));
          await t.pumpAndSettle();
          await t.tapAt(
            key == 'today-info'
                ? t.getCenter(find.byKey(ValueKey(key)))
                : t.getRect(find.byKey(ValueKey(key))).topCenter + const Offset(0, 24),
          );
          await _settle(t);
          expect(
            find.byKey(const ValueKey('overview-sheet')),
            sheet == null ? findsNothing : findsOneWidget,
            reason: '$key ${basis.name}',
          );
          expect(t.takeException(), isNull, reason: '$key ${basis.name}');
          await _scrollThrough(t);
          expect(t.takeException(), isNull, reason: '$key ${basis.name} (gescrollt)');
          Navigator.of(t.element(find.byType(BottomSheet))).pop();
          await _settle(t);
        }
      }
      await go(const NavState(area: AppArea.revenueCat));
      await go(const NavState(area: AppArea.revenueCat, rcView: RcView.transactions));
      await go(const NavState(area: AppArea.adMob));
      await go(const NavState(area: AppArea.adMob, adView: AdView.analysis));
      await go(const NavState(area: AppArea.settings));

      // RC-Detailseite einer Kennzahlkarte.
      await go(const NavState(area: AppArea.revenueCat));
      final cards = find
          .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
          .hitTestable()
          .first;
      // Von oben, weil die gemerkte Position unter der Karte liegen kann.
      await t.drag(cards, const Offset(0, 20000));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.byKey(const ValueKey('kpi-mrr')), 200, scrollable: cards);
      await Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('kpi-mrr'))), alignment: 0);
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

  for (final tag in ['de', 'nl']) {
    testWidgets('360 dp, 200 % Text, $tag: Projekt-Chips, Projektauswahl und Projektliste ohne Überlauf', (t) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await t.binding.setSurfaceSize(const Size(360, 740));
      t.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      addTearDown(() => t.binding.setSurfaceSize(null));
      Future<ProviderContainer> start(AppSettings settings) async {
        await t.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(FakeClock(DateTime.utc(2026, 12, 9, 14))),
              initialSettingsProvider.overrideWithValue(settings),
            ],
            child: const RevenueWatchApp(tabBuilder: buildTab),
          ),
        );
        await _settle(t);
        return ProviderScope.containerOf(t.element(find.byType(NavigationBar)));
      }

      Finder down() =>
          find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable().first;
      Future<void> choose(String chip, String option) async {
        await t.scrollUntilVisible(find.byKey(ValueKey(chip)), 300, scrollable: down());
        await t.ensureVisible(find.byKey(ValueKey(chip)));
        await t.pumpAndSettle();
        await t.tap(find.byKey(ValueKey(chip)));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$chip: Auswahl');
        await t.tap(find.byKey(ValueKey('project-option-$option')));
        await _settle(t);
        expect(t.takeException(), isNull, reason: '$chip: gewählt');
      }

      await start(
        AppSettings(
          localeTag: tag,
          demoMode: true,
          nav: const NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
        ),
      );
      await choose('tx-filter-project', 'demo-tracker');
      final row = find.byKey(const ValueKey('row-project'));
      for (var i = 0; i < 10 && row.evaluate().isEmpty; i++) {
        await t.drag(down(), const Offset(0, -200));
        await t.pumpAndSettle();
      }
      await Scrollable.ensureVisible(t.element(row.first), alignment: 0.4);
      await t.pumpAndSettle();
      await t.tap(row.first, warnIfMissed: false);
      await _settle(t);
      expect(find.byKey(const ValueKey('tx-detail-project')), findsOneWidget);
      expect(t.takeException(), isNull, reason: 'Transaktionsdetail');

      // Detailseite einer Rate: Projekt im Kopf und als Filter.
      final c = await start(
        AppSettings(
          localeTag: tag,
          demoMode: true,
          nav: const NavState(area: AppArea.revenueCat),
        ),
      );
      expect(c.read(includedProjectsProvider), hasLength(2));
      unawaited(
        Navigator.of(t.element(find.byKey(const ValueKey('rc-kpis'))))
            .push(MaterialPageRoute<void>(builder: (_) => const RcDetailPage(metric: RcMetric.churn))),
      );
      await _settle(t);
      await choose('filter-project', 'demo-tracker');
      await _scrollThrough(t);
      expect(t.takeException(), isNull, reason: 'Detailseite');

      // Verbindungsseite mit langen Namen und allen Zuständen.
      await start(
        AppSettings(
          localeTag: tag,
          rcProjects: const [
            IncludedProject(id: 'a', name: 'Habit Tracker Professional Edition', maskedKey: 'sk_…aaaa'),
            IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…b', status: SourceStatus.reauthRequired),
            IncludedProject(id: 'c', name: 'Gamma', status: SourceStatus.historical),
          ],
          nav: const NavState(area: AppArea.settings),
        ),
      );
      unawaited(
        Navigator.of(t.element(find.byKey(const ValueKey('settings-rc'))))
            .push(MaterialPageRoute<void>(builder: (_) => const RcSettingsPage())),
      );
      await _settle(t);
      expect(find.byType(RcSettingsPage), findsOneWidget);
      await _scrollThrough(t);
      expect(t.takeException(), isNull, reason: 'Verbindungsseite');
    });
  }
}
