/// Lokale SQLite-Datenbank (drift), Tabellen gemäß design.md D3.
///
/// Unbekannte Werte sind NULL, nie 0. Secrets liegen nie hier.
library;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Kurvenpunkte einer RevenueCat-Kennzahl in nativer Auflösung.
class RcChartPoints extends Table {
  TextColumn get project => text()();
  TextColumn get chart => text()(); // Kennzahl-ID (z. B. gross, mrr)
  TextColumn get resolution => text()(); // day|week|month
  TextColumn get currency => text()();
  TextColumn get date => text()(); // ISO-Datum (UTC)
  RealColumn get value => real().nullable()();
  BoolColumn get incomplete => boolean().withDefault(const Constant(false))();
  IntColumn get fetchedAt => integer()(); // ms seit Epoch

  /// Filter als kanonisch sortiertes JSON; '' = ungefiltert (Schema v2).
  TextColumn get filterKey => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {project, chart, resolution, currency, filterKey, date};
}

/// Metadaten je abgerufenem Kurvenausschnitt (Stand, Abdeckung, Ausschlüsse).
class RcChartFetches extends Table {
  TextColumn get project => text()();
  TextColumn get chart => text()();
  TextColumn get resolution => text()();
  TextColumn get currency => text()();
  TextColumn get rangeStart => text()();
  TextColumn get rangeEnd => text()();
  IntColumn get excluded => integer().withDefault(const Constant(0))();
  IntColumn get fetchedAt => integer()();
  TextColumn get filterKey => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {project, chart, resolution, currency, filterKey, rangeStart, rangeEnd};
}

/// Heutiger, unvollständiger Umsatzpunkt (`realtime`), getrennt von den
/// Kurven, damit unvollständige Punkte nie in `RcChartPoints` landen.
@DataClassName('RcTodayRow')
class RcToday extends Table {
  @override
  String get tableName => 'rc_today';

  TextColumn get project => text()();
  TextColumn get currency => text()();
  TextColumn get date => text()(); // ISO-Datum (UTC)
  RealColumn get value => real().nullable()();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, currency};
}

/// Filter-Optionen je Projekt und Chart (`/charts/{name}/options`), 24 h gültig.
class RcChartOptions extends Table {
  TextColumn get project => text()();
  TextColumn get chart => text()();
  TextColumn get json => text()();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, chart};
}

/// Übersicht aus `/metrics/overview` (Kacheln), getrennt von Kurven.
class RcOverview extends Table {
  TextColumn get project => text()();
  TextColumn get currency => text()();
  RealColumn get mrr => real().nullable()();
  RealColumn get activeSubscriptions => real().nullable()();
  RealColumn get activeCustomers28d => real().nullable()();
  RealColumn get activeTrials => real().nullable()();
  RealColumn get revenue28d => real().nullable()();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, currency};
}

class RcTransactions extends Table {
  TextColumn get project => text()();
  TextColumn get store => text()();
  TextColumn get transactionId => text()();
  TextColumn get publicId => text()(); // sha256(store\0id)
  TextColumn get customerRef => text()(); // gehashte Kunden-ID
  TextColumn get product => text().withDefault(const Constant(''))();
  TextColumn get purchasedAt => text()(); // ISO-Zeitpunkt UTC
  TextColumn get date => text()(); // UTC-Kauftag
  TextColumn get type => text()(); // INITIAL_PURCHASE|RENEWAL|…|UNKNOWN
  TextColumn get country => text().nullable()();
  RealColumn get amount => real().nullable()();
  TextColumn get currency => text().nullable()();
  // Betrag in der Berichtswährung, nur wenn explizit geliefert.
  RealColumn get amountReport => real().nullable()();
  TextColumn get reportCurrency => text().nullable()();
  TextColumn get status => text()(); // paid|refunded|unknown
  TextColumn get subscriptionId => text().withDefault(const Constant(''))();
  TextColumn get expirationAt => text().nullable()();
  TextColumn get subscriptionJson => text().nullable()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => {project, store, transactionId};
}

class RcTxDetails extends Table {
  TextColumn get project => text()();
  TextColumn get store => text()();
  TextColumn get transactionId => text()();
  TextColumn get currency => text().nullable()();
  RealColumn get gross => real().nullable()();
  RealColumn get tax => real().nullable()();
  RealColumn get commission => real().nullable()();
  RealColumn get proceeds => real().nullable()();
  TextColumn get eventJson => text().nullable()();
  TextColumn get effectiveExpirationAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {project, store, transactionId};
}

