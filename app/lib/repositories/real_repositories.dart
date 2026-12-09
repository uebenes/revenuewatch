/// Repositories für echte Quellen: lesen aus drift, schreiben per Sync.
library;

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../core/rate_limiter.dart';
import '../data/database.dart';
import '../data/tx_dao.dart';
import '../domain/metrics.dart';
import '../domain/periods.dart';
import '../domain/rc_metrics.dart';
import '../domain/transactions.dart';
import '../sources/admob/admob_sync.dart';
import '../sources/revenuecat/rc_client.dart';
import '../sources/revenuecat/tx_sync.dart';
import 'repositories.dart';

class RealRevenueCatRepository implements RevenueCatRepository {
  RealRevenueCatRepository({
    required this.db,
    required this.project,
    required this.currency,
    required this.client,
    Clock? clock,
  }) : clock = clock ?? const SystemClock();

  final AppDatabase db;
  final String project;
  final String currency;

  /// Erzeugt den Client erst beim ersten Abruf (Key aus dem sicheren Speicher).
  final Future<RevenueCatClient> Function() client;
  final Clock clock;

  @override
  Future<RcOverviewSnapshot?> cachedOverview() async {
    final r = await (db.select(
      db.rcOverview,
    )..where((t) => t.project.equals(project) & t.currency.equals(currency))).getSingleOrNull();
    if (r == null) return null;
    return RcOverviewSnapshot(
      currency: r.currency,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(r.fetchedAt, isUtc: true),
      mrr: r.mrr,
      activeSubscriptions: r.activeSubscriptions,
      activeCustomers28d: r.activeCustomers28d,
    );
  }

  @override
  Future<void> fetchOverview() async {
    final json = await (await client()).overview(currency: currency);
    double? metric(String id, {String? period}) {
      for (final m in (json['metrics'] as List?) ?? const []) {
        if (m is Map && m['id'] == id && (period == null || m['period'] == period)) {
          final v = m['value'];
          if (v is num && v.isFinite && v is! bool) return v.toDouble();
        }
      }
      return null;
    }

    await db
        .into(db.rcOverview)
        .insertOnConflictUpdate(
          RcOverviewCompanion.insert(
            project: project,
            currency: currency,
            mrr: Value(metric('mrr')),
            activeSubscriptions: Value(metric('active_subscriptions')),
            activeCustomers28d: Value(metric('active_users', period: 'P28D')),
            activeTrials: Value(metric('active_trials')),
            revenue28d: Value(metric('revenue')),
            fetchedAt: clock.now().millisecondsSinceEpoch,
          ),
        );
  }

  @override
  Future<RcSeriesSnapshot?> cachedSeries(RcMetric metric, DateRange range, Resolution resolution) async {
    final chartKey = chartMetricFor(metric).name;
    final meta =
        await (db.select(db.rcChartFetches)..where(
              (t) =>
                  t.project.equals(project) &
                  t.chart.equals(chartKey) &
                  t.resolution.equals(resolution.name) &
                  t.currency.equals(currency) &
                  t.rangeStart.equals(isoDate(range.start)) &
                  t.rangeEnd.equals(isoDate(range.end)),
            ))
            .getSingleOrNull();
    if (meta == null) return null;
    final rows =
        await (db.select(db.rcChartPoints)
              ..where(
                (t) =>
                    t.project.equals(project) &
                    t.chart.equals(chartKey) &
                    t.resolution.equals(resolution.name) &
                    t.currency.equals(currency) &
                    t.date.isBetweenValues(isoDate(range.start), isoDate(range.end)),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.date)]))
            .get();
    return RcSeriesSnapshot(
      points: [
        for (final r in rows)
          if (!r.incomplete) SeriesPoint(parseIsoDate(r.date), r.value),
      ],
      excluded: meta.excluded,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(meta.fetchedAt, isUtc: true),
      currency: currency,
    );
  }

  @override
  Future<void> fetchSeries(RcMetric metric, DateRange range, Resolution resolution) async {
    final def = rcMetricDefs[chartMetricFor(metric)]!;
    final json = await (await client()).chart(
      def.chart,
      start: isoDate(range.start),
      end: isoDate(range.end),
      resolution: rcResolutionCode(resolution),
      currency: currency,
      selectors: def.selectors,
    );
    final now = clock.now();
    final result = extractRcPoints(json, def.measure, range, cohortMaturity: def.cohortMaturity, today: now);
    final chartKey = chartMetricFor(metric).name;
    final stamp = now.millisecondsSinceEpoch;
    // Ganze Antwort in einer Transaktion: kein Teilstand bei Abbruch.
    await db.transaction(() async {
      await (db.delete(db.rcChartPoints)..where(
            (t) =>
                t.project.equals(project) &
                t.chart.equals(chartKey) &
                t.resolution.equals(resolution.name) &
                t.currency.equals(currency) &
                t.date.isBetweenValues(isoDate(range.start), isoDate(range.end)),
          ))
          .go();
      for (final p in result.points) {
        await db
            .into(db.rcChartPoints)
            .insertOnConflictUpdate(
              RcChartPointsCompanion.insert(
                project: project,
                chart: chartKey,
                resolution: resolution.name,
                currency: currency,
                date: isoDate(p.date),
                value: Value(p.value),
                fetchedAt: stamp,
              ),
            );
      }
      await db
          .into(db.rcChartFetches)
          .insertOnConflictUpdate(
            RcChartFetchesCompanion.insert(
              project: project,
              chart: chartKey,
              resolution: resolution.name,
              currency: currency,
              rangeStart: isoDate(range.start),
              rangeEnd: isoDate(range.end),
              excluded: Value(result.excluded),
              fetchedAt: stamp,
            ),
          );
    });
  }
}

