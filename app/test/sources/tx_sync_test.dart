import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:drift/drift.dart' show Value;
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_rc_project.dart';

void main() {
  late AppDatabase db;
  late FakeAdapter http;
  late FakeClock clock;
  late FakeProject project;

  TxSync sync({
    String owner = 'a',
    int maxRetries = 3,
    int concurrency = 4,
    String currency = 'EUR',
    RateLimiter? usage,
  }) => TxSync(
    db: db,
    client: RevenueCatClient(
      apiKey: 'sk_x1234567890',
      projectId: 'proj',
      dio: fakeDio(http),
      clock: clock,
      maxRetries: maxRetries,
      chartLimiter: RateLimiter(clock: clock),
      audienceLimiter: RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: clock),
      customerUsage: usage,
    ),
    project: 'proj',
    reportCurrency: currency,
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
    final r = await sync(
      concurrency: 1,
    ).run(payers: false, deadline: clock.now().subtract(const Duration(seconds: 1)));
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
    expect((await sync().coverage()).scanPending, isTrue);
    expect(await sync().isLocked(), isFalse);
  });

  test('Zahler-Phase: nur bekannte Zahler, neueste zuerst, ohne Kundenliste', () async {
    project = FakeProject(8, payers: {1, 3, 6});
    http.handler = project.handle;
    await sync().run();
    clock.advance(const Duration(minutes: 1));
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
      (TxSyncPhase.today, 0, 0),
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
    // Laufende Perioden: Sonst wären die Abos fällig und kämen im Schritt „Heute“ dran.
    for (final i in project.payers) {
      project.periodEnd[i] = DateTime.utc(2030);
    }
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
    clock.advance(const Duration(minutes: 1));
    await sync().run(scan: false);
    expect(project.checked, unorderedEquals(['c0', 'c3']));
  });

  group('Details nur bei Änderungen', () {
    /// Kunden, für die Events geladen wurden.
    late List<String> detailed;

    setUp(() async {
      project = FakeProject(6);
      for (final i in project.payers) {
        project.periodEnd[i] = DateTime.utc(2030);
      }
      detailed = [];
      http.handler = (o) {
        if (RegExp(r'/customers/(c\d+)/events').firstMatch(o.uri.path) case final m?) detailed.add(m.group(1)!);
        return project.handle(o);
      };
      await sync().run();
      expect(detailed, hasLength(6));
    });

    /// Eine Zahler-Aktualisierung nach [after]; liefert die Kunden mit neu
    /// geladenen Details.
    Future<Set<String>> refresh(Duration after, {String currency = 'EUR'}) async {
      clock.advance(after);
      detailed.clear();
      project.checked.clear();
      final r = await sync(currency: currency).run(scan: false);
      expect(r.outcome, TxSyncOutcome.completed);
      expect(project.checked, hasLength(6), reason: 'Abos und Käufe werden immer abgefragt');
      return detailed.toSet();
    }

    test('Unveränderte Zahler: nach der zweiten Prüfung nur noch Abos und Käufe', () async {
      expect(await refresh(const Duration(minutes: 20)), hasLength(6), reason: 'Stand noch zu frisch');
      expect(await refresh(const Duration(hours: 1)), hasLength(6), reason: 'zweite Prüfung nach einer Stunde');
      http.requests.clear();
      expect(await refresh(const Duration(hours: 1)), isEmpty);
      expect(http.requests, hasLength(12));
      expect(await rowCount(), 6);
    });

    test('Verlängerung und Erstattung laden die Details, danach einmal erneut', () async {
      await refresh(const Duration(hours: 2));
      expect(await refresh(const Duration(hours: 1)), isEmpty);

      project.renewedAt[2] = DateTime.utc(2026, 8, 15, 14);
      project.refunded.add(4);
      expect(await refresh(const Duration(hours: 1)), {'c2', 'c4'});
      expect(await rowCount(), 7);
      expect(await refresh(const Duration(hours: 1)), {'c2', 'c4'});
      expect(await refresh(const Duration(hours: 1)), isEmpty);
    });

    test('Spätestens nach sieben Tagen und bei neuer Berichtswährung werden alle Details geladen', () async {
      await refresh(const Duration(hours: 2));
      expect(await refresh(const Duration(days: 6)), isEmpty);
      expect(await refresh(const Duration(days: 1)), hasLength(6));
      expect(await refresh(const Duration(hours: 1), currency: 'USD'), hasLength(6));
    });

    test('Kundenbestand bleibt aktuell: aktive Tage wachsen, Prüfzeitpunkt wandert', () async {
      await refresh(const Duration(hours: 2));
      final dao = CustomersDao(db, 'proj', reportCurrency: 'EUR');
      final before = (await dao.detail('c1'))!;
      expect(await refresh(const Duration(days: 3)), isEmpty);
      final after = (await dao.detail('c1'))!;
      expect(after.row.activeDays, before.row.activeDays + 3);
      expect(after.subscriptions.single.productId, before.subscriptions.single.productId);
      expect(after.revenue.report, before.revenue.report);
      final row = await (db.select(db.rcPayers)..where((t) => t.customerId.equals('c1'))).getSingle();
      expect(row.checkedAt, clock.now().millisecondsSinceEpoch);
    });
  });

  group('Gleichzeitige Blöcke in der Zahler-Phase', () {
    /// Größte Zahl gleichzeitig abgefragter Kunden bei [used] schon
    /// verbrauchten Anfragen in dieser Minute.
    Future<int> widest(int used) async {
      project = FakeProject(40);
      for (final i in project.payers) {
        project.periodEnd[i] = DateTime.utc(2030);
      }
      http.handler = project.handle;
      await sync().run();
      clock.advance(const Duration(hours: 2));
      final usage = RateLimiter(maxPerWindow: RevenueCatClient.customerRequestsPerMinute, clock: clock);
      for (var i = 0; i < used; i++) {
        usage.book();
      }
      var open = 0;
      var max = 0;
      http.handler = (o) {
        if (o.uri.path.endsWith('/subscriptions')) {
          open++;
          if (open > max) max = open;
        }
        if (o.uri.path.endsWith('/events')) open--;
        return project.handle(o);
      };
      project.checked.clear();
      expect((await sync(usage: usage).run(scan: false)).outcome, TxSyncOutcome.completed);
      expect(project.checked.toSet(), hasLength(40));
      expect(project.checked, hasLength(40), reason: 'kein Kunde doppelt');
      return max;
    }

    test('Kontingent frei: mehrere Blöcke gleichzeitig', () async => expect(await widest(0), greaterThan(4)));
    test('Kontingent verbraucht: ein Block nach dem anderen', () async => expect(await widest(480), 4));

    test('Fehler in einem Block beendet den Lauf, fertige Blöcke bleiben gespeichert', () async {
      project = FakeProject(40);
      http.handler = project.handle;
      await sync().run();
      clock.advance(const Duration(hours: 2));
      project
        ..customerCalls = 0
        ..failAfterCustomerCalls = 20;
      final r = await sync(maxRetries: 0).run(scan: false);
      expect((r.outcome, r.error?.kind), (TxSyncOutcome.failed, ErrorKind.server));
      final now = clock.now().millisecondsSinceEpoch;
      final done = (await db.select(db.rcPayers).get()).where((p) => p.checkedAt == now);
      expect(done.length, inInclusiveRange(4, 20));
      expect(await sync().isLocked(), isFalse);
    });
  });

  group('Heute zuerst, ohne Audience-Abfrage (lokal fällige Abos)', () {
    test('Heutige Verlängerung vor den übrigen Zahlern, jeder Kunde einmal', () async {
      project = FakeProject(8, payers: {1, 3, 6});
      http.handler = project.handle;
      // c1 hat den ältesten Kauf; seine Periode endet in 20 Stunden.
      project.periodEnd[1] = clock.now().add(const Duration(hours: 20));
      await sync().run();
      // Nächster Tag: verlängert, neue Periode.
      clock.advance(const Duration(hours: 21));
      project
        ..renewedAt[1] = clock.now().subtract(const Duration(hours: 1))
        ..periodEnd[1] = clock.now().add(const Duration(days: 30))
        ..checked.clear();
      final progress = <TxSyncProgress>[];
      final r = await sync(concurrency: 1).run(scan: false, onProgress: progress.add);
      expect(r.newTransactions, 1);
      expect(project.checked, ['c1', 'c6', 'c3']);
      expect(progress.map((p) => (p.phase, p.done, p.total)), [
        (TxSyncPhase.today, 0, 1),
        (TxSyncPhase.today, 0, 1),
        (TxSyncPhase.today, 1, 1),
        (TxSyncPhase.payers, 0, 2),
        (TxSyncPhase.payers, 1, 2),
        (TxSyncPhase.payers, 2, 2),
      ]);

      // Die neue Periode endet erst in 30 Tagen: kein Vorziehen mehr.
      clock.advance(const Duration(minutes: 20));
      project.checked.clear();
      await sync(concurrency: 1).run(scan: false);
      expect(project.checked, ['c1', 'c6', 'c3']); // jetzt mit dem neuesten Kauf
    });

    test('Fehlgeschlagene Prüfung: Kunde wird in der Zahler-Phase erneut versucht', () async {
      project = FakeProject(8, payers: {1, 3});
      http.handler = project.handle;
      project.periodEnd[1] = clock.now().add(const Duration(hours: 5));
      await sync().run();
      clock.advance(const Duration(hours: 1));
      project
        ..brokenCustomers.add(1)
        ..checked.clear();
      final r = await sync(concurrency: 1).run(scan: false);
      expect(r.outcome, TxSyncOutcome.completed);
      expect(project.checked, ['c1', 'c3', 'c1']);
    });

    test('Unterbrechung: „Letzte Aktualisierung“ bleibt, der nächste Lauf prüft heute erneut', () async {
      project = FakeProject(8, payers: {1, 3, 6});
      http.handler = project.handle;
      project.periodEnd[1] = clock.now().add(const Duration(hours: 5));
      await sync().run();
      final before = (await sync().coverage()).lastPayers;
      clock.advance(const Duration(hours: 1));
      project.checked.clear();
      final cancel = CancelToken();
      final r = await sync(concurrency: 1).run(
        cancel: cancel,
        onProgress: (p) {
          if (p.phase == TxSyncPhase.today && p.done == 1) cancel.cancel();
        },
      );
      expect(r.outcome, TxSyncOutcome.cancelled);
      expect(project.checked, ['c1']);
      expect((await sync().coverage()).lastPayers, before);
      expect(await sync().isLocked(), isFalse);

      clock.advance(const Duration(minutes: 5));
      project.checked.clear();
      expect((await sync(concurrency: 1).run()).outcome, TxSyncOutcome.completed);
      expect(project.checked, ['c1', 'c6', 'c3']);
      expect((await sync().coverage()).lastPayers, isNot(before));
    });
  });

  group('Kundenbestand (customer-lifecycle-view)', () {
    CustomersDao customers() => CustomersDao(db, 'proj', reportCurrency: 'EUR');
    Map<String, Object?> rcSub(String id, {String env = 'production', String status = 'active', int startDay = 1}) => {
      'id': id,
      'store': 'app_store',
      'environment': env,
      'ownership': 'purchased',
      'product_id': 'prod-monthly',
      'status': status,
      'auto_renewal_status': status == 'active' ? 'will_renew' : 'will_not_renew',
      'gives_access': status == 'active',
      'starts_at': DateTime.utc(2026, 1, startDay).millisecondsSinceEpoch,
      'current_period_ends_at': DateTime.utc(2027, 1, startDay).millisecondsSinceEpoch,
      'ends_at': DateTime.utc(2027, 1, startDay).millisecondsSinceEpoch,
    };

    test('jeder Zahler bekommt einen Kundeneintrag mit Store-Produktkennung', () async {
      project = FakeProject(4, payers: {0, 2}, oneTime: {3});
      http.handler = project.handle;
      await sync().run();
      final rows = await db.select(db.rcCustomers).get();
      expect({for (final r in rows) r.appUserId: r.state}, {'c0': 'active', 'c2': 'active', 'c3': 'oneTime'});
      final c0 = rows.firstWhere((r) => r.appUserId == 'c0');
      expect(c0.product, 'premium_monthly');
      expect(c0.customerRef, customerRef('c0'));
      expect(c0.revenueReport, closeTo(9.99, 1e-9));
      expect((await db.select(db.rcSubscriptions).get()).map((s) => s.id), unorderedEquals(['sub-c0', 'sub-c2']));
    });

    test('Nutzungsdaten ruft der Sync nicht ab, gespeicherte bleiben', () async {
      project = FakeProject(3, payers: {0, 2});
      http.handler = project.handle;
      await sync().run();
      await customers().saveUsage('c0', const CustomerUsage(appVersion: '1.0'), fetchedAt: clock.now());
      clock.advance(const Duration(hours: 2));
      await sync().run();
      expect(http.requests.where((r) => RegExp(r'/customers/[^/]+$').hasMatch(r.uri.path)), isEmpty);
      expect((await customers().detail('c0'))!.usage!.appVersion, '1.0');
    });

    test('Abo nach Prüfung entfernt', () async {
      project = FakeProject(2, payers: {1});
      project.subscriptionsFor[1] = [rcSub('sub-c1', status: 'expired'), rcSub('sub-c1-b', startDay: 20)];
      project.eventsFor[1] = [
        {
          'type': 'PURCHASES_CANCELLATION',
          'occurred_at': DateTime.utc(2026, 1, 5).millisecondsSinceEpoch,
          'body': {'cancel_reason': 'UNSUBSCRIBE', 'environment': 'PRODUCTION', r'$email': 'x@example.com'},
        },
      ];
      http.handler = project.handle;
      await sync().run();
      expect((await db.select(db.rcSubscriptions).get()), hasLength(2));
      expect((await db.select(db.rcLifecycleEvents).get()).single.subscriptionId, 'sub-c1');
      project.subscriptionsFor[1] = [rcSub('sub-c1-b', startDay: 20)];
      project.eventsFor[1] = [];
      clock.advance(const Duration(minutes: 1));
      await sync().run(scan: false);
      expect((await db.select(db.rcSubscriptions).get()).map((s) => s.id), ['sub-c1-b']);
      expect(await db.select(db.rcLifecycleEvents).get(), isEmpty);
      expect((await customers().detail('c1'))!.state, CustomerState.active);
    });

    test('Sandbox-Abo: Kunde erscheint nicht in der Kundensicht', () async {
      project = FakeProject(2, payers: {0});
      project.subscriptionsFor[1] = [rcSub('sub-c1', env: 'sandbox')];
      http.handler = project.handle;
      await sync().run();
      expect((await db.select(db.rcCustomers).get()).map((r) => r.appUserId), ['c0']);
    });

    test('abgebrochener Batch: Index und Kundenbestand haben denselben Stand', () async {
      project = FakeProject(12)..failAfterCustomerCalls = 6;
      http.handler = project.handle;
      expect((await sync().run()).outcome, TxSyncOutcome.failed);
      final refs = {for (final t in await db.select(db.rcTransactions).get()) t.customerRef};
      final known = {for (final c in await db.select(db.rcCustomers).get()) c.customerRef};
      expect(refs, isNotEmpty);
      expect(known, refs);
    });

    test('Nachladen: Fortschritt 0 von 1.000, nach einem Teil-Lauf der Zwischenstand', () async {
      project = FakeProject(1000);
      http.handler = project.handle;
      await db.batch((b) {
        b.insertAll(db.rcPayers, [
          for (var i = 0; i < 1000; i++)
            RcPayersCompanion.insert(project: 'proj', customerId: 'c$i', lastPurchaseAt: const Value(0)),
        ]);
      });
      var b = await customers().backfill();
      expect((b.checked, b.total, b.loading), (0, 1000, true));
      project.failAfterCustomerCalls = 100;
      await sync().run(scan: false);
      b = await customers().backfill();
      expect(b.checked, (await db.select(db.rcCustomers).get()).length);
      expect(b.checked, inInclusiveRange(90, 100));
      expect(b.loading, isTrue);
      project.failAfterCustomerCalls = -1;
      await sync().run(scan: false);
      b = await customers().backfill();
      expect((b.checked, b.total, b.loading), (1000, 1000, false));
    });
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
