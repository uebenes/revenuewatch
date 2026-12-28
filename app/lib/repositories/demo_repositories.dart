/// Demo-Repositories: nur Speicher, kein Netzwerk, keine Datenbank (demo-mode).
library;

import 'package:dio/dio.dart';

import '../data/tx_dao.dart';
import '../domain/periods.dart';
import '../domain/rc_filters.dart';
import '../domain/ad_analysis.dart';
import '../domain/rc_metrics.dart';
import '../domain/rc_projects.dart';
import '../domain/rc_today.dart';
import '../domain/transactions.dart';
import '../sources/demo/demo_generator.dart';
import '../sources/revenuecat/tx_sync.dart';
import 'multi_project_repository.dart';
import 'repositories.dart';

/// Kennzahlen eines Demo-Projekts (bzw. des Gesamtstands).
class DemoRevenueCatRepository implements RcProjectRepository {
  DemoRevenueCatRepository(this.data, {DateTime Function()? now, IncludedProject? included})
    : now = now ?? DateTime.now,
      included = included ?? const IncludedProject(id: 'demo', name: 'Demo');
  final DemoRcData data;
  final DateTime Function() now;
  @override
  final IncludedProject included;

  @override
  List<IncludedProject> get projects => [included];

  @override
  Future<RcOverviewSnapshot?> cachedOverview({String? project}) async => RcOverviewSnapshot(
    currency: DemoData.currency,
    fetchedAt: data.today,
    mrr: data.overview.mrr,
    activeSubscriptions: data.overview.activeSubscriptions,
    activeCustomers28d: data.overview.activeCustomers28d,
  );

  @override
  Future<void> fetchOverview({String? project, void Function()? onQueued}) async {}

  @override
  Future<RcSeriesSnapshot?> cachedSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  }) async {
    final points = data.rcSeries(chartMetricFor(metric), range, resolution, filter: filter);
    final expected = bucketsIn(range, resolution).length;
    return RcSeriesSnapshot(
      range: range,
      points: points,
      excluded: (expected - points.length).clamp(0, expected),
      fetchedAt: data.today,
      currency: DemoData.currency,
    );
  }

  /// Demodaten gibt es für jeden Zeitraum.
  @override
  Future<RcSeriesSnapshot?> latestSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    String? project,
    bool settled = false,
  }) => cachedSeries(metric, range, resolution);

  @override
  Future<void> fetchSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  }) async {}

  @override
  Future<RcChartFilterOptions> filterOptions(RcMetric metric, {String? project}) async => data.filterOptions(metric);

  @override
  Future<RcTodaySnapshot?> cachedToday({String? project}) async {
    final t = now();
    final today = data.rcToday(t);
    return RcTodaySnapshot(
      date: data.today,
      value: double.parse(today.value.toStringAsFixed(2)),
      source: RcTodaySource.api,
      fetchedAt: t,
      previous: today.previous,
      previousDay: data.rcDaily[RcMetric.gross]![data.today.subtract(const Duration(days: 7))],
    );
  }

  @override
  Future<List<RcTodayCount>> fetchToday({String? project, void Function()? onQueued}) async => const [];
}

class DemoAdMobRepository implements AdMobRepository {
  DemoAdMobRepository(this.data, {DateTime Function()? now})
    : now = now ?? DateTime.now,
      _selected = {for (final a in data.adApps) a.appId};
  final DemoData data;
  final DateTime Function() now;
  Set<String> _selected;

  @override
  Future<AdMobSnapshot> snapshot() async {
    final t = now();
    final at = data.adAt(t);
    return AdMobSnapshot(
      days: at.days(_selected),
      rows: [
        for (final r in at.rows)
          if (_selected.contains(r.appId)) AdRow(r.date, r.appId, r.platform, r.counts),
      ],
      provisional: at.provisional,
      apps: [
        for (final a in data.adApps)
          AdMobApp(
            appId: a.appId,
            name: a.name,
            platform: a.platform,
            selected: _selected.contains(a.appId),
            acknowledged: true,
          ),
      ],
      currency: DemoData.currency,
      currencyMismatch: false,
      timeZone: DemoData.adTimeZone,
      lastOk: data.today,
      recentAt: t,
      lastCompleteDay: at.today.subtract(const Duration(days: 1)),
      backfillDone: true,
    );
  }

