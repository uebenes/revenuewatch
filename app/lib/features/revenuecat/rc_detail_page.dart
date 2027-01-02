/// Detailseite einer RevenueCat-Kennzahl (revenuecat-overview „Detailseite je
/// Kennzahl“): Kopfwert mit Delta und Zeitraum, Kurve mit Vorperiode,
/// Statistik nach Kennzahlart, Einstellungen Zeitraum, Auflösung, Basis
/// (nur Umsatz), Filter (nur auf dieser Seite, nicht gespeichert) und
/// Vorperiode. Zeitraum/Auflösung/Basis/Vorperiode gelten für alle
/// Detailseiten.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/sync_policy.dart';
import '../../core/theme.dart';
import '../../domain/load_plan.dart';
import '../../domain/metrics.dart';
import '../../domain/net_model.dart';
import '../../domain/periods.dart';
import '../../domain/rc_filters.dart';
import '../../domain/rc_kpis.dart';
import '../../domain/rc_metrics.dart';
import '../../domain/rc_projects.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/rc_loader.dart';
import '../charts/csv_export.dart';
import '../charts/revenue_chart.dart';
import '../common/chips.dart';
import '../common/delta_text.dart';
import '../common/formatting.dart';
import '../common/glass.dart';
import '../common/glass_switch.dart';
import '../common/header.dart';
import '../common/info_sheet.dart';
import '../common/labels.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import 'rc_fetch.dart';
import '../common/dock_padding.dart';

/// Tatsächliche Auswahl einer Detailseite: Aktive Kunden immer die letzten
/// 28 Tage in Tagesauflösung.
({DateRange range, DateRange previous, Resolution resolution, PeriodId period, bool window28}) rcDetailEffective(
  RcMetric metric,
  RcDetailSelection sel,
  DateTime now,
) {
  if (metric == RcMetric.activeCustomers) {
    final r = last28Days(now);
    return (range: r, previous: r.previous(), resolution: Resolution.day, period: sel.period, window28: true);
  }
  final p = isPeriodAvailable(sel.period, now) ? sel.period : PeriodId.lastMonth;
  final r = periodRange(p, now);
  return (
    range: r,
    previous: r.previous(calendarMonths: isCalendarMonthPeriod(p)),
    resolution: allowedResolution(p, sel.resolution),
    period: p,
    window28: false,
  );
}

/// Berechnungsbasis für die CSV: Umrechnung der Kennzahl (Netto-Prozentsätze,
/// ARR aus MRR), Projekt (nur bei mehreren; `all` = Summe) und aktive Filter.
String rcCsvBasis({
  required RcMetric metric,
  required NetModel model,
  required RcFilterSelection filter,
  String? project,
}) {
  final base = switch (metric) {
    RcMetric.net =>
      'net_model vat=${compactPercent(model.vatPercent)}% store_fee=${compactPercent(model.storeFeePercent)}%',
    RcMetric.arr => 'revenuecat; arr=mrr*12',
    _ => 'revenuecat',
  };
  final parts = [
    if (project != null) 'project=$project',
    for (final d in RcFilterDimension.values)
      if (filter.values[d] != null) '${d.name}=${filter.values[d]}',
  ];
  if (parts.isEmpty) return base;
  return '$base; filter ${parts.join(' ')}';
}

class RcDetailPage extends ConsumerStatefulWidget {
  const RcDetailPage({super.key, required this.metric}) : assert(metric != RcMetric.net, 'Basis der Seite Umsatz');

  /// Kennzahl der Seite. Netto hat keine eigene Seite, sondern ist die Basis
  /// Netto ([RcDetailSelection.basis]) der Seite Umsatz.
  final RcMetric metric;

  @override
  ConsumerState<RcDetailPage> createState() => _RcDetailPageState();
}

class _RcDetailPageState extends ConsumerState<RcDetailPage> {
  RcFilterSelection _filter = RcFilterSelection.none;

  /// Gewähltes Projekt; null = Standard der Kennzahl. Gilt nur auf dieser Seite.
  String? _project;
  RcChartFilterOptions _options = RcChartFilterOptions.empty;
  List<RcFetchOutcome> _out = const [];
  bool _loading = false;
  final _latest = LatestOnly();

  RcMetric get _metric => widget.metric;

  List<IncludedProject> get _projects => ref.read(includedProjectsProvider);
  bool get _summable => rcMetricDefs[_metric]!.summable;

