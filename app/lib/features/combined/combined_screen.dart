/// Bereich Gesamt (combined-overview): Abo-Umsatz + Werbeeinnahmen als
/// gestapelte Kurve, Kacheln, Hinweise zu Basis, Zeitzone und Währung.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/sync_status.dart';
import '../../app/connectivity.dart';
import '../../app/sync_policy.dart';
import '../../app/settings.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/combined.dart';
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

class CombinedScreen extends ConsumerStatefulWidget {
  const CombinedScreen({super.key});

  @override
  ConsumerState<CombinedScreen> createState() => _CombinedScreenState();
}

class _CombinedScreenState extends ConsumerState<CombinedScreen> {
  RcSeriesSnapshot? _rc;
  RcSeriesSnapshot? _rcPrev;
  AdMobSnapshot? _ads;
  bool _loading = false;
  bool _error = false;
  final _latest = LatestOnly();
  ProviderSubscription<Object?>? _sub;
  ProviderSubscription<Object?>? _dataSub;

  @override
  void initState() {
    super.initState();
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _load();
    });
    _sub = ref.listenManual(
      settingsProvider.select(
        (s) => (s.selection(AppArea.combined), s.reportCurrency, s.rcStatus, s.adMobStatus, s.demoMode),
      ),
      (_, _) => _load(),
    );
    _dataSub = ref.listenManual(dataVersionProvider, (_, _) => _load());
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _sub?.close();
    _dataSub?.close();
    super.dispose();
  }

  ({DateRange range, DateRange previous, Resolution resolution}) _ranges(AreaSelection sel) {
    final now = ref.read(clockProvider).now();
    final period = isPeriodAvailable(sel.period, now) ? sel.period : PeriodId.lastMonth;
    final range = periodRange(period, now);
    return (
      range: range,
      previous: range.previous(calendarMonths: isCalendarMonthPeriod(period)),
      resolution: sel.resolution,
    );
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    final gen = _latest.begin();
    final s = ref.read(settingsProvider);
    final r = _ranges(s.selection(AppArea.combined));
    final rcRepo = ref.read(revenueCatRepositoryProvider);
    final adRepo = ref.read(adMobRepositoryProvider);

    Future<void> read() async {
      final rc = await rcRepo?.cachedSeries(RcMetric.gross, r.range, r.resolution);
      final prev = await rcRepo?.cachedSeries(RcMetric.gross, r.previous, r.resolution);
      final ads = await adRepo?.snapshot();
      if (!mounted || !_latest.isCurrent(gen)) return;
      setState(() {
        _rc = rc;
        _rcPrev = prev;
        _ads = ads;
      });
    }

    await read();
    if (!mounted || !_latest.isCurrent(gen)) return;
    final now = ref.read(clockProvider).now();
    bool stale(DateTime? t, Duration max) => isStale(t, now, max, force: force);
    final tracker = ref.read(syncStatusProvider.notifier);
    Future<void> track(DataSource src, Future<void> Function() f) => s.demoMode ? f() : tracker.track(src, f);
    final jobs = <Future<void> Function()>[
      if (rcRepo != null && s.rcUsable && stale(_rc?.fetchedAt, rcFreshness))
        () => track(DataSource.revenueCat, () => rcRepo.fetchSeries(RcMetric.gross, r.range, r.resolution)),
      if (rcRepo != null && s.rcUsable && stale(_rcPrev?.fetchedAt, rcFreshness))
        () => track(DataSource.revenueCat, () => rcRepo.fetchSeries(RcMetric.gross, r.previous, r.resolution)),
      if (adRepo != null && s.adMobUsable && !s.demoMode && stale(_ads?.lastOk, adMobFreshness))
        () => track(DataSource.adMob, adRepo.refresh),
    ];
    if (jobs.isEmpty || !ref.isOnline) return; // offline: Cache zeigen
    setState(() {
      _loading = true;
      _error = false;
    });
    var failed = false;
    for (final job in jobs) {
      try {
        await job();
      } on SourceException catch (e) {
        failed = true;
        if (e.isAuthorization && !s.demoMode) {
          if (e.source == DataSource.revenueCat) await ref.read(rcConnectorProvider).markReauthRequired();
          if (e.source == DataSource.adMob) await ref.read(adMobConnectorProvider).markReauthRequired();
        }
      } catch (_) {
        failed = true;
      }
    }
    if (!mounted) return;
    if (!s.demoMode) {
      final rating = ref.read(ratingServiceProvider);
      if (failed) {
        rating.sessionError();
      } else {
        await rating.realFetchSucceeded();
        if (force) await rating.positiveMoment();
      }
    }
    await read();
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _loading = false;
      _error = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = ref.watch(settingsProvider);
    final sel = ref.watch(selectionProvider(AppArea.combined));
    final net = ref.watch(netModelProvider);
    final controller = ref.read(settingsProvider.notifier);
    void select(AreaSelection n) => controller.setSelection(AppArea.combined, n);
    final r = _ranges(sel);
    final now = ref.read(clockProvider).now();
    final rcOn = s.rcHasData;
    final adOn = s.adMobHasData;
    final rcCurrency = _rc?.currency ?? s.reportCurrency;
    final ads = _ads;
    final adCurrency = ads?.currency ?? s.reportCurrency;
    final sameCurrency = !(rcOn && adOn) || rcCurrency.toUpperCase() == adCurrency.toUpperCase();
    final transform = s.combinedNet ? net.apply : null;

    CombinedInput input(DateRange range, RcSeriesSnapshot? rc) => CombinedInput(
      range: range,
      resolution: r.resolution,
      rcConnected: rcOn,
      adConnected: adOn,
      rcByBucket: {for (final p in rc?.points ?? const <SeriesPoint>[]) bucketStart(p.date, r.resolution): p.value},
      adDays: ads?.days ?? const {},
      adProvisional: ads?.provisional ?? const {},
      rcCurrency: rcCurrency,
      adCurrency: adCurrency,
      subscriptionsTransform: transform,
    );

    final points = combinePoints(input(r.range, _rc));
    final summary = summarizeCombined(points, sameCurrency: sameCurrency);
    final prevSummary = summarizeCombined(combinePoints(input(r.previous, _rcPrev)), sameCurrency: sameCurrency);
    final change = periodChangePercent(summary, prevSummary);
    final currency = rcOn ? rcCurrency : adCurrency;
    String money(double? v, [String? c]) => v == null ? l.notAvailable : f.currency(v, c ?? currency);

    final tiles = [
      MetricTile(label: l.tileTotal, value: summary.complete ? money(summary.total) : l.incomplete),
      if (rcOn) MetricTile(label: l.tileSubscriptionShare, value: money(summary.subscriptions, rcCurrency)),
      if (adOn) MetricTile(label: l.tileAdShare, value: money(summary.ads, adCurrency), accent: Palette.peach),
      if (rcOn && adOn)
        MetricTile(
          label: l.tileAdSharePercent,
          value: summary.adSharePercent == null ? l.notAvailable : f.percent(summary.adSharePercent!),
        ),
      MetricTile(
        key: const ValueKey('tile-change'),
        label: l.tileChange,
        value: change == null ? l.notAvailable : '${change >= 0 ? '+' : ''}${f.percent(change)}',
      ),
    ];

    final stacked = rcOn && adOn;
    final chartPoints = [
      for (final p in points)
        stacked
            ? ChartPoint(p.date, p.subscriptions, secondary: p.ads, incomplete: p.incomplete)
            : ChartPoint(p.date, rcOn ? p.subscriptions : p.ads, incomplete: p.incomplete),
    ];
    final st = chartStats(chartPoints, stacked: stacked);
    final metricName = l.tileTotal;
    final labels = ChartLabels(
      metric: metricName,
      formatValue: (v) => f.currency(v, currency),
      formatAxis: (v) => f.currency(v, currency, compact: true),
      formatDate: (d) => r.resolution == Resolution.month ? f.monthYear(d) : f.shortDate(d),
      provisional: l.provisional,
      incomplete: l.incomplete,
      unknown: l.unknownValue,
      primaryName: l.seriesSubscriptions,
      secondaryName: l.seriesAds,
      summary: l.chartSummary(
        metric: metricName,
        start: f.date(r.range.start),
        end: f.date(r.range.end),
        min: st.min == null ? l.unknownValue : f.currency(st.min!, currency),
        max: st.max == null ? l.unknownValue : f.currency(st.max!, currency),
        last: st.last == null ? l.unknownValue : f.currency(st.last!, currency),
      ),
    );

    final tz = ads?.timeZone ?? s.adMob?.timeZone;
    final netLabel = l.netModel(vat: compactPercent(net.vatPercent), fee: compactPercent(net.storeFeePercent));
    // Datenstand: der ältere der beiden Quellenstände.
    final stands = [_rc?.fetchedAt, _ads?.lastOk].whereType<DateTime>().toList()..sort();
    final notes = <Widget>[
      DataStandLine(stands.isEmpty ? null : stands.first),
      if (!rcOn)
        StatusLine(
          icon: Icons.link,
          color: Palette.mint,
          text: l.connectRcHint,
          action: TextButton(onPressed: () => openRcConnect(context), child: Text(l.connect)),
        ),
      if (!adOn)
        StatusLine(
          icon: Icons.link,
          color: Palette.mint,
          text: l.connectAdMobHint,
          action: TextButton(onPressed: () => openAdMobConnect(context), child: Text(l.connect)),
        ),
      if (!sameCurrency)
        StatusLine(
          icon: Icons.currency_exchange,
          color: Palette.peach,
          text: l.currencyDiffers(adCurrency, rcCurrency),
        ),
      if (_error) StatusLine(icon: Icons.cloud_off, color: Palette.peach, text: l.staleHint),
    ];

    // Erster Abruf (z. B. direkt nach dem Onboarding): Fortschritt statt leerer Kurven.
    final backfill = ref.watch(backfillProgressProvider);
    final firstLoad = _loading && _rc == null && (_ads?.days.isEmpty ?? true);
    if (firstLoad || backfill != null) {
      notes.insert(
        0,
        Padding(
          key: const ValueKey('first-load'),
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (firstLoad) Text(l.firstLoad, style: Theme.of(context).textTheme.bodyMedium),
              if (backfill != null) Text(l.backfillProgress(backfill), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              LinearProgressIndicator(value: firstLoad ? null : backfill! / 100),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ...notes,
          const SizedBox(height: 8),
          TileGrid(tiles: tiles),
          const SizedBox(height: 16),
          if (rcOn) ...[
            SegmentedButton<bool>(
              key: const ValueKey('basis-toggle'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l.basisGross)),
                ButtonSegment(value: true, label: Text(l.basisNet)),
              ],
              selected: {s.combinedNet},
              onSelectionChanged: (v) => controller.update((x) => x.copyWith(combinedNet: v.single)),
            ),
            const SizedBox(height: 12),
          ],
          SelectionBar<String>(
            metrics: [MetricOption('total', l.tileTotal, l.mixedBasisHint)],
            metric: 'total',
            onMetric: (_) {},
            period: isPeriodAvailable(sel.period, now) ? sel.period : PeriodId.lastMonth,
            onPeriod: (p) => select(sel.copyWith(period: p)),
            resolution: sel.resolution,
            onResolution: (res) => select(sel.copyWith(resolution: res)),
            rangeText: l.range(f.date(r.range.start), f.date(r.range.end)),
            disabledPeriods: {
              for (final p in PeriodId.values)
                if (!isPeriodAvailable(p, now)) p,
            },
          ),
          const SizedBox(height: 12),
          ChartCard(
            points: chartPoints,
            labels: labels,
            stacked: stacked,
            loading: _loading,
            footer: [
              if (stacked) _Legend(subs: l.seriesSubscriptions, ads: l.seriesAds),
              StatusLine(key: const ValueKey('mixed-basis'), icon: Icons.info_outline, text: l.mixedBasisHint),
              if (s.combinedNet && rcOn) StatusLine(icon: Icons.calculate_outlined, text: netLabel),
              if (adOn && tz != null && tz != 'UTC' && tz != 'Etc/UTC' && r.resolution != Resolution.month)
                StatusLine(key: const ValueKey('tz-hint'), icon: Icons.public, text: l.tzHint(tz)),
              if (chartPoints.any((p) => p.hasValue))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const ValueKey('export-csv'),
                    onPressed: () {
                      final demo = ref.read(demoModeProvider);
                      shareCsv(
                        context,
                        fileName: csvFileName(area: 'combined', metricId: 'total', range: r.range, demo: demo),
                        csv: buildCsv(
                          rows: [for (final p in points) CsvRow(p.date, p.total, provisional: p.incomplete)],
                          metricId: 'total',
                          unit: currency,
                          resolution: r.resolution,
                          basis: s.combinedNet ? 'net_model+admob_estimated' : 'gross+admob_estimated',
                          demo: demo,
                        ),
                      );
                    },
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

class _Legend extends StatelessWidget {
  const _Legend({required this.subs, required this.ads});
  final String subs;
  final String ads;

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Wrap(spacing: 16, children: [item(Palette.mint, subs), item(Palette.peach, ads)]),
    );
  }
}
