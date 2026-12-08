import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';

/// Simuliertes Projekt mit [customers] Kunden auf Seiten zu je 2.
class FakeProject {
  FakeProject(this.customers);
  final int customers;
  int failAfterCustomerCalls = -1;
  int customerCalls = 0;

  FakeReply? handle(RequestOptions o) {
    final p = o.uri.path;
    if (p.endsWith('/projects/proj/customers')) {
      final after = int.tryParse(o.uri.queryParameters['after'] ?? '0') ?? 0;
      final items = [
        for (var i = after; i < (after + 2).clamp(0, customers); i++)
          {
            'id': 'c$i',
            'first_seen_at': DateTime.utc(2026, 8, 1).millisecondsSinceEpoch,
            'active_entitlements': {'items': <Object>[]},
          },
      ];
      final next = after + 2 < customers ? '/v2/projects/proj/customers?limit=100&after=${after + 2}' : null;
      return FakeReply(200, {'items': items, 'next_page': next});
    }
    final sub = RegExp(r'/customers/(c\d+)/subscriptions').firstMatch(p);
    if (sub != null) {
      customerCalls++;
      if (failAfterCustomerCalls >= 0 && customerCalls > failAfterCustomerCalls) return const FakeReply(503);
      return FakeReply(200, {
        'items': [
          {'id': 'sub-${sub.group(1)}', 'store': 'app_store', 'environment': 'production', 'ownership': 'purchased'},
        ],
      });
    }
    if (p.contains('/events')) return const FakeReply(200, {'items': <Object>[]});
    final tx = RegExp(r'/subscriptions/sub-(c\d+)/transactions').firstMatch(p);
    if (tx != null) {
      return FakeReply(200, {
        'items': [
          {
            'id': 'tx-${tx.group(1)}',
            'purchased_at': DateTime.utc(2026, 8, 2).millisecondsSinceEpoch,
            'revenue_in_local_currency': {'currency': 'EUR', 'gross': 9.99},
          },
        ],
      });
    }
    return null;
  }
}

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late FakeProject project;

  TxSync sync({String owner = 'a', int maxRetries = 3}) => TxSync(
    db: db,
    client: RevenueCatClient(
      apiKey: 'sk_x1234567890',
      projectId: 'proj',
      dio: fakeDio(http),
      clock: clock,
      maxRetries: maxRetries,
      chartLimiter: RateLimiter(clock: clock),
    ),
    project: 'proj',
    reportCurrency: 'EUR',
    owner: owner,
    clock: clock,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    http = FakeAdapter();
    clock = FakeClock();
    project = FakeProject(6);
    http.handler = project.handle;
  });
  tearDown(() => db.close());

  test('Zweiter Sync startet nicht bei aktivem Lock; abgelaufene Lease wird übernommen', () async {
    final a = sync(owner: 'a');
    final b = sync(owner: 'b');
    expect(await a.tryLock(), isTrue);
    expect((await b.run(TxSyncMode.quick)).outcome, TxSyncOutcome.locked);
    expect(http.requests, isEmpty);
    clock.advance(const Duration(minutes: 3));
    expect(await b.tryLock(), isTrue);
  });

  test('Full-Sync: Abbruch, Fortsetzen ab Checkpoint, erst dann vollständig', () async {
    project.failAfterCustomerCalls = 4; // nach dem ersten Block scheitern
    final first = await sync(maxRetries: 0).run(TxSyncMode.full);
    expect(first.outcome, TxSyncOutcome.partial);
    var cov = await sync().coverage();
    expect(cov.complete, isFalse);
    expect(cov.resumableFull, isTrue);
    final cp = (await sync().savedCheckpoint(TxSyncMode.full))!;
    expect(cp.listingComplete, isTrue);
    expect(cp.done, hasLength(4));
    // Index bleibt lesbar.
    expect(await TxDao(db, 'proj').page(const TxFilter()), hasLength(4));

    project.failAfterCustomerCalls = -1;
    final callsBefore = project.customerCalls;
    final second = await sync().run(TxSyncMode.full);
    expect(second.outcome, TxSyncOutcome.completed);
    // Nur die zwei fehlenden Kunden wurden erneut abgefragt.
    expect(project.customerCalls - callsBefore, 2);
    cov = await sync().coverage();
    expect(cov.complete, isTrue);
    expect(cov.lastFull, isNotNull);
    expect(await TxDao(db, 'proj').page(const TxFilter()), hasLength(6));
  });

  test('Abbrechen speichert Checkpoint', () async {
    final cancel = CancelToken()..cancel();
    final r = await sync().run(TxSyncMode.full, cancel: cancel);
    expect(r.outcome, TxSyncOutcome.cancelled);
    expect(await sync().savedCheckpoint(TxSyncMode.full), isNotNull);
    expect(await sync().isLocked(), isFalse);
  });

  test('Quick-Sync: Index dedupliziert bei Wiederholung', () async {
    await sync().run(TxSyncMode.quick, since: '');
    await sync().run(TxSyncMode.quick, since: '');
    final dao = TxDao(db, 'proj');
    expect(await dao.page(const TxFilter()), hasLength(6));
    expect((await sync().coverage()).complete, isFalse);
    expect((await sync().coverage()).lastQuick, isNotNull);
  });

  group('DAO: Filter, Gruppen und Summen', () {
    TxRow row(
      String id,
      String date, {
      double? amount = 9.99,
      String currency = 'EUR',
      String? country = 'DE',
      String store = 'app_store',
      TxType type = TxType.renewal,
    }) {
      final t = DateTime.parse('${date}T10:00:00Z');
      return TxRow(
        publicId: publicTxId(store, id),
        transactionId: id,
        customerRef: 'customer_x',
        product: 'monthly',
        purchasedAt: t,
        store: store,
        type: type,
        country: country,
        amount: amount,
        currency: currency,
        amountReport: currency == 'EUR' ? amount : null,
        reportCurrency: 'EUR',
        status: TxStatus.paid,
        subscriptionId: 's',
        expirationAt: null,
        effectiveExpirationAt: null,
        gross: amount,
        tax: null,
        commission: null,
        proceeds: null,
        subscription: const {},
        event: null,
        updatedAt: t,
      );
    }

    test('Summen über alle gefilterten Zeilen, Fremdwährung separat', () async {
      final dao = TxDao(db, 'proj');
      await dao.upsertAll([
        for (var i = 0; i < 30; i++) row('de$i', '2026-08-0${1 + i % 3}'),
        row('us1', '2026-08-01', currency: 'USD', country: 'US'),
        row('jp1', '2026-08-02', amount: 1200, currency: 'JPY', country: 'JP', store: 'play_store'),
      ]);
      final de = await dao.total(const TxFilter(country: 'DE'));
      expect(de.count, 30);
      expect(de.reportSum, closeTo(299.7, 1e-6));
      expect(await dao.page(const TxFilter(country: 'DE'), limit: 10), hasLength(10));
      final all = await dao.total(const TxFilter());
      expect(all.otherCurrencies, {'USD': 9.99, 'JPY': 1200});
      final groups = await dao.dayGroups(const TxFilter());
      expect(groups.first.date, '2026-08-03');
      expect(groups.firstWhere((g) => g.date == '2026-08-01').aggregate.otherCurrencies, {'USD': 9.99});
      expect((await dao.total(const TxFilter(start: '2026-08-02', end: '2026-08-02'))).count, 11);
      expect((await dao.total(const TxFilter(store: 'play_store'))).count, 1);
      expect((await dao.total(const TxFilter(query: 'jp1'))).count, 1);
      final f = await dao.facets();
      expect(f.countries, ['DE', 'JP', 'US']);
      expect(f.stores, ['app_store', 'play_store']);
    });

    test('nur Fremdwährung: Berichtswährungssumme ist unbekannt, nicht 0', () async {
      final dao = TxDao(db, 'proj');
      await dao.upsertAll([row('us1', '2026-08-01', currency: 'USD')]);
      expect((await dao.total(const TxFilter())).reportSum, isNull);
    });
  });
}
