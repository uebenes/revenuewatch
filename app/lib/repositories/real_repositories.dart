/// Repositories für echte Quellen: lesen aus drift, schreiben per Sync.
library;

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../core/errors.dart';
import '../core/rate_limiter.dart';
import '../data/database.dart';
import '../data/tx_dao.dart';
import '../domain/ad_analysis.dart';
import '../domain/metrics.dart';
import '../domain/periods.dart';
import '../domain/rc_filters.dart';
import '../domain/rc_metrics.dart';
import '../domain/rc_today.dart';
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

  String _chartKey(RcMetric metric) => chartMetricFor(metric).name;

  /// Gesendete Filter: nur unterstützte Dimensionen mit Werten aus den Options.
  Future<List<Map<String, Object?>>?> _apiFilters(RcMetric metric, RcFilterSelection filter) async {
    if (filter.isEmpty) return null;
    return filter.toApi(await _cachedOptions(metric) ?? RcChartFilterOptions.empty);
  }

  @override
  Future<RcSeriesSnapshot?> cachedSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
  }) async {
    final chartKey = _chartKey(metric);
    final key = rcFilterKey(await _apiFilters(metric, filter));
    final meta =
        await (db.select(db.rcChartFetches)..where(
              (t) =>
                  t.project.equals(project) &
                  t.chart.equals(chartKey) &
                  t.resolution.equals(resolution.name) &
                  t.currency.equals(currency) &
                  t.filterKey.equals(key) &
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
                    t.filterKey.equals(key) &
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
  Future<void> fetchSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
  }) async {
    final def = rcMetricDefs[chartMetricFor(metric)]!;
    final filters = await _apiFilters(metric, filter);
    final json = await (await client()).chart(
      def.chart,
      start: isoDate(range.start),
      end: isoDate(range.end),
      resolution: rcResolutionCode(resolution),
      currency: currency,
      selectors: def.selectors,
      filters: filters,
    );
    final now = clock.now();
    // Unvollständige Punkte (z. B. heute) werden hier ausgeschlossen und nie
    // gespeichert; der Heute-Wert liegt getrennt in rc_today.
    final result = extractRcPoints(json, def.measure, range, cohortMaturity: def.cohortMaturity, today: now);
    final chartKey = _chartKey(metric);
    final key = rcFilterKey(filters);
    final stamp = now.millisecondsSinceEpoch;
    // Ganze Antwort in einer Transaktion: kein Teilstand bei Abbruch.
    await db.transaction(() async {
      await (db.delete(db.rcChartPoints)..where(
            (t) =>
                t.project.equals(project) &
                t.chart.equals(chartKey) &
                t.resolution.equals(resolution.name) &
                t.currency.equals(currency) &
                t.filterKey.equals(key) &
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
                filterKey: Value(key),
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
              filterKey: Value(key),
            ),
          );
    });
  }

  // ---- Filter-Optionen ----

  Future<RcChartOption?> _optionsRow(RcMetric metric) => (db.select(
    db.rcChartOptions,
  )..where((t) => t.project.equals(project) & t.chart.equals(_chartKey(metric)))).getSingleOrNull();

  Future<RcChartFilterOptions?> _cachedOptions(RcMetric metric) async {
    final row = await _optionsRow(metric);
    if (row == null) return null;
    try {
      return RcChartFilterOptions.fromJson((jsonDecode(row.json) as Map).cast<String, Object?>());
    } on Object {
      return null;
    }
  }

  @override
  Future<RcChartFilterOptions> filterOptions(RcMetric metric) async {
    final row = await _optionsRow(metric);
    final now = clock.now();
    final fresh =
        row != null &&
        now.difference(DateTime.fromMillisecondsSinceEpoch(row.fetchedAt, isUtc: true)) < rcOptionsMaxAge;
    if (!fresh) {
      try {
        final json = await (await client()).options(rcMetricDefs[chartMetricFor(metric)]!.chart);
        await db
            .into(db.rcChartOptions)
            .insertOnConflictUpdate(
              RcChartOptionsCompanion.insert(
                project: project,
                chart: _chartKey(metric),
                json: jsonEncode(json),
                fetchedAt: now.millisecondsSinceEpoch,
              ),
            );
      } on SourceException {
        // Letzter Stand bleibt; ohne Stand keine Filter.
      }
    }
    return await _cachedOptions(metric) ?? RcChartFilterOptions.empty;
  }

  // ---- Heute ----

  @override
  Future<RcTodayCount?> fetchToday() async {
    final today = dateOnly(clock.now());
    final def = rcMetricDefs[RcMetric.gross]!;
    final json = await (await client()).chart(
      def.chart,
      start: isoDate(today),
      end: isoDate(today),
      resolution: rcResolutionCode(Resolution.day),
      currency: currency,
    );
    await db
        .into(db.rcToday)
        .insertOnConflictUpdate(
          RcTodayCompanion.insert(
            project: project,
            currency: currency,
            date: isoDate(today),
            value: Value(rcTodayValue(json, def.measure, today)),
            fetchedAt: clock.now().millisecondsSinceEpoch,
          ),
        );
    return RcTodayCount(
      day: today,
      api: rcTodayValue(json, rcTransactionsMeasure, today)?.round(),
      index: await TxDao(db, project).countPurchased(today, today.add(const Duration(days: 1))),
    );
  }

  @override
  Future<RcTodaySnapshot?> cachedToday() async {
    final now = clock.now().toUtc();
    final today = dateOnly(now);
    final row =
        await (db.select(db.rcToday)
              ..where((t) => t.project.equals(project) & t.currency.equals(currency) & t.date.equals(isoDate(today))))
            .getSingleOrNull();
    if (row == null) return null;
    final dao = TxDao(db, project);
    final current = await dao.paidSum(today, now, currency);
    final weekAgo = today.subtract(const Duration(days: 7));
    final previous = await dao.paidSum(weekAgo, now.subtract(const Duration(days: 7)), currency);
    final coverage = await _indexCoverage();
    final delta = todayDelta(
      current: current,
      previous: previous,
      indexComplete: coverage.complete,
      lastPayers: coverage.lastPayers,
      now: now,
    );
    final fetchedAt = DateTime.fromMillisecondsSinceEpoch(row.fetchedAt, isUtc: true);
    final apiValue = row.value;
    if (apiValue != null) {
      return RcTodaySnapshot(
        date: today,
        value: apiValue,
        source: RcTodaySource.api,
        fetchedAt: fetchedAt,
        delta: delta,
      );
    }
    // Rückfall: API ohne Punkt für heute → Summe der bezahlten Käufe des UTC-Tages.
    final day = await dao.paidSum(today, today.add(const Duration(days: 1)), currency);
    return RcTodaySnapshot(
      date: today,
      value: day.sum,
      source: RcTodaySource.transactionIndex,
      fetchedAt: fetchedAt,
      otherCurrencyPurchases: day.otherCurrency,
      delta: delta,
    );
  }

  Future<({bool complete, DateTime? lastPayers})> _indexCoverage() async {
    final rows = await (db.select(db.rcSyncState)..where((t) => t.project.equals(project))).get();
    bool complete = false;
    DateTime? payers;
    for (final r in rows) {
      if (r.mode == 'full') complete = r.coverageComplete;
      if (r.mode == 'quick' && r.lastOk != null) payers = DateTime.fromMillisecondsSinceEpoch(r.lastOk!, isUtc: true);
    }
    return (complete: complete, lastPayers: payers);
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
    final adRows = <AdRow>[];
    if (selected.isNotEmpty) {
      final rows = await (db.select(
        db.admobDaily,
      )..where((t) => t.publisher.equals(publisherId) & t.appId.isIn(selected))).get();
      for (final r in rows) {
        final d = parseIsoDate(r.date);
        if (!days.containsKey(d)) continue; // nur abgedeckte Tage
        currencies.add(r.currency);
        final micros = r.earningsMicros ?? 0;
        final counts = AdCounts(
          earningsMicros: micros,
          androidMicros: r.platform == 'ANDROID' ? micros : 0,
          iosMicros: r.platform == 'IOS' ? micros : 0,
          impressions: r.impressions ?? 0,
          requests: r.requests ?? 0,
          matched: r.matched ?? 0,
          clicks: r.clicks ?? 0,
        );
        days[d] = days[d]! + counts;
        adRows.add(AdRow(d, r.appId, r.platform, counts));
      }
    }
    final currency = state?.currency ?? (currencies.length == 1 ? currencies.single : 'EUR');
    DateTime? ms(int? v) => v == null ? null : DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    DateTime? d(String? v) => v == null ? null : parseIsoDate(v);
    return AdMobSnapshot(
      days: days,
      rows: adRows,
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