class RcSyncState extends Table {
  TextColumn get project => text()();
  TextColumn get mode => text()(); // quick|full|lock
  TextColumn get checkpointJson => text().nullable()();
  IntColumn get progressDone => integer().withDefault(const Constant(0))();
  IntColumn get progressTotal => integer().withDefault(const Constant(0))();
  BoolColumn get coverageComplete => boolean().withDefault(const Constant(false))();
  IntColumn get lastOk => integer().nullable()();
  TextColumn get lastError => text().nullable()();
  IntColumn get lastErrorAt => integer().nullable()();
  TextColumn get lockOwner => text().nullable()();
  IntColumn get lockUntil => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {project, mode};
}

class AdmobDaily extends Table {
  TextColumn get publisher => text()();
  TextColumn get appId => text()();
  TextColumn get platform => text()(); // ANDROID|IOS|…
  TextColumn get date => text()(); // Berichtstag in Konto-Zeitzone
  IntColumn get earningsMicros => integer().nullable()();
  TextColumn get currency => text()();
  IntColumn get impressions => integer().nullable()();
  IntColumn get requests => integer().nullable()();
  IntColumn get matched => integer().nullable()();
  IntColumn get clicks => integer().nullable()();
  BoolColumn get provisional => boolean().withDefault(const Constant(false))();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {publisher, appId, platform, date};
}

/// Abgedeckte Berichtstage je Publisher (auch Tage ohne Zeilen = keine Aktivität).
class AdmobCoverage extends Table {
  TextColumn get publisher => text()();
  TextColumn get date => text()();
  BoolColumn get provisional => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {publisher, date};
}

class AdmobApps extends Table {
  TextColumn get publisher => text()();
  TextColumn get appId => text()();
  TextColumn get name => text()();
  TextColumn get platform => text()();
  BoolColumn get selected => boolean().withDefault(const Constant(true))();
  BoolColumn get acknowledged => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {publisher, appId};
}

class AdmobSyncState extends Table {
  TextColumn get publisher => text()();
  TextColumn get backfillCursor => text().nullable()(); // ältester geladener Tag
  BoolColumn get backfillDone => boolean().withDefault(const Constant(false))();
  TextColumn get oldestData => text().nullable()();
  TextColumn get lastCompleteDay => text().nullable()();
  TextColumn get timezone => text().nullable()();
  TextColumn get currency => text().nullable()();
  IntColumn get lastOk => integer().nullable()();
  TextColumn get lastError => text().nullable()();
  IntColumn get lastErrorAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {publisher};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    RcChartPoints,
    RcChartFetches,
    RcOverview,
    RcToday,
    RcChartOptions,
    RcTransactions,
    RcTxDetails,
    RcSyncState,
    AdmobDaily,
    AdmobCoverage,
    AdmobApps,
    AdmobSyncState,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Standarddatei im App-Verzeichnis.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'revenuewatch'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // local-cache: Migration ohne Datenverlust.
      if (from < 2) {
        // v2: Filterdimension im Kurven-Cache, Heute-Wert, Filter-Optionen.
        await m.alterTable(TableMigration(rcChartPoints, newColumns: [rcChartPoints.filterKey]));
        await m.alterTable(TableMigration(rcChartFetches, newColumns: [rcChartFetches.filterKey]));
        await m.createTable(rcToday);
        await m.createTable(rcChartOptions);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // ---- Settings ----

  Future<String?> getSetting(String key) async =>
      (await (select(settings)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watchSetting(String key) =>
      (select(settings)..where((t) => t.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  Future<void> setSetting(String key, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> deleteSetting(String key) => (delete(settings)..where((t) => t.key.equals(key))).go();

  // ---- Löschen ----

  Future<void> clearRevenueCat() => transaction(() async {
    for (final t in <TableInfo<Table, Object?>>[
      rcChartPoints,
      rcChartFetches,
      rcOverview,
      rcToday,
      rcChartOptions,
      rcTransactions,
      rcTxDetails,
      rcSyncState,
    ]) {
      await delete(t).go();
    }
  });

  Future<void> clearRevenueCatCharts() => transaction(() async {
    await delete(rcChartPoints).go();
    await delete(rcChartFetches).go();
    await delete(rcOverview).go();
    await delete(rcToday).go();
    await delete(rcChartOptions).go();
  });

  Future<void> clearAdMob() => transaction(() async {
    for (final t in <TableInfo<Table, Object?>>[admobDaily, admobCoverage, admobApps, admobSyncState]) {
      await delete(t).go();
    }
  });

  /// Entfernt alle Anbieterdaten und Einstellungen (App zurücksetzen).
  Future<void> wipeAll() => transaction(() async {
    for (final t in allTables) {
      await delete(t).go();
    }
  });
}
