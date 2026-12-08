import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/repositories/repositories.dart';

class FakeRcRepo implements RevenueCatRepository {
  FakeRcRepo(this.now);
  final DateTime now;
  bool failSeries = false;
  final List<(RcMetric, DateRange, Resolution)> fetches = [];
  final Map<(RcMetric, DateRange, Resolution), RcSeriesSnapshot> _cache = {};
  RcOverviewSnapshot? _overview;

  @override
  Future<RcOverviewSnapshot?> cachedOverview() async => _overview;

  @override
  Future<void> fetchOverview() async => _overview = RcOverviewSnapshot(
    currency: 'EUR',
    fetchedAt: now,
    mrr: 529.38,
    activeSubscriptions: 68,
    activeCustomers28d: 1103,
  );

  @override
  Future<RcSeriesSnapshot?> cachedSeries(RcMetric metric, DateRange range, Resolution resolution) async =>
      _cache[(chartMetricFor(metric), range, resolution)];

  @override
  Future<void> fetchSeries(RcMetric metric, DateRange range, Resolution resolution) async {
    fetches.add((metric, range, resolution));
    if (failSeries) throw const SourceException(ErrorKind.server, source: DataSource.revenueCat, status: 500);
    _cache[(chartMetricFor(metric), range, resolution)] = RcSeriesSnapshot(
      points: [for (final b in bucketsIn(range, resolution)) SeriesPoint(b, 10)],
      excluded: 1,
      fetchedAt: now,
      currency: 'EUR',
    );
  }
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
