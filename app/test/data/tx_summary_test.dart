// Zusammensetzung eines Zeitraums und letzte Käufe (combined-overview „RevenueCat-Details im Sheet“).
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/rc_projects.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/repositories/demo_repositories.dart';
import 'package:revenuewatch/repositories/real_repositories.dart';
import 'package:revenuewatch/sources/demo/demo_generator.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  var n = 0;
  Future<void> tx(
    String project,
    TxType type, {
    String product = 'pro',
    double? eur = 10,
    String status = 'paid',
    String at = '2026-08-14T08:00:00.000Z',
    double? amount,
    String currency = 'EUR',
  }) => db
      .into(db.rcTransactions)
      .insert(
        RcTransactionsCompanion.insert(
          project: project,
          store: 'app_store',
          transactionId: 't${n++}',
          publicId: 'h$n',
          customerRef: 'c',
          product: Value(product),
          purchasedAt: at,
          date: at.substring(0, 10),
          type: txTypeCode(type),
          amount: Value(amount ?? eur),
          currency: Value(currency),
          amountReport: Value(eur),
          reportCurrency: const Value('EUR'),
          status: status,
          updatedAt: at,
        ),
      );

  RealTransactionsRepository repo(List<String> projects) => RealTransactionsRepository(
    db: db,
    projects: [for (final p in projects) IncludedProject(id: p, name: p)],
    syncFactory: (_) => throw UnimplementedError(),
  );
  const day = TxFilter(start: '2026-08-14', end: '2026-08-14');

  test('Käufe nach Art über mehrere Projekte; Erstattungen zählen nur als erstattet', () async {
    for (var i = 0; i < 3; i++) {
      await tx(i == 0 ? 'b' : 'a', TxType.initialPurchase);
    }
    for (var i = 0; i < 5; i++) {
      await tx('a', TxType.renewal);
    }
    await tx('b', TxType.nonRenewing);
    await tx('a', TxType.productChange);
    await tx('a', TxType.unknown);
    await tx('a', TxType.renewal, status: 'refunded');
    await tx('a', TxType.initialPurchase, eur: 0, status: 'unknown'); // Testphase
    await tx('c', TxType.renewal); // nicht einbezogen
    await tx('a', TxType.renewal, at: '2026-08-13T23:59:59.000Z');
    final s = await repo(['a', 'b']).summary(day, 'EUR');
    expect((s.newPurchases, s.renewals, s.oneTime, s.other, s.refunded), (3, 5, 1, 2, 1));
    final a = await repo(['a']).summary(day, 'EUR');
    expect((a.newPurchases, a.oneTime), (2, 0));
  });

  test('Top-5-Produkte: Umsatz in Berichtswährung, ohne Erstattungen und andere Währung', () async {
    for (final (i, p) in ['p1', 'p2', 'p3', 'p4', 'p5', 'p6'].indexed) {
      await tx('a', TxType.renewal, product: p, eur: 10.0 * (i + 1));
    }
    await tx('b', TxType.renewal, product: 'p1', eur: 100);
    await tx('a', TxType.renewal, product: 'p2', eur: 500, status: 'refunded');
    await tx('a', TxType.renewal, product: 'usd', eur: null, amount: 900, currency: 'USD');
    final s = await repo(['a', 'b']).summary(day, 'EUR');
    expect(s.products.map((p) => (p.product, p.revenue)), [
      ('p1', 110),
      ('p6', 60),
      ('p5', 50),
      ('p4', 40),
      ('p3', 30),
    ]);
    expect(s.renewals, 8); // USD-Kauf zählt als Kauf
    // Nach einem Wechsel der Berichtswährung passt kein gespeicherter Betrag.
    expect((await repo(['a', 'b']).summary(day, 'USD')).products, isEmpty);
  });

  test('Letzte Käufe eines Tages: neueste zuerst, nur bezahlte, höchstens fünf', () async {
    for (var h = 1; h <= 7; h++) {
      await tx(h.isEven ? 'a' : 'b', TxType.renewal, product: 'h$h', at: '2026-08-14T0$h:00:00.000Z');
    }
    await tx('a', TxType.renewal, product: 'refund', at: '2026-08-14T09:00:00.000Z', status: 'refunded');
    await tx('a', TxType.renewal, product: 'morgen', at: '2026-08-15T00:00:00.000Z');
    final rows = await repo(['a', 'b']).page(day.copyWith(status: () => TxStatus.paid), limit: 5);
    expect(rows.map((r) => r.product), ['h7', 'h6', 'h5', 'h4', 'h3']);
  });

  test('Leerer Zeitraum', () async {
    final s = await repo(['a']).summary(day, 'EUR');
    expect((s.newPurchases, s.refunded, s.products.length), (0, 0, 0));
  });

  test('Demo liefert dieselbe Zusammensetzung wie der Index mit denselben Zeilen', () async {
    final data = generateDemoData(appVersion: '1.0.0', now: DateTime.utc(2026, 8, 15, 9));
    final byProject = <String, List<TxRow>>{};
    for (final t in data.transactions) {
      (byProject[t.project] ??= []).add(t);
    }
    for (final e in byProject.entries) {
      await TxDao(db, e.key).upsertAll(e.value);
    }
    const all = TxFilter(start: '2026-05-01', end: '2026-08-15');
    final demo = await DemoTransactionsRepository(data).summary(all, 'EUR');
    final real = await TxDao.forProjects(db, byProject.keys.toList()).summary(all, 'EUR');
    expect(
      (demo.newPurchases, demo.renewals, demo.oneTime, demo.other, demo.refunded),
      (real.newPurchases, real.renewals, real.oneTime, real.other, real.refunded),
    );
    expect(demo.products.map((p) => p.product), real.products.map((p) => p.product));
    expect(demo.renewals, greaterThan(0));
  });
}
