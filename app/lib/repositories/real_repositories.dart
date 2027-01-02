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
import '../domain/rc_projects.dart';
import '../domain/rc_today.dart';
import '../domain/transactions.dart';
import '../sources/admob/admob_sync.dart';
import '../sources/revenuecat/rc_client.dart';
import '../sources/revenuecat/tx_sync.dart';
import 'multi_project_repository.dart';
import 'repositories.dart';

/// Kennzahlen eines Projekts. Mehrere Projekte fasst
/// [MultiProjectRevenueCatRepository] zusammen.
class RealRevenueCatRepository implements RcProjectRepository {
  RealRevenueCatRepository({
    required this.db,
    required this.project,
    required this.currency,
    required this.client,
    IncludedProject? included,
    Clock? clock,
  }) : clock = clock ?? const SystemClock(),
       included = included ?? IncludedProject(id: project, name: project);

  final AppDatabase db;
  final String project;
  final String currency;
  @override
  final IncludedProject included;

  @override
  List<IncludedProject> get projects => [included];

  /// Erzeugt den Client erst beim ersten Abruf (Key aus dem sicheren Speicher).
  final Future<RevenueCatClient> Function() client;
  final Clock clock;

  @override
  Future<RcOverviewSnapshot?> cachedOverview({String? project}) async {
    final r = await (db.select(
      db.rcOverview,
    )..where((t) => t.project.equals(this.project) & t.currency.equals(currency))).getSingleOrNull();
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
  Future<void> fetchOverview({String? project, void Function()? onQueued}) async {
    final json = await (await client()).overview(currency: currency, onQueued: onQueued);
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
            project: this.project,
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
    String? project,
  }) async {
    final chartKey = _chartKey(metric);
    final key = rcFilterKey(await _apiFilters(metric, filter));
    final meta =
        await (db.select(db.rcChartFetches)..where(
              (t) =>
                  t.project.equals(this.project) &
                  t.chart.equals(chartKey) &
                  t.resolution.equals(resolution.name) &
                  t.currency.equals(currency) &
                  t.filterKey.equals(key) &
                  t.rangeStart.equals(isoDate(range.start)) &
                  t.rangeEnd.equals(isoDate(range.end)),
            ))
            .getSingleOrNull();
    return meta == null ? null : _snapshot(meta);
  }

