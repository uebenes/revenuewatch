// Schema-Migration v1 → v2 ohne Datenverlust (redesign-v2 Task 4.1) und
// v3 → v4 mit Kundenbestand (customer-lifecycle-view Task 3.1).
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/data/database.dart';

import '../drift/app/generated/schema.dart';

/// Datenbank im Schema v1 (Stand vor redesign-v2) mit Beispieldaten.
NativeDatabase _v1() => NativeDatabase.memory(
  setup: (raw) {
    for (final stmt in File('test/fixtures/schema_v1.sql').readAsStringSync().split(';\n')) {
      final sql = stmt.trim().replaceAll(RegExp(r';$'), '');
      if (sql.isNotEmpty) raw.execute(sql);
    }
    raw.execute("INSERT INTO settings VALUES ('nav_state', '{\"area\":\"transactions\"}')");
    raw.execute("INSERT INTO rc_chart_points VALUES ('p', 'revenue', 'day', 'EUR', '2026-12-01', 12.5, 0, 1000)");
    raw.execute("INSERT INTO rc_chart_points VALUES ('p', 'revenue', 'day', 'EUR', '2026-12-02', NULL, 0, 1000)");
    raw.execute(
      "INSERT INTO rc_chart_fetches VALUES ('p', 'revenue', 'day', 'EUR', '2026-12-01', '2026-12-02', 1, 1000)",
    );
    raw.execute("INSERT INTO rc_overview VALUES ('p', 'EUR', 100, 5, 7, 1, 300, 1000)");
    raw.execute(
      'INSERT INTO rc_transactions (project, store, transaction_id, public_id, customer_ref, purchased_at, date, type, '
      "amount_report, report_currency, status, updated_at) VALUES ('p', 'app_store', 't1', 'h1', 'c1', "
      "'2026-12-01T10:00:00Z', '2026-12-01', 'renewal', 4.99, 'EUR', 'paid', '2026-12-01T10:00:00Z')",
    );
    raw.execute(
      "INSERT INTO rc_sync_state (project, mode, coverage_complete, progress_done) VALUES ('p', 'scan', 1, 42)",
    );
    raw.execute(
      "INSERT INTO admob_daily VALUES ('pub', 'a1', 'ANDROID', '2026-12-01', 1000000, 'EUR', 10, 20, 15, 1, 0, 1000)",
    );
    raw.execute("INSERT INTO admob_apps VALUES ('pub', 'a1', 'App', 'ANDROID', 1, 1)");
    raw.execute('PRAGMA user_version = 1');
  },
);