  /// Wirksame Projektwahl: null = alle (bzw. das einzige). Raten gibt es nur
  /// je Projekt, Standard ist das erste.
  String? get _effectiveProject {
    final projects = _projects;
    if (projects.length < 2) return null;
    if (projects.any((p) => p.id == _project)) return _project;
    return _summable ? null : projects.first.id;
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      settingsProvider.select((s) => (s.nav.rcDetail, s.reportCurrency, s.demoMode, projectsSignature(s.rcProjects))),
      (prev, next) {
        // Basis-Wechsel braucht keinen Abruf (Netto wird lokal berechnet).
        if (prev != null &&
            prev.$1.period == next.$1.period &&
            prev.$1.resolution == next.$1.resolution &&
            prev.$1.compare == next.$1.compare &&
            prev.$2 == next.$2 &&
            prev.$3 == next.$3 &&
            prev.$4 == next.$4) {
          return;
        }
        reloadAfterChange(this, _load);
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _loadOptions();
    });
  }

  Future<void> _loadOptions() async {
    final repo = ref.read(revenueCatRepositoryProvider);
    if (repo == null) return;
    // Bei „Alle Projekte“ nur, um die unterstützten Filter (deaktiviert) zu zeigen.
    final projects = _projects;
    final wanted = _effectiveProject;
    final project = projects.length < 2
        ? null
        : wanted ?? (projects.where((p) => p.usable).firstOrNull ?? projects.first).id;
    try {
      final o = await repo.filterOptions(_metric, project: project);
      if (mounted && _effectiveProject == wanted) setState(() => _options = o);
    } catch (_) {
      // Ohne Options keine Filter (nicht unterstützt bzw. offline).
    }
  }

  List<RcFetch> _plan() {
    final now = ref.read(clockProvider).now();
    final sel = ref.read(settingsProvider).nav.rcDetail;
    final eff = rcDetailEffective(_metric, sel, now);
    return [
      RcFetch(_metric, eff.range, eff.resolution, filter: _filter, project: _effectiveProject),
      if (sel.compare) RcFetch(_metric, eff.previous, eff.resolution, filter: _filter, project: _effectiveProject),
    ];
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    final gen = _latest.begin();
    final plan = _plan();
    setState(() => _loading = true);
    final out = await loadRcPlan(
      ref,
      plan,
      force: force,
      onCached: (c) {
        if (mounted && _latest.isCurrent(gen)) setState(() => _out = c);
      },
    );
    if (!mounted || !_latest.isCurrent(gen)) return;
    setState(() {
      _out = out;
      _loading = false;
    });
  }

  void _setProject(String? id) {
    // Filterwerte sind je Projekt verschieden.
    setState(() {
      _project = id;
      _filter = RcFilterSelection.none;
      _options = RcChartFilterOptions.empty;
    });
    _load();
    _loadOptions();
  }

  Future<void> _pickProject(List<IncludedProject> projects) async {
    final l = AppLocalizations.of(context);
    final current = _effectiveProject;
    final picked = await showProjectPicker(context, projects, current, all: _summable ? l.filterAllProjects : null);
    if (picked != null && picked.id != current) _setProject(picked.id);
  }

  void _setFilter(RcFilterDimension d, String? value) {
    setState(() => _filter = _filter.withValue(d, value));
    _load();
  }

  Future<void> _pickFilter(RcFilterDimension d, RcFilterSpec spec) async {
    final l = AppLocalizations.of(context);
    final all = switch (d) {
      RcFilterDimension.store => l.filterAllStores,
      RcFilterDimension.country => l.filterAllCountries,
      RcFilterDimension.product => l.filterAllProducts,
    };
    final current = _filter.values[d];
    final picked = await showRwSheet<({String? id})>(
      context,
      builder: (c) {
        final rw = c.rw;
        Widget option(String? id, String label) => ListTile(
          key: ValueKey('filter-option-${id ?? 'all'}'),
          contentPadding: EdgeInsets.zero,
          title: Text(label, style: TextStyle(color: rw.text)),
          trailing: id == current ? Icon(Icons.check_rounded, color: rw.rcText) : null,
          onTap: () => Navigator.of(c).pop((id: id)),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(title: _dimName(l, d)),
            option(null, all),
            for (final v in spec.values) option(v.id, v.displayName),
          ],
        );
      },
    );
    if (picked != null && picked.id != current) _setFilter(d, picked.id);
  }

  String _dimName(AppLocalizations l, RcFilterDimension d) => switch (d) {
    RcFilterDimension.store => l.txStore,
    RcFilterDimension.country => l.txCountry,
    RcFilterDimension.product => l.txProduct,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final s = ref.watch(settingsProvider);
    final sel = s.nav.rcDetail;
    final netModel = ref.watch(netModelProvider);
    final now = ref.read(clockProvider).now();
    final eff = rcDetailEffective(_metric, sel, now);
    final isRevenue = _metric == RcMetric.gross;
    final net = isRevenue && sel.basis == RcBasis.net;
    final shownMetric = net ? RcMetric.net : _metric;
    final def = rcMetricDefs[shownMetric]!;
    final controller = ref.read(settingsProvider.notifier);
    final projects = ref.watch(includedProjectsProvider);
    final multi = projects.length > 1;
    final projectId = _effectiveProject;
    final project = projects.where((p) => p.id == projectId).firstOrNull;
    final allProjects = multi && project == null;
    void update(RcDetailSelection n) => controller.setRcDetail(n);

    // Ergebnisse der aktuellen Auswahl (Zeitraum, Vorperiode).
    RcFetchOutcome? find(DateRange r) => _out
        .where(
          (o) =>
              o.fetch.range == r &&
              o.fetch.resolution == eff.resolution &&
              o.fetch.filter == _filter &&
              o.fetch.project == projectId,
        )
        .firstOrNull;
    final cur = find(eff.range);
    final prevOut = sel.compare ? find(eff.previous) : null;
    final currency = cur?.snapshot?.currency ?? s.reportCurrency;
    final aligned = alignDetail(
      cur?.snapshot?.points ?? const [],
      prevOut?.snapshot?.points ?? const [],
      eff.range,
      eff.previous,
      eff.resolution,
      transform: (v) => rcMetricValue(shownMetric, v, netModel: netModel),
    );
    final summary = summarizeDetail(shownMetric, aligned.current, sel.compare ? aligned.previous : const []);
    String fmt(double? v) => f.metric(v, def.unit, currencyCode: currency, unknown: l.unknownValue);
    final points = cur?.snapshot == null
        ? null
        : [
            for (var i = 0; i < aligned.buckets.length; i++)
              ChartPoint(
                aligned.buckets[i],
                aligned.current[i],
                incomplete: allProjects && aligned.missing[i].isNotEmpty,
                note: withoutProjectsText(l, projects, aligned.missing[i]),
              ),
          ];
    // Teilsumme im Kopfwert: Summe über den Zeitraum bzw. letzter Wert.
    final headMissing = summary.kind == DetailKind.flow
        ? {for (final m in aligned.missing) ...m}
        : {...?aligned.missing.elementAtOrNull(aligned.current.lastIndexWhere((v) => v != null).clamp(0, 1 << 30))};
    final without = withoutProjectsText(l, projects, headMissing);
    final staleIds = project != null && !project.usable && cur?.snapshot != null
        ? {project.id}
        : staleProjectIds(
            projects,
            withData: [
              for (final e in (cur?.snapshot?.byProject ?? const {}).entries)
                if (e.value != null) e.key,
              if (project != null && cur?.snapshot != null) project.id,
            ],
            errors: cur?.errors ?? const {},
          );
    final name = l.rcMetric(shownMetric);
    final st = points == null ? null : chartStats(points);
    final labels = ChartLabels(
      metric: name,
      formatValue: fmt,
      formatAxis: (v) => def.unit == MetricUnit.currency
          ? f.currency(v, currency, compact: true)
          : def.unit == MetricUnit.percent
          ? f.percent(v, fractionDigits: 0)
          : f.compactNumber(v),
      formatDate: (d) => eff.resolution == Resolution.month ? f.monthYear(d) : f.shortDate(d),
      provisional: l.provisional,
      incomplete: l.incomplete,
      unknown: l.unknownValue,
      previousName: sel.compare ? l.previousPeriod : null,
      summary: l.chartSummary(
        metric: name,
        start: f.date(eff.range.start),
        end: f.date(eff.range.end),
        min: fmt(st?.min),
        max: fmt(st?.max),
        last: fmt(st?.last),
      ),
    );
    final rangeText = l.range(f.date(eff.range.start), f.date(eff.range.end));
    final netLabel = l.netModel(
      vat: compactPercent(netModel.vatPercent),
      fee: compactPercent(netModel.storeFeePercent),
    );
    final excluded = (cur?.snapshot?.excluded ?? 0);

    void exportCsv() {
      final demo = ref.read(demoModeProvider);
      shareCsv(
        context,
        fileName: csvFileName(area: 'revenuecat', metricId: shownMetric.name, range: eff.range, demo: demo),
        csv: buildCsv(
          rows: [for (final p in points!) CsvRow(p.date, p.value)],
          metricId: shownMetric.name,
          unit: def.unit == MetricUnit.currency ? currency : def.unit.name,
          resolution: eff.resolution,
          basis: rcCsvBasis(
            metric: shownMetric,
            model: netModel,
            filter: _filter,
            project: multi ? project?.name ?? 'all' : null,
          ),
          demo: demo,
        ),
      );
    }

    final statLabels = {
      DetailStat.sum: l.statSum,
      DetailStat.average: l.statAverage(l.resolution(eff.resolution)),
      DetailStat.max: l.statMax,
      DetailStat.min: l.statMin,
      DetailStat.last: l.statLast,
    };
    final valueStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: rw.text,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final settingsBlock = GlassCard(
      key: const ValueKey('detail-settings'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ControlRow(
            label: l.periodLabel,
            child: FilterChipRow(
              bleed: 0,
              children: [
                for (final p in PeriodId.values)
                  RwChip(
                    key: ValueKey('period-${p.name}'),
                    label: l.period(p),
                    compact: true,
                    accent: ChipAccent.rc,
                    selected: !eff.window28 && p == eff.period,
                    onTap: eff.window28 || !isPeriodAvailable(p, now) ? null : () => update(sel.copyWith(period: p)),
                  ),
              ],
            ),
          ),
          ControlRow(
            label: l.resolutionLabel,
            child: InlineSegments<Resolution>(
              values: Resolution.values,
              labels: [for (final r in Resolution.values) l.resolution(r)],
              selected: eff.resolution,
              enabled: (r) => eff.window28 ? r == Resolution.day : allowedResolution(eff.period, r) == r,
              onChanged: (r) => update(sel.copyWith(resolution: r)),
            ),
          ),
          if (isRevenue)
            ControlRow(
              label: l.basisLabel,
              child: InlineSegments<RcBasis>(
                key: const ValueKey('basis-toggle'),
                values: RcBasis.values,
                labels: [l.basisGross, l.basisNet],
                selected: net ? RcBasis.net : RcBasis.gross,
                onChanged: (b) => update(sel.copyWith(basis: b)),
              ),
            ),
          if (multi || _options.dimensions.isNotEmpty)
            ControlRow(
              label: l.filterLabel,
              child: FilterChipRow(
                bleed: 0,
                children: [
                  if (multi)
                    RwChip(
                      key: const ValueKey('filter-project'),
                      label: project?.name ?? l.filterAllProjects,
                      semanticsLabel: l.filterChipValue(l.project, project?.name ?? l.filterAllProjects),
                      leading: project == null ? null : ProjectAvatar(project, size: 18),
                      compact: true,
                      dropdown: true,
                      accent: ChipAccent.rc,
                      selected: project != null,
                      onTap: () => _pickProject(projects),
                    ),
                  for (final e in _options.dimensions.entries)
                    () {
                      final v = _filter.values[e.key];
                      final display = e.value.values.where((x) => x.id == v).firstOrNull?.displayName ?? v;
                      return RwChip(
                        key: ValueKey('filter-${e.key.name}'),
                        label: v == null ? _dimName(l, e.key) : l.filterChipValue(_dimName(l, e.key), display!),
                        compact: true,
                        dropdown: true,
                        accent: ChipAccent.rc,
                        selected: v != null,
                        semanticsLabel: allProjects ? '${_dimName(l, e.key)}. ${l.filterNeedsProject}' : null,
                        onTap: allProjects ? null : () => _pickFilter(e.key, e.value),
                      );
                    }(),
                ],
              ),
            ),
          if (allProjects && _options.dimensions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
              child: Text(
                l.filterNeedsProject,
                key: const ValueKey('filter-needs-project'),
                style: TextStyle(fontSize: 12, color: rw.text3),
              ),
            ),
          ControlRow(
            label: l.compareLabel,
            child: Row(
              children: [
                Expanded(
                  child: Text(l.previousPeriod, style: TextStyle(fontSize: 13.5, color: rw.text)),
                ),
                GlassSwitch(
                  key: const ValueKey('compare-switch'),
                  semanticLabel: '${l.compareLabel}: ${l.previousPeriod}',
                  value: sel.compare,
                  onChanged: (v) => update(sel.copyWith(compare: v)),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _load(force: true),
          child: ListView(
            key: ValueKey('rc-detail-${widget.metric.name}'),
            padding: dockListPadding(context),
            children: [
              DetailHeader(
                title: name,
                actions: [
                  RoundGlassButton(
                    key: const ValueKey('metric-info'),
                    icon: RwIcons.info,
                    tooltip: l.metricInfo,
                    onPressed: () => showInfoSheet(context, title: name, paragraphs: [l.rcMetricDesc(shownMetric)]),
                  ),
                  if (points != null && points.any((p) => p.hasValue))
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: ShareButton(onPressed: exportCsv),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // Kopf: Quelle · Basis, Wert, Delta und Zeitraum.
              Row(
                children: [
                  Icon(kpiIconFor(_metric), size: 18, color: rw.rcText),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      isRevenue ? 'RevenueCat · ${net ? l.metricNet : l.basisGross}' : 'RevenueCat',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: rw.rcText),
                    ),
                  ),
                ],
              ),
              if (multi)
                Padding(
                  key: const ValueKey('detail-project'),
                  padding: const EdgeInsets.only(top: 4),
                  child: project == null
                      ? Text(l.filterAllProjects, style: TextStyle(fontSize: 13, color: rw.text2))
                      : ProjectLabel(project, size: 18, style: TextStyle(fontSize: 13, color: rw.text2)),
                ),
              Text(
                fmt(summary.head),
                key: const ValueKey('detail-head'),
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                  color: rw.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (summary.delta != null)
                    DeltaText(
                      current: summary.head!,
                      previous: summary.previousHead!,
                      unit: def.unit == MetricUnit.currency ? DeltaUnit.currency : DeltaUnit.count,
                      currency: currency,
                    ),
                  Text(
                    rangeText,
                    key: const ValueKey('detail-range'),
                    style: TextStyle(fontSize: 12, color: rw.text3),
                  ),
                  if (eff.window28)
                    Text(
                      l.window28,
                      key: const ValueKey('window28'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: rw.text2),
                    ),
                ],
              ),
              if (without != null || staleIds.isNotEmpty)
                Text(
                  [
                    if (without != null) '${l.incomplete} · $without',
                    if (staleIds.isNotEmpty) l.staleProjects(projectNames(projects, staleIds)),
                  ].join('\n'),
                  key: const ValueKey('detail-partial'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: rw.text2),
                ),
              const SizedBox(height: 14),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(12, 0, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (points == null)
                      SizedBox(
                        height: 260,
                        child: Center(
                          child: cur?.error != null
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(l.chartError, style: TextStyle(color: rw.text2)),
                                    TextButton(
                                      key: const ValueKey('detail-retry'),
                                      onPressed: () => _load(force: true),
                                      child: Text(l.retry),
                                    ),
                                  ],
                                )
                              : _loading
                              ? const CircularProgressIndicator()
                              : Text(l.noData, style: TextStyle(color: rw.text3)),
                        ),
                      )
                    else
                      RevenueChart(
                        key: const ValueKey('detail-chart'),
                        points: points,
                        previous: sel.compare ? aligned.previous : null,
                        labels: labels,
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        _Legend(color: rw.rc, label: l.legendPeriod),
                        if (sel.compare) _Legend(color: rw.text3, label: l.previousPeriod, dashed: true),
                      ],
                    ),
                    if (excluded > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(l.excludedPoints(excluded), style: TextStyle(fontSize: 12, color: rw.text3)),
                      ),
                    if (net) ...[
                      const SizedBox(height: 6),
                      Text(
                        netLabel,
                        key: const ValueKey('net-label'),
                        style: TextStyle(fontSize: 12, color: rw.text2),
                      ),
                      Text(l.netModelDisclaimer, style: TextStyle(fontSize: 12, color: rw.text3)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              GlassCard(
                key: const ValueKey('detail-stats'),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final e in summary.stats.entries)
                      Expanded(
                        child: Semantics(
                          container: true,
                          child: Column(
                            key: ValueKey('stat-${e.key.name}'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(statLabels[e.key]!, style: TextStyle(fontSize: 12, color: rw.text3)),
                              const SizedBox(height: 2),
                              Text(fmt(e.value), style: valueStyle),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SectionLabel(l.tabSettings),
              settingsBlock,
            ],
          ),
        ),
      ),
    );
  }
}

IconData kpiIconFor(RcMetric m) => switch (m) {
  RcMetric.mrr || RcMetric.arr => RwIcons.mrr,
  RcMetric.gross || RcMetric.net => RwIcons.revenue,
  RcMetric.subscriptions => RwIcons.subscriptions,
  RcMetric.newCustomers => RwIcons.newCustomers,
  RcMetric.activeCustomers => RwIcons.activeCustomers,
  RcMetric.churn => RwIcons.churn,
  RcMetric.arpu => RwIcons.arpu,
};

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.dashed = false});
  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 14,
        height: 3,
        child: dashed
            ? Row(
                children: [
                  Expanded(child: ColoredBox(color: color)),
                  const SizedBox(width: 3),
                  Expanded(child: ColoredBox(color: color)),
                ],
              )
            : ColoredBox(color: color),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: TextStyle(fontSize: 12, color: context.rw.text2)),
      ),
    ],
  );
}
