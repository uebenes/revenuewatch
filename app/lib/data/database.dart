/// Lokale SQLite-Datenbank (drift), Tabellen gemäß design.md D3.
///
/// Unbekannte Werte sind NULL, nie 0. Secrets liegen nie hier.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Vordergrund und Hintergrundlauf öffnen die Datei je mit eigener Verbindung,
/// nach einem Update auch gleichzeitig zur Migration. Ohne Wartezeit bricht
/// eine Seite sofort mit „database is locked“ ab, im Vordergrund vor `runApp`.
const lockTimeoutPragma = 'PRAGMA busy_timeout = 10000';

/// Einbezogene RevenueCat-Projekte (multi-project-revenuecat, Schema v5). Jede
/// Zeile ist ein einbezogenes Projekt; der Key liegt nur im sicheren Speicher.
@DataClassName('RcProjectRow')
class RcProjects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get iconUrl => text().nullable()();
  TextColumn get iconUrlLarge => text().nullable()();

  /// Maskierter Key für die Anzeige (`maskKey`), nie der Key selbst.
  TextColumn get maskedKey => text()();

  /// connected|reauthRequired|historical
  TextColumn get status => text()();

  /// Letzter erfolgreicher Abruf von Name und Icon-URL (ms).
  IntColumn get lastListedAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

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

