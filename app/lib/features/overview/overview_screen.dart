/// Bereich Übersicht (combined-overview, period-comparison): Heute-Karte mit
/// Aufteilung nach Quelle, feste Zeitraumkarten und 30-Tage-Verlauf als
/// gestapelte Balken. Keine Auswahl von Zeitraum, Auflösung oder Kennzahl;
/// RevenueCat-Anteil immer brutto.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../app/sync_policy.dart';
import '../../app/sync_status.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/delta.dart';
import '../../domain/load_plan.dart';
import '../../domain/overview.dart';
import '../../domain/period_cards.dart';
import '../../domain/rc_metrics.dart';
import '../../domain/rc_projects.dart';
import '../../domain/rc_today.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/rc_loader.dart';
import '../../repositories/repositories.dart';
import '../../sources/admob/admob_sync.dart' show todayInZone;
import '../charts/csv_export.dart';
import '../charts/stacked_bars.dart';
import '../common/cards.dart';
import '../common/delta_text.dart';
import '../common/glass.dart';
import '../common/header.dart';
import '../common/info_sheet.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../common/status_meta.dart';
import '../connections/connectors.dart';
import '../rating/rating_service.dart';
import '../settings/connection_pages.dart';
import '../transactions/tx_sync_controller.dart';
import '../common/dock_padding.dart';

bool _utcZone(String? tz) => tz == null || tz == 'UTC' || tz == 'Etc/UTC' || tz == 'GMT';

class OverviewScreen extends ConsumerStatefulWidget {
  const OverviewScreen({super.key});

  @override
  ConsumerState<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends ConsumerState<OverviewScreen> {
  RcSeriesSnapshot? _rc;
  RcTodaySnapshot? _today;
  AdMobSnapshot? _ads;
  final _loading = <DataSource>{};
  final _errors = <DataSource, ErrorKind>{};
  final _latest = LatestOnly();

  /// Fehler des letzten Abrufs je RevenueCat-Projekt.
  Map<String, SourceException> _projectErrors = const {};
  ProviderSubscription<Object?>? _dataSub;

  @override
  void initState() {
    super.initState();
    // Neue Daten (Hintergrund-Sync, Verbindung, Demo) → neu lesen.
    _dataSub = ref.listenManual(
      settingsProvider.select((s) => (projectsSignature(s.rcProjects), s.adMobHasData, s.demoMode, s.reportCurrency)),
      (_, _) => reloadAfterChange(this, _load),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _dataSub?.close();
    super.dispose();
  }

  DateTime get _now => ref.read(clockProvider).now().toUtc();

  Future<void> _read(int gen) async {
    final rcRepo = ref.read(revenueCatRepositoryProvider);
    final adRepo = ref.read(adMobRepositoryProvider);
    final s = ref.read(settingsProvider);
    final f = overviewPlan(_now).single;
    final rc = s.rcHasData ? await rcRepo?.cachedSeries(f.metric, f.range, f.resolution) : null;
    final today = s.rcHasData ? await rcRepo?.cachedToday() : null;
    final ads = s.adMobHasData ? await adRepo?.snapshot() : null;
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _rc = rc;
      _today = today;
      _ads = ads;
    });
  }

