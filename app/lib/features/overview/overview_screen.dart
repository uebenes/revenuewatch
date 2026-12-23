/// Bereich Übersicht (combined-overview, period-comparison): Heute-Karte mit
/// Aufteilung nach Quelle, feste Zeitraumkarten und 30-Tage-Verlauf als
/// gestapelte Balken. Keine Auswahl von Zeitraum, Auflösung oder Kennzahl;
/// die Umsatzbasis des RevenueCat-Anteils (brutto oder Netto-Modell) kommt aus
/// den Einstellungen. Karten öffnen ein Detail-Sheet.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/sync_policy.dart';
import '../../app/sync_status.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/delta.dart';
import '../../domain/load_plan.dart';
import '../../domain/overview.dart';
import '../../domain/net_model.dart' show compactPercent;
import '../../domain/periods.dart' show dateOnly;
import '../../domain/rc_filters.dart';
import '../../domain/rc_metrics.dart';
import '../../domain/rc_projects.dart' show projectsSignature;
import '../../domain/rc_today.dart';
import '../../domain/zone_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/rc_loader.dart';
import '../../repositories/repositories.dart';
import '../admob/admob_overview.dart' show cardPeriodCompare, cardPeriodTitle;
import '../charts/csv_export.dart';
import '../charts/stacked_bars.dart';
import '../common/cards.dart';
import '../common/delta_text.dart';
import '../common/glass.dart';
import '../common/header.dart';
import '../common/info_sheet.dart';
import '../common/labels.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../common/status_meta.dart';
import '../connections/connectors.dart';
import '../rating/rating_service.dart';
import '../revenuecat/rc_detail_page.dart' show rcCsvBasis;
import '../settings/connection_pages.dart';
import '../transactions/tx_sync_controller.dart';
import '../common/dock_padding.dart';
import 'overview_sheet.dart';

bool _utcZone(String? tz) => tz == null || tz == 'UTC' || tz == 'Etc/UTC' || tz == 'GMT';

class OverviewScreen extends ConsumerStatefulWidget {
  const OverviewScreen({super.key});

  @override
  ConsumerState<OverviewScreen> createState() => _OverviewScreenState();
}

/// Unabhängige Abrufe der Übersicht (data-sync „Heute zuerst laden“).
enum _Job {
  rcToday(DataSource.revenueCat),
  rcSeries(DataSource.revenueCat),
  adMob(DataSource.adMob);

  const _Job(this.source);
  final DataSource source;
}

class _OverviewScreenState extends ConsumerState<OverviewScreen> {
  RcSeriesSnapshot? _rc;
  RcTodaySnapshot? _today;
  AdMobSnapshot? _ads;
  final _loading = <_Job>{};

  /// Projekte, deren Heute-Wert gerade abgerufen wird.
  final _todayPending = <String>{};
  final _errors = <DataSource, ErrorKind>{};
  final _latest = LatestOnly();

  /// Ticket des laufenden Abrufs und Wunsch nach einem weiteren danach.
  int? _running;
  bool _again = false;

  /// Reihenfolge der Lesevorgänge: Ein älterer überschreibt keinen neueren.
  int _reads = 0;
  int _shown = 0;

  /// Fehler des letzten Abrufs je RevenueCat-Projekt.
  Map<String, SourceException> _projectErrors = const {};
  late final AppLifecycleListener _life;
  Timer? _rereadTimer;

