import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';

/// Simuliertes Projekt mit [customers] Kunden auf Seiten zu je 2. Zahlende
/// Kunden ([payers]) haben ein Abo mit einer Transaktion, alle anderen keins.
class FakeProject {
  FakeProject(this.customers, {Set<int>? payers, Set<int>? oneTime})
    : payers = payers ?? {for (var i = 0; i < customers; i++) i},
      oneTime = oneTime ?? {};
  final int customers;
  final Set<int> payers;

  /// Kunden mit einem Einmalkauf (z. B. „Werbung entfernen“).
  final Set<int> oneTime;
  final lastSeen = <int, DateTime>{};
  int failAfterCustomerCalls = -1;
  int customerCalls = 0;
  int listCalls = 0;
  final checked = <String>[];

  FakeReply? handle(RequestOptions o) {
    final p = o.uri.path;
    if (p.endsWith('/projects/proj/customers')) {
      listCalls++;
      final after = int.tryParse(o.uri.queryParameters['after'] ?? '0') ?? 0;
      final items = [
        for (var i = after; i < (after + 2).clamp(0, customers); i++)
          {
            'id': 'c$i',
            'first_seen_at': DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
            'last_seen_at': (lastSeen[i] ?? DateTime.utc(2026, 1, 2)).millisecondsSinceEpoch,
          },
      ];
      final next = after + 2 < customers ? '/v2/projects/proj/customers?limit=100&after=${after + 2}' : null;
      return FakeReply(200, {'items': items, 'next_page': next});
    }
    final sub = RegExp(r'/customers/c(\d+)/subscriptions').firstMatch(p);
    if (sub != null) {
      customerCalls++;
      if (failAfterCustomerCalls >= 0 && customerCalls > failAfterCustomerCalls) return const FakeReply(503);
      final i = int.parse(sub.group(1)!);
      checked.add('c$i');
      return FakeReply(200, {
        'items': [
          if (payers.contains(i))
            {'id': 'sub-c$i', 'store': 'app_store', 'environment': 'production', 'ownership': 'purchased'},
        ],
      });
    }
    final purchases = RegExp(r'/customers/c(\d+)/purchases').firstMatch(p);
    if (purchases != null) {
      final i = int.parse(purchases.group(1)!);
      return FakeReply(200, {
        'items': [
          if (oneTime.contains(i))
            {
              'id': 'purch-c$i',
              'product_id': 'prod1',
              'purchased_at': DateTime.utc(2026, 8, 3).add(Duration(hours: i)).millisecondsSinceEpoch,
              'revenue_in_usd': {'currency': 'USD', 'gross': 5.49},
              'status': 'owned',
              'environment': 'production',
              'store': 'play_store',
              'store_purchase_identifier': 'GPA.c$i',
              'ownership': 'purchased',
            },
        ],
      });
    }
    if (p.contains('/events')) return const FakeReply(200, {'items': <Object>[]});
    final tx = RegExp(r'/subscriptions/sub-c(\d+)/transactions').firstMatch(p);
    if (tx != null) {
      final i = int.parse(tx.group(1)!);
      return FakeReply(200, {
        'items': [
          {
            'id': 'tx-c$i',
            // Jüngere Kunden-Nummer = jüngerer Kauf.
            'purchased_at': DateTime.utc(2026, 8, 1).add(Duration(hours: i)).millisecondsSinceEpoch,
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

  TxSync sync({String owner = 'a', int maxRetries = 3, int concurrency = 4}) => TxSync(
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
    concurrency: concurrency,
  );

  Future<int> rowCount() async => (await TxDao(db, 'proj').page(const TxFilter(), limit: 1000)).length;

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
    expect((await b.run()).outcome, TxSyncOutcome.locked);
    expect(http.requests, isEmpty);
    clock.advance(const Duration(minutes: 3));
    expect(await b.tryLock(), isTrue);
  });

  test('Erster Lauf: Vervollständigung prüft alle Kunden, merkt sich nur die Zahler', () async {
    project = FakeProject(6, payers: {1, 4});
    http.handler = project.handle;
    final progress = <TxSyncProgress>[];
    final r = await sync().run(onProgress: progress.add);
    expect(r.outcome, TxSyncOutcome.completed);
    expect(r.newTransactions, 2);
    expect(project.customerCalls, 6);
    expect((await sync().knownPayers()).keys, unorderedEquals(['c1', 'c4']));
    final cov = await sync().coverage();
    expect(cov.complete, isTrue);
    expect(cov.lastComplete, isNotNull);
    expect(cov.lastPayers, isNotNull);
    expect(cov.scanPending, isFalse);
    // Fortschritt kommt laufend, nicht erst am Ende.
    final scan = progress.where((p) => p.phase == TxSyncPhase.scan).toList();
    expect(scan.length, greaterThan(3));
    expect(scan.last.done, 6);
    expect(scan.last.listingComplete, isTrue);
  });

  test('Abbruch durch Serverfehler: Checkpoint, gefundene Zeilen lesbar, Fortsetzen nur mit offenen Kunden', () async {
    project.failAfterCustomerCalls = 3;
    final first = await sync(maxRetries: 0, concurrency: 1).run();
    expect(first.outcome, TxSyncOutcome.failed);
    expect(first.error?.kind, ErrorKind.server);
    var cov = await sync().coverage();
    expect(cov.complete, isFalse);
    expect(cov.scanPending, isTrue);
    expect(cov.scanChecked, 3);
    expect(await rowCount(), 3);
    // Der Checkpoint ist klein: Cursor und offene Kunden der aktuellen Seite.
    final cp = (await sync().savedCheckpoint())!;
    expect(cp.pending, hasLength(1));

    project.failAfterCustomerCalls = -1;
    final callsBefore = project.customerCalls;
    final second = await sync().run(payers: false);
    expect(second.outcome, TxSyncOutcome.completed);
    // Nur die drei fehlenden Kunden (der fehlgeschlagene eingeschlossen) wurden abgefragt.
    expect(project.customerCalls - callsBefore, 3);
    cov = await sync().coverage();
    expect(cov.complete, isTrue);
    expect(cov.scanPending, isFalse);
    expect(await rowCount(), 6);
  });

  test('Frist: Lauf endet am nächsten Checkpoint mit „partial“ und wird später fortgesetzt', () async {
    project = FakeProject(6, payers: {});
    http.handler = project.handle;
    final r = await sync(concurrency: 1).run(deadline: clock.now().subtract(const Duration(seconds: 1)));
    expect(r.outcome, TxSyncOutcome.partial);
    expect(await sync().isLocked(), isFalse);
    expect((await sync().coverage()).scanPending, isTrue);
    expect((await sync().run()).outcome, TxSyncOutcome.completed);
    expect(project.customerCalls, 6);
  });

  test('Abbrechen speichert Checkpoint und gibt den Lock frei', () async {
    final cancel = CancelToken()..cancel();
    final r = await sync().run(payers: false, cancel: cancel);
    expect(r.outcome, TxSyncOutcome.cancelled);
    expect(await sync().savedCheckpoint(), isNotNull);
    expect(await sync().isLocked(), isFalse);
  });

  test('Zahler-Phase: nur bekannte Zahler, neueste zuerst, ohne Kundenliste', () async {
    project = FakeProject(8, payers: {1, 3, 6});
    http.handler = project.handle;
    await sync().run();
    project.checked.clear();
    project.listCalls = 0;
    project.customerCalls = 0;

    final progress = <TxSyncProgress>[];
    final r = await sync(concurrency: 1).run(onProgress: progress.add);
    expect(r.outcome, TxSyncOutcome.completed);
    expect(project.checked, ['c6', 'c3', 'c1']);
    // Vervollständigung erst nach dem Intervall wieder fällig.
    expect(project.listCalls, 0);
    expect(progress.map((p) => (p.phase, p.done, p.total)), [
      (TxSyncPhase.payers, 0, 3),
      (TxSyncPhase.payers, 1, 3),
      (TxSyncPhase.payers, 2, 3),
      (TxSyncPhase.payers, 3, 3),
    ]);
    expect(await rowCount(), 3); // dedupliziert
  });

  test('Zahler ohne Kauf seit über 400 Tagen werden in der Zahler-Phase übersprungen', () async {
    project = FakeProject(4, payers: {0, 2});
    http.handler = project.handle;
    await sync().run();
    clock.advance(const Duration(days: 500));
    project.checked.clear();
    await sync().run(scan: false);
    expect(project.checked, isEmpty);
  });

  test('Folgedurchlauf ist inkrementell: nur seit dem letzten Durchlauf aktive Kunden', () async {
    project = FakeProject(8, payers: {2});
    http.handler = project.handle;
    await sync().run();
    clock.advance(const Duration(hours: 2));
    // c5 war aktiv und hat inzwischen gekauft; c7 war aktiv, ohne Kauf.
    project.lastSeen[5] = clock.now();
    project.lastSeen[7] = clock.now();
    project.payers.add(5);
    project.checked.clear();

    final r = await sync().run();
    expect(r.outcome, TxSyncOutcome.completed);
    // Zahler-Phase: c2; Durchlauf: nur c5 und c7 (c2 schon erledigt).
    expect(project.checked, ['c2', 'c5', 'c7']);
    expect((await sync().knownPayers()).keys, unorderedEquals(['c2', 'c5']));

    // Nach 30 Tagen wieder ein vollständiger Durchlauf.
    clock.advance(const Duration(days: 31));
    project.checked.clear();
    await sync().run(scan: true, payers: false);
    expect(project.checked, hasLength(6)); // alle außer den Zahlern c2, c5
  });

  test('Neuer Käufer: erst nach dem Intervall gefunden, mit forceScan sofort', () async {
    project = FakeProject(8, payers: {2});
    http.handler = project.handle;
    await sync().run();
    clock.advance(const Duration(minutes: 10));
    // c5 kauft zum ersten Mal (bisher kein Zahler).
    project.payers.add(5);
    project.lastSeen[5] = clock.now();

    await sync().run();
    expect(await rowCount(), 1); // Zahler-Phase kennt c5 nicht, Durchlauf nicht fällig

    final r = await sync().run(payers: false, forceScan: true);
    expect(r.outcome, TxSyncOutcome.completed);
    expect(r.newTransactions, 1);
    expect((await sync().knownPayers()).keys, unorderedEquals(['c2', 'c5']));
  });

  test('forceScan mit angefangenem Durchlauf: zu Ende führen und neuen anhängen', () async {
    project = FakeProject(8, payers: {2});
    http.handler = project.handle;
    await sync().run();
    clock.advance(const Duration(hours: 2));
    // Folgedurchlauf prüft c1 und c6; er bricht nach c1 ab (Seite 1 liegt hinter ihm).
    project.lastSeen[1] = clock.now();
    project.lastSeen[6] = clock.now();
    project.failAfterCustomerCalls = project.customerCalls + 1;
    final first = await sync(maxRetries: 0, concurrency: 1).run(payers: false);
    expect(first.outcome, TxSyncOutcome.failed);
    expect((await sync().savedCheckpoint())?.listed, greaterThan(2));

    // Danach kauft c0 – auf der Seite, die der Durchlauf schon hinter sich hat.
    clock.advance(const Duration(minutes: 5));
    project.payers.add(0);
    project.lastSeen[0] = clock.now();
    project.failAfterCustomerCalls = -1;

    final r = await sync().run(payers: false, forceScan: true);
    expect(r.outcome, TxSyncOutcome.completed);
    expect((await sync().knownPayers()).keys, unorderedEquals(['c0', 'c2']));
    expect(await sync().savedCheckpoint(), isNull);
  });

  test('Ohne forceScan endet ein fortgesetzter Durchlauf ohne Anhang', () async {
    project = FakeProject(8, payers: {2});
    http.handler = project.handle;
    await sync().run();
    clock.advance(const Duration(hours: 2));
    project.lastSeen[1] = clock.now();
    project.lastSeen[6] = clock.now();
    project.failAfterCustomerCalls = project.customerCalls + 1;
    await sync(maxRetries: 0, concurrency: 1).run(payers: false);
    project.payers.add(0);
    project.lastSeen[0] = clock.now();
    project.failAfterCustomerCalls = -1;
    final listBefore = project.listCalls;

    await sync().run(payers: false);
    expect((await sync().knownPayers()).keys, ['c2']);
    // Nur die restlichen Seiten des angefangenen Durchlaufs.
    expect(project.listCalls - listBefore, lessThan(4));
  });

  test('Einmalkäufe: Kunde ohne Abo wird als Zahler gefunden und aktualisiert', () async {
    project = FakeProject(4, payers: {0}, oneTime: {0, 3});
    http.handler = project.handle;
    await sync().run();
    expect((await sync().knownPayers()).keys, unorderedEquals(['c0', 'c3']));
    final rows = await TxDao(db, 'proj').page(const TxFilter());
    final oneTime = rows.where((r) => r.type == TxType.nonRenewing).toList();
    expect(oneTime.map((r) => r.transactionId), unorderedEquals(['GPA.c0', 'GPA.c3']));
    expect(oneTime.first.currency, 'USD');
    expect(rows, hasLength(3)); // plus die Abo-Transaktion von c0

    // Zahler-Phase erfasst den reinen Einmalkäufer ebenfalls.
    project.checked.clear();
    await sync().run(scan: false);
    expect(project.checked, unorderedEquals(['c0', 'c3']));
  });

  test('Ältere Zahlerliste (nur IDs) wird weiter gelesen', () async {
    await db
        .into(db.rcSyncState)
        .insert(RcSyncStateCompanion.insert(project: 'proj', mode: 'payers', checkpointJson: const Value('["c1"]')));
    expect(await sync().knownPayers(), {'c1': 0});
    project.checked.clear();
    await sync().run(scan: false);
    expect(project.checked, ['c1']);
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
