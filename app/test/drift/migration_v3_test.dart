// Schema-Migration v2 → v3 ohne Datenverlust (audience-based-payer-sync 3.1).
import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';

import 'app/generated/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('v2 → v3: Schema entspricht dem Dump', () async {
    final schema = await verifier.schemaAt(2);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
  });

  Future<AppDatabase> v2With(List<String> statements) async {
    final schema = await verifier.schemaAt(2);
    statements.forEach(schema.rawDatabase.execute);
    return AppDatabase(schema.newConnection());
  }

  test('v2 → v3: Zahler-JSON wird übernommen, übrige Daten bleiben', () async {
    final db = await v2With([
      "INSERT INTO settings VALUES ('nav_state', 'x')",
      'INSERT INTO rc_transactions (project, store, transaction_id, public_id, customer_ref, product, purchased_at, '
          "date, type, amount_report, report_currency, status, subscription_id, updated_at) VALUES ('p', 'app_store', "
          "'t1', 'h1', 'c1', '', '2026-12-01T10:00:00Z', '2026-12-01', 'renewal', 4.99, 'EUR', 'paid', '', "
          "'2026-12-01T10:00:00Z')",
      'INSERT INTO rc_sync_state (project, mode, checkpoint_json, progress_done, progress_total, '
          "coverage_complete) VALUES ('p', 'payers', '{\"a\":1700000000000,\"b\":0}', 0, 0, 0)",
      'INSERT INTO rc_sync_state (project, mode, checkpoint_json, progress_done, progress_total, '
          "coverage_complete) VALUES ('q', 'payers', '[\"x\"]', 0, 0, 0)",
      'INSERT INTO rc_sync_state (project, mode, checkpoint_json, progress_done, progress_total, '
          "coverage_complete, last_ok) VALUES ('p', 'full', '{\"v\":2}', 5, 9, 1, 123)",
    ]);
    addTearDown(db.close);

    final payers = await db.select(db.rcPayers).get();
    expect({for (final p in payers) '${p.project}/${p.customerId}': p.lastPurchaseAt}, {
      'p/a': 1700000000000,
      'p/b': 0,
      'q/x': 0,
    });
    expect(payers.every((p) => p.status == null && p.checkedAt == null), isTrue);

    final sync = await db.select(db.rcSyncState).get();
    expect(sync.map((r) => r.mode), ['full']);
    expect(sync.single.coverageComplete, isTrue);
    expect(sync.single.lastOk, 123);
    expect(sync.single.checkpointJson, '{"v":2}');
    expect((await db.select(db.rcTransactions).get()).single.amountReport, 4.99);
    expect(await db.getSetting('nav_state'), 'x');
    expect(await db.select(db.rcAudienceState).get(), isEmpty);
  });

  test('v1 → v3 direkt', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
  });

  test('neue Tabellen beschreibbar und beim Trennen gelöscht', () async {
    final schema = await verifier.schemaAt(3);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await db
        .into(db.rcPayers)
        .insert(
          RcPayersCompanion.insert(
            project: 'p',
            customerId: 'a',
            status: const Value('active'),
            totalSpent: const Value(9.97),
            currency: const Value('EUR'),
            checkedAt: const Value(5),
          ),
        );
    await db
        .into(db.rcAudienceState)
        .insert(RcAudienceStateCompanion.insert(project: 'p', checkedAt: 1, result: 'forbidden'));
    await db.clearRevenueCat();
    expect(await db.select(db.rcPayers).get(), isEmpty);
    expect(await db.select(db.rcAudienceState).get(), isEmpty);
  });
}
