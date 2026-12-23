// Übernahme einer Installation mit genau einem Projekt (multi-project-revenuecat 2.4).
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/rc_migration.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/background/background_sync.dart';
import 'package:revenuewatch/core/secret_store.dart';
import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';

import '../helpers/customer_fakes.dart';

/// Sicherer Speicher, dessen Aufrufe an einer Stelle scheitern.
class _FailingStore extends InMemorySecretStore {
  bool failRead = false;
  bool failWrite = false;
  bool failDelete = false;

  @override
  Future<String?> read(SecretKey key) => failRead ? Future.error(StateError('gesperrt')) : super.read(key);
  @override
  Future<void> write(SecretKey key, String value) =>
      failWrite ? Future.error(StateError('gesperrt')) : super.write(key, value);
  @override
  Future<void> delete(SecretKey key) => failDelete ? Future.error(StateError('gesperrt')) : super.delete(key);
}

void main() {
  late AppDatabase db;
  late _FailingStore secrets;
  const target = SecretKey.revenueCat('proj1');
  const legacy = SecretKey.legacyRevenueCatKey;
  final now = DateTime.utc(2026, 12, 22, 12);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    secrets = _FailingStore();
  });
  tearDown(() => db.close());

  Future<void> oldInstall({String status = 'connected', bool key = true}) async {
    await db.setSetting('rc_connection', '{"id":"proj1","name":"Eins","masked":"sk_…1111"}');
    await db.setSetting('rc_status', status);
    if (key) secrets.values[legacy] = 'sk_old';
  }

  Future<List<IncludedProject>> projects() async => (await SettingsStore(db).load()).rcProjects;

  test('Update einer bestehenden Installation: Projekt, Key und Daten übernommen', () async {
    await oldInstall();
    await db
        .into(db.rcOverview)
        .insert(RcOverviewCompanion.insert(project: 'proj1', currency: 'EUR', mrr: const Value(12), fetchedAt: 1));
    final dao = CustomersDao(db, 'proj1', reportCurrency: 'EUR');
    final tx = TxDao(db, 'proj1');
    await putCustomer(
      dao,
      tx,
      'k',
      subs: [customerSub('s', start: now, periodEnd: now.add(const Duration(days: 30)))],
      rows: [customerTx('k', 't', at: now)],
      now: now,
    );
    await migrateRcConnection(db, secrets);
    expect(await projects(), [const IncludedProject(id: 'proj1', name: 'Eins', maskedKey: 'sk_…1111')]);
    expect((await SettingsStore(db).load()).rcStatus, SourceStatus.connected);
    expect(secrets.values, {target: 'sk_old'});
    expect(await db.getSetting('rc_connection'), isNull);
    expect(await db.getSetting('rc_status'), isNull);
    expect(await db.getSetting(rcKeyMigrationSetting), isNull);
    expect(await tx.page(const TxFilter()), hasLength(1));
    expect(await dao.page(const CustomerFilter(), now: now), hasLength(1));
    expect((await db.select(db.rcOverview).get()).single.mrr, 12);

    // Wiederholung ändert nichts.
    await migrateRcConnection(db, secrets);
    expect(await projects(), hasLength(1));
    expect(secrets.values, {target: 'sk_old'});
  });

  test('Sicherer Speicher beim Update nicht lesbar: Projekt bleibt verbunden, nächster Start zieht um', () async {
    await oldInstall();
    secrets.failRead = true;
    await migrateRcConnection(db, secrets);
    expect((await projects()).single.status, SourceStatus.connected);
    expect(secrets.values, {legacy: 'sk_old'});
    expect(await db.getSetting(rcKeyMigrationSetting), 'proj1');
    secrets.failRead = false;
    await migrateRcConnection(db, secrets);
    expect(secrets.values, {target: 'sk_old'});
  });

  test('Abbruch zwischen den Schritten: der alte Eintrag verschwindet erst nach dem Schreiben', () async {
    await oldInstall();
    secrets.failWrite = true;
    await migrateRcConnection(db, secrets);
    expect(secrets.values, {legacy: 'sk_old'});
    secrets
      ..failWrite = false
      ..failDelete = true;
    await migrateRcConnection(db, secrets);
    expect(secrets.values, {legacy: 'sk_old', target: 'sk_old'});
    expect(await db.getSetting(rcKeyMigrationSetting), 'proj1');
    secrets.failDelete = false;
    // Inzwischen neu eingegebener Key hat Vorrang.
    secrets.values[target] = 'sk_new';
    await migrateRcConnection(db, secrets);
    expect(secrets.values, {target: 'sk_new'});
    expect(await db.getSetting(rcKeyMigrationSetting), isNull);
  });

  test('Getrennte Installation mit behaltenen Daten: historisches Projekt ohne Key', () async {
    await oldInstall(status: 'historical', key: false);
    await migrateRcConnection(db, secrets);
    expect((await projects()).single.status, SourceStatus.historical);
    expect((await SettingsStore(db).load()).rcStatus, SourceStatus.historical);
    expect(secrets.values, isEmpty);
  });

  test('Neue Installation: nichts zu tun', () async {
    await migrateRcConnection(db, secrets);
    expect(await projects(), isEmpty);
    expect(await db.select(db.settings).get(), isEmpty);
  });

  test('Der Hintergrund-Task übernimmt die Verbindung ebenfalls', () async {
    await oldInstall();
    await db.setSetting('background_sync', 'false');
    await runBackgroundSync(
      db: db,
      budget: const Duration(milliseconds: 1),
      overrides: [secretStoreProvider.overrideWithValue(secrets)],
    );
    expect((await projects()).single.id, 'proj1');
    expect(secrets.values, {target: 'sk_old'});
  });
}
