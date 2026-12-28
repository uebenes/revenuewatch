/// RevenueCat-Übersicht (revenuecat-overview „Kennzahlkarten der Übersicht“):
/// Kennzahlkarten mit Wert, Bezugsfenster, Delta und Sparkline. Jede Karte
/// lädt, aktualisiert sich und scheitert unabhängig; Antippen öffnet die
/// Detailseite. Karten mit derselben Reihe (Brutto und Netto, MRR und ARR)
/// werden gemeinsam fertig.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/sync_policy.dart';
import '../../app/sync_status.dart';
import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../domain/load_plan.dart';
import '../../domain/metrics.dart';
import '../../domain/periods.dart';
import '../../domain/rc_kpis.dart';
import '../../domain/rc_metrics.dart';
import '../../domain/rc_projects.dart' show projectsSignature;
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/rc_loader.dart';
import '../../repositories/repositories.dart';
import '../charts/sparkline.dart';
import '../common/cards.dart';
import '../common/delta_text.dart';
import '../common/labels.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../connections/connectors.dart';
import '../customers/customers_page.dart';
import '../settings/connection_pages.dart';
import 'rc_detail_page.dart';
import 'rc_fetch.dart';
import '../common/dock_padding.dart';

class RevenueCatScreen extends ConsumerStatefulWidget {
  const RevenueCatScreen({super.key});

  @override
  ConsumerState<RevenueCatScreen> createState() => _RevenueCatScreenState();
}

class _RevenueCatScreenState extends ConsumerState<RevenueCatScreen> {
  /// Ergebnis und Ladezustand je abgerufener Reihe ([chartMetricFor]).
  final _out = <RcMetric, RcFetchOutcome>{};
  final _loading = <RcMetric>{};

  /// Neuester Lauf je Reihe: Ein älterer ändert weder deren Wert noch deren
  /// Ladezustand. Je Reihe, weil „Wiederholen“ nur eine davon lädt.
  final _runs = <RcMetric, LatestOnly>{};

  RcOverviewSnapshot? _overview;
  bool _overviewLoading = false;
  final _overviewRun = LatestOnly();
  Map<String, SourceException> _overviewErrors = const {};