  @override
  void initState() {
    super.initState();
    // Neue Daten (Hintergrund-Sync, Verbindung, Demo) → neu lesen.
    ref.listenManual(
      settingsProvider.select((s) => (projectsSignature(s.rcProjects), s.adMobHasData, s.demoMode, s.reportCurrency)),
      (_, _) => reloadAfterChange(this, _load),
    );
    // Rückkehr in die App oder den Bereich, wieder online: wie beim Öffnen.
    _life = AppLifecycleListener(onResume: _refresh);
    ref.listenManual(settingsProvider.select((s) => s.area == AppArea.overview), (_, visible) {
      if (visible) _refresh();
    });
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _refresh();
    });
    // Der Sync erhöht die Revision je Fortschrittsschritt: gebündelt neu lesen.
    ref.listenManual(txSyncControllerProvider.select((s) => s.revision), (_, _) {
      if (_rereadTimer?.isActive ?? false) return;
      _rereadTimer = Timer(const Duration(seconds: 1), _reread);
    });
    ref.listenManual(dataVersionProvider, (_, _) => _reread());
    ref.listenManual(backfillProgressProvider, (_, _) => _reread());
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _life.dispose();
    _rereadTimer?.cancel();
    super.dispose();
  }

  DateTime get _now => ref.read(clockProvider).now().toUtc();
  bool get _visible => ref.read(settingsProvider).area == AppArea.overview;

  /// Nur den Cache neu lesen; beim Öffnen des Bereichs geschieht das ohnehin.
  void _reread() {
    if (mounted && _visible) unawaited(_read(_latest.current));
  }

  /// Aktualisieren wie beim Öffnen. Läuft schon ein Abruf, folgt der nächste
  /// erst danach, damit nichts doppelt angefordert wird.
  void _refresh() {
    if (!mounted || !_visible) return;
    if (_running != null) {
      _again = true;
      _reread();
      return;
    }
    unawaited(_load());
  }

  /// Liest den Cache; [apply] ändert im selben Schritt den Ladezustand.
  Future<void> _read(int gen, [void Function()? apply]) async {
    final read = ++_reads;
    final rcRepo = ref.read(revenueCatRepositoryProvider);
    final adRepo = ref.read(adMobRepositoryProvider);
    final s = ref.read(settingsProvider);
    final f = overviewPlan(_now).single;
    final rc = s.rcHasData ? await rcRepo?.cachedSeries(f.metric, f.range, f.resolution) : null;
    final today = s.rcHasData ? await rcRepo?.cachedToday() : null;
    final ads = s.adMobHasData ? await adRepo?.snapshot() : null;
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      if (read > _shown) {
        _shown = read;
        _rc = rc;
        _today = today;
        _ads = ads;
      }
      apply?.call();
    });
  }

  Future<void> _load({bool force = false}) async {
    final gen = _running = _latest.begin();
    _again = false;
    try {
      await _run(gen, force: force);
    } finally {
      if (_running == gen) {
        _running = null;
        if (_again) _refresh();
      }
    }
  }

  Future<void> _run(int gen, {required bool force}) async {
    await _read(gen);
    if (!mounted || !_latest.isCurrent(gen)) return;
    final s = ref.read(settingsProvider);
    final now = _now;
    final plan = overviewPlan(now);
    final rcRepo = ref.read(revenueCatRepositoryProvider);
    final adRepo = ref.read(adMobRepositoryProvider);
    final tracker = ref.read(syncStatusProvider.notifier);
    final fetchAllowed = _visible && ref.isOnline; // offline: Cache zeigen
    final useRc = fetchAllowed && rcRepo != null && s.rcUsable;
    final todayDue = <String>{
      if (useRc)
        for (final p in rcRepo.projects)
          if (p.usable &&
              isStale((await rcRepo.cachedToday(project: p.id))?.fetchedAt, now, rcTodayFreshness, force: force))
            p.id,
    };
    final seriesDue = useRc && await planIsStale(rcRepo, plan, now: now, force: force);
    final adDue =
        fetchAllowed &&
        adRepo != null &&
        s.adMobUsable &&
        !s.demoMode &&
        isStale(_ads?.recentAt, now, adMobTodayFreshness, force: force);
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _loading
        ..clear()
        ..addAll([if (todayDue.isNotEmpty) _Job.rcToday, if (seriesDue) _Job.rcSeries, if (adDue) _Job.adMob]);
      _todayPending
        ..clear()
        ..addAll(todayDue);
      if (_loading.isNotEmpty) _errors.clear();
    });
    if (_loading.isEmpty) return;

    final errors = <DataSource, SourceException?>{};
    final rcErrors = <String, SourceException>{};

    /// Führt einen Abruf aus und zeigt sein Ergebnis sofort an.
    Future<void> run(_Job job, Future<void> Function() fetch) async {
      final src = job.source;
      var failed = false;
      try {
        await (s.demoMode ? fetch() : tracker.track(src, fetch));
      } on SourceException catch (e) {
        failed = true;
        errors[src] ??= e;
      } catch (_) {
        failed = true;
        errors[src] ??= SourceException(ErrorKind.unknown, source: src);
      }
      if (!mounted) return;
      await _read(gen, () {
        _loading.remove(job);
        if (job == _Job.rcToday) _todayPending.clear();
        if (failed) _errors[src] = errors[src]!.kind;
        _projectErrors = {...rcErrors};
      });
    }

    // Die Tagesreihe folgt, sobald alle Heute-Abrufe im Limiter stehen; auf
    // deren Antwort wartet sie nicht.
    final queued = Completer<void>();
    var open = todayDue.length;
    if (open == 0) queued.complete();
    void todayQueued() {
      if (--open == 0) queued.complete();
    }

    await Future.wait([
      if (todayDue.isNotEmpty)
        run(_Job.rcToday, () async {
          final counts = <RcTodayCount>[];
          final r = await refreshStaleProjects(
            rcRepo!,
            now: now,
            freshness: rcTodayFreshness,
            force: force,
            fetchedAt: (id) async => todayDue.contains(id) ? null : now,
            fetch: (id) async {
              var reported = false;
              void report() {
                if (reported) return;
                reported = true;
                todayQueued();
              }

              try {
                counts.addAll(await rcRepo.fetchToday(project: id, onQueued: report));
              } finally {
                report();
                if (mounted) await _read(gen, () => _todayPending.remove(id));
              }
            },
          );
          rcErrors.addAll(r.errors);
          // Fehlt ein heutiger Kauf im Index (z. B. neuer Käufer), gleich nachsehen.
          if (counts.isNotEmpty && !s.demoMode && mounted) {
            unawaited(ref.read(txSyncControllerProvider.notifier).reconcileToday(counts));
          }
          if (r.errors.isNotEmpty && r.errors.length == r.fetched.length) throw r.errors.values.first;
        }),
      if (seriesDue)
        run(_Job.rcSeries, () async {
          await queued.future;
          final out = await runRcPlan(rcRepo, plan, now: now, force: force);
          for (final o in out) {
            for (final e in o.errors.entries) {
              rcErrors.putIfAbsent(e.key, () => e.value);
            }
          }
          final err = out.map((o) => o.error).whereType<SourceException>().firstOrNull;
          if (err != null) throw err;
        }),
      if (adDue) run(_Job.adMob, adRepo.refresh),
    ]);
    if (!mounted || s.demoMode) return;
    if (errors[DataSource.adMob]?.isAuthorization ?? false) {
      await ref.read(adMobConnectorProvider).markReauthRequired();
      if (!mounted) return;
    }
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

  /// Heute-Wert, sofern er vom laufenden UTC-Tag stammt.
  RcTodaySnapshot? get _currentToday => _today?.date == dateOnly(_now) ? _today : null;

  /// Fehlt dem Heute-Anteil noch ein Wert, der gerade geladen wird? Dann steht
  /// ein Platzhalter statt einer kurzzeitigen Teilsumme.
  bool get _rcTodayLoading {
    final today = _currentToday;
    if (_todayPending.isEmpty) return false;
    if (today == null || today.byProject.isEmpty) return today?.value == null;
    return _todayPending.any((id) => today.byProject[id]?.value == null);
  }

  OverviewInput _input() {
    final s = ref.read(settingsProvider);
    final now = _now;
    final tz = _ads?.timeZone ?? s.adMob?.timeZone;
    final adToday = todayInZone(tz, now);
    final adDays = {for (final e in (_ads?.days ?? const {}).entries) e.key: e.value.earnings};
    final today = _currentToday;
    // Einzige Stelle der Umrechnung: Karten, Balken, Sheets und CSV rechnen mit
    // dem Ergebnis weiter.
    double? basis(double? gross) => s.overviewBasis == RcBasis.net ? s.netModel.apply(gross) : gross;
    return OverviewInput(
      rcConnected: s.rcHasData,
      adConnected: s.adMobHasData,
      rcToday: DateTime.utc(now.year, now.month, now.day),
      adToday: adToday,
      rcTodayValue: basis(today?.value),
      rcTodayPrevious: basis(today?.previous),
      rcTodayPreviousDay: basis(today?.previousDay),
      adTodayPrevious: adPreviousUntil(adDays, adToday, zone: tz, asOf: _ads?.recentAt),
      rcDays: {
        for (final p in _rc?.points ?? const <SeriesPoint>[])
          if (p.value != null) p.date: basis(p.value)!,
      },
      rcMissing: {
        for (final p in _rc?.points ?? const <SeriesPoint>[])
          if (p.missing.isNotEmpty) p.date: p.missing,
      },
      adDays: adDays,
      adProvisional: _ads?.provisional ?? const {},
      rcCurrency: _rc?.currency ?? s.reportCurrency,
      adCurrency: _ads?.currency ?? s.reportCurrency,
    );
  }

  SourceMeta _meta(DataSource src, DateTime? asOf, Duration freshness, {String? note}) {
    final now = _now;
    // Demo-Daten sind immer aktuell (synthetisch, kein Abruf).
    if (ref.read(demoModeProvider)) return SourceMeta(state: MetaState.fresh, source: src, asOf: now);
    final state = _loading.any((j) => j.source == src)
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
    final s = ref.read(settingsProvider);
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
        rcBasis: s.overviewBasis == RcBasis.net
            ? rcCsvBasis(net: true, model: s.netModel, filter: RcFilterSelection.none)
            : 'gross',
      ),
    );
  }

  void _openSheet(OverviewInput i, String? tz, {OverviewCard? card}) {
    final s = ref.read(settingsProvider);
    showOverviewSheet(
      context,
      data: OverviewSheetData(
        input: i,
        card: card,
        today: _currentToday,
        series: _rc,
        ads: _ads,
        projects: ref.read(includedProjectsProvider),
        net: s.overviewBasis == RcBasis.net,
        netModel: s.netModel,
      ),
      transactions: i.rcConnected ? ref.read(transactionsRepositoryProvider) : null,
    );
  }

  void _openInfo(OverviewInput i, String? tz) {
    final l = AppLocalizations.of(context);
    final s = ref.read(settingsProvider);
    final net = s.overviewBasis == RcBasis.net;
    showInfoSheet(
      context,
      title: l.overviewInfoTitle,
      paragraphs: [
        l.mixedBasisHint,
        if (i.rcConnected) l.overviewBasisInfo(net ? l.metricNet : l.basisGross),
        if (i.rcConnected && net)
          '${l.netModel(vat: compactPercent(s.netModel.vatPercent), fee: compactPercent(s.netModel.storeFeePercent))}. '
              '${l.netModelDisclaimer}',
        [l.todayApproxHint, if (i.adConnected) l.todayApproxAdHint].join(' '),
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
    final s = ref.watch(settingsProvider);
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
          if (i.adConnected) _meta(DataSource.adMob, _ads?.recentAt, adMobTodayFreshness),
        ],
      ),
    );

    Widget periodCard(OverviewCard c) {
      final v = c.current;
      final value = money(v.total);
      final without = withoutProjectsText(l, projects, v.missing);
      return PeriodCard(
        key: ValueKey('period-${c.period.name}'),
        title: cardPeriodTitle(l, c.period),
        onTap: () => _openSheet(i, tz, card: c),
        value: value,
        compareText: cardPeriodCompare(l, c.period),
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
      _TodayCard(
        input: i,
        today: _currentToday,
        adAsOf: _ads?.recentAt,
        rcLoading: _rcTodayLoading,
        adLoading: _loading.contains(_Job.adMob),
        net: i.rcConnected && s.overviewBasis == RcBasis.net,
        projects: projects,
        timeZone: tz,
        onInfo: () => _openInfo(i, tz),
        onTap: () => _openSheet(i, tz),
      ),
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

/// Heute-Karte: Gesamtwert mit angenähertem Vergleich zur Vorwoche, RevenueCat
/// bis jetzt mit Stand-Uhrzeit und Delta in %, AdMob vorläufig mit Stand-Uhrzeit
/// ohne Delta, Aufteilungsbalken, Info-Symbol. Antippen öffnet das Detail-Sheet.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.input,
    required this.today,
    required this.adAsOf,
    required this.rcLoading,
    required this.adLoading,
    required this.net,
    required this.projects,
    required this.timeZone,
    required this.onInfo,
    required this.onTap,
  });
  final OverviewInput input;
  final RcTodaySnapshot? today;

  /// Stand der AdMob-Werte.
  final DateTime? adAsOf;

  /// Ein noch unbekannter Wert (auch eines Projekts) wird gerade geladen.
  final bool rcLoading;
  final bool adLoading;

  /// Umsatzbasis Netto (Modell).
  final bool net;
  final List<IncludedProject> projects;
  final String? timeZone;
  final VoidCallback onInfo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final i = input;
    final adValue = adTodayValue(i);
    final adPending = i.adConnected && adLoading && adValue == null;
    final pending = rcLoading || adPending;
    final rcValue = rcLoading ? null : i.rcTodayValue;
    final total = pending ? null : todayTotal(i);
    final previous = pending ? null : todayPreviousTotal(i);
    final cur = i.rcConnected ? i.rcCurrency : i.adCurrency;
    String clock(DateTime t) => DateFormat.Hm(f.locale).format(t.toLocal());
    final time = today == null ? null : clock(today!.fetchedAt);
    final d = rcLoading ? null : today?.delta;
    final without = rcLoading ? null : withoutProjectsText(l, projects, today?.missing ?? const []);
    const tabular = [FontFeature.tabularFigures()];

    Widget source({
      required String name,
      required Color color,
      required Color textColor,
      required double? value,
      required bool loading,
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
              value != null
                  ? f.currency(value, currency)
                  : loading
                  ? l.loading
                  : l.notAvailable,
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
      loading: rcLoading,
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
      loading: adPending,
      currency: i.adCurrency,
      extra: [
        Text(l.provisional, key: const ValueKey('today-provisional'), style: small),
        if (adValue != null && adAsOf != null)
          Text(l.todayAsOf(clock(adAsOf!)), key: const ValueKey('today-ad-asof'), style: small),
        if (!_utcZone(timeZone)) Text(l.todayTzShort(timeZone!), key: const ValueKey('today-tz'), style: small),
      ],
    );
    final stacked = largeText(context);
    final parts = [if (i.rcConnected) rcPart, if (i.adConnected) adPart];

    return GlassCard(
      key: const ValueKey('today-card'),
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 18),
      child: Semantics(
        button: true,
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
                total != null
                    ? f.currency(total, cur)
                    : pending
                    ? l.loading
                    : l.notAvailable,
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
            if (total != null && previous != null)
              Padding(
                padding: const EdgeInsets.only(right: 10, top: 2),
                child: ApproxDeltaText(
                  key: const ValueKey('today-delta'),
                  current: total,
                  previous: previous,
                  currency: cur,
                ),
              ),
            if (net)
              Padding(
                padding: const EdgeInsets.only(right: 10, top: 2),
                child: Text(l.metricNet, key: const ValueKey('today-basis'), style: small),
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
    final text = deltaLabel(d, formattersOf(context), DeltaUnit.percentOnly);
    final color = deltaColor(context.rw, d, neutral: d.noBase);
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
