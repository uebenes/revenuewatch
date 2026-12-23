// Kunden-Seite (customer-lifecycle-view Tasks 5.2, 5.3).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/features/customers/customer_detail_page.dart';
import 'package:revenuewatch/features/customers/customers_page.dart';

import '../helpers/customer_fakes.dart';
import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

final now = DateTime.utc(2026, 12, 22, 12);
DateTime ago(int d) => now.subtract(Duration(days: d));
DateTime ahead(int d) => now.add(Duration(days: d));

void main() {
  late AppDatabase db;
  late CustomersDao dao;
  late TxDao tx;
  late IdleTxRepo txRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = CustomersDao(db, 'proj', reportCurrency: 'EUR');
    tx = TxDao(db, 'proj');
    txRepo = IdleTxRepo();
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 5; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    }
    await t.pumpAndSettle();
  }

  Future<void> active(String id, {int startDays = 30}) => putCustomer(
    dao,
    tx,
    id,
    subs: [customerSub('s-$id', start: ago(startDays), periodEnd: ahead(5))],
    rows: [customerTx(id, 't-$id', at: ago(startDays), subscriptionId: 's-$id')],
    now: now,
  );

  Future<void> cancelled(String id, int endsIn, {DateTime? at}) => putCustomer(
    dao,
    tx,
    id,
    subs: [
      customerSub(
        's-$id',
        renew: 'will_not_renew',
        start: ago(25),
        periodEnd: now.add(Duration(days: endsIn)),
      ),
    ],
    events: [
      LifecycleEvent(
        type: LifecycleType.cancellation,
        at: ago(3),
        subscriptionId: 's-$id',
        cancelReason: 'UNSUBSCRIBE',
      ),
    ],
    rows: [customerTx(id, 't-$id', at: ago(25), subscriptionId: 's-$id')],
    now: at ?? now,
  );

  Future<void> expired(String id, int endedDaysAgo, String reason) => putCustomer(
    dao,
    tx,
    id,
    subs: [
      customerSub(
        's-$id',
        status: 'expired',
        renew: 'will_not_renew',
        access: false,
        start: ago(endedDaysAgo + 30),
        periodEnd: ago(endedDaysAgo),
      ),
    ],
    events: [
      LifecycleEvent(
        type: LifecycleType.expiration,
        at: ago(endedDaysAgo),
        subscriptionId: 's-$id',
        expirationReason: reason,
      ),
    ],
    rows: [customerTx(id, 't-$id', at: ago(endedDaysAgo + 30), subscriptionId: 's-$id')],
    now: now,
  );

  /// Öffnet die App im Bereich RevenueCat und dort die Kunden-Seite.
  Future<ProviderContainer> pump(
    WidgetTester t, {
    Future<void> Function()? seed,
    SourceStatus status = SourceStatus.connected,
    List<IncludedProject>? projects,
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
          transactionsRepositoryProvider.overrideWithValue(txRepo),
          connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              nav: const NavState(area: AppArea.revenueCat),
              rcProjects: projects ?? [IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1', status: status)],
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    await t.tap(find.byKey(const ValueKey('rc-customers')));
    await settle(t);
    expect(find.byType(CustomersPage), findsOneWidget);
    return ProviderScope.containerOf(t.element(find.byType(CustomersPage)));
  }

  Iterable<String> listed(WidgetTester t) => t
      .widgetList<InkWell>(find.byWidgetPredicate((w) => w is InkWell && '${w.key}'.startsWith("[<'cust-")))
      .map((w) => '${w.key}'.replaceAll(RegExp(r"^\[<'cust-|'>\]$"), ''))
      .where((k) => !k.startsWith('tx-'));

  String tileValue(WidgetTester t, String state) => t
      .widget<Text>(
        find.descendant(
          of: find.byKey(ValueKey('cust-tile-$state')),
          matching: find.byKey(const ValueKey('cust-tile-value')),
        ),
      )
      .data!;

  testWidgets('Kachel antippen: Liste zeigt genau die Kunden dieses Zustands', (t) async {
    await pump(
      t,
      seed: () async {
        for (var i = 0; i < 3; i++) {
          await cancelled('gekuendigt$i', 10 + i);
        }
        await active('aktiv1');
        await active('aktiv2');
      },
    );
    expect(tileValue(t, 'cancelled'), '3');
    expect(tileValue(t, 'active'), '2');
    expect(listed(t).length, 5);
    await t.tap(find.byKey(const ValueKey('cust-tile-cancelled')));
    await settle(t);
    expect(listed(t), unorderedEquals(['gekuendigt0', 'gekuendigt1', 'gekuendigt2']));
    expect(find.text('3 customers'), findsOneWidget);
    // Erneut antippen hebt den Filter auf.
    await t.tap(find.byKey(const ValueKey('cust-tile-cancelled')));
    await settle(t);
    expect(listed(t).length, 5);
  });

  testWidgets('Bald endende Abos: gekündigt → nächstes Ablaufdatum oben; Kachel 7 Tage', (t) async {
    final c = await pump(
      t,
      seed: () async {
        await cancelled('spaet', 20);
        await cancelled('frueh', 2);
        await cancelled('mitte', 6);
        await active('aktiv');
      },
    );
    expect(tileValue(t, 'ending'), '2');
    await t.tap(find.byKey(const ValueKey('cust-filter-state')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('cust-option-cancelled')));
    await settle(t);
    expect(listed(t).toList(), ['frueh', 'mitte', 'spaet']);
    // Filter werden wie die übrigen Ansichtseinstellungen gespeichert.
    expect(c.read(settingsProvider).nav.customers, {'state': 'cancelled'});
    expect(await t.runAsync(() => SettingsStore(db).load()).then((s) => s?.nav.customers), {'state': 'cancelled'});
    await t.tap(find.byKey(const ValueKey('cust-tile-ending')));
    await settle(t);
    expect(listed(t).toList(), ['frueh', 'mitte']);
  });

  testWidgets('Suche nach Kennung', (t) async {
    await pump(
      t,
      seed: () async {
        await active(r'$RCAnonymousID:abc123');
        await active('nutzer_42');
      },
    );
    await t.tap(find.byKey(const ValueKey('cust-search-toggle')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('cust-search')), 'C12');
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(listed(t).toList(), [r'$RCAnonymousID:abc123']);
  });

  testWidgets('Erster Start nach dem Update: Ladefortschritt statt Teilzahlen', (t) async {
    await pump(
      t,
      // Kein automatischer Sync, damit der Stand stehen bleibt.
      status: SourceStatus.historical,
      seed: () async {
        await db.batch((b) {
          b.insertAll(db.rcPayers, [
            for (var i = 0; i < 1000; i++)
              RcPayersCompanion.insert(project: 'proj', customerId: 'z$i', checkedAt: Value(i < 312 ? 1 : null)),
          ]);
        });
        await active('z0');
      },
    );
    expect(find.byKey(const ValueKey('cust-loading')), findsOneWidget);
    expect(find.text('Loading customers: 312 of 1,000'), findsOneWidget);
    for (final st in [...CustomerState.values.map((s) => s.name), 'ending']) {
      expect(tileValue(t, st), '–', reason: st);
    }
  });

  testWidgets('Ablaufdatum überschritten: Kunde erscheint als abgelaufen', (t) async {
    await pump(
      t,
      status: SourceStatus.historical,
      // Stand von vor drei Tagen: gekündigt bis gestern.
      seed: () => cancelled('gestern', -1, at: ago(3)),
    );
    expect(tileValue(t, 'expired'), '1');
    expect(tileValue(t, 'cancelled'), '0');
    expect(find.textContaining('Expired – voluntary'), findsOneWidget);
  });

  testWidgets('Pull-to-Refresh: Zahler und Vervollständigung, Liste aktualisiert sich', (t) async {
    await pump(t, seed: () => active('erst'));
    final before = txRepo.syncs;
    await t.runAsync(() => active('neu'));
    // Zugweg: ein Viertel der (hohen) Testfläche.
    await t.fling(find.byKey(const ValueKey('cust-tile-active')), const Offset(0, 1200), 1000);
    await settle(t);
    expect(txRepo.syncs, greaterThan(before));
    expect(listed(t), containsAll(['erst', 'neu']));
  });

  testWidgets('Kündigungsgründe: 90 Tage zählt, Tipp auf Zahlungsfehler filtert', (t) async {
    await pump(
      t,
      seed: () async {
        for (var i = 0; i < 20; i++) {
          await expired('frei$i', 10 + i, 'UNSUBSCRIBE');
        }
        for (var i = 0; i < 5; i++) {
          await expired('zahl$i', 40 + i, 'BILLING_ERROR');
        }
        await expired('alt', 200, 'BILLING_ERROR');
      },
    );
    String bar(String reason) => t
        .widget<Text>(
          find.descendant(
            of: find.byKey(ValueKey('cust-reason-$reason')),
            matching: find.byKey(const ValueKey('cust-bar-value')),
          ),
        )
        .data!;
    expect(bar('voluntary'), '20');
    expect(bar('billingError'), '5');
    // Farbe nie allein: jeder Balken hat einen Text.
    expect(
      find.descendant(of: find.byKey(const ValueKey('cust-reasons')), matching: find.text('billing error')),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('cust-reason-billingError')));
    await settle(t);
    expect(listed(t), unorderedEquals([for (var i = 0; i < 5; i++) 'zahl$i']));
    await t.tap(find.byKey(ValueKey('inline-${const Duration(days: 365)}')));
    await settle(t);
    expect(bar('billingError'), '6');
  });

  testWidgets('Verteilung der aktiven Zeit: Tipp filtert', (t) async {
    await pump(
      t,
      seed: () async {
        await active('kurz', startDays: 10);
        await active('lang', startDays: 400);
      },
    );
    await t.tap(find.byKey(const ValueKey('cust-bucket-overTwelve')));
    await settle(t);
    expect(listed(t).toList(), ['lang']);
  });

  testWidgets('Kundensicht im Demo-Modus: alle Zustände, Dashboard-Link deaktiviert', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 3200));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          urlLauncherProvider.overrideWithValue((_) async => fail('kein Link im Demo-Modus')),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(demoMode: true, nav: NavState(area: AppArea.revenueCat)),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    await t.tap(find.byKey(const ValueKey('rc-customers')));
    await settle(t);
    expect(find.byKey(const ValueKey('cust-loading')), findsNothing);
    expect(find.byKey(const ValueKey('cust-asof')), findsNothing);
    for (final st in CustomerState.values) {
      expect(int.parse(tileValue(t, st.name).replaceAll(',', '')), greaterThan(0), reason: st.name);
    }
    // Ein Kunde mit Zahlungsproblem: Transaktionen aus den Demo-Transaktionen.
    await t.tap(find.byKey(const ValueKey('cust-tile-billingIssue')));
    await settle(t);
    await t.tap(find.byKey(ValueKey('cust-${listed(t).first}')));
    await settle(t);
    expect(find.byType(CustomerDetailPage), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('cust-tx-')),
      findsWidgets,
    );
    final button = t.widget<ButtonStyleButton>(find.byKey(const ValueKey('cust-dashboard')));
    expect(button.onPressed, isNull);
    expect(find.text('Not available in demo mode'), findsOneWidget);
  });

  group('Mehrere Projekte', () {
    const two = [IncludedProject(id: 'proj', name: 'Alpha'), IncludedProject(id: 'b', name: 'Beta')];
    Future<void> seed() async {
      await active('gleich');
      await active('nur-a');
      final other = CustomersDao(db, 'b', reportCurrency: 'EUR');
      await putCustomer(
        other,
        TxDao(db, 'b'),
        'gleich',
        subs: [customerSub('s-b', start: ago(3), periodEnd: now.add(const Duration(days: 4)))],
        rows: [customerTx('gleich', 't-b', at: ago(3), amount: 42, subscriptionId: 's-b')],
        now: now,
      );
    }

    testWidgets('Gleiche Kennung in zwei Projekten: zwei Kunden mit Projekt-Icon', (t) async {
      final handle = t.ensureSemantics();
      await pump(t, seed: seed, projects: two);
      expect(listed(t).where((k) => k.contains('gleich')), hasLength(2));
      expect(tileValue(t, 'active'), '3');
      expect(find.byKey(const ValueKey('row-project')), findsNWidgets(3));
      expect(find.bySemanticsLabel(RegExp('Project: Beta')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Filter Projekt: Liste und Kacheln; Detail zeigt den Kunden dieses Projekts', (t) async {
      await pump(t, seed: seed, projects: two);
      await t.tap(find.byKey(const ValueKey('cust-filter-project')));
      await settle(t);
      await t.tap(find.byKey(const ValueKey('project-option-b')));
      await settle(t);
      expect(listed(t), hasLength(1));
      expect(tileValue(t, 'active'), '1');
      await t.tap(find.byKey(const ValueKey('row-project')));
      await settle(t);
      expect(t.widget<CustomerDetailPage>(find.byType(CustomerDetailPage)).project, 'b');
      expect(
        find.descendant(of: find.byKey(const ValueKey('cust-detail-project')), matching: find.text('Beta')),
        findsOneWidget,
      );
      expect(find.textContaining('€42.00'), findsWidgets);
    });

    testWidgets('Ein Projekt einbezogen: keine Projektkennzeichnung', (t) async {
      await pump(t, seed: () => active('k'));
      expect(find.byKey(const ValueKey('row-project')), findsNothing);
      expect(find.byKey(const ValueKey('cust-filter-project')), findsNothing);
    });
  });
}