  @override
  void initState() {
    super.initState();
    ref.listenManual(onlineProvider, (prev, next) {
      if (prev?.value == false && next.value == true) _load();
    });
    ref.listenManual(
      settingsProvider.select((s) => (s.reportCurrency, projectsSignature(s.rcProjects), s.demoMode)),
      (_, _) => reloadAfterChange(this, () => _load(reset: true)),
    );
    // Abrufe erst, wenn der Bereich sichtbar wird (IndexedStack baut alle Tabs);
    // sonst belegen die Kennzahlen das Kontingent vor dem Heute-Wert.
    ref.listenManual(settingsProvider.select((s) => s.rcOverviewVisible), (_, visible) {
      if (visible) _load();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// [only]: nur diese Reihen (Wiederholen einer Karte). [reset]: andere
  /// Projekte oder Währung, die angezeigten Werte gelten nicht mehr.
  Future<void> _load({bool force = false, Set<RcMetric>? only, bool reset = false}) async {
    final repo = ref.read(revenueCatRepositoryProvider);
    if (repo == null || !mounted) return;
    final now = ref.read(clockProvider).now();
    // Raten gibt es bei mehreren Projekten nur je Projekt (Detailseite).
    final plan = [
      for (final f in kpiPlan(now))
        if ((only == null || only.contains(f.metric)) && fetchTargets(repo, f).isNotEmpty) f,
    ];
    final runs = {for (final f in plan) f.metric: (_runs[f.metric] ??= LatestOnly()).begin()};
    bool current(RcMetric m) => mounted && _runs[m]!.isCurrent(runs[m]!);
    final overviewRun = only == null ? _overviewRun.begin() : null;
    bool overviewCurrent() => mounted && overviewRun != null && _overviewRun.isCurrent(overviewRun);
    final wasLoading = {..._loading};
    final overviewWasLoading = _overviewLoading;

    void finish(RcMetric m, [RcFetchOutcome? o]) {
      if (!current(m)) return;
      setState(() {
        if (o != null) _out[m] = o;
        _loading.remove(m);
      });
    }

    /// Gespeicherter Stand. Läuft für eine Reihe noch ein Abruf, kann er erst
    /// für einen Teil der Projekte neu sein: Dann bleibt der bisherige Wert,
    /// ebenso wenn er schon einen neueren Zeitraum zeigt.
    void showCached(List<RcFetchOutcome> cached) {
      if (!mounted) return;
      setState(() {
        for (final o in cached) {
          final m = o.fetch.metric;
          if (!current(m)) continue;
          final shown = _out[m]?.snapshot;
          final end = o.snapshot?.range.end;
          final keep =
              !reset &&
              shown != null &&
              (wasLoading.contains(m) || end == null || shown.range.end.isAfter(end));
          if (!keep) _out[m] = o;
        }
      });
    }

    final s = ref.read(settingsProvider);
    final fetching = s.rcOverviewVisible;
    setState(() {
      if (fetching) _loading.addAll(plan.map((f) => f.metric));
      if (overviewRun != null) _overviewLoading = fetching;
    });
    try {
      if (overviewRun != null) {
        final overview = await repo.cachedOverview();
        if (overviewCurrent() && (reset || !overviewWasLoading || _overview == null)) {
          setState(() => _overview = overview);
        }
      }
      if (!mounted) return;
      if (!fetching) {
        showCached(await runRcPlan(repo, plan, now: now, allowFetch: false, fallback: true));
        return;
      }
      // Die aktuellen Werte (MRR, Abos, Aktive Kunden) gehen vor den Reihen
      // hinaus; auf ihre Antwort warten die Reihen nicht.
      final queued = Completer<void>();
      await Future.wait([
        if (overviewRun != null)
          _loadOverview(repo, now, force: force, onQueued: queued.complete, isCurrent: overviewCurrent),
        loadRcPlan(
          ref,
          plan,
          force: force,
          fallback: true,
          after: overviewRun == null ? null : queued.future,
          onCached: showCached,
          onResult: (o) => finish(o.fetch.metric, o),
        ),
      ]);
    } finally {
      for (final m in runs.keys) {
        finish(m);
      }
      if (overviewCurrent()) setState(() => _overviewLoading = false);
    }
  }

  /// Aktuelle Werte der RevenueCat-Übersicht. Sie wechseln erst, wenn der
  /// Abruf für alle Projekte beendet ist. [onQueued]: genau einmal, sobald alle
  /// Anfragen eingereiht sind oder keine nötig ist.
  Future<void> _loadOverview(
    RevenueCatRepository repo,
    DateTime now, {
    required bool force,
    required void Function() onQueued,
    required bool Function() isCurrent,
  }) async {
    final s = ref.read(settingsProvider);
    final due = <String>{};
    try {
      // Dieser Abruf ist der erste beim Öffnen: Netzstatus abwarten, sonst
      // liefe er offline los (unbekannt gilt als online).
      await ref.read(onlineProvider.future);
      if (mounted && s.rcUsable && ref.isOnline) {
        for (final p in repo.projects) {
          if (!p.usable) continue;
          final at = (await repo.cachedOverview(project: p.id))?.fetchedAt;
          if (isStale(at, now, rcFreshness, force: force)) due.add(p.id);
        }
      }
    } finally {
      if (due.isEmpty) onQueued();
    }
    if (due.isEmpty) {
      if (isCurrent()) setState(() => _overviewLoading = false);
      return;
    }
    final open = {...due};
    void queued(String id) {
      if (open.remove(id) && open.isEmpty) onQueued();
    }

    Future<Map<String, SourceException>> refresh() => forEachUsableProject(repo, (id) async {
      if (!due.contains(id)) return;
      try {
        await repo.fetchOverview(project: id, onQueued: () => queued(id));
      } finally {
        queued(id);
      }
    });
    var errors = const <String, SourceException>{};
    if (s.demoMode) {
      await refresh();
    } else {
      try {
        await ref.read(syncStatusProvider.notifier).track(DataSource.revenueCat, () async {
          errors = await refresh();
          if (errors.isNotEmpty && errors.length == due.length) throw errors.values.first;
        });
      } on SourceException {
        // Fehler je Projekt stehen in [errors].
      }
    }
    if (!mounted) return;
    final overview = await repo.cachedOverview();
    if (isCurrent()) {
      setState(() {
        _overview = overview ?? _overview;
        _overviewErrors = errors;
        _overviewLoading = false;
      });
    }
    if (mounted && !s.demoMode) await ref.read(rcConnectorProvider).markRejected(errors);
  }

  void _openDetail(RcMetric metric) {
    var page = metric;
    // Brutto und Netto öffnen dieselbe Seite mit ihrer Basis.
    if (chartMetricFor(metric) == RcMetric.gross) {
      page = RcMetric.gross;
      final detail = ref.read(settingsProvider).nav.rcDetail;
      final basis = metric == RcMetric.net ? RcBasis.net : RcBasis.gross;
      unawaited(ref.read(settingsProvider.notifier).setRcDetail(detail.copyWith(basis: basis)));
    }
    unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RcDetailPage(metric: page))));
  }

