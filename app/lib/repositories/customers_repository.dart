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
import '../domain/rc_projects.dart';
import '../sources/demo/demo_generator.dart';

class CustomersRepository {
  CustomersRepository._(
    this._dao, {
    required this.demo,
    required this.now,
    this.ownedDb,
  });

  /// Kundenbestand der einbezogenen Projekte.
  factory CustomersRepository.real({
    required AppDatabase db,
    required List<IncludedProject> projects,
    required String reportCurrency,
    required DateTime Function() now,
  }) => CustomersRepository._(
    Future.value(CustomersDao.forProjects(db, [for (final p in projects) p.id], reportCurrency: reportCurrency)),
    demo: false,
    now: now,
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
      final dao = CustomersDao.forProjects(db, [for (final p in data.projects) p.id], reportCurrency: 'EUR');
      for (final p in data.projects) {
        final writer = dao.forProject(p.id);
        await TxDao(db, p.id).upsertAll(p.transactions);
        await db.transaction(() async {
          for (final c in p.customers) {
            await writer.replaceCustomer(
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
      }
      return dao;
    }

    return CustomersRepository._(seed(), demo: true, now: now, ownedDb: db);
  }

  final Future<CustomersDao> _dao;
  final bool demo;
  final DateTime Function() now;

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

  Future<Map<ExpiryReason, int>> expiryReasons(Duration window, {String? project}) async =>
      (await _dao).expiryReasons(_now.subtract(window), project: project);

  Future<Map<ActiveBucket, int>> activeDistribution({String? project}) async =>
      (await _dao).activeDistribution(project: project);

  Future<({List<String> products, List<String> stores})> facets({String? project}) async =>
      (await _dao).facets(project: project);

  /// Ein Kunde ist durch Projekt und Kennung bestimmt.
  Future<CustomerDetail?> detail(String project, String appUserId) async =>
      (await _dao).forProject(project).detail(appUserId);

  Future<String?> appUserIdForRef(String project, String ref) async =>
      (await _dao).forProject(project).appUserIdForRef(ref);

  /// Nachladen nach dem Update; im Demo-Modus nie.
  Future<CustomerBackfill> backfill() async =>
      demo ? const CustomerBackfill(total: 0, checked: 0) : (await _dao).backfill();

  /// Link zur Kundenseite im RevenueCat-Dashboard; null im Demo-Modus.
  Uri? dashboardUrl(String project, String appUserId) => demo ? null : customerDashboardUrl(project, appUserId);
}
