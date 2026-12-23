import 'package:dio/dio.dart' show CancelToken;
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_filters.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/domain/rc_projects.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/domain/rc_today.dart';
import 'package:revenuewatch/repositories/repositories.dart';

class FakeRcRepo implements RevenueCatRepository {
  FakeRcRepo(this.now);

  @override
  List<IncludedProject> get projects => const [IncludedProject(id: 'p', name: 'P')];

  /// Übersicht nicht abrufbar.
  bool failOverview = false;
  final DateTime now;
  bool failSeries = false;
  final List<(RcMetric, DateRange, Resolution)> fetches = [];
  final List<(RcMetric, DateRange, Resolution, RcFilterSelection)> filteredFetches = [];
  final Map<(RcMetric, DateRange, Resolution, RcFilterSelection), RcSeriesSnapshot> _cache = {};
  RcOverviewSnapshot? _overview;

  /// Heute-Wert nach fetchToday; null = API ohne Punkt.
  double? todayValue = 12.5;

  /// Vorwochenwert bis zur gleichen Uhrzeit; gesetzt → Delta.
  double? todayPrevious;
  RcTodaySnapshot? _today;
  int todayFetches = 0;
  bool failToday = false;
  RcChartFilterOptions options = RcChartFilterOptions.empty;
  final Map<RcMetric, int> optionCalls = {};
  final Set<RcMetric> failingMetrics = {};

  /// Wert je Kennzahl und Bucket; Standard 10. null = Lücke.
  double? Function(RcMetric metric, DateTime bucket, RcFilterSelection filter)? valueOf;

  @override
  Future<RcOverviewSnapshot?> cachedOverview({String? project}) async => _overview;

  @override
  Future<void> fetchOverview({String? project}) async {
    if (failOverview) throw const SourceException(ErrorKind.server, source: DataSource.revenueCat, status: 500);
    _overview = RcOverviewSnapshot(
      currency: 'EUR',
      fetchedAt: now,
      mrr: 529.38,
      activeSubscriptions: 68,
      activeCustomers28d: 1103,
    );
  }

  @override
  Future<RcSeriesSnapshot?> cachedSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  }) async => _cache[(chartMetricFor(metric), range, resolution, filter)];

  @override
  Future<void> fetchSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  }) async {
    fetches.add((metric, range, resolution));
    filteredFetches.add((metric, range, resolution, filter));
    if (failSeries || failingMetrics.contains(metric)) {
      throw const SourceException(ErrorKind.server, source: DataSource.revenueCat, status: 500);
    }
    _cache[(chartMetricFor(metric), range, resolution, filter)] = RcSeriesSnapshot(
      points: [
        for (final b in bucketsIn(range, resolution))
          if (valueOf == null) SeriesPoint(b, 10) else if (valueOf!(metric, b, filter) case final v?) SeriesPoint(b, v),
      ],
      excluded: 1,
      fetchedAt: now,
      currency: 'EUR',
    );
  }

  @override
  Future<RcChartFilterOptions> filterOptions(RcMetric metric, {String? project}) async {
    optionCalls[metric] = (optionCalls[metric] ?? 0) + 1;
    return options;
  }

  @override
  Future<RcTodaySnapshot?> cachedToday({String? project}) async => _today;

  /// Ergebnis des Abgleichs nach fetchToday (Transaktionen laut API und Index).
  RcTodayCount? todayCount;

  @override
  Future<List<RcTodayCount>> fetchToday({String? project}) async {
    todayFetches++;
    if (failToday) throw const SourceException(ErrorKind.network, source: DataSource.revenueCat);
    _today = RcTodaySnapshot(
      date: dateOnly(now),
      value: todayValue,
      source: RcTodaySource.api,
      fetchedAt: now,
      delta: todayPrevious == null || todayValue == null ? null : computeDelta(todayValue!, todayPrevious!),
    );
    return [?todayCount];
  }
}

/// Ein Projekt für die Summe über mehrere Projekte.
class FakeRcPart extends FakeRcRepo implements RcProjectRepository {
  FakeRcPart(super.now, this.included);

  @override
  final IncludedProject included;

  @override
  List<IncludedProject> get projects => [included];

  /// Index-Stand für das Heute-Delta; Standard: nicht vollständig geprüft.
  RcTodayIndex index = const RcTodayIndex(
    current: PaidSum(sum: 0, otherCurrency: 0),
    previous: PaidSum(sum: 0, otherCurrency: 0),
    complete: false,
    lastPayers: null,
  );

  @override
  Future<RcTodayIndex> todayIndex() async => index;
}

class FakeAdRepo implements AdMobRepository {
  FakeAdRepo({required this.days, this.currency = 'EUR', this.timeZone = 'UTC', DateTime? lastOk})
    : lastOk = lastOk ?? DateTime.now().toUtc();
  final Map<DateTime, AdCounts> days;
  final String currency;
  final String timeZone;
  final DateTime lastOk;
  int refreshes = 0;

  @override
  Future<AdMobSnapshot> snapshot() async => AdMobSnapshot(
    days: days,
    provisional: const {},
    apps: const [AdMobApp(appId: 'a', name: 'A', platform: 'Android', selected: true, acknowledged: true)],
    currency: currency,
    currencyMismatch: false,
    timeZone: timeZone,
    lastOk: lastOk,
    backfillDone: true,
  );

  @override
  Future<void> refresh() async => refreshes++;

  @override
  Future<bool> backfillStep() async => false;

  @override
  Future<void> setSelection(Set<String> appIds) async {}
}

/// Transaktionsindex ohne Zeilen, dessen Sync sofort fertig ist (für Tests,
/// die den RevenueCat-Bereich öffnen, aber keine Transaktionen prüfen).
class IdleTxRepo implements TransactionsRepository {
  int syncs = 0;
  DateTime? lastPayers;

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    String? project,
  }) async {
    syncs++;
    if (payers) lastPayers = DateTime.now().toUtc();
    return const TxSyncResult(TxSyncOutcome.completed);
  }

  @override
  Future<TxCoverage> coverage() async => TxCoverage(
    lastPayers: lastPayers,
    lastComplete: lastPayers,
    complete: true,
    scanPending: false,
    scanChecked: 0,
    scanListed: 0,
    running: false,
  );

  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) async => const [];
  @override
  Future<List<TxDayGroup>> dayGroups(TxFilter filter) async => const [];
  @override
  Future<TxAggregate> total(TxFilter filter) async => const TxAggregate(count: 0, reportSum: null, otherCurrencies: {});
  @override
  Future<TxFacets> facets({String? project}) async => const TxFacets(stores: [], countries: [], types: []);
  @override
  Future<TxRow?> detail(String publicId, {String? project}) async => null;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}
