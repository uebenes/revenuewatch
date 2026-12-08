/// Bereich AdMob (admob-reporting): alle Werte lokal aus gespeicherten
/// Tageswerten der ausgewählten Apps; Kennzahl-/Auflösungswechsel ohne API.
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
import '../../domain/metrics.dart';
import '../../domain/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../../sources/admob/admob_sync.dart';
import '../charts/csv_export.dart';
import '../charts/revenue_chart.dart';
import '../common/area_widgets.dart';
import '../common/common_widgets.dart';
import '../common/data_stand.dart';
import '../common/labels.dart';
import '../connections/connectors.dart';
import '../settings/connection_pages.dart';
import '../rating/rating_service.dart';

/// Frische-Grenze für AdMob (data-sync).

/// Fortschritt des Backfills in Prozent (24 Monate rückwärts ab heute).
int backfillPercent(AdMobSnapshot s, DateTime today) {
  if (s.backfillDone) return 100;
  final cursor = s.backfillCursor;
  if (cursor == null) return 0;
  final months = monthsBetween(cursor, today).clamp(0, backfillMonths);
  return (months * 100 / backfillMonths).round();
}

class AdMobScreen extends ConsumerStatefulWidget {
  const AdMobScreen({super.key});

  @override
  ConsumerState<AdMobScreen> createState() => _AdMobScreenState();
}

class _AdMobScreenState extends ConsumerState<AdMobScreen> {
  AdMobSnapshot? _snap;
  bool _loading = false;
  bool _backfilling = false;
  ProviderSubscription<Object?>? _sub;
  ProviderSubscription<Object?>? _dataSub;

