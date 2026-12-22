/// Kundensicht (customer-lifecycle-view): Echtdaten aus dem lokalen
/// Kundenbestand, Demodaten aus einem flüchtigen In-Memory-Bestand mit
/// denselben Abfragen (D8). Die UI liest nur lokal.
library;

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';

import '../data/customers_dao.dart';
import '../data/database.dart';
import '../data/tx_dao.dart';
import '../domain/customers.dart';
import '../sources/demo/demo_generator.dart';

class CustomersRepository {
  CustomersRepository._(this._dao, {required this.demo, required this.now, this.projectId, this.ownedDb});

  /// Kundenbestand des verbundenen Projekts.
  factory CustomersRepository.real({
    required AppDatabase db,
    required String project,
    required String reportCurrency,
    required DateTime Function() now,
  }) => CustomersRepository._(
    Future.value(CustomersDao(db, project, reportCurrency: reportCurrency)),
    demo: false,
    now: now,
    projectId: project,
  );

  /// Demo: Kunden und Transaktionen des Demo-Generators in einer eigenen
  /// In-Memory-Datenbank, damit Filter, Kacheln und Auswertungen genauso
  /// rechnen wie mit Echtdaten.
  factory CustomersRepository.demo(DemoData data, {required DateTime Function() now}) {
    // Eigene In-Memory-Datenbank, getrennt vom Nutzerbestand: kein geteilter
    // Executor, die Warnung vor mehrfachen Instanzen gilt hier nicht.
    final warn = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(DatabaseConnection(NativeDatabase.memory()));
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = warn;
    Future<CustomersDao> seed() async {
      const project = 'demo';
      final dao = CustomersDao(db, project, reportCurrency: 'EUR');
      await TxDao(db, project).upsertAll(data.transactions);
      await db.transaction(() async {
        for (final c in data.customers) {
          await dao.replaceCustomer(
            c.appUserId,
            subscriptions: c.subscriptions,
            events: c.events,
            derived: deriveCustomer(
              subscriptions: c.subscriptions,
              events: c.events,
              hasPurchases: true,
              now: data.today,
            ),
            now: data.today,
          );
        }
      });
      return dao;
    }

    return CustomersRepository._(seed(), demo: true, now: now, ownedDb: db);
  }

  final Future<CustomersDao> _dao;
  final bool demo;
  final DateTime Function() now;

  /// RevenueCat-Projekt für den Dashboard-Link; null im Demo-Modus.
  final String? projectId;

  /// Eigene Datenbank (Demo), wird mit [dispose] geschlossen.
  final AppDatabase? ownedDb;

  DateTime get _now => now().toUtc();

  Future<void> dispose() async => ownedDb?.close();

  Stream<void> changes() async* {
    yield* (await _dao).changes();
  }

  /// Gekündigte Kunden, deren Ende vorbei ist, lokal neu einordnen.
  Future<int> rederiveExpired() async => (await _dao).rederiveExpired(_now);

  Future<List<CustomerListItem>> page(CustomerFilter f, {CustomerSort? sort, int offset = 0, int limit = 50}) async =>
      (await _dao).page(f, now: _now, sort: sort, offset: offset, limit: limit);

  Future<int> count(CustomerFilter f) async => (await _dao).count(f, now: _now);

  Future<CustomerCounts> counts(CustomerFilter f) async => (await _dao).counts(f, now: _now);

  Future<Map<ExpiryReason, int>> expiryReasons(Duration window) async =>
      (await _dao).expiryReasons(_now.subtract(window));

  Future<Map<ActiveBucket, int>> activeDistribution() async => (await _dao).activeDistribution();

  Future<({List<String> products, List<String> stores})> facets() async => (await _dao).facets();

  Future<CustomerDetail?> detail(String appUserId) async => (await _dao).detail(appUserId);

  Future<String?> appUserIdForRef(String ref) async => (await _dao).appUserIdForRef(ref);

  /// Nachladen nach dem Update; im Demo-Modus nie.
  Future<CustomerBackfill> backfill() async =>
      demo ? const CustomerBackfill(total: 0, checked: 0) : (await _dao).backfill();

  /// Link zur Kundenseite im RevenueCat-Dashboard; null im Demo-Modus.
  Uri? dashboardUrl(String appUserId) => projectId == null ? null : customerDashboardUrl(projectId!, appUserId);
}