  Future<void> _load({bool force = false}) async {
    final gen = _latest.begin();
    await _read(gen);
    if (!mounted || !_latest.isCurrent(gen)) return;
    final s = ref.read(settingsProvider);
    final now = _now;
    final rcRepo = ref.read(revenueCatRepositoryProvider);
    final adRepo = ref.read(adMobRepositoryProvider);
    final tracker = ref.read(syncStatusProvider.notifier);
    Future<void> track(DataSource src, Future<void> Function() f) => s.demoMode ? f() : tracker.track(src, f);
    final rcErrors = <String, SourceException>{};
    final jobs = <(DataSource, Future<void> Function())>[
      if (rcRepo != null && s.rcUsable)
        (
          DataSource.revenueCat,
          () async {
            final out = await runRcPlan(rcRepo, overviewPlan(now), now: now, force: force);
            for (final o in out) {
              rcErrors.addAll(o.errors);
            }
            final err = out.map((o) => o.error).whereType<SourceException>().firstOrNull;
            if (err != null) throw err;
          },
        ),
      if (rcRepo != null && s.rcUsable && await _todayStale(rcRepo, now, force))
        (
          DataSource.revenueCat,
          () async {
            final counts = <RcTodayCount>[];
            final r = await refreshStaleProjects(
              rcRepo,
              now: now,
              force: force,
              fetchedAt: (id) async => (await rcRepo.cachedToday(project: id))?.fetchedAt,
              fetch: (id) async => counts.addAll(await rcRepo.fetchToday(project: id)),
            );
            rcErrors.addAll(r.errors);
            // Fehlt ein heutiger Kauf im Index (z. B. neuer Käufer), gleich nachsehen.
            if (counts.isNotEmpty && !s.demoMode && mounted) {
              unawaited(ref.read(txSyncControllerProvider.notifier).reconcileToday(counts));
            }
            if (r.errors.isNotEmpty && r.errors.length == r.fetched.length) throw r.errors.values.first;
          },
        ),
      if (adRepo != null && s.adMobUsable && !s.demoMode && isStale(_ads?.lastOk, now, adMobFreshness, force: force))
        (DataSource.adMob, adRepo.refresh),
    ];
    if (!mounted || !_latest.isCurrent(gen) || jobs.isEmpty || !ref.isOnline) return; // offline: Cache zeigen
    setState(() {
      _loading.addAll(jobs.map((j) => j.$1));
      _errors.clear();
    });
    final errors = <DataSource, ErrorKind>{};
    for (final (src, job) in jobs) {
      try {
        await track(src, job);
      } on SourceException catch (e) {
        errors[src] = e.kind;
        if (e.isAuthorization && !s.demoMode) {
          if (src == DataSource.adMob) await ref.read(adMobConnectorProvider).markReauthRequired();
        }
      } catch (_) {
        errors[src] = ErrorKind.unknown;
      }
    }
    if (!mounted) return;
    if (!s.demoMode) {
      final connector = ref.read(rcConnectorProvider);
      await connector.markRejected(rcErrors);
      if (s.rcUsable) unawaited(connector.refreshListings());
      if (!mounted) return;
      final rating = ref.read(ratingServiceProvider);
      if (errors.isNotEmpty || rcErrors.isNotEmpty) {
        rating.sessionError();
      } else {
        await rating.realFetchSucceeded();
        if (force) await rating.positiveMoment();
      }
    }
    await _read(gen);
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _loading.clear();
      _projectErrors = rcErrors;
      _errors.addAll(errors);
    });
  }

  /// Fehlt für ein Projekt mit gültigem Key der Heute-Wert oder ist er zu alt?
  Future<bool> _todayStale(RevenueCatRepository repo, DateTime now, bool force) async {
    for (final p in repo.projects) {
      if (!p.usable) continue;
      if (isStale((await repo.cachedToday(project: p.id))?.fetchedAt, now, rcFreshness, force: force)) return true;
    }
    return false;
  }

  /// Stand der Quelle RevenueCat: ältester Abruf der Projekte mit gültigem
  /// Key; die übrigen nennt der Zusatz „Veraltet: …“.
  DateTime? _rcAsOf(List<IncludedProject> projects) {
    final by = _rc?.byProject ?? const <String, RcSeriesSnapshot?>{};
    final times = [
      for (final p in projects)
        if (p.usable && by[p.id] != null) by[p.id]!.fetchedAt,
    ];
    return times.isEmpty ? _rc?.fetchedAt : times.reduce((a, b) => a.isBefore(b) ? a : b);
  }

  OverviewInput _input() {
    final s = ref.read(settingsProvider);
    final now = _now;
    final tz = _ads?.timeZone ?? s.adMob?.timeZone;
    return OverviewInput(
      rcConnected: s.rcHasData,
      adConnected: s.adMobHasData,
      rcToday: DateTime.utc(now.year, now.month, now.day),
      adToday: todayInZone(tz, now),
      rcDays: {
        for (final p in _rc?.points ?? const <SeriesPoint>[])
          if (p.value != null) p.date: p.value!,
      },
      rcMissing: {
        for (final p in _rc?.points ?? const <SeriesPoint>[])
          if (p.missing.isNotEmpty) p.date: p.missing,
      },
      adDays: {for (final e in (_ads?.days ?? const {}).entries) e.key: e.value.earnings},
      adProvisional: _ads?.provisional ?? const {},
      rcCurrency: _rc?.currency ?? s.reportCurrency,
      adCurrency: _ads?.currency ?? s.reportCurrency,
    );
  }

  SourceMeta _meta(DataSource src, DateTime? asOf, Duration freshness, {String? note}) {
    final now = _now;
    // Demo-Daten sind immer aktuell (synthetisch, kein Abruf).
    if (ref.read(demoModeProvider)) return SourceMeta(state: MetaState.fresh, source: src, asOf: now);
    final state = _loading.contains(src)
        ? MetaState.loading
        : _errors.containsKey(src)
        ? MetaState.error
        : isStale(asOf, now, freshness)
        ? MetaState.stale
        : MetaState.fresh;
    return SourceMeta(
      state: state,
      source: src,
      asOf: asOf,
      errorKind: _errors[src],
      onRetry: () => _load(force: true),
      note: note,
    );
  }

  void _exportCsv(OverviewInput i, List<OverviewBar> bars) {
    final demo = ref.read(demoModeProvider);
    final range = overviewHistoryRange(i.rcConnected ? i.rcToday : i.adToday);
    shareCsv(
      context,
      fileName: csvFileName(area: 'overview', metricId: 'total', range: range, demo: demo),
      csv: buildOverviewCsv(
        rows: [
          for (final b in bars) OverviewCsvRow(b.date, rc: b.rc, ad: b.ad, total: b.total, incomplete: b.incomplete),
        ],
        currency: i.rcConnected ? i.rcCurrency : i.adCurrency,
        includeRc: i.rcConnected,
        includeAd: i.adConnected,
        demo: demo,
      ),
    );
  }

  void _openInfo(OverviewInput i, String? tz) {
    final l = AppLocalizations.of(context);
    showInfoSheet(
      context,
      title: l.overviewInfoTitle,
      paragraphs: [
        l.mixedBasisHint,
        if (i.adConnected && !_utcZone(tz)) l.tzHint(tz!),
        if (!i.sameCurrency) l.currencyDiffers(i.adCurrency, i.rcCurrency),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    ref.watch(settingsProvider);
    ref.watch(syncStatusProvider);
    final i = _input();
    final tz = _ads?.timeZone ?? ref.read(settingsProvider).adMob?.timeZone;
    final cur = i.rcConnected ? i.rcCurrency : i.adCurrency;
    String money(double? v, [String? c]) => v == null ? l.notAvailable : f.currency(v, c ?? cur);
    final projects = ref.watch(includedProjectsProvider);
    final stale = staleProjectIds(
      projects,
      withData: [
        for (final e in (_rc?.byProject ?? const <String, RcSeriesSnapshot?>{}).entries)
          if (e.value != null) e.key,
      ],
      errors: _projectErrors,
    );
    final cards = overviewCards(i);
    final bars = overviewBars(i);
    final backfill = ref.watch(backfillProgressProvider);
    final firstLoad = _loading.isNotEmpty && _rc == null && (_ads?.days.isEmpty ?? true);

    final header = LargeTitleHeader(
      title: l.tabOverview,
      actions: [if (bars.any((b) => b.rc != null || b.ad != null)) ShareButton(onPressed: () => _exportCsv(i, bars))],
      meta: MetaStatusLine(
        sources: [
          if (i.rcConnected)
            _meta(
              DataSource.revenueCat,
              _rcAsOf(projects),
              rcFreshness,
              note: stale.isEmpty ? null : l.staleProjects(projectNames(projects, stale)),
            ),
          if (i.adConnected) _meta(DataSource.adMob, _ads?.lastOk, adMobFreshness),
        ],
      ),
    );

    String title(CardPeriod p) => switch (p) {
      CardPeriod.today => l.cardToday,
      CardPeriod.yesterday => l.cardYesterday,
      CardPeriod.days7 => l.periodDays7,
      CardPeriod.thisMonth => l.cardThisMonth,
      CardPeriod.lastMonth => l.periodLastMonth,
      CardPeriod.thisYear => l.cardThisYear,
    };
    String compare(CardPeriod p) => switch (p) {
      CardPeriod.today || CardPeriod.yesterday => l.cmpSameWeekday,
      CardPeriod.days7 => l.cmpPrev7,
      CardPeriod.thisMonth => l.cmpPrevMonthSame,
      CardPeriod.lastMonth => l.cmpPrevMonth,
      CardPeriod.thisYear => l.cmpPrevYearSame,
    };

    Widget periodCard(OverviewCard c) {
      final v = c.current;
      final value = money(v.total);
      final without = withoutProjectsText(l, projects, v.missing);
      return PeriodCard(
        key: ValueKey('period-${c.period.name}'),
        title: title(c.period),
        value: value,
        compareText: compare(c.period),
        delta: c.delta == null
            ? null
            : DeltaText(current: v.total!, previous: c.previous.total!, currency: cur, fontSize: 12.5),
        note: c.incomplete
            ? [l.incomplete, ?without].join(' · ')
            : c.delta == null
            ? l.comparisonUnavailable
            : null,
        split: i.both
            ? CardSplit(
                rc: i.sameCurrency ? (v.rc ?? 0) : 0,
                ad: i.sameCurrency ? (v.ad ?? 0) : 0,
                rcText: money(v.rc, i.rcCurrency),
                adText: money(v.ad, i.adCurrency),
              )
            : null,
      );
    }

    final children = <Widget>[
      header,
      if (firstLoad || backfill != null) ...[
        BackfillCard(percent: firstLoad ? null : backfill),
        const SizedBox(height: 12),
      ],
      _TodayCard(input: i, today: _today, projects: projects, timeZone: tz, onInfo: () => _openInfo(i, tz)),
      if (!i.rcConnected || !i.adConnected) ...[
        const SizedBox(height: 10),
        NotConnectedCard(
          compact: true,
          source: i.rcConnected ? DataSource.adMob : DataSource.revenueCat,
          onConnect: () => i.rcConnected ? openAdMobConnect(context) : openRcConnect(context),
        ),
      ],
      SectionLabel(l.sectionPeriods),
      for (final c in cards) periodCard(c),
      SectionLabel(l.periodDays30),
      GlassCard(
        padding: const EdgeInsets.fromLTRB(12, 0, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StackedBarChart(
              key: const ValueKey('overview-bars'),
              showRc: i.rcConnected,
              showAd: i.adConnected,
              bars: [
                for (final b in bars)
                  StackedBar(
                    b.date,
                    rc: b.rc,
                    ad: b.ad,
                    total: b.total,
                    incomplete: b.incomplete,
                    note: withoutProjectsText(l, projects, b.missing),
                  ),
              ],
              labels: StackedBarLabels(
                formatValue: (v) => f.currency(v, cur),
                formatAxis: (v) => f.currency(v, cur, compact: true),
                formatDate: f.shortDate,
                rcName: 'RevenueCat',
                adName: 'AdMob',
                incomplete: l.incomplete,
                unknown: l.unknownValue,
                summary: l.periodDays30,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: [
                if (i.rcConnected) _LegendItem(color: rw.rc, label: 'RevenueCat'),
                if (i.adConnected) _LegendItem(color: rw.ad, label: 'AdMob'),
              ],
            ),
          ],
        ),
      ),
    ];

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(key: const ValueKey('overview-list'), padding: dockListPadding(context), children: children),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SourceDot(color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: TextStyle(fontSize: 12, color: context.rw.text2)),
      ),
    ],
  );
}

