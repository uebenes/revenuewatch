// Kundendetail und Sprung vom Kauf zum Kunden (customer-lifecycle-view Tasks 5.4, 5.5).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/customers/customer_detail_page.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/features/transactions/transaction_detail_page.dart';

import '../helpers/customer_fakes.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

final now = DateTime.utc(2026, 12, 22, 12);
DateTime ago(int d) => now.subtract(Duration(days: d));
DateTime ahead(int d) => now.add(Duration(days: d));

void main() {
  late AppDatabase db;
  late CustomersDao dao;
  late TxDao tx;
  late List<Uri> launched;
  var launchResult = true;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = CustomersDao(db, 'proj1234ab', reportCurrency: 'EUR');
    tx = TxDao(db, 'proj1234ab');
    launched = [];
    launchResult = true;
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    }
    await t.pumpAndSettle();
  }

  /// Monatsabo 4 Monate, dann direkt Jahresabo seit 2 Monaten.
  Future<void> switcher(String id) => putCustomer(
    dao,
    tx,
    id,
    subs: [
      customerSub(
        'm-$id',
        status: 'expired',
        renew: 'will_not_renew',
        access: false,
        start: ago(182),
        periodEnd: ago(61),
      ),
      customerSub('y-$id', start: ago(61), periodEnd: ahead(304), product: 'premium_yearly'),
    ],
    events: [
      LifecycleEvent(
        type: LifecycleType.productChange,
        at: ago(61),
        subscriptionId: 'm-$id',
        productId: 'premium_monthly',
        newProductId: 'premium_yearly',
      ),
    ],
    rows: [
      for (var i = 0; i < 4; i++)
        customerTx(
          id,
          'm$i-$id',
          at: ago(182 - 30 * i),
          subscriptionId: 'm-$id',
          type: i == 0 ? TxType.initialPurchase : TxType.renewal,
        ),
      customerTx(id, 'y0-$id', at: ago(61), subscriptionId: 'y-$id', product: 'premium_yearly', amount: 59.99),
    ],
    now: now,
  );

  Future<void> pumpApp(
    WidgetTester t, {
    Future<void> Function()? seed,
    NavState nav = const NavState(),
    List<IncludedProject> more = const [],
  }) async {
    if (seed != null) await t.runAsync(seed);
    await t.binding.setSurfaceSize(const Size(420, 3200));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
          urlLauncherProvider.overrideWithValue((uri) async {
            launched.add(uri);
            return launchResult;
          }),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              nav: nav,
              rcProjects: [
                const IncludedProject(id: 'proj1234ab', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.historical),
                ...more,
              ],
              // Historisch: Index lesbar, kein automatischer Sync.
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
  }

  Future<void> openCustomers(WidgetTester t) async {
    await t.tap(find.byKey(const ValueKey('rc-customers')));
    await settle(t);
  }

  Future<void> openDetail(WidgetTester t, String id) async {
    await openCustomers(t);
    await t.tap(find.byKey(ValueKey('cust-$id')));
    await settle(t);
    expect(find.byType(CustomerDetailPage), findsOneWidget);
  }

  String textOf(WidgetTester t, String key) {
    final texts = t.widgetList<Text>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(Text)));
    return texts.map((e) => e.data).join(' | ');
  }

  testWidgets('Kunde mit Produktwechsel: Zeitleiste zeigt beide Abos und den Wechsel mit Datum', (t) async {
    final handle = t.ensureSemantics();
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat),
      seed: () => switcher('wechsler'),
    );
    await openDetail(t, 'wechsler');
    expect(find.text('wechsler'), findsOneWidget);
    expect(textOf(t, 'cust-detail-active'), contains('6 months'));
    expect(textOf(t, 'cust-detail-renewals'), contains('3'));
    expect(textOf(t, 'cust-detail-revenue'), contains('€99.95'));
    expect(find.text('premium_monthly started'), findsOneWidget);
    expect(find.text('premium_yearly started'), findsOneWidget);
    expect(find.text('Switched from premium_monthly to premium_yearly'), findsOneWidget);
    final changeDate = formatDateEn(ago(61));
    expect(find.bySemanticsLabel(RegExp('$changeDate: Switched')), findsOneWidget);
    // Alle Transaktionen des Kunden, Tipp öffnet die Transaktionsdetails.
    expect(find.byKey(ValueKey('cust-tx-${publicTxId('app_store', 'y0-wechsler')}')), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('cust-tx-')),
      findsNWidgets(5),
    );
    await t.tap(find.byKey(ValueKey('cust-tx-${publicTxId('app_store', 'y0-wechsler')}')));
    await settle(t);
    expect(find.byType(TransactionDetailPage), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Kennung kopierbar', (t) async {
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat),
      seed: () => switcher(r'$RCAnonymousID:x1'),
    );
    await openDetail(t, r'$RCAnonymousID:x1');
    await t.tap(find.byKey(const ValueKey('cust-copy')));
    await t.pump();
    expect(copied, r'$RCAnonymousID:x1');
    expect(find.text('Customer ID copied'), findsOneWidget);
  });

  testWidgets('Dashboard öffnen: Kundenseite dieses Kunden im RevenueCat-Dashboard', (t) async {
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat),
      seed: () => switcher(r'$RCAnonymousID:x1'),
    );
    await openDetail(t, r'$RCAnonymousID:x1');
    await t.tap(find.byKey(const ValueKey('cust-dashboard')));
    await settle(t);
    expect(launched, [Uri.parse('https://app.revenuecat.com/customers/proj1234ab/%24RCAnonymousID%3Ax1')]);
    // Browser nicht verfügbar: Hinweis.
    launchResult = false;
    await t.tap(find.byKey(const ValueKey('cust-dashboard')));
    await settle(t);
    expect(find.text('Could not open the browser'), findsOneWidget);
  });

  testWidgets('Kunde aus dem zweiten Projekt: Projektname im Detail, Dashboard-Link mit dessen Projekt-ID', (t) async {
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat),
      more: const [
        IncludedProject(id: 'proj5678cd', name: 'Zweites', maskedKey: 'sk_…2', status: SourceStatus.historical),
      ],
      seed: () {
        dao = CustomersDao(db, 'proj5678cd', reportCurrency: 'EUR');
        tx = TxDao(db, 'proj5678cd');
        return switcher('u2');
      },
    );
    await openDetail(t, 'u2');
    expect(find.descendant(of: find.byType(CustomerDetailPage), matching: find.text('Zweites')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('cust-dashboard')));
    await settle(t);
    expect(launched, [Uri.parse('https://app.revenuecat.com/customers/proj5678cd/u2')]);
  });

  testWidgets('Zurück aus dem Kundendetail: Filter und Scrollposition bleiben, Tab RevenueCat markiert', (t) async {
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat),
      seed: () async {
        for (var i = 0; i < 40; i++) {
          await switcher('k${i.toString().padLeft(2, '0')}');
        }
        await putCustomer(
          dao,
          tx,
          'aktiv',
          subs: [customerSub('s-aktiv', start: ago(10), periodEnd: ahead(20))],
          rows: [customerTx('aktiv', 't-aktiv', at: ago(10), subscriptionId: 's-aktiv')],
          now: now,
        );
      },
    );
    await t.binding.setSurfaceSize(const Size(420, 900));
    await settle(t);
    await openCustomers(t);
    await t.tap(find.byKey(const ValueKey('cust-filter-product')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('cust-option-premium_yearly')));
    await settle(t);
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('cust-k30')),
      300,
      scrollable: find.descendant(of: find.byKey(const ValueKey('cust-list')), matching: find.byType(Scrollable)).first,
    );
    await settle(t);
    final position = t
        .state<ScrollableState>(
          find.descendant(of: find.byKey(const ValueKey('cust-list')), matching: find.byType(Scrollable)).first,
        )
        .position;
    final offset = position.pixels;
    expect(offset, greaterThan(0));
    await t.tap(find.byKey(const ValueKey('cust-k30')));
    await settle(t);
    expect(find.byType(CustomerDetailPage), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-revenueCat')), findsOneWidget);
    await t.tap(find.byTooltip('Back'));
    await settle(t);
    expect(find.byType(CustomerDetailPage), findsNothing);
    expect(find.byType(CustomersPage), findsOneWidget);
    expect(find.byKey(const ValueKey('cust-aktiv')), findsNothing);
    expect(
      t
          .state<ScrollableState>(
            find.descendant(of: find.byKey(const ValueKey('cust-list')), matching: find.byType(Scrollable)).first,
          )
          .position
          .pixels,
      offset,
    );
    final c = ProviderScope.containerOf(t.element(find.byType(CustomersPage)));
    expect(c.read(settingsProvider).nav.area, AppArea.revenueCat);
  });

  testWidgets('Vom Kauf zum Kunden: Eintrag „Kunde“ öffnet das Kundendetail', (t) async {
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
      seed: () async {
        await switcher('kaeufer');
        // Kauf eines Kunden ohne Eintrag im Bestand.
        await tx.upsertAll([
          customerTx('fremd', 'f1', at: ago(1)),
          customerTx('kaeufer', 'k1', at: ago(2), subscriptionId: 'y-kaeufer'),
        ]);
      },
    );
    await t.tap(find.byKey(ValueKey('tx-${publicTxId('app_store', 'f1')}')));
    await settle(t);
    expect(find.byType(TransactionDetailPage), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-customer')), findsNothing);
    await t.tap(find.byTooltip('Back'));
    await settle(t);
    await t.tap(find.byKey(ValueKey('tx-${publicTxId('app_store', 'k1')}')));
    await settle(t);
    await t.tap(find.byKey(const ValueKey('tx-customer')));
    await settle(t);
    expect(find.byType(CustomerDetailPage), findsOneWidget);
    expect(find.text('kaeufer'), findsWidgets);
  });
}

/// Datum wie `Formatters.date` im Englischen.
String formatDateEn(DateTime d) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}
