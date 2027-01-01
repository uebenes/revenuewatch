// Kundendetail und Sprung vom Kauf zum Kunden (customer-lifecycle-view Tasks 5.4, 5.5).
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/core/format.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/customers/customer_detail_page.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';
import 'package:revenuewatch/features/transactions/transaction_detail_page.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import '../fixtures/rc_customer.dart';
import '../helpers/customer_fakes.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import '../helpers/themed.dart';

final now = DateTime.utc(2026, 12, 22, 12);
DateTime ago(int d) => now.subtract(Duration(days: d));
DateTime ahead(int d) => now.add(Duration(days: d));
String time(DateTime d) => Formatters('en').dateTime(d);

/// Clients, die nur [http] abfragen.
class _Clients extends NetworkClientFactory {
  const _Clients(this.http);
  final FakeAdapter http;

  @override
  RevenueCatClient revenueCat({required String apiKey, String? projectId}) =>
      RevenueCatClient(apiKey: apiKey, projectId: projectId, dio: fakeDio(http), clock: FakeClock(now));
}

void main() {
  late AppDatabase db;
  late CustomersDao dao;
  late TxDao tx;
  late List<Uri> launched;
  late FakeAdapter http;
  late InMemorySecretStore secrets;
  var launchResult = true;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = CustomersDao(db, 'proj1234ab', reportCurrency: 'EUR');
    tx = TxDao(db, 'proj1234ab');
    launched = [];
    http = FakeAdapter();
    secrets = InMemorySecretStore()..values[const SecretKey.revenueCat('proj1234ab')] = 'sk_x1234567890';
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
          secretStoreProvider.overrideWithValue(secrets),
          networkClientFactoryProvider.overrideWithValue(_Clients(http)),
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

  testWidgets('Kunde mit Produktwechsel: Zeitleiste zeigt beide Abos und den bezahlten Wechsel einmal', (t) async {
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
    // Beginn und Wechsel stehen in den Zahlungen, nicht doppelt.
    expect(find.text('premium_monthly started'), findsNothing);
    expect(find.text('premium_yearly started'), findsNothing);
    expect(find.text('Switched from premium_monthly to premium_yearly'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        '${time(ago(61))}: Switched from premium_monthly to premium_yearly, premium_yearly, €59.99',
      ),
      findsOneWidget,
    );
    expect(find.text('Transactions'), findsNothing);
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

  group('Nutzungsdaten', () {
    const nav = NavState(area: AppArea.revenueCat);
    final lastSeen = ago(2);
    Future<void> store(String id, {DateTime? at}) => dao.saveUsage(
      id,
      CustomerUsage(lastSeenAt: ago(9), country: 'AT', appVersion: '2.1.0', platform: 'android', platformVersion: '37'),
      fetchedAt: at ?? ago(1),
    );

    testWidgets('Erstes Öffnen: Abo und Zeitleiste sofort, Nutzungsdaten nach dem Abruf', (t) async {
      final answer = Completer<void>();
      http
        ..hold = ((_) => answer.future)
        ..on((_) => true, FakeReply(200, rcCustomer(lastSeen: lastSeen, country: 'ES')));
      await pumpApp(t, nav: nav, seed: () => switcher('u'));
      await openDetail(t, 'u');
      expect(textOf(t, 'cust-detail-revenue'), contains('€99.95'));
      expect(find.byKey(const ValueKey('cust-timeline-0')), findsOneWidget);
      // Platzhalter: Beschriftungen stehen schon da, Werte noch nicht.
      expect(find.text('App version'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('App version\nLoading')), findsOneWidget);
      expect(find.byKey(const ValueKey('cust-usage-app')), findsNothing);
      int rows() => t
          .widgetList(
            find.descendant(of: find.byKey(const ValueKey('cust-detail-usage')), matching: find.byType(Divider)),
          )
          .length;
      final before = rows();

      answer.complete();
      await settle(t);
      expect(http.requests, hasLength(1));
      expect(textOf(t, 'cust-usage-opened'), contains(time(lastSeen)));
      expect(textOf(t, 'cust-usage-app'), contains('2.2.8'));
      expect(textOf(t, 'cust-usage-platform'), contains('iOS 27.2.1'));
      expect(textOf(t, 'cust-usage-asof'), contains(time(now)));
      // Abweichende Länder mit eigener Beschriftung.
      expect(textOf(t, 'cust-usage-country'), allOf(startsWith('Last seen in'), endsWith('ES')));
      expect(textOf(t, 'cust-usage-store-country'), allOf(startsWith('Country (store)'), endsWith('DE')));
      expect(rows(), before); // gleich viele Zeilen: die Seite springt nicht
      // Genau ein Eintrag in der Zeitleiste.
      expect(textOf(t, 'cust-timeline-0'), 'Last opened | iOS 27.2.1 · App 2.2.8 · ES | ${time(lastSeen)}');
      expect(
        find.descendant(of: find.byKey(const ValueKey('cust-timeline-1')), matching: find.text('Last opened')),
        findsNothing,
      );
    });

    testWidgets('Getrennte Blöcke „Abo“ und „Nutzung“', (t) async {
      http.on((_) => true, FakeReply(200, rcCustomer(lastSeen: lastSeen)));
      await pumpApp(t, nav: nav, seed: () => switcher('u'));
      await openDetail(t, 'u');
      double y(Finder f) => t.getTopLeft(f).dy;
      final usage = y(find.text('Usage'));
      expect(y(find.text('Subscription')), lessThan(y(find.byKey(const ValueKey('cust-detail-renewals')))));
      expect(y(find.byKey(const ValueKey('cust-detail-renewals'))), lessThan(usage));
      expect(y(find.byKey(const ValueKey('cust-usage-app'))), greaterThan(usage));
    });

    testWidgets('Offline mit früherem Stand: Werte und Stand bleiben, kein Dialog', (t) async {
      http.hold = (_) => Future.error(Exception('offline'));
      await pumpApp(
        t,
        nav: nav,
        seed: () async {
          await switcher('u');
          await store('u');
        },
      );
      await openDetail(t, 'u');
      expect(textOf(t, 'cust-usage-platform'), contains('Android (API 37)'));
      expect(textOf(t, 'cust-usage-asof'), contains(time(ago(1))));
      expect(find.byKey(const ValueKey('cust-usage-failed')), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('Offline ohne früheren Stand: Hinweis, übrige Daten sichtbar', (t) async {
      http.hold = (_) => Future.error(Exception('offline'));
      await pumpApp(t, nav: nav, seed: () => switcher('u'));
      await openDetail(t, 'u');
      expect(textOf(t, 'cust-usage-failed'), 'Usage data could not be loaded');
      expect(find.text('App version'), findsNothing);
      expect(textOf(t, 'cust-usage-store-country'), endsWith('DE'));
      expect(textOf(t, 'cust-detail-revenue'), contains('€99.95'));
      expect(find.text('Last opened'), findsNothing);
    });

    testWidgets('Einzelne fehlende Werte: nur deren Zeile entfällt', (t) async {
      http.on((_) => true, FakeReply(200, rcCustomer(appVersion: null)));
      await pumpApp(t, nav: nav, seed: () => switcher('u'));
      await openDetail(t, 'u');
      expect(find.byKey(const ValueKey('cust-usage-app')), findsNothing);
      // Ohne Zeitpunkt auch kein Eintrag in der Zeitleiste.
      expect(find.text('Last opened'), findsNothing);
      expect(textOf(t, 'cust-usage-platform'), contains('iOS 27.2.1'));
      expect(textOf(t, 'cust-usage-country'), endsWith('DE'));
    });

    testWidgets('Seite vor der Antwort verlassen: kein Fehler, Antwort ist gespeichert', (t) async {
      final answer = Completer<void>();
      http
        ..hold = ((_) => answer.future)
        ..on((_) => true, FakeReply(200, rcCustomer(lastSeen: lastSeen)));
      await pumpApp(t, nav: nav, seed: () => switcher('u'));
      await openDetail(t, 'u');
      await t.tap(find.byTooltip('Back'));
      await settle(t);
      expect(find.byType(CustomerDetailPage), findsNothing);
      answer.complete();
      await settle(t);
      expect(t.takeException(), isNull);
      final usage = await t.runAsync(() async => (await dao.detail('u'))!.usage);
      expect(usage!.appVersion, '2.2.8');
    });
  });

  testWidgets('Erstattete Zahlung: durchgestrichen und als Text, auch für Screenreader; Trefferfläche', (t) async {
    final handle = t.ensureSemantics();
    await pumpApp(
      t,
      nav: const NavState(area: AppArea.revenueCat),
      seed: () => putCustomer(
        dao,
        tx,
        'r',
        subs: [customerSub('s', start: ago(40), periodEnd: ahead(20))],
        rows: [
          customerTx('r', 't0', at: ago(40), subscriptionId: 's', type: TxType.initialPurchase),
          customerTx('r', 't1', at: ago(10), subscriptionId: 's', status: TxStatus.refunded),
        ],
        now: now,
      ),
    );
    await openDetail(t, 'r');
    final tile = find.byKey(ValueKey('cust-tx-${publicTxId('app_store', 't1')}'));
    final amount = t.widget<Text>(find.descendant(of: tile, matching: find.text('€9.99')));
    expect(amount.style!.decoration, TextDecoration.lineThrough);
    expect(find.descendant(of: tile, matching: find.text('premium_monthly · Refunded')), findsOneWidget);
    expect(t.getSize(tile).height, greaterThanOrEqualTo(44));
    final node = find.bySemanticsLabel('${time(ago(10))}: Renewal, Refunded, premium_monthly, €9.99');
    expect(node, findsOneWidget);
    expect(t.getSemantics(node), isSemantics(isButton: true, hasTapAction: true));
    handle.dispose();
  });

  testWidgets('Große Schrift auf schmalem Gerät: kein Überlauf', (t) async {
    http.on((_) => true, FakeReply(200, rcCustomer(lastSeen: ago(2))));
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.runAsync(() => switcher('u'));
    await t.binding.setSurfaceSize(const Size(360, 5000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      themed(
        const CustomerDetailPage(project: 'proj1234ab', appUserId: 'u'),
        scroll: false,
        settings: const AppSettings(
          rcProjects: [IncludedProject(id: 'proj1234ab', name: 'P', maskedKey: 'sk_…1')],
        ),
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          secretStoreProvider.overrideWithValue(secrets),
          networkClientFactoryProvider.overrideWithValue(_Clients(http)),
        ],
      ),
    );
    await settle(t);
    expect(find.byKey(const ValueKey('cust-usage-app')), findsOneWidget);
    expect(t.takeException(), isNull);
    // Betrag unter dem Text statt daneben.
    final tile = find.byKey(ValueKey('cust-tx-${publicTxId('app_store', 'y0-u')}'));
    final amount = find.descendant(of: tile, matching: find.textContaining('59'));
    expect(t.getTopLeft(amount).dx, lessThan(120));
  });
}