/// Heute-Karte: Gesamtwert (ohne Delta), RevenueCat bis jetzt mit Stand-Uhrzeit
/// und Delta in %, AdMob vorläufig ohne Delta, Aufteilungsbalken, Info-Symbol.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.input,
    required this.today,
    required this.projects,
    required this.timeZone,
    required this.onInfo,
  });
  final OverviewInput input;
  final RcTodaySnapshot? today;
  final List<IncludedProject> projects;
  final String? timeZone;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final i = input;
    final rcValue = today?.value;
    final adValue = adTodayValue(i);
    final total = todayTotal(i, rcValue);
    final cur = i.rcConnected ? i.rcCurrency : i.adCurrency;
    final time = today == null ? null : DateFormat.Hm(f.locale).format(today!.fetchedAt.toLocal());
    final d = today?.delta;
    final without = withoutProjectsText(l, projects, today?.missing ?? const []);
    const tabular = [FontFeature.tabularFigures()];

    Widget source({
      required String name,
      required Color color,
      required Color textColor,
      required double? value,
      required String currency,
      required List<Widget> extra,
      required Key key,
    }) => Expanded(
      child: Semantics(
        container: true,
        child: Column(
          key: key,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SourceDot(color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    name,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              value == null ? l.notAvailable : f.currency(value, currency),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: rw.text, fontFeatures: tabular),
            ),
            ...extra,
          ],
        ),
      ),
    );

    final small = TextStyle(fontSize: 12, color: rw.text3);
    final rcPart = source(
      key: const ValueKey('today-rc'),
      name: 'RevenueCat',
      color: rw.rc,
      textColor: rw.rcText,
      value: rcValue,
      currency: i.rcCurrency,
      extra: [
        if (d != null) _PercentDelta(d),
        if (time != null) Text(l.todayAsOf(time), key: const ValueKey('today-asof'), style: small),
        if (without != null) Text('${l.incomplete} · $without', key: const ValueKey('today-partial'), style: small),
        if ((today?.otherCurrencyPurchases ?? 0) > 0)
          Text(
            l.otherCurrencyPurchases(today!.otherCurrencyPurchases),
            key: const ValueKey('today-other-currency'),
            style: small,
          ),
      ],
    );
    final adPart = source(
      key: const ValueKey('today-ad'),
      name: 'AdMob',
      color: rw.ad,
      textColor: rw.adText,
      value: adValue,
      currency: i.adCurrency,
      extra: [
        Text(l.provisional, key: const ValueKey('today-provisional'), style: small),
        if (!_utcZone(timeZone)) Text(l.todayTzShort(timeZone!), key: const ValueKey('today-tz'), style: small),
      ],
    );
    final stacked = largeText(context);
    final parts = [if (i.rcConnected) rcPart, if (i.adConnected) adPart];

    return GlassCard(
      key: const ValueKey('today-card'),
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.cardToday,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: rw.text2),
                ),
              ),
              IconButton(
                key: const ValueKey('today-info'),
                tooltip: l.overviewInfoTitle,
                icon: Icon(RwIcons.info, size: 20, color: rw.text3),
                onPressed: onInfo,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(
              total == null ? l.notAvailable : f.currency(total, cur),
              key: const ValueKey('today-total'),
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.2,
                color: rw.text,
                fontFeatures: tabular,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final p in parts) Row(children: [p]),
                    ].expand((w) => [w, const SizedBox(height: 10)]).toList(),
                  )
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: parts),
          ),
          if (i.both && i.sameCurrency) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SplitBar(rc: rcValue ?? 0, ad: adValue ?? 0),
            ),
          ],
        ],
      ),
    );
  }
}

/// RevenueCat-Heute-Delta: nur Prozent mit Richtungssymbol.
class _PercentDelta extends StatelessWidget {
  const _PercentDelta(this.d);
  final Delta d;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    final text = deltaLabel(d, formattersOf(context), DeltaUnit.percentOnly);
    final color = d.noBase
        ? rw.text3
        : switch (d.direction) {
            DeltaDirection.up => rw.upText,
            DeltaDirection.down => rw.downText,
            DeltaDirection.flat => rw.text3,
          };
    final plain = text.length > 2 ? text.substring(2) : text;
    return Semantics(
      label: d.noBase
          ? l.deltaNoBase
          : switch (d.direction) {
              DeltaDirection.up => l.deltaUp(plain),
              DeltaDirection.down => l.deltaDown(plain),
              DeltaDirection.flat => l.deltaFlat(plain),
            },
      excludeSemantics: true,
      child: Text(
        text,
        key: const ValueKey('today-rc-delta'),
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