  static RcOverviewValues? _values(RcOverviewSnapshot? o) => o == null
      ? null
      : RcOverviewValues(
          mrr: o.mrr,
          activeSubscriptions: o.activeSubscriptions,
          activeCustomers28d: o.activeCustomers28d,
        );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final s = ref.watch(settingsProvider);
    final now = ref.read(clockProvider).now();
    final o = _overview;
    final projects = ref.watch(includedProjectsProvider);
    final multi = projects.length > 1;
    final netModel = ref.watch(netModelProvider);

    /// Tag nach dem Ende der angezeigten Reihe; bei aktuellem Stand heute.
    DateTime seriesToday(RcMetric chart) =>
        _out[chart]?.snapshot?.range.end.add(const Duration(days: 1)) ?? dateOnly(now);
    final overviewValues = multi
        ? sumOverviewValues(
            projects: [for (final p in projects) p.id],
            overview: (id) => _values(o?.byProject[id]),
            series: (id, m) => _out[m]?.snapshot?.byProject[id]?.points,
            today: seriesToday,
          )
        : _values(o) ?? const RcOverviewValues();
    final series = {for (final e in _out.entries) e.key: e.value.snapshot?.points};

    /// Datum des Stands, wenn er nicht der aktuelle ist: Abrufdatum der
    /// aktuellen Werte bzw. Ende der Reihe.
    String? asOf(RcMetric chart) {
      String day(DateTime d) => d.year == now.toUtc().year ? f.shortDate(d) : f.date(d);
      if (o != null && _values(o)!.of(chart) != null) {
        // Projekte ohne gültigen Key oder mit Fehler nennt der Hinweis.
        final parts = [
          for (final p in projects)
            if (p.usable && !_overviewErrors.containsKey(p.id)) ?o.byProject[p.id]?.fetchedAt,
        ]..sort();
        final at = dateOnly(parts.firstOrNull ?? o.fetchedAt);
        return at == dateOnly(now) ? null : l.asOf(day(at));
      }
      final end = _out[chart]?.snapshot?.range.end;
      final expected = kpiPlan(now).firstWhere((f) => f.metric == chart).range.end;
      return end == null || !end.isBefore(expected) ? null : l.kpiDataUntil(day(end));
    }