  @override
  Future<RcSeriesSnapshot?> latestSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    String? project,
    bool settled = false,
  }) async {
    final exact = await cachedSeries(metric, range, resolution);
    if (exact != null) return exact;
    final fetches =
        await (db.select(db.rcChartFetches)
              ..where(
                (t) =>
                    t.project.equals(this.project) &
                    t.chart.equals(_chartKey(metric)) &
                    t.resolution.equals(resolution.name) &
                    t.currency.equals(currency) &
                    t.filterKey.equals('') &
                    t.rangeEnd.isSmallerThanValue(isoDate(range.end)),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.rangeEnd), (t) => OrderingTerm.desc(t.fetchedAt)]))
            .get();
    // Perioden statt Tage: Zwölf Monate haben 365 oder 366 Tage.
    final periods = bucketsIn(range, resolution).length;
    for (final f in fetches) {
      if (bucketsIn(_rangeOf(f), resolution).length == periods) return _snapshot(f);
    }
    return null;
  }

  static DateRange _rangeOf(RcChartFetche f) => DateRange(parseIsoDate(f.rangeStart), parseIsoDate(f.rangeEnd));

  /// Punkte eines gespeicherten Abrufs.
  Future<RcSeriesSnapshot> _snapshot(RcChartFetche meta) async {
    final rows =
        await (db.select(db.rcChartPoints)
              ..where(
                (t) =>
                    t.project.equals(meta.project) &
                    t.chart.equals(meta.chart) &
                    t.resolution.equals(meta.resolution) &
                    t.currency.equals(meta.currency) &
                    t.filterKey.equals(meta.filterKey) &
                    t.date.isBetweenValues(meta.rangeStart, meta.rangeEnd),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.date)]))
            .get();
    return RcSeriesSnapshot(
      range: _rangeOf(meta),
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
    String? project,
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
                t.project.equals(this.project) &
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
                project: this.project,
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
              project: this.project,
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
  Future<RcChartFilterOptions> filterOptions(RcMetric metric, {String? project}) async {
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
                project: this.project,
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
  Future<List<RcTodayCount>> fetchToday({String? project, void Function()? onQueued}) async {
    final today = dateOnly(clock.now());
    final def = rcMetricDefs[RcMetric.gross]!;
    final json = await (await client()).chart(
      def.chart,
      start: isoDate(today),
      end: isoDate(today),
      resolution: rcResolutionCode(Resolution.day),
      currency: currency,
      onQueued: onQueued,
    );
    await db
        .into(db.rcToday)
        .insertOnConflictUpdate(
          RcTodayCompanion.insert(
            project: this.project,
            currency: currency,
            date: isoDate(today),
            value: Value(rcTodayValue(json, def.measure, today)),
            fetchedAt: clock.now().millisecondsSinceEpoch,
          ),
        );
    return [
      RcTodayCount(
        project: this.project,
        day: today,
        api: rcTodayValue(json, rcTransactionsMeasure, today)?.round(),
        index: await TxDao(db, this.project).countPurchased(today, today.add(const Duration(days: 1))),
      ),
    ];
  }

  @override
  Future<RcTodaySnapshot?> cachedToday({String? project}) async {
    final now = clock.now().toUtc();
    final today = dateOnly(now);
    final row =
        await (db.select(db.rcToday)..where(
              (t) => t.project.equals(this.project) & t.currency.equals(currency) & t.date.equals(isoDate(today)),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    final fetchedAt = DateTime.fromMillisecondsSinceEpoch(row.fetchedAt, isUtc: true);
    final basis = await _todayBasis(today, fetchedAt);
    final previous = rcTodayPrevious(basis, fetchedAt);
    final apiValue = row.value;
    if (apiValue != null) {
      return RcTodaySnapshot(
        date: today,
        value: apiValue,
        source: RcTodaySource.api,
        fetchedAt: fetchedAt,
        previous: previous,
        previousDay: basis.dayRevenue,
      );
    }
    // Ohne gültigen Key ist auch der Index nicht mehr aktuell: Wert fehlt.
    if (!included.usable) return null;
    // Rückfall: API ohne Punkt für heute → Summe der bezahlten Käufe des UTC-Tages.
    final day = await TxDao(db, this.project).paidSum(today, today.add(const Duration(days: 1)), currency);
    return RcTodaySnapshot(
      date: today,
      value: day.sum,
      source: RcTodaySource.transactionIndex,
      fetchedAt: fetchedAt,
      otherCurrencyPurchases: day.otherCurrency,
      previous: previous,
      previousDay: basis.dayRevenue,
    );
  }

  /// Grundlage des Vergleichswerts, wenn der Heute-Wert den Stand [asOf] hat.
  /// Der Tagesumsatz kommt direkt aus den gespeicherten Punkten, unabhängig vom
  /// abgerufenen Zeitraum: Er liegt so auch beim ersten Start eines Tages vor.
  Future<RcTodayBasis> _todayBasis(DateTime today, DateTime asOf) async {
    const week = Duration(days: 7);
    final day = today.subtract(week);
    final dao = TxDao(db, project);
    final point =
        await (db.select(db.rcChartPoints)..where(
              (t) =>
                  t.project.equals(project) &
                  t.chart.equals(_chartKey(RcMetric.gross)) &
                  t.resolution.equals(Resolution.day.name) &
                  t.currency.equals(currency) &
                  t.filterKey.equals('') &
                  t.date.equals(isoDate(day)),
            ))
            .getSingleOrNull();
    DateTime? payers;
    DateTime? scan;
    var complete = false;
    DateTime? at(int? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    for (final r in await (db.select(db.rcSyncState)..where((t) => t.project.equals(project))).get()) {
      if (r.mode == 'full') {
        complete = r.coverageComplete;
        scan = at(r.lastOk); // Beginn des letzten fehlerfreien Durchlaufs
      }
      if (r.mode == 'quick') payers = at(payersStartedAt(r));
    }
    return RcTodayBasis(
      day: day,
      dayRevenue: point == null || point.incomplete ? null : point.value,
      indexUntil: (await dao.paidSum(day, asOf.subtract(week), currency)).sum,
      indexDay: (await dao.paidSum(day, day.add(const Duration(days: 1)), currency)).sum,
      indexComplete: complete,
      payersSince: payers,
      scanSince: scan,
    );
  }
}

class RealAdMobRepository implements AdMobRepository {
  RealAdMobRepository({
    required this.db,
    required this.publisherId,
    required this.sync,
    this.currency,
    this.clock = const SystemClock(),
  });
  final AppDatabase db;
  final Clock clock;
  final String publisherId;

  /// Berichtswährung der App; null = nicht prüfen.
  final String? currency;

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
    final today = todayInZone(state?.timezone, clock.now());
    final recentFrom = isoDate(today.subtract(const Duration(days: correctionDays - 1)));
    final fetchedAt = db.admobDaily.fetchedAt.max();
    final recent =
        await (db.selectOnly(db.admobDaily)
              ..addColumns([fetchedAt])
              ..where(
                db.admobDaily.publisher.equals(publisherId) & db.admobDaily.date.isBiggerOrEqualValue(recentFrom),
              ))
            .map((r) => r.read(fetchedAt))
            .getSingle();
    final currencies = <String>{};
    final foreign = <DateTime>{};
    final adRows = <AdRow>[];
    if (selected.isNotEmpty) {
      final rows = await (db.select(
        db.admobDaily,
      )..where((t) => t.publisher.equals(publisherId) & t.appId.isIn(selected))).get();
      for (final r in rows) {
        final d = parseIsoDate(r.date);
        if (!days.containsKey(d)) continue; // nur abgedeckte Tage
        currencies.add(r.currency);
        // Rest in einer früheren Berichtswährung: nie mitsummieren.
        if (state?.currency != null && r.currency != state!.currency) {
          foreign.add(d);
          continue;
        }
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
    days.removeWhere((d, _) => foreign.contains(d));
    adRows.removeWhere((r) => foreign.contains(r.date));
    final stored = state?.currency ?? (currencies.length == 1 ? currencies.single : 'EUR');
    final requested = await db.getSetting(admobRequestedCurrencyKey(publisherId)) ?? state?.currency;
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
      currency: stored,
      currencyMismatch: currencies.length > 1,
      currencyOutdated: currency != null && requested != null && requested != currency,
      timeZone: state?.timezone,
      lastOk: ms(state?.lastOk),
      recentAt: ms(recent),
      hasGaps: coverageGaps(days.keys.toSet(), today).isNotEmpty,
      lastCompleteDay: d(state?.lastCompleteDay),
      lastError: state?.lastError,
      lastErrorAt: ms(state?.lastErrorAt),
      backfillDone: state != null && storedHistoryComplete(state, today),
      backfillCursor: d(state?.backfillCursor),
      oldestData: d(state?.oldestData),
    );
  }

  Future<void>? _refreshing;

  /// Gleichzeitige Aufrufer (Übersicht, Bereich AdMob) teilen einen Abruf.
  @override
  Future<void> refresh() => _refreshing ??= () async {
    await (await sync()).refreshRecent();
  }().whenComplete(() => _refreshing = null);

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

/// Transaktionen aller einbezogenen Projekte: gemeinsam gelesen, nacheinander
/// synchronisiert (design.md Entscheidungen 5 und 7).
class RealTransactionsRepository implements TransactionsRepository {
  RealTransactionsRepository({required this.db, required this.projects, required this.syncFactory})
    : dao = TxDao.forProjects(db, [for (final p in projects) p.id]);
  final AppDatabase db;
  final List<IncludedProject> projects;
  final TxDao dao;
  final Future<TxSync> Function(String project) syncFactory;

  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) =>
      dao.page(filter, offset: offset, limit: limit);

  @override
  Future<List<TxDayGroup>> dayGroups(TxFilter filter) => dao.dayGroups(filter);

  @override
  Future<TxAggregate> total(TxFilter filter) => dao.total(filter);

  @override
  Future<TxPeriodSummary> summary(TxFilter filter, String currency) => dao.summary(filter, currency);

  @override
  Future<TxFacets> facets({String? project}) => dao.facets(project: project);

  @override
  Future<TxRow?> detail(String publicId, {String? project}) => dao.byPublicId(publicId, project: project);

  final Map<String, SourceException> _rejected = {};

  // Status liest nur aus der DB; der Client wird dafür nie benutzt.
  late final Map<String, TxSync> _status = {for (final p in projects) p.id: offlineTxSync(db, p.id, 'EUR')};

  @override
  Future<TxCoverage> coverage() async =>
      TxCoverage.combine([for (final p in projects) (p, await _status[p.id]!.coverage())]);

  /// Projekte mit gültigem Key, ältester Stand zuerst (nie = zuerst), damit
  /// bei knappem Budget keines dauerhaft übergangen wird.
  Future<List<String>> _order(DateTime? Function(TxCoverage) at) async {
    final entries = [
      for (final p in projects)
        if (p.usable) (p.id, at(await _status[p.id]!.coverage())),
    ];
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return [for (final e in stableSorted(entries, (a, b) => (a.$2 ?? epoch).compareTo(b.$2 ?? epoch))) e.$1];
  }

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  }) async {
    // Nach einem Autorisierungsfehler keine Wiederholung für dieses Projekt;
    // ein neuer Key erzeugt ein neues Repository.
    final errors = <String, SourceException>{..._rejected};
    var added = 0;
    var completed = 0;

    /// Beginn des Schritts „Heute“ je Projekt; seither geprüfte Kunden werden
    /// in den Phasen danach nicht erneut geprüft.
    final since = <String, int?>{};

    /// Bearbeitet die Projekte einer Phase; liefert ein Ergebnis, wenn der
    /// ganze Lauf endet (Abbruch, Budget, Sperre, kein Netz).
    Future<TxSyncResult?> phase(List<String> order, TxSyncPhase phase) async {
      for (final id in order) {
        if (!(projects?.contains(id) ?? true) || errors.containsKey(id)) continue;
        TxSyncResult r;
        try {
          r = await (await syncFactory(id)).run(
            today: phase == TxSyncPhase.today,
            payers: phase == TxSyncPhase.payers,
            scan: phase == TxSyncPhase.scan,
            forceScan: forceScan,
            checkedSince: since[id],
            deadline: deadline,
            cancel: cancel,
            onProgress: onProgress == null ? null : (p) => onProgress(p.forProject(id)),
          );
        } on SourceException catch (e) {
          // Key nicht lesbar: nur dieses Projekt überspringen.
          r = TxSyncResult(TxSyncOutcome.failed, error: e);
        }
        added += r.newTransactions;
        switch (r.outcome) {
          case TxSyncOutcome.completed:
            if (phase == TxSyncPhase.today) {
              since[id] = r.startedAt;
            } else {
              completed++;
            }
          case TxSyncOutcome.failed:
            final e = r.error ?? const SourceException(ErrorKind.unknown, source: DataSource.revenueCat);
            errors[id] = e;
            if (e.isAuthorization) _rejected[id] = e;
            // Ohne Netz scheitern auch die übrigen Projekte.
            if (e.kind == ErrorKind.network) {
              return TxSyncResult(TxSyncOutcome.failed, newTransactions: added, error: e, errors: errors);
            }
          case TxSyncOutcome.partial || TxSyncOutcome.cancelled || TxSyncOutcome.locked:
            return TxSyncResult(r.outcome, newTransactions: added, errors: errors);
        }
      }
      return null;
    }

    if (payers) {
      // Heutige Käufe aller Projekte vor den Zahlern des ersten.
      final order = await _order((c) => c.lastPayers);
      final stop = await phase(order, TxSyncPhase.today) ?? await phase(order, TxSyncPhase.payers);
      if (stop != null) return stop;
    }
    if (scan) {
      final stop = await phase(await _order((c) => c.lastComplete), TxSyncPhase.scan);
      if (stop != null) return stop;
    }
    // Fehler einzelner Projekte beenden nur deren Teil.
    return completed == 0 && errors.isNotEmpty
        ? TxSyncResult(TxSyncOutcome.failed, newTransactions: added, error: errors.values.first, errors: errors)
        : TxSyncResult(TxSyncOutcome.completed, newTransactions: added, errors: errors);
  }
}

/// Sortierung mit fester Reihenfolge bei Gleichstand (List.sort ist nicht stabil).
List<T> stableSorted<T>(List<T> list, int Function(T a, T b) compare) {
  final indexed = list.indexed.toList()
    ..sort((a, b) {
      final c = compare(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final e in indexed) e.$2];
}

/// Lesender Zugriff ohne Client (für den Status ohne gültigen Key).
TxSync offlineTxSync(AppDatabase db, String project, String currency) => TxSync(
  db: db,
  client: RevenueCatClient(apiKey: '', projectId: project),
  project: project,
  reportCurrency: currency,
  owner: 'status',
);