void main() {
  test('v1 → v2: alle Daten bleiben, Filterspalte mit Default, neue Tabellen leer', () async {
    final db = AppDatabase(_v1());
    addTearDown(db.close);

    expect(await db.getSetting('nav_state'), '{"area":"transactions"}');

    final points = await (db.select(db.rcChartPoints)..orderBy([(t) => OrderingTerm(expression: t.date)])).get();
    expect(points, hasLength(2));
    expect(points.first.value, 12.5);
    expect(points.last.value, isNull); // unbekannt bleibt NULL, nicht 0
    expect(points.every((p) => p.filterKey == ''), isTrue);

    final fetches = await db.select(db.rcChartFetches).get();
    expect(fetches.single.excluded, 1);
    expect(fetches.single.filterKey, '');

    expect((await db.select(db.rcOverview).get()).single.mrr, 100);
    expect((await db.select(db.rcTransactions).get()).single.amountReport, 4.99);
    final sync = (await db.select(db.rcSyncState).get()).single;
    expect(sync.coverageComplete, isTrue);
    expect(sync.progressDone, 42);
    expect((await db.select(db.admobDaily).get()).single.earningsMicros, 1000000);
    expect((await db.select(db.admobApps).get()).single.name, 'App');

    expect(await db.select(db.rcToday).get(), isEmpty);
    expect(await db.select(db.rcChartOptions).get(), isEmpty);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), db.schemaVersion);
  });

  test('v2: gefilterte und ungefilterte Punkte desselben Tages koexistieren', () async {
    final db = AppDatabase(_v1());
    addTearDown(db.close);
    await db
        .into(db.rcChartPoints)
        .insert(
          RcChartPointsCompanion.insert(
            project: 'p',
            chart: 'revenue',
            resolution: 'day',
            currency: 'EUR',
            date: '2026-12-01',
            value: const Value(3),
            fetchedAt: 2000,
            filterKey: const Value('[{"name":"store","values":["app_store"]}]'),
          ),
        );
    final all = await (db.select(db.rcChartPoints)..where((t) => t.date.equals('2026-12-01'))).get();
    expect(all.map((p) => (p.filterKey, p.value)).toSet(), {
      ('', 12.5),
      ('[{"name":"store","values":["app_store"]}]', 3.0),
    });
  });

  test('Neuinstallation: Schema v2 direkt', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.rcToday)
        .insert(
          RcTodayCompanion.insert(
            project: 'p',
            currency: 'EUR',
            date: '2026-12-09',
            value: const Value(1.5),
            fetchedAt: 1,
          ),
        );
    expect((await db.select(db.rcToday).get()).single.value, 1.5);
  });

  group('v3 → v4 (Kundenbestand)', () {
    late SchemaVerifier verifier;
    setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

    test('Schema entspricht dem Dump', () async {
      final schema = await verifier.schemaAt(3);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 7);
    });

    test('Index bleibt erhalten, Zahler sind zur Prüfung fällig, Bestand leer', () async {
      final schema = await verifier.schemaAt(3);
      for (final sql in [
        'INSERT INTO rc_transactions (project, store, transaction_id, public_id, customer_ref, product, purchased_at, '
            "date, type, amount_report, report_currency, status, subscription_id, updated_at) VALUES ('p', 'app_store', "
            "'t1', 'h1', 'c1', 'premium', '2026-12-01T10:00:00Z', '2026-12-01', 'RENEWAL', 4.99, 'EUR', 'paid', 's1', "
            "'2026-12-01T10:00:00Z')",
        'INSERT INTO rc_payers (project, customer_id, last_purchase_at, status, checked_at, is_payer) '
            "VALUES ('p', 'a', 1700000000000, 'active', 1765000000000, 1)",
        'INSERT INTO rc_payers (project, customer_id, last_purchase_at, status, checked_at, is_payer) '
            "VALUES ('p', 'b', 0, 'expired', 1765000000000, 0)",
      ]) {
        schema.rawDatabase.execute(sql);
      }
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      final tx = (await db.select(db.rcTransactions).get()).single;
      expect(tx.amountReport, 4.99);
      expect(tx.customerRef, 'c1');
      final payers = await db.select(db.rcPayers).get();
      expect(payers, hasLength(2));
      expect(payers.every((p) => p.checkedAt == null), isTrue);
      expect(payers.firstWhere((p) => p.customerId == 'a').lastPurchaseAt, 1700000000000);
      expect(await db.select(db.rcCustomers).get(), isEmpty);
      expect(await db.select(db.rcSubscriptions).get(), isEmpty);
      expect(await db.select(db.rcLifecycleEvents).get(), isEmpty);
      final indexes = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'index'").get();
      expect(
        indexes.map((r) => r.read<String>('name')),
        containsAll(['rc_transactions_customer', 'rc_customers_state', 'rc_subscriptions_customer']),
      );
    });

    test('v1 → v4 direkt', () async {
      final schema = await verifier.schemaAt(1);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 7);
    });
  });

  group('v4 → v5 (mehrere Projekte)', () {
    late SchemaVerifier verifier;
    setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

    test('Schema entspricht dem Dump', () async {
      final schema = await verifier.schemaAt(4);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 7);
    });

    test('Bestehende RevenueCat-Tabellen bleiben unverändert, Projektliste ist leer', () async {
      final schema = await verifier.schemaAt(4);
      List<String> rcTables() => [
        for (final r in schema.rawDatabase.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name LIKE 'rc_%' "
          "AND name NOT IN ('rc_projects', 'rc_payer_details', 'rc_customer_usage') ORDER BY name",
        ))
          r['name'] as String,
      ];
      final tables = rcTables();
      for (final t in tables) {
        final needed = schema.rawDatabase
            .select("PRAGMA table_info('$t')")
            .where((c) => (c['pk'] as int) > 0 || (c['notnull'] == 1 && c['dflt_value'] == null));
        schema.rawDatabase.execute(
          'INSERT INTO $t (${needed.map((c) => c['name']).join(', ')}) '
          'VALUES (${needed.map((c) => c['type'] == 'TEXT' ? "'x'" : '1').join(', ')})',
        );
      }
      List<Object> content() => [
        for (final t in tables) [for (final r in schema.rawDatabase.select('SELECT * FROM $t')) r.toString()],
        for (final r in schema.rawDatabase.select(
          "SELECT sql FROM sqlite_master WHERE name LIKE 'rc_%' AND name NOT LIKE 'rc_projects%' AND name NOT IN ('rc_payer_details', 'rc_customer_usage') ORDER BY name",
        ))
          '${r['sql']}',
      ];
      final before = content();
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      expect(await db.select(db.rcProjects).get(), isEmpty);
      expect(tables, isNotEmpty);
      expect(rcTables(), tables);
      expect(content(), before);
    });
  });

  test('v5 → v6: Zahler bleiben, ihre Details gelten als noch nicht geladen', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(5);
    schema.rawDatabase.execute(
      'INSERT INTO rc_payers (project, customer_id, last_purchase_at, status, checked_at, is_payer) '
      "VALUES ('p', 'a', 1700000000000, 'active', 1765000000000, 1)",
    );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    final p = (await db.select(db.rcPayers).get()).single;
    expect((p.customerId, p.lastPurchaseAt, p.status, p.checkedAt), ('a', 1700000000000, 'active', 1765000000000));
    expect(await db.select(db.rcPayerDetails).get(), isEmpty);

    final empty = await verifier.schemaAt(5);
    final db2 = AppDatabase(empty.newConnection());
    addTearDown(db2.close);
    await verifier.migrateAndValidate(db2, 7);
  });

  test('v6 → v7: Kundenbestand bleibt, Nutzungsdaten sind leer', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(6);
    schema.rawDatabase
      ..execute(
        'INSERT INTO rc_customers (project, app_user_id, customer_ref, state, active_days, revenue_report, checked_at) '
        "VALUES ('p', 'a', 'ref', 'active', 42, 9.99, 1765000000000)",
      )
      ..execute(
        'INSERT INTO rc_subscriptions (project, id, app_user_id, product_id, store, status, starts_at, snapshot_at) '
        "VALUES ('p', 's', 'a', 'premium', 'app_store', 'active', 1700000000000, 1765000000000)",
      );
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    final c = (await db.select(db.rcCustomers).get()).single;
    expect((c.appUserId, c.state, c.activeDays, c.revenueReport), ('a', 'active', 42, 9.99));
    expect((await db.select(db.rcSubscriptions).get()).single.id, 's');
    expect(await db.select(db.rcCustomerUsage).get(), isEmpty);

    final empty = await verifier.schemaAt(6);
    final db2 = AppDatabase(empty.newConnection());
    addTearDown(db2.close);
    await verifier.migrateAndValidate(db2, 7);
  });
}