@TableIndex(name: 'rc_transactions_customer', columns: {#project, #customerRef})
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

/// Zahlende Kunden je Projekt (v3, audience-based-payer-sync). Ersetzt die
/// JSON-Liste in `rc_sync_state` (mode `payers`). [customerId] ist die
/// RevenueCat-Kunden-ID; der Index speichert Kunden nur gehasht.
class RcPayers extends Table {
  TextColumn get project => text()();
  TextColumn get customerId => text()();

  /// Letzter Kauf (ms); 0 = unbekannt.
  IntColumn get lastPurchaseAt => integer().withDefault(const Constant(0))();

  /// Werte der Audience-Abfrage bei der letzten erfolgreichen Detailprüfung.
  TextColumn get status => text().nullable()();
  RealColumn get totalSpent => real().nullable()();
  TextColumn get currency => text().nullable()();

  /// Letzte erfolgreiche Detailprüfung (ms); null = nie bzw. vor v3.
  IntColumn get checkedAt => integer().nullable()();

  /// false: laut Audience-Abfrage Zahler, laut Detailprüfung ohne
  /// berücksichtigten Kauf (z. B. nur promotional). Bleibt gespeichert, damit
  /// jeder Durchlauf ihn nicht als neu ansieht.
  BoolColumn get isPayer => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {project, customerId};
}

/// Stand der zuletzt geladenen Events und Transaktionen eines Zahlers. Eigene
/// Tabelle statt Spalten in [RcPayers]: Vordergrund und Hintergrundlauf können
/// gleichzeitig migrieren, und nur das Anlegen einer Tabelle ist wiederholbar.
class RcPayerDetails extends Table {
  TextColumn get project => text()();
  TextColumn get customerId => text()();

  /// Fingerabdruck der Abos und Käufe beim Laden (siehe `TxSync`).
  TextColumn get stateKey => text()();

  /// Seit wann (ms) dieser Fingerabdruck gilt.
  IntColumn get since => integer()();

  /// Letztes Laden (ms).
  IntColumn get loadedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, customerId};
}

/// Verfügbarkeit der Audience-Abfrage je Projekt (D5).
class RcAudienceState extends Table {
  TextColumn get project => text()();

  /// Zeitpunkt der letzten Prüfung (ms).
  IntColumn get checkedAt => integer()();

  /// available | forbidden | missing | invalid
  TextColumn get result => text()();

  /// Fingerprint des Keys, mit dem geprüft wurde (kein Key-Material).
  TextColumn get keyFingerprint => text().nullable()();

  /// Start des letzten beendeten Audience-Durchlaufs (ms), auch mit Fehlern.
  IntColumn get lastRunAt => integer().nullable()();

  /// Der letzte beendete Durchlauf hatte nicht vollständig aufzählbare Fenster (D2).
  BoolColumn get incomplete => boolean().withDefault(const Constant(false))();

  /// Letzter Rückfall-Scan wegen nicht vollständig aufzählbarer Fenster (D2).
  IntColumn get lastFallbackScan => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {project};
}

/// Kundenbestand (customer-lifecycle-view D1): ein Eintrag je zahlendem
/// Kunden mit den abgeleiteten Werten (D3), damit Liste, Filter, Sortierung
/// und Kacheln per SQL laufen. [appUserId] ist die RevenueCat-Kunden-ID; sie
/// verlässt das Gerät nur im Dashboard-Link (D7).
@TableIndex(name: 'rc_customers_state', columns: {#project, #state})
@TableIndex(name: 'rc_customers_product', columns: {#project, #product})
@TableIndex(name: 'rc_customers_store', columns: {#project, #store})
@TableIndex(name: 'rc_customers_ends', columns: {#project, #endsAt})
@TableIndex(name: 'rc_customers_ref', columns: {#project, #customerRef})
class RcCustomers extends Table {
  TextColumn get project => text()();
  TextColumn get appUserId => text()();

  /// Derselbe Hash wie `rc_transactions.customer_ref`.
  TextColumn get customerRef => text()();

  /// active|cancelled|billingIssue|paused|expired|oneTime
  TextColumn get state => text()();
  BoolColumn get trial => boolean().withDefault(const Constant(false))();
  BoolColumn get billingWithAccess => boolean().withDefault(const Constant(false))();
  TextColumn get product => text().nullable()();
  TextColumn get store => text().nullable()();

  /// Zeitpunkte in ms.
  IntColumn get cancelledAt => integer().nullable()();
  TextColumn get cancelReason => text().nullable()();

  /// voluntary|billingError|unknown, nur bei abgelaufenen Kunden.
  TextColumn get expiryReason => text().nullable()();
  IntColumn get firstStart => integer().nullable()();
  IntColumn get endsAt => integer().nullable()();
  IntColumn get activeDays => integer().withDefault(const Constant(0))();
  IntColumn get subscriptionCount => integer().withDefault(const Constant(0))();

  /// Aus dem Index beim Schreiben: Umsatz in Berichtswährung (nur explizit
  /// gelieferte Beträge, ohne Erstattungen) und letzter Kauf (ms), für die Sortierung.
  RealColumn get revenueReport => real().nullable()();
  IntColumn get lastPurchaseAt => integer().nullable()();
  IntColumn get checkedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, appUserId};
}

/// Production-Abos der Kunden (D1), je Abo-Objekt.
@TableIndex(name: 'rc_subscriptions_customer', columns: {#project, #appUserId})
@TableIndex(name: 'rc_subscriptions_period_end', columns: {#project, #currentPeriodEndsAt})
class RcSubscriptions extends Table {
  TextColumn get project => text()();
  TextColumn get id => text()();
  TextColumn get appUserId => text()();
  TextColumn get storeSubscriptionId => text().nullable()();
  TextColumn get productId => text()();
  TextColumn get store => text()();
  TextColumn get status => text()();
  TextColumn get autoRenewalStatus => text().nullable()();
  BoolColumn get givesAccess => boolean().nullable()();
  IntColumn get startsAt => integer()();
  IntColumn get currentPeriodEndsAt => integer().nullable()();
  IntColumn get endsAt => integer().nullable()();
  BoolColumn get trialing => boolean().withDefault(const Constant(false))();
  IntColumn get snapshotAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, id};
}

/// Lebenszyklus-Ereignisse der Kunden (D1): nur Typ, Zeitpunkt, Abo- bzw.
/// Produktbezug und Gründe.
@TableIndex(name: 'rc_lifecycle_events_customer', columns: {#project, #appUserId})
class RcLifecycleEvents extends Table {
  IntColumn get rowId => integer().autoIncrement()();
  TextColumn get project => text()();
  TextColumn get appUserId => text()();
  TextColumn get type => text()();
  IntColumn get at => integer()();
  TextColumn get subscriptionId => text().nullable()();
  TextColumn get productId => text().nullable()();
  TextColumn get newProductId => text().nullable()();
  TextColumn get cancelReason => text().nullable()();
  TextColumn get expirationReason => text().nullable()();
}

/// Letzte Nutzung der App je Kunde, beim Öffnen des Kundendetails geladen.
/// Eigene Tabelle, weil jede Detailprüfung den Eintrag in [RcCustomers]
/// ersetzt, und damit die Migration wiederholbar bleibt (siehe [RcPayerDetails]).
@DataClassName('RcCustomerUsageRow')
class RcCustomerUsage extends Table {
  TextColumn get project => text()();
  TextColumn get appUserId => text()();

  /// Zeitpunkt des letzten Öffnens (ms).
  IntColumn get lastSeenAt => integer().nullable()();
  TextColumn get country => text().nullable()();
  TextColumn get appVersion => text().nullable()();

  /// Plattform und Systemversion wie geliefert.
  TextColumn get platform => text().nullable()();
  TextColumn get platformVersion => text().nullable()();
  IntColumn get fetchedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {project, appUserId};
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
    RcProjects,
    RcChartPoints,
    RcChartFetches,
    RcOverview,
    RcToday,
    RcChartOptions,
    RcTransactions,
    RcTxDetails,
    RcSyncState,
    RcPayers,
    RcPayerDetails,
    RcAudienceState,
    RcCustomers,
    RcSubscriptions,
    RcLifecycleEvents,
    RcCustomerUsage,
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
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: 'revenuewatch',
      native: DriftNativeOptions(setup: (raw) => raw.execute(lockTimeoutPragma)),
    ),
  );

  @override
  int get schemaVersion => 7;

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
      if (from < 3) {
        // v3: Zahler als Tabelle mit Audience-Werten, Verfügbarkeit der Preview.
        await m.createTable(rcPayers);
        await m.createTable(rcAudienceState);
        await _migratePayersJson();
      }
      if (from < 4) {
        // v4 (customer-lifecycle-view): Kundenbestand und Index über Kunden.
        await m.createTable(rcCustomers);
        await m.createTable(rcSubscriptions);
        await m.createTable(rcLifecycleEvents);
        for (final i in [
          rcTransactionsCustomer,
          rcCustomersState,
          rcCustomersProduct,
          rcCustomersStore,
          rcCustomersEnds,
          rcCustomersRef,
          rcSubscriptionsCustomer,
          rcSubscriptionsPeriodEnd,
          rcLifecycleEventsCustomer,
        ]) {
          await m.createIndex(i);
        }
        // D2: alle bekannten Zahler einmal neu prüfen, damit der Bestand entsteht.
        await customStatement('UPDATE rc_payers SET checked_at = NULL');
      }
      if (from < 5) {
        // v5 (multi-project-revenuecat): Projektliste. Das bisher verbundene
        // Projekt überträgt `migrateRcConnection` beim Start samt Key.
        await m.createTable(rcProjects);
      }
      if (from < 6) {
        // v6 (revenuecat-fast-load-net-arr): Stand der zuletzt geladenen Details.
        await m.createTable(rcPayerDetails);
      }
      if (from < 7) {
        // v7 (customer-detail-unified-timeline): letzte Nutzung je Kunde.
        await m.createTable(rcCustomerUsage);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Überträgt die Zahler-Liste aus `rc_sync_state` (mode `payers`) nach
  /// `rc_payers`. Ältere Fassung: Liste von IDs, neuere: ID → letzter Kauf.
  Future<void> _migratePayersJson() async {
    final rows = await customSelect(
      "SELECT project, checkpoint_json FROM rc_sync_state WHERE mode = 'payers' AND checkpoint_json IS NOT NULL",
    ).get();
    for (final r in rows) {
      final project = r.read<String>('project');
      final Object? raw;
      try {
        raw = jsonDecode(r.read<String>('checkpoint_json'));
      } on FormatException {
        continue;
      }
      final entries = <String, int>{
        if (raw is List)
          for (final id in raw.whereType<String>()) id: 0
        else if (raw is Map)
          for (final e in raw.entries)
            if (e.key is String) e.key as String: e.value is num ? (e.value as num).toInt() : 0,
      };
      await batch((b) {
        b.insertAll(rcPayers, [
          for (final e in entries.entries)
            RcPayersCompanion.insert(project: project, customerId: e.key, lastPurchaseAt: Value(e.value)),
        ], mode: InsertMode.insertOrReplace);
      });
    }
    await customStatement("DELETE FROM rc_sync_state WHERE mode = 'payers'");
  }

  // ---- Settings ----

  Future<String?> getSetting(String key) async =>
      (await (select(settings)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watchSetting(String key) =>
      (select(settings)..where((t) => t.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  Future<void> setSetting(String key, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> deleteSetting(String key) => (delete(settings)..where((t) => t.key.equals(key))).go();

  // ---- Löschen ----

  /// Löscht die RevenueCat-Daten aller Projekte oder nur von [project]. Die
  /// Projektliste selbst bleibt (siehe `ProjectsDao`).
  Future<void> clearRevenueCat({String? project}) => transaction(() async {
    for (final t in <TableInfo<Table, Object?>>[
      rcChartPoints,
      rcChartFetches,
      rcOverview,
      rcToday,
      rcChartOptions,
      rcTransactions,
      rcTxDetails,
      rcSyncState,
      rcPayers,
      rcPayerDetails,
      rcAudienceState,
      rcCustomers,
      rcSubscriptions,
      rcLifecycleEvents,
      rcCustomerUsage,
    ]) {
      if (project == null) {
        await delete(t).go();
      } else {
        await customUpdate(
          'DELETE FROM ${t.actualTableName} WHERE project = ?',
          variables: [Variable.withString(project)],
          updates: {t},
          updateKind: UpdateKind.delete,
        );
      }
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
