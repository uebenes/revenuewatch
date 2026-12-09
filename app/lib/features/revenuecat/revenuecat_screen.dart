/// Bereich RevenueCat (revenuecat-overview): Kacheln aus der Übersicht,
/// eine Kurve der gewählten Kennzahl, Zeitraum und Auflösung.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/sync_status.dart';
import '../../app/connectivity.dart';
import '../../app/sync_policy.dart';
import '../../app/settings.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/metrics.dart';
import '../../domain/net_model.dart';
import '../../domain/periods.dart';
import '../../domain/rc_metrics.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../charts/csv_export.dart';
import '../charts/revenue_chart.dart';
import '../common/area_widgets.dart';
import '../common/common_widgets.dart';
import '../common/data_stand.dart';
import '../common/labels.dart';
import '../connections/connectors.dart';
import '../settings/connection_pages.dart';
import '../rating/rating_service.dart';

/// Frische-Grenze für RevenueCat (data-sync).

/// Tatsächlich angezeigte Auswahl: Aktive Kunden immer 28 Tage / Tag.
({DateRange range, Resolution resolution, bool window28}) effectiveRcSelection(
  RcMetric metric,
  PeriodId period,
  Resolution resolution,
  DateTime now,
) {
  if (metric == RcMetric.activeCustomers) {
    return (range: last28Days(now), resolution: Resolution.day, window28: true);
  }
  final p = isPeriodAvailable(period, now) ? period : PeriodId.lastMonth;
  return (range: periodRange(p, now), resolution: resolution, window28: false);
}

/// Baut Kurvenpunkte je Bucket; fehlende Buckets sind Lücken (nicht 0).
List<ChartPoint> rcChartPoints(
  List<SeriesPoint> series,
  DateRange range,
  Resolution resolution, {
  double? Function(double?)? transform,
}) {
  final byBucket = <DateTime, double?>{for (final p in series) bucketStart(p.date, resolution): p.value};
  return [
    for (final b in bucketsIn(range, resolution))
      ChartPoint(b, transform == null ? byBucket[b] : transform(byBucket[b])),
  ];
}

class RevenueCatScreen extends ConsumerStatefulWidget {
  const RevenueCatScreen({super.key});

  @override
  ConsumerState<RevenueCatScreen> createState() => _RevenueCatScreenState();
}

class _RevenueCatScreenState extends ConsumerState<RevenueCatScreen> {
  RcOverviewSnapshot? _overview;
  RcSeriesSnapshot? _series;
  RcSeriesSnapshot? _gross;
  bool _loading = false;
  SourceException? _seriesError;
  bool _overviewFailed = false;
  final _latest = LatestOnly();
  ProviderSubscription<Object?>? _sub;