    /// „ohne Projekt B“ bei Teilsummen, „Veraltet: B“ bei altem Stand.
    String? note(RcMetric chart, KpiFigure fig) {
      final outcome = _out[chart];
      final withData = {
        for (final e in (outcome?.snapshot?.byProject ?? const {}).entries)
          if (e.value != null) e.key,
      };
      final errors = {
        ...?outcome?.errors,
        if (rcOverviewMetrics.contains(chart)) ..._overviewErrors,
      };
      final stale = staleProjectIds(projects, withData: withData, errors: errors);
      final parts = [
        if (withoutProjectsText(l, projects, fig.missing) case final t?) '${l.incomplete} · $t',
        if (stale.isNotEmpty) l.staleProjects(projectNames(projects, stale)),
      ];
      return parts.isEmpty ? null : parts.join('\n');
    }

    final currency = _out[RcMetric.gross]?.snapshot?.currency ?? o?.currency ?? s.reportCurrency;

    Widget card(RcKpi k) {
      final metric = kpiMetric(k);
      final chart = chartMetricFor(metric);
      final def = rcMetricDefs[metric]!;
      if (multi && !def.summable) {
        return KpiCard(
          key: ValueKey('kpi-${k.name}'),
          icon: kpiIconFor(metric),
          title: l.rcMetric(metric),
          window: '',
          placeholder: l.perProject,
          onTap: () => _openDetail(metric),
        );
      }
      final fig = kpiFigure(
        k,
        series: series,
        today: seriesToday(chart),
        overview: overviewValues,
        netModel: netModel,
      );
      final outcome = _out[chart];
      final err = outcome?.error;
      final window = switch (kpiWindow(k)) {
        KpiWindow.current => chart == RcMetric.mrr ? l.kpiCurrentGross : l.kpiCurrent,
        KpiWindow.last28 => l.windowLast28,
        KpiWindow.lastMonth => l.periodLastMonth,
        KpiWindow.arpu30 => l.windowArpu30,
      };
      final hasData = outcome?.snapshot != null || (fig.value != null && (multi || k == RcKpi.activeCustomers));
      return KpiCard(
        key: ValueKey('kpi-${k.name}'),
        icon: kpiIconFor(metric),
        title: l.rcMetric(metric),
        window: window,
        value: fig.value == null && !hasData ? null : f.metric(fig.value, def.unit, currencyCode: currency),
        delta: fig.delta == null
            ? null
            : DeltaText(
                current: fig.value!,
                previous: fig.previous!,
                unit: def.unit == MetricUnit.currency ? DeltaUnit.currency : DeltaUnit.count,
                currency: currency,
                fontSize: 12.5,
              ),
        sparkline: fig.spark.any((v) => v != null) ? Sparkline(values: fig.spark, color: rw.rc) : null,
        note: note(chart, fig),
        asOf: asOf(chart),
        loading: _loading.contains(chart) || (_overviewLoading && rcOverviewMetrics.contains(chart)),
        error: err == null ? null : l.kpiLoadError,
        onRetry: () => _load(force: true, only: {chart}),
        onTap: () => _openDetail(metric),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(
        key: const ValueKey('rc-kpis'),
        padding: dockListPadding(context),
        children: [
          // Einstieg in die Kundensicht (revenuecat-overview), auch während des Nachladens.
          const Align(alignment: Alignment.centerRight, child: CustomersButton()),
          const SizedBox(height: 8),
          const ProjectStatusLines(),
          for (final k in RcKpi.values) card(k),
        ],
      ),
    );
  }
}

/// Kompakter Button „Kunden“ (Symbol und Text, Quellfarbe Violett,
/// Trefferfläche mindestens 44×44); öffnet die Kunden-Seite im Bereich.
class CustomersButton extends StatelessWidget {
  const CustomersButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    return TextButton.icon(
      key: const ValueKey('rc-customers'),
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        foregroundColor: rw.rcText,
        backgroundColor: rw.rcSoft,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CustomersPage())),
      icon: const Icon(RwIcons.activeCustomers, size: 20),
      label: Text(l.customersOpen, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