class RealAdMobRepository implements AdMobRepository {
  RealAdMobRepository({required this.db, required this.publisherId, required this.sync});
  final AppDatabase db;
  final String publisherId;

  /// Erzeugt die Synchronisierung erst beim ersten Abruf.
  final Future<AdMobSync> Function() sync;

  @override
  Future<AdMobSnapshot> snapshot() async {
    final apps = await (db.select(db.admobApps)..where((t) => t.publisher.equals(publisherId))).get();
    final selected = {
      for (final a in apps)
        if (a.selected) a.appId,
    };
    final state = await (db.select(db.admobSyncState)..where((t) => t.publisher.equals(publisherId))).getSingleOrNull();
    final coverage = await (db.select(db.admobCoverage)..where((t) => t.publisher.equals(publisherId))).get();
    final days = <DateTime, AdCounts>{for (final c in coverage) parseIsoDate(c.date): AdCounts.zero};
    final provisional = {
      for (final c in coverage)
        if (c.provisional) parseIsoDate(c.date),
    };
    final currencies = <String>{};
    if (selected.isNotEmpty) {
      final rows = await (db.select(
        db.admobDaily,
      )..where((t) => t.publisher.equals(publisherId) & t.appId.isIn(selected))).get();
      for (final r in rows) {
        final d = parseIsoDate(r.date);
        if (!days.containsKey(d)) continue; // nur abgedeckte Tage
        currencies.add(r.currency);
        final micros = r.earningsMicros ?? 0;
        days[d] =
            days[d]! +
            AdCounts(
              earningsMicros: micros,
              androidMicros: r.platform == 'ANDROID' ? micros : 0,
              iosMicros: r.platform == 'IOS' ? micros : 0,
              impressions: r.impressions ?? 0,
              requests: r.requests ?? 0,
              matched: r.matched ?? 0,
              clicks: r.clicks ?? 0,
            );
      }
    }
    final currency = state?.currency ?? (currencies.length == 1 ? currencies.single : 'EUR');
    DateTime? ms(int? v) => v == null ? null : DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    DateTime? d(String? v) => v == null ? null : parseIsoDate(v);
    return AdMobSnapshot(
      days: days,
      provisional: provisional,
      apps: [
        for (final a in apps)
          AdMobApp(
            appId: a.appId,
            name: a.name,
            platform: a.platform,
            selected: a.selected,
            acknowledged: a.acknowledged,
          ),
      ],
      currency: currency,
      currencyMismatch: currencies.length > 1,
      timeZone: state?.timezone,
      lastOk: ms(state?.lastOk),
      lastCompleteDay: d(state?.lastCompleteDay),
      lastError: state?.lastError,
      lastErrorAt: ms(state?.lastErrorAt),
      backfillDone: state?.backfillDone ?? false,
      backfillCursor: d(state?.backfillCursor),
      oldestData: d(state?.oldestData),
    );
  }

  @override
  Future<void> refresh() async => (await sync()).refreshRecent();

  @override
  Future<bool> backfillStep() async => (await sync()).backfillStep();

  @override
  Future<void> setSelection(Set<String> appIds) async {
    if (appIds.isEmpty) throw ArgumentError('Mindestens eine App auswählen');
    await db.transaction(() async {
      final apps = await (db.select(db.admobApps)..where((t) => t.publisher.equals(publisherId))).get();
      for (final a in apps) {
        await (db.update(db.admobApps)..where((t) => t.publisher.equals(publisherId) & t.appId.equals(a.appId))).write(
          AdmobAppsCompanion(selected: Value(appIds.contains(a.appId)), acknowledged: const Value(true)),
        );
      }
      await db.setSetting('admob_selection_custom:$publisherId', '1');
    });
  }
}

class RealTransactionsRepository implements TransactionsRepository {
  RealTransactionsRepository({required this.db, required this.project, required this.syncFactory})
    : dao = TxDao(db, project);
  final AppDatabase db;
  final String project;
  final TxDao dao;
  final Future<TxSync> Function() syncFactory;

  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) =>
      dao.page(filter, offset: offset, limit: limit);

  @override
  Future<List<TxDayGroup>> dayGroups(TxFilter filter) => dao.dayGroups(filter);

  @override
  Future<TxAggregate> total(TxFilter filter) => dao.total(filter);

  @override
  Future<TxFacets> facets() => dao.facets();

  @override
  Future<TxRow?> detail(String publicId) => dao.byPublicId(publicId);

  @override
  Future<TxCoverage> coverage() => _status.coverage();

  // Status liest nur aus der DB; der Client wird dafür nie benutzt.
  late final TxSync _status = offlineTxSync(db, project, 'EUR');

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
  }) async => (await syncFactory()).run(
    payers: payers,
    scan: scan,
    forceScan: forceScan,
    deadline: deadline,
    cancel: cancel,
    onProgress: onProgress,
  );
}

/// Lesender Zugriff ohne Client (für den Status ohne gültigen Key).
TxSync offlineTxSync(AppDatabase db, String project, String currency) => TxSync(
  db: db,
  client: RevenueCatClient(apiKey: '', projectId: project),
  project: project,
  reportCurrency: currency,
  owner: 'status',
);