  @override
  void initState() {
    super.initState();
    // Wieder online: anstehende Aktualisierung nachholen.
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _load();
    });
    _sub = ref.listenManual(
      settingsProvider.select((s) => (s.selection(AppArea.revenueCat), s.reportCurrency, s.rcStatus, s.demoMode)),
      (_, _) => _load(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _sub?.close();
    super.dispose();
  }

  // Direkt aus den Einstellungen: abgeleitete Provider können im Listener
  // noch den alten Stand liefern.
  AreaSelection get _selection => ref.read(settingsProvider).selection(AppArea.revenueCat);

  RcMetric get _metric => RcMetric.values.asNameMap()[_selection.metric] ?? RcMetric.gross;

  Future<void> _load({bool force = false}) async {
    final repo = ref.read(revenueCatRepositoryProvider);
    if (repo == null || !mounted) return;
    final gen = _latest.begin();
    final sel = _selection;
    final metric = _metric;
    final eff = effectiveRcSelection(metric, sel.period, sel.resolution, ref.read(clockProvider).now());
    // Brutto für die Kacheln im gewählten Zeitraum (unabhängig von der Kennzahl).
    final tileRange = effectiveRcSelection(RcMetric.gross, sel.period, sel.resolution, ref.read(clockProvider).now());

    Future<void> readCache() async {
      final o = await repo.cachedOverview();
      final s = await repo.cachedSeries(metric, eff.range, eff.resolution);
      final g = await repo.cachedSeries(RcMetric.gross, tileRange.range, tileRange.resolution);
      if (!mounted || !_latest.isCurrent(gen)) return;
      setState(() {
        _overview = o;
        _series = s;
        _gross = g;
      });
    }

    await readCache();
    if (!mounted || !_latest.isCurrent(gen)) return;
    final settings = ref.read(settingsProvider);
    // Nur bei nutzbarer Verbindung abrufen (nicht bei historisch/abgelaufen).
    if (!settings.rcUsable) return;
    // Offline: nur Cache anzeigen, Abruf zurückstellen (kein Fehler).
    if (!ref.isOnline) return;
    final now = ref.read(clockProvider).now();
    bool stale(DateTime? t) => isStale(t, now, rcFreshness, force: force);
    final needSeries = stale(_series?.fetchedAt);
    final needGross = metric != RcMetric.gross && metric != RcMetric.net && stale(_gross?.fetchedAt);
    final needOverview = stale(_overview?.fetchedAt);
    if (!needSeries && !needGross && !needOverview) return;
    setState(() {
      _loading = true;
      if (needSeries) _seriesError = null;
    });
    SourceException? seriesError;
    var overviewFailed = false;
    final tracker = ref.read(syncStatusProvider.notifier);
    Future<void> guard(Future<void> Function() f, {bool series = false}) async {
      try {
        // Demodaten zählen nicht in den Sync-Status der echten Quelle.
        await (settings.demoMode ? f() : tracker.track(DataSource.revenueCat, f));
      } on SourceException catch (e) {
        if (series) seriesError = e;
        if (!series) overviewFailed = true;
        if (e.isAuthorization && !settings.demoMode) await ref.read(rcConnectorProvider).markReauthRequired();
      } catch (_) {
        if (series) seriesError = const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);
      }
    }

    // Übersicht und Kurve unabhängig: ein Fehler entfernt das andere nicht.
    if (needOverview) await guard(repo.fetchOverview);
    if (needSeries) await guard(() => repo.fetchSeries(metric, eff.range, eff.resolution), series: true);
    if (needGross) await guard(() => repo.fetchSeries(RcMetric.gross, tileRange.range, tileRange.resolution));
    if (!mounted) return;
    if (!settings.demoMode) {
      final rating = ref.read(ratingServiceProvider);
      if (seriesError != null || overviewFailed) {
        rating.sessionError();
      } else {
        await rating.realFetchSucceeded();
        // Positiver Moment nur nach aktiver Aktualisierung, nie beim Start.
        if (force) unawaited(rating.positiveMoment());
      }
    }
    if (!mounted || !_latest.isCurrent(gen)) return;
    await readCache();
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _loading = false;
      _seriesError = seriesError;
      _overviewFailed = overviewFailed;
    });
  }

  Future<void> _export(List<ChartPoint> points, RcMetric metric, DateRange range, Resolution res, String currency) {
    final demo = ref.read(demoModeProvider);
    final def = rcMetricDefs[metric]!;
    final csv = buildCsv(
      rows: [for (final p in points) CsvRow(p.date, p.value, provisional: p.provisional)],
      metricId: metric.name,
      unit: def.unit == MetricUnit.currency ? currency : def.unit.name,
      resolution: res,
      basis: metric == RcMetric.net ? 'net_model' : 'revenuecat',
      demo: demo,
    );
    return shareCsv(
      context,
      fileName: csvFileName(area: 'revenuecat', metricId: metric.name, range: range, demo: demo),
      csv: csv,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = ref.watch(settingsProvider);
    final sel = ref.watch(selectionProvider(AppArea.revenueCat));
    final net = ref.watch(netModelProvider);
    final now = ref.read(clockProvider).now();
    final metric = _metric;
    final def = rcMetricDefs[metric]!;
    final eff = effectiveRcSelection(metric, sel.period, sel.resolution, now);
    final currency = _series?.currency ?? s.reportCurrency;
    final controller = ref.read(settingsProvider.notifier);
    void select(AreaSelection n) => controller.setSelection(AppArea.revenueCat, n);

    String fmt(double? v, {MetricUnit? unit}) =>
        f.metric(v, unit ?? def.unit, currencyCode: currency, unknown: l.unknownValue);

    // Kacheln
    final grossSeries = metric == RcMetric.gross || metric == RcMetric.net ? _series : _gross;
    final grossSum = grossSeries == null ? null : summarizeSeries(grossSeries.points, RcAggregate.sum);
    final o = _overview;
    final netLabel = l.netModel(vat: compactPercent(net.vatPercent), fee: compactPercent(net.storeFeePercent));
    final tiles = [
      MetricTile(
        label: l.tileGross,
        value: fmt(grossSum, unit: MetricUnit.currency),
      ),
      MetricTile(
        label: l.tileNet,
        value: fmt(net.apply(grossSum), unit: MetricUnit.currency),
        sub: netLabel,
      ),
      MetricTile(
        label: l.tileMrr,
        value: fmt(o?.mrr, unit: MetricUnit.currency),
      ),
      MetricTile(
        label: l.tileSubscriptions,
        value: fmt(o?.activeSubscriptions, unit: MetricUnit.count),
      ),
      MetricTile(
        label: l.tileActiveCustomers,
        value: fmt(o?.activeCustomers28d, unit: MetricUnit.count),
      ),
    ];

    // Kurve
    final series = _series;
    final points = series == null
        ? null
        : rcChartPoints(series.points, eff.range, eff.resolution, transform: metric == RcMetric.net ? net.apply : null);
    final metricName = l.rcMetric(metric);
    ChartLabels? labels;
    if (points != null) {
      final st = chartStats(points);
      labels = ChartLabels(
        metric: metricName,
        formatValue: (v) => fmt(v),
        formatAxis: (v) => def.unit == MetricUnit.currency
            ? f.currency(v, currency, compact: true)
            : def.unit == MetricUnit.percent
            ? f.percent(v, fractionDigits: 0)
            : f.compactNumber(v),
        formatDate: (d) => eff.resolution == Resolution.month ? f.monthYear(d) : f.shortDate(d),
        provisional: l.provisional,
        incomplete: l.incomplete,
        unknown: l.unknownValue,
        summary: l.chartSummary(
          metric: metricName,
          start: f.date(eff.range.start),
          end: f.date(eff.range.end),
          min: fmt(st.min),
          max: fmt(st.max),
          last: fmt(st.last),
        ),
      );
    }

    final stale = _overviewFailed || _seriesError != null;
    final statusLines = <Widget>[
      if (s.rcStatus == SourceStatus.reauthRequired)
        StatusLine(
          icon: Icons.key_off,
          color: Palette.peach,
          text: l.rcReauth,
          action: TextButton(onPressed: () => openRcConnect(context), child: Text(l.reconnect)),
        ),
      if (s.rcStatus == SourceStatus.historical) StatusLine(icon: Icons.history, text: l.historicalBadge),
      if (stale && series != null) StatusLine(icon: Icons.cloud_off, color: Palette.peach, text: l.staleHint),
      if (series != null || !s.demoMode) DataStandLine(series?.fetchedAt ?? _overview?.fetchedAt),
    ];

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ...statusLines,
          const SizedBox(height: 8),
          TileGrid(tiles: tiles),
          const SizedBox(height: 16),
          SelectionBar<RcMetric>(
            metrics: [for (final m in RcMetric.values) MetricOption(m, l.rcMetric(m), l.rcMetricDesc(m))],
            metric: metric,
            onMetric: (m) => select(sel.copyWith(metric: m.name)),
            period: sel.period,
            onPeriod: (p) => select(sel.copyWith(period: p)),
            resolution: eff.resolution,
            onResolution: (r) => select(sel.copyWith(resolution: r)),
            rangeText: l.range(f.date(eff.range.start), f.date(eff.range.end)),
            disabledPeriods: {
              for (final p in PeriodId.values)
                if (!isPeriodAvailable(p, now)) p,
            },
            periodsEnabled: !eff.window28,
            enabledResolutions: eff.window28 ? const {Resolution.day} : Resolution.values.toSet(),
            note: eff.window28 ? l.window28 : null,
          ),
          const SizedBox(height: 12),
          ChartCard(
            points: points,
            labels: labels,
            loading: _loading,
            error: _seriesError == null ? null : l.chartError,
            onRetry: () => _load(force: true),
            footer: [
              if (series != null && series.excluded > 0)
                StatusLine(icon: Icons.content_cut, text: l.excludedPoints(series.excluded)),
              if (metric == RcMetric.net) ...[
                StatusLine(icon: Icons.calculate_outlined, text: netLabel),
                StatusLine(icon: Icons.info_outline, text: l.netModelDisclaimer),
              ],
              if (points != null && points.any((p) => p.hasValue))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const ValueKey('export-csv'),
                    onPressed: () => _export(points, metric, eff.range, eff.resolution, currency),
                    icon: const Icon(Icons.ios_share),
                    label: Text(l.exportCsv),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