  @override
  Future<void> refresh() async {}

  @override
  Future<bool> backfillStep() async => false;

  @override
  Future<void> setSelection(Set<String> appIds) async => _selected = {...appIds};
}

class DemoTransactionsRepository implements TransactionsRepository {
  DemoTransactionsRepository(this.data);
  final DemoData data;

  Iterable<TxRow> _filter(TxFilter f) {
    final q = f.query.trim().toLowerCase();
    return data.transactions.where(
      (t) =>
          (f.project == null || t.project == f.project) &&
          (f.start == null || t.date.compareTo(f.start!) >= 0) &&
          (f.end == null || t.date.compareTo(f.end!) <= 0) &&
          (f.store == null || t.store == f.store) &&
          (f.type == null || t.type == f.type) &&
          (f.country == null || t.country == f.country) &&
          (f.status == null || t.status == f.status) &&
          (f.product == null || t.product == f.product) &&
          (q.isEmpty ||
              [t.product, t.transactionId, t.customerRef, t.publicId].any((s) => s.toLowerCase().contains(q))),
    );
  }

  static TxAggregate _aggregate(Iterable<TxRow> rows) {
    double? sum;
    final others = <String, double>{};
    var n = 0;
    for (final r in rows) {
      n++;
      if (r.amountReport != null) {
        sum = (sum ?? 0) + r.amountReport!;
      } else if (r.amount != null && r.currency != null) {
        others[r.currency!] = (others[r.currency!] ?? 0) + r.amount!;
      }
    }
    return TxAggregate(count: n, reportSum: sum, otherCurrencies: others);
  }

  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) async =>
      _filter(filter).skip(offset).take(limit).toList();

  @override
  Future<List<TxDayGroup>> dayGroups(TxFilter filter) async {
    final byDay = <String, List<TxRow>>{};
    for (final r in _filter(filter)) {
      (byDay[r.date] ??= []).add(r);
    }
    final keys = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final k in keys) TxDayGroup(k, _aggregate(byDay[k]!))];
  }

  @override
  Future<TxAggregate> total(TxFilter filter) async => _aggregate(_filter(filter));

  @override
  Future<TxPeriodSummary> summary(TxFilter filter, String currency) async {
    final rows = _filter(filter).toList();
    final byProduct = <String, double>{};
    for (final r in rows) {
      if (r.status != TxStatus.paid || r.amountReport == null || r.reportCurrency != currency) continue;
      byProduct[r.product] = (byProduct[r.product] ?? 0) + r.amountReport!;
    }
    final products = [for (final e in byProduct.entries) TxProductSum(e.key, e.value)]
      ..sort((a, b) {
        final c = b.revenue.compareTo(a.revenue);
        return c != 0 ? c : a.product.compareTo(b.product);
      });
    return TxPeriodSummary.of([for (final r in rows) (r.type, r.status, 1)], products.take(topProductCount).toList());
  }

  @override
  Future<TxFacets> facets({String? project}) async {
    List<String> sorted(Iterable<String?> v) => v.whereType<String>().toSet().toList()..sort();
    final rows = data.transactions.where((t) => project == null || t.project == project);
    return TxFacets(
      stores: sorted(rows.map((t) => t.store)),
      countries: sorted(rows.map((t) => t.country)),
      types: rows.map((t) => t.type).toSet().toList()..sort((a, b) => a.index.compareTo(b.index)),
      products: sorted(rows.map((t) => t.product)),
    );
  }

  @override
  Future<TxRow?> detail(String publicId, {String? project}) async {
    for (final t in data.transactions) {
      if (t.publicId == publicId && (project == null || t.project == project)) return t;
    }
    return null;
  }

  @override
  Future<TxCoverage> coverage() async => TxCoverage(
    lastPayers: data.today,
    lastComplete: data.today,
    complete: true,
    scanPending: false,
    scanChecked: 0,
    scanListed: 0,
    running: false,
    // Demo: Fortschritt in Zahlern, nie ein Hinweis auf fehlende Berechtigungen.
    countsPayers: true,
  );

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  }) async => const TxSyncResult(TxSyncOutcome.completed);
}