  @override
  void initState() {
    super.initState();
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _load();
    });
    _sub = ref.listenManual(
      settingsProvider.select((s) => (s.adMobStatus, s.demoMode, s.adMob?.publisherId, s.reportCurrency)),
      (_, _) => _load(),
    );
    _dataSub = ref.listenManual(dataVersionProvider, (_, _) => _read());
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _sub?.close();
    _dataSub?.close();
    super.dispose();
  }

  Future<void> _read() async {
    final repo = ref.read(adMobRepositoryProvider);
    if (repo == null) return;
    final s = await repo.snapshot();
    if (mounted) setState(() => _snap = s);
  }

  Future<void> _load({bool force = false}) async {
    final repo = ref.read(adMobRepositoryProvider);
    if (repo == null || !mounted) return;
    await _read();
    final settings = ref.read(settingsProvider);
    if (!settings.adMobUsable || settings.demoMode || !mounted) return;
    if (!ref.isOnline) return; // offline: Cache zeigen, später nachholen
    final last = _snap?.lastOk;
    final now = ref.read(clockProvider).now();
    if (isStale(last, now, adMobFreshness, force: force)) {
      setState(() => _loading = true);
      final rating = ref.read(ratingServiceProvider);
      try {
        await ref.read(syncStatusProvider.notifier).track(DataSource.adMob, repo.refresh);
        await rating.realFetchSucceeded();
        if (force) await rating.positiveMoment();
      } on SourceException catch (e) {
        rating.sessionError();
        if (e.isAuthorization) await ref.read(adMobConnectorProvider).markReauthRequired();
      } catch (_) {
        rating.sessionError();
      }
      if (!mounted) return;
      setState(() => _loading = false);
      await _read();
    }
    await _backfill();
  }

  /// Lädt die Historie schrittweise nach (neueste Monate zuerst); setzt bei
  /// erneutem Öffnen am gespeicherten Cursor fort.
  Future<void> _backfill() async {
    final repo = ref.read(adMobRepositoryProvider);
    if (_backfilling || repo == null || _snap == null || _snap!.backfillDone) return;
    _backfilling = true;
    try {
      while (mounted &&
          ref.read(settingsProvider).adMobUsable &&
          !ref.read(settingsProvider).demoMode &&
          ref.isOnline) {
        _publishProgress();
        final more = await ref.read(syncStatusProvider.notifier).track(DataSource.adMob, repo.backfillStep);
        await _read();
        if (!more) break;
      }
    } on SourceException catch (e) {
      if (e.isAuthorization) await ref.read(adMobConnectorProvider).markReauthRequired();
    } catch (_) {
      // Fehlerklasse ist im Sync-Zustand gespeichert und wird angezeigt.
    } finally {
      _backfilling = false;
      if (mounted) await _read();
      if (mounted) ref.read(backfillProgressProvider.notifier).set(null);
    }
  }

  void _publishProgress() {
    final snap = _snap;
    if (snap == null) return;
    final today = todayInZone(
      snap.timeZone ?? ref.read(settingsProvider).adMob?.timeZone,
      ref.read(clockProvider).now(),
    );
    ref.read(backfillProgressProvider.notifier).set(backfillPercent(snap, today));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = ref.watch(settingsProvider);
    final sel = ref.watch(selectionProvider(AppArea.adMob));
    final controller = ref.read(settingsProvider.notifier);
    void select(AreaSelection n) => controller.setSelection(AppArea.adMob, n);
    final snap = _snap;
    final now = ref.read(clockProvider).now();
    final today = todayInZone(snap?.timeZone ?? s.adMob?.timeZone, now);
    final metric = AdMetric.values.asNameMap()[sel.metric] ?? AdMetric.revenue;
    final unit = adMetricUnit(metric);
    final period = isPeriodAvailable(sel.period, today) ? sel.period : PeriodId.lastMonth;
    // Zeitraum in der Konto-Zeitzone: „heute“ ist der Kontotag.
    final range = periodRange(period, today);
    final currency = snap?.currency ?? s.reportCurrency;

    String fmt(double? v, MetricUnit u) => f.metric(v, u, currencyCode: currency, unknown: l.unknownValue);

    if (snap == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Kacheln
    final sum = summarizeAdDays(snap.days, range);
    final c = sum.counts;
    final tiles = [
      MetricTile(
        label: l.tileAdRevenue,
        value: fmt(c?.earnings, MetricUnit.currency),
        sub: c == null
            ? null
            : l.tilePlatformSplit(
                fmt(c.androidMicros / 1e6, MetricUnit.currency),
                fmt(c.iosMicros / 1e6, MetricUnit.currency),
              ),
      ),
      MetricTile(label: l.tileEcpm, value: fmt(c?.ecpm, MetricUnit.currency)),
      MetricTile(label: l.tileImpressions, value: fmt(c?.impressions.toDouble(), MetricUnit.count)),
    ];

    // Kurve
    final buckets = aggregateAdDays(
      days: snap.days,
      range: range,
      resolution: sel.resolution,
      provisionalDays: snap.provisional,
    );
    final points = [
      for (final b in buckets)
        ChartPoint(b.start, b.value(metric), provisional: b.provisional, incomplete: b.coveredDays < b.totalDays),
    ];
    final st = chartStats(points);
    final name = l.adMetric(metric);
    final labels = ChartLabels(
      metric: name,
      formatValue: (v) => fmt(v, unit),
      formatAxis: (v) => unit == MetricUnit.currency
          ? f.currency(v, currency, compact: true)
          : unit == MetricUnit.percent
          ? f.percent(v, fractionDigits: 0)
          : f.compactNumber(v),
      formatDate: (d) => sel.resolution == Resolution.month ? f.monthYear(d) : f.shortDate(d),
      provisional: l.provisional,
      incomplete: l.incomplete,
      unknown: l.unknownValue,
      summary: l.chartSummary(
        metric: name,
        start: f.date(range.start),
        end: f.date(range.end),
        min: fmt(st.min, unit),
        max: fmt(st.max, unit),
        last: fmt(st.last, unit),
      ),
    );

    final oldest = snap.oldestData;
    final percent = backfillPercent(snap, today);
    final notes = <Widget>[
      if (s.adMobStatus == SourceStatus.reauthRequired)
        StatusLine(
          icon: Icons.key_off,
          color: Palette.peach,
          text: l.admobReauth,
          action: TextButton(onPressed: () => openAdMobConnect(context), child: Text(l.reconnect)),
        ),
      if (s.adMobStatus == SourceStatus.historical) StatusLine(icon: Icons.history, text: l.historicalBadge),
      if (snap.stale && snap.lastError != null)
        StatusLine(
          icon: Icons.cloud_off,
          color: Palette.peach,
          text: '${l.staleHint} · ${errorKindText(l, snap.lastError!)}',
        ),
      StatusLine(icon: Icons.apps, text: l.appsIncluded(snap.selectedCount, snap.apps.length)),
      if (snap.hasUnacknowledgedApps && !s.demoMode)
        StatusLine(
          icon: Icons.fiber_new_outlined,
          color: Palette.mint,
          text: l.newAppsHint,
          action: TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const AdMobSettingsPage()))
                    .then((_) => _read()),
            child: Text(l.includedApps),
          ),
        ),
      DataStandLine(snap.lastOk),
    ];

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ...notes,
          const SizedBox(height: 8),
          TileGrid(tiles: tiles),
          const SizedBox(height: 16),
          SelectionBar<AdMetric>(
            metrics: [for (final m in AdMetric.values) MetricOption(m, l.adMetric(m), l.adMetricDesc(m))],
            metric: metric,
            onMetric: (m) => select(sel.copyWith(metric: m.name)),
            period: period,
            onPeriod: (p) => select(sel.copyWith(period: p)),
            resolution: sel.resolution,
            onResolution: (r) => select(sel.copyWith(resolution: r)),
            rangeText: l.range(f.date(range.start), f.date(range.end)),
            disabledPeriods: {
              for (final p in PeriodId.values)
                if (!isPeriodAvailable(p, today)) p,
            },
          ),
          const SizedBox(height: 12),
          ChartCard(
            points: points,
            labels: labels,
            loading: _loading,
            footer: [
              if (snap.timeZone != null) StatusLine(icon: Icons.public, text: l.admobTimezone(snap.timeZone!)),
              StatusLine(icon: Icons.hourglass_bottom, text: l.admobDelay),
              if (snap.currencyMismatch) StatusLine(icon: Icons.currency_exchange, text: l.currencyMismatch(currency)),
              if (!snap.backfillDone && !s.demoMode)
                StatusLine(
                  key: const ValueKey('backfill-progress'),
                  icon: Icons.downloading,
                  text: l.backfillProgress(percent),
                ),
              if (oldest != null && range.start.isBefore(oldest))
                StatusLine(icon: Icons.block, text: l.historyUnavailable(f.date(oldest))),
              if (points.any((p) => p.hasValue))
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const ValueKey('export-csv'),
                    onPressed: () {
                      final demo = ref.read(demoModeProvider);
                      shareCsv(
                        context,
                        fileName: csvFileName(area: 'admob', metricId: metric.name, range: range, demo: demo),
                        csv: buildCsv(
                          rows: [for (final p in points) CsvRow(p.date, p.value, provisional: p.provisional)],
                          metricId: metric.name,
                          unit: unit == MetricUnit.currency ? currency : unit.name,
                          resolution: sel.resolution,
                          basis: 'admob_estimated',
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
