// Kundenbestand (customer-lifecycle-view Task 3.2) mit In-Memory-DB.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/transactions.dart';

import '../helpers/customer_fakes.dart';

final now = DateTime.utc(2026, 12, 22, 12);
DateTime ago(int d) => now.subtract(Duration(days: d));
DateTime ahead(int d) => now.add(Duration(days: d));

void main() {
  late AppDatabase db;
  late CustomersDao dao;
  late TxDao tx;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = CustomersDao(db, 'p', reportCurrency: 'EUR');
    tx = TxDao(db, 'p');
  });
  tearDown(() => db.close());

  Future<void> active(String id, {int startDays = 30, double amount = 9.99, String store = 'app_store'}) => putCustomer(
    dao,
    tx,
    id,
    subs: [customerSub('s-$id', start: ago(startDays), periodEnd: ahead(5), store: store)],
    rows: [customerTx(id, 't-$id', at: ago(startDays), amount: amount, subscriptionId: 's-$id', store: store)],
    now: now,
  );

  test('Fällige Abos: Periodenende seit der letzten Prüfung oder innerhalb von 24 Stunden', () async {
    Future<void> sub(String id, DateTime periodEnd, {required DateTime checked}) => putCustomer(
      dao,
      tx,
      id,
      subs: [customerSub('s-$id', start: ago(400), periodEnd: periodEnd)],
      rows: [customerTx(id, 't-$id', at: ago(400), subscriptionId: 's-$id')],
      now: checked,
    );
    await sub('seitPrüfung', now.subtract(const Duration(hours: 3)), checked: ago(2));
    await sub('langHer', ago(20), checked: ago(40));
    await sub('bald', now.add(const Duration(hours: 2)), checked: ago(2));
    await sub('in24h', now.add(const Duration(hours: 24)), checked: ago(2));
    await sub('später', now.add(const Duration(hours: 25)), checked: ago(2));
    await sub('geprüft', now.subtract(const Duration(hours: 3)), checked: now.subtract(const Duration(hours: 1)));
    // Nächstes Periodenende zuerst.
    expect(await dao.dueCustomers(now), ['bald', 'seitPrüfung', 'in24h', 'langHer']);
    // Nur das eigene Projekt.
    expect(await CustomersDao(db, 'q', reportCurrency: 'EUR').dueCustomers(now), isEmpty);
  });

  Future<void> cancelled(String id, int endsInDays) => putCustomer(
    dao,
    tx,
    id,
    subs: [customerSub('s-$id', renew: 'will_not_renew', start: ago(20), periodEnd: ahead(endsInDays))],
    rows: [customerTx(id, 't-$id', at: ago(20), subscriptionId: 's-$id')],
    now: now,
  );

  Future<void> expired(String id, {required int endedDaysAgo, String? reason}) => putCustomer(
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
      if (reason != null)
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

  test('Abo nach Prüfung entfernt: Kunde wird vollständig ersetzt', () async {
    final subs = [
      customerSub('a', start: ago(100), periodEnd: ago(70)),
      customerSub('b', start: ago(30), periodEnd: ahead(1)),
    ];
    final events = [
      LifecycleEvent(type: LifecycleType.cancellation, at: ago(80), subscriptionId: 'a', cancelReason: 'UNSUBSCRIBE'),
    ];
    await putCustomer(
      dao,
      tx,
      'k',
      subs: subs,
      events: events,
      rows: [customerTx('k', 't1', at: ago(100))],
      now: now,
    );
    expect(await db.select(db.rcSubscriptions).get(), hasLength(2));
    await putCustomer(
      dao,
      tx,
      'k',
      subs: [subs.last],
      rows: [customerTx('k', 't1', at: ago(100))],
      now: now,
    );
    expect((await db.select(db.rcSubscriptions).get()).map((s) => s.id), ['b']);
    expect(await db.select(db.rcLifecycleEvents).get(), isEmpty);
    expect((await dao.detail('k'))!.subscriptions, hasLength(1));
  });

  test('ohne Abos und Käufe wird der Kunde entfernt', () async {
    await active('k');
    await dao.replaceCustomer('k', subscriptions: const [], events: const [], derived: null, now: now);
    expect(await db.select(db.rcCustomers).get(), isEmpty);
    expect(await db.select(db.rcSubscriptions).get(), isEmpty);
  });

  test('Kacheln je Zustand und Liste stimmen überein (Kachel antippen)', () async {
    await active('a1');
    await active('a2');
    await cancelled('c1', 3);
    await cancelled('c2', 20);
    await expired('e1', endedDaysAgo: 10, reason: 'BILLING_ERROR');
    final counts = await dao.counts(const CustomerFilter(), now: now);
    expect(counts.byState[CustomerState.active], 2);
    expect(counts.byState[CustomerState.cancelled], 2);
    expect(counts.byState[CustomerState.expired], 1);
    expect(counts.endingSoon, 1);
    const filter = CustomerFilter(state: CustomerState.cancelled);
    final list = await dao.page(filter, now: now);
    expect(list.length, counts.byState[CustomerState.cancelled]);
    expect(await dao.count(filter, now: now), 2);
    final soon = await dao.page(const CustomerFilter(endingWithin: Duration(days: 7)), now: now);
    expect(soon.map((c) => c.appUserId), ['c1']);
  });

  test('Bald endende Abos: gekündigt → nach nächstem Ablaufdatum sortiert', () async {
    await cancelled('spaet', 20);
    await cancelled('frueh', 2);
    await cancelled('mitte', 9);
    final list = await dao.page(const CustomerFilter(state: CustomerState.cancelled), now: now);
    expect(list.map((c) => c.appUserId), ['frueh', 'mitte', 'spaet']);
  });

  test('Sortierung nach Umsatz, aktiver Zeit und letztem Kauf', () async {
    await active('wenig', startDays: 10, amount: 1);
    await active('viel', startDays: 200, amount: 50);
    await active('mittel', startDays: 5, amount: 10);
    expect((await dao.page(const CustomerFilter(), now: now)).map((c) => c.appUserId), ['viel', 'mittel', 'wenig']);
    expect((await dao.page(const CustomerFilter(), now: now, sort: CustomerSort.activeTime)).map((c) => c.appUserId), [
      'viel',
      'wenig',
      'mittel',
    ]);
    expect(
      (await dao.page(const CustomerFilter(), now: now, sort: CustomerSort.lastPurchase)).map((c) => c.appUserId),
      ['mittel', 'wenig', 'viel'],
    );
  });

  test('Suche nach Kennung, Filter Store und Produkt', () async {
    await active(r'$RCAnonymousID:abc123');
    await active('nutzer_42', store: 'play_store');
    expect((await dao.page(const CustomerFilter(query: 'ABC1'), now: now)).map((c) => c.appUserId), [
      r'$RCAnonymousID:abc123',
    ]);
    expect((await dao.page(const CustomerFilter(query: '_4'), now: now)).map((c) => c.appUserId), ['nutzer_42']);
    expect((await dao.page(const CustomerFilter(query: '%'), now: now)), isEmpty);
    expect((await dao.page(const CustomerFilter(store: 'play_store'), now: now)).map((c) => c.appUserId), [
      'nutzer_42',
    ]);
    final facets = await dao.facets();
    expect(facets.stores, ['app_store', 'play_store']);
    expect(facets.products, ['premium_monthly']);
  });

  test('Kunde mit USD-Kauf ohne EUR-Betrag; erstattete Transaktionen zählen nicht', () async {
    await putCustomer(
      dao,
      tx,
      'k',
      subs: [customerSub('s', start: ago(60), periodEnd: ahead(5))],
      rows: [
        customerTx('k', 't1', at: ago(60), amount: 4.99, subscriptionId: 's'),
        customerTx('k', 't2', at: ago(30), amount: 9.99, currency: 'USD', subscriptionId: 's'),
        customerTx('k', 't3', at: ago(1), amount: 100, status: TxStatus.refunded, subscriptionId: 's'),
        customerTx('k', 't4', at: ago(2), amount: 50, currency: 'USD', status: TxStatus.refunded, subscriptionId: 's'),
      ],
      now: now,
    );
    final item = (await dao.page(const CustomerFilter(), now: now)).single;
    expect(item.revenue.report, closeTo(4.99, 1e-9));
    expect(item.revenue.other, {'USD': closeTo(9.99, 1e-9)});
    final d = (await dao.detail('k'))!;
    expect(d.revenue.report, closeTo(4.99, 1e-9));
    expect(d.revenue.other, {'USD': closeTo(9.99, 1e-9)});
    expect(d.transactions, hasLength(4));
    // t2 nach t1 zählt, t3/t4 sind erstattet.
    expect(d.renewals, 1);
  });

  test('Verlängerungen: erste Zahlung eines erneuten Abos zählt nicht (App Store meldet RENEWAL)', () async {
    final rows = [
      customerTx('k', 'a1', at: ago(200), type: TxType.initialPurchase, subscriptionId: 'alt'),
      customerTx('k', 'a2', at: ago(170), subscriptionId: 'alt'),
      customerTx('k', 'n1', at: ago(30), subscriptionId: 'neu'),
      customerTx('k', 'o1', at: ago(10), type: TxType.nonRenewing, subscriptionId: 'kauf'),
    ];
    expect(countRenewals(rows), 1);
  });

  test('Auswertungen: Gründe je Zeitraum und Verteilung der aktiven Zeit', () async {
    for (var i = 0; i < 4; i++) {
      await expired('frei$i', endedDaysAgo: 10 + i, reason: 'UNSUBSCRIBE');
    }
    await expired('zahl', endedDaysAgo: 50, reason: 'BILLING_ERROR');
    await expired('alt', endedDaysAgo: 200);
    expect(await dao.expiryReasons(ago(30)), {
      ExpiryReason.voluntary: 4,
      ExpiryReason.billingError: 0,
      ExpiryReason.unknown: 0,
    });
    expect(await dao.expiryReasons(ago(90)), {
      ExpiryReason.voluntary: 4,
      ExpiryReason.billingError: 1,
      ExpiryReason.unknown: 0,
    });
    expect(await dao.expiryReasons(ago(365)), {
      ExpiryReason.voluntary: 4,
      ExpiryReason.billingError: 1,
      ExpiryReason.unknown: 1,
    });
    final filtered = await dao.page(
      CustomerFilter(expiryReason: ExpiryReason.billingError, expiredSince: ago(90)),
      now: now,
    );
    expect(filtered.map((c) => c.appUserId), ['zahl']);

    await active('lang', startDays: 400);
    final dist = await dao.activeDistribution();
    expect(dist[ActiveBucket.oneToThree], 6); // je 30 Tage
    expect(dist[ActiveBucket.overTwelve], 1);
    final lang = await dao.page(const CustomerFilter(activeBucket: ActiveBucket.overTwelve), now: now);
    expect(lang.map((c) => c.appUserId), ['lang']);
  });

  test('Ablaufdatum überschritten: lokale Neueinordnung ohne Netzwerk', () async {
    await putCustomer(
      dao,
      tx,
      'k',
      subs: [customerSub('s', renew: 'will_not_renew', start: ago(31), periodEnd: ago(1))],
      events: [
        LifecycleEvent(type: LifecycleType.cancellation, at: ago(10), subscriptionId: 's', cancelReason: 'UNSUBSCRIBE'),
      ],
      rows: [customerTx('k', 't', at: ago(31), subscriptionId: 's')],
      now: ago(2),
    );
    expect((await dao.page(const CustomerFilter(), now: now)).single.state, CustomerState.cancelled);
    expect(await dao.rederiveExpired(now), 1);
    final c = (await dao.page(const CustomerFilter(), now: now)).single;
    expect(c.state, CustomerState.expired);
    expect(c.row.expiryReason, 'voluntary');
    expect(c.revenue.report, closeTo(9.99, 1e-9));
    expect(await dao.rederiveExpired(now), 0);
  });

  test('Kunde zu customer_ref finden; Detail mit Events', () async {
    await active('k');
    expect(await dao.appUserIdForRef(customerRef('k')), 'k');
    expect(await dao.appUserIdForRef(customerRef('fremd')), isNull);
  });

  group('Nutzungsdaten', () {
    final usage = CustomerUsage(
      lastSeenAt: ago(2),
      country: 'ES',
      appVersion: '2.2.8',
      platform: 'android',
      platformVersion: '37',
    );

    test('schreiben, lesen, ersetzen', () async {
      await active('k');
      expect((await dao.detail('k'))!.usage, isNull);
      await dao.saveUsage('k', usage, fetchedAt: ago(1));
      final d = (await dao.detail('k'))!;
      expect(
        (d.usage!.lastSeenAt, d.usage!.country, d.usage!.appVersion, d.usage!.platform, d.usage!.platformVersion),
        (ago(2), 'ES', '2.2.8', 'android', '37'),
      );
      expect(d.usageFetchedAt, ago(1));
      await dao.saveUsage('k', const CustomerUsage(country: 'FR'), fetchedAt: now);
      final e = (await dao.detail('k'))!;
      expect((e.usage!.lastSeenAt, e.usage!.country, e.usage!.appVersion), (null, 'FR', null));
      expect(e.usageFetchedAt, now);
    });

    test('Erneute Detailprüfung: Werte bleiben', () async {
      await active('k');
      await dao.saveUsage('k', usage, fetchedAt: ago(1));
      await active('k', amount: 5);
      await dao.refreshCustomer('k', now: now);
      expect((await dao.detail('k'))!.usage!.appVersion, '2.2.8');
    });

    test('Kunde entfällt: Nutzungsdaten sind gelöscht und entstehen nicht neu', () async {
      await active('k');
      await dao.saveUsage('k', usage, fetchedAt: ago(1));
      await dao.replaceCustomer('k', subscriptions: const [], events: const [], derived: null, now: now);
      expect(await db.select(db.rcCustomerUsage).get(), isEmpty);
      // Antwort, die erst nach dem Entfernen eintrifft.
      await dao.saveUsage('k', usage, fetchedAt: now);
      expect(await db.select(db.rcCustomerUsage).get(), isEmpty);
    });

    test('Projekt entfernen und alle Daten löschen; gleiche Kennung in zwei Projekten', () async {
      final q = CustomersDao(db, 'q', reportCurrency: 'EUR');
      await active('k');
      await putCustomer(
        q,
        TxDao(db, 'q'),
        'k',
        subs: [customerSub('s-q', start: ago(3), periodEnd: ahead(20))],
        rows: [customerTx('k', 't-q', at: ago(3), subscriptionId: 's-q')],
        now: now,
      );
      await dao.saveUsage('k', usage, fetchedAt: now);
      await q.saveUsage('k', const CustomerUsage(country: 'AT'), fetchedAt: now);
      expect((await dao.detail('k'))!.usage!.country, 'ES');
      expect((await q.detail('k'))!.usage!.country, 'AT');
      await db.clearRevenueCat(project: 'p');
      expect((await db.select(db.rcCustomerUsage).get()).map((r) => r.project), ['q']);
      await db.wipeAll();
      expect(await db.select(db.rcCustomerUsage).get(), isEmpty);
    });

    test('meldet keine Änderung am Kundenbestand', () async {
      await active('k');
      var changes = 0;
      final sub = dao.changes().listen((_) => changes++);
      addTearDown(sub.cancel);
      await dao.saveUsage('k', usage, fetchedAt: now);
      await pumpEventQueue();
      expect(changes, 0);
    });
  });

  test('Land der neuesten Transaktion mit bekanntem Land', () async {
    Future<void> put(List<TxRow> rows) => putCustomer(
      dao,
      tx,
      'k',
      subs: [customerSub('s', start: ago(60), periodEnd: ahead(5))],
      rows: rows,
      now: now,
    );
    await put([customerTx('k', 't1', at: ago(60), country: null)]);
    expect((await dao.detail('k'))!.storeCountry, isNull);
    await put([
      customerTx('k', 't2', at: ago(50), country: 'DE'),
      customerTx('k', 't3', at: ago(30), country: 'AT'),
      customerTx('k', 't4', at: ago(1), country: null),
    ]);
    expect((await dao.detail('k'))!.storeCountry, 'AT');
  });

  test('Nachladen: Fortschritt geprüfte von bekannten Zahlern', () async {
    await db.batch((b) {
      b.insertAll(db.rcPayers, [
        for (var i = 0; i < 10; i++)
          RcPayersCompanion.insert(project: 'p', customerId: 'z$i', checkedAt: Value(i < 3 ? 1 : null)),
        RcPayersCompanion.insert(project: 'p', customerId: 'kein', isPayer: const Value(false)),
      ]);
    });
    final b = await dao.backfill();
    expect((b.checked, b.total, b.loading), (3, 10, true));
  });

  test('Berichtswährung gewechselt: Umsatz wird neu berechnet', () async {
    await active('k', amount: 5);
    await CustomersDao(db, 'p', reportCurrency: 'USD').refreshRevenue();
    expect((await dao.page(const CustomerFilter(), now: now)).single.revenue.report, isNull);
    await dao.refreshRevenue();
    expect((await dao.page(const CustomerFilter(), now: now)).single.revenue.report, 5);
  });

  group('Mehrere Projekte', () {
    late CustomersDao both;
    setUp(() async {
      both = CustomersDao.forProjects(db, const ['p', 'q'], reportCurrency: 'EUR');
      final q = CustomersDao(db, 'q', reportCurrency: 'EUR');
      await active('gleich', amount: 5);
      await cancelled('a', 5);
      await expired('weg', endedDaysAgo: 10, reason: 'UNSUBSCRIBE');
      await putCustomer(
        q,
        TxDao(db, 'q'),
        'gleich',
        subs: [customerSub('s-q', start: ago(3), periodEnd: ahead(20))],
        rows: [customerTx('gleich', 't-q', at: ago(3), amount: 7, subscriptionId: 's-q')],
        now: now,
      );
    });

    test('Gleiche Kennung in zwei Projekten: getrennte Kunden, Detail je Projekt', () async {
      final rows = await both.page(const CustomerFilter(), now: now);
      expect(rows.where((c) => c.appUserId == 'gleich').map((c) => (c.project, c.revenue.report)).toSet(), {
        ('p', 5.0),
        ('q', 7.0),
      });
      expect((await both.forProject('q').detail('gleich'))!.subscriptions.single.id, 's-q');
      expect((await both.forProject('p').detail('gleich'))!.subscriptions.single.id, 's-gleich');
    });

    test('Kacheln mit Projektfilter; Auswertungen je Projekt', () async {
      final all = await both.counts(const CustomerFilter(), now: now);
      final q = await both.counts(const CustomerFilter(project: 'q'), now: now);
      expect(all.byState[CustomerState.active], 2);
      expect(all.byState[CustomerState.cancelled], 1);
      expect(q.byState[CustomerState.active], 1);
      expect(q.byState[CustomerState.cancelled] ?? 0, 0);
      expect((await both.expiryReasons(ago(30), project: 'q'))[ExpiryReason.voluntary], 0);
      expect((await both.expiryReasons(ago(30)))[ExpiryReason.voluntary], 1);
      expect((await both.activeDistribution(project: 'q')).values.fold<int>(0, (a, b) => a + b), 1);
    });

    test('Projektfilter im gespeicherten Zustand', () {
      const f = CustomerFilter(project: 'q', state: CustomerState.active);
      expect(CustomerFilter.fromJson(f.toJson()).toJson(), f.toJson());
      expect(CustomerFilter.fromJson(f.toJson()).project, 'q');
    });
  });
}
