/// AdMob-Analyse (admob-reporting): eine Kennzahl als Kurve mit Vorperiode,
/// Kopfwert mit Delta (nicht bei Quoten), Zeitraum, Auflösung, Filter App
/// und Plattform sowie Aufteilung nach App – alles lokal, ohne Abruf.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../core/theme.dart';
import '../../domain/ad_analysis.dart';
import '../../domain/metrics.dart';
import '../../domain/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../charts/csv_export.dart';
import '../charts/revenue_chart.dart';
import '../common/chips.dart';
import '../common/common_widgets.dart';
import '../common/delta_text.dart';
import '../common/glass.dart';
import '../common/glass_switch.dart';
import '../common/header.dart';
import '../common/labels.dart';
import '../common/rw_icons.dart';
import '../settings/connection_pages.dart';
import 'admob_overview.dart';
import '../common/dock_padding.dart';

/// Effektive Auswahl: App-Filter nur innerhalb der ausgewählten Apps,
/// verfügbarer Zeitraum, Vorperiode.
({AdMetric metric, PeriodId period, DateRange range, DateRange previous, Resolution resolution, String? appId})
adAnalysisEffective(AdAnalysisSelection sel, AdMobSnapshot snap, DateTime today) {
  final metric = AdMetric.values.asNameMap()[sel.metric];
  final p = isPeriodAvailable(sel.period, today) ? sel.period : PeriodId.lastMonth;
  final range = periodRange(p, today);
  final selectedIds = {
    for (final a in snap.apps)
      if (a.selected) a.appId,
  };
  return (
    metric: metric != null && adAnalysisMetricList.contains(metric) ? metric : AdMetric.revenue,
    period: p,
    range: range,
    previous: range.previous(calendarMonths: isCalendarMonthPeriod(p)),
    resolution: allowedResolution(p, sel.resolution),
    appId: selectedIds.contains(sel.appId) ? sel.appId : null,
  );
}

/// Berechnungsbasis der CSV mit aktiven Filtern.
String adCsvBasis(String? appId, AdPlatformFilter platform) {
  final parts = [if (appId != null) 'app=$appId', if (platform != AdPlatformFilter.all) 'platform=${platform.name}'];
  return parts.isEmpty ? 'admob_estimated' : 'admob_estimated; filter ${parts.join(' ')}';
}

class AdAnalysisView extends ConsumerWidget {
  const AdAnalysisView({
    super.key,
    required this.snap,
    required this.today,
    required this.currency,
    required this.leading,
    required this.footer,
  });
  final AdMobSnapshot snap;
  final DateTime today;
  final String currency;
  final List<Widget> leading;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final sel = ref.watch(settingsProvider.select((s) => s.nav.adAnalysis));
    void update(AdAnalysisSelection n) => ref.read(settingsProvider.notifier).setAdAnalysis(n);
    final eff = adAnalysisEffective(sel, snap, today);
    final metric = eff.metric;
    final unit = adMetricUnit(metric);
    String fmt(double? v) => f.metric(v, unit, currencyCode: currency, unknown: l.unknownValue);

    final days = filterAdDays(snap.days, snap.rows, appId: eff.appId, platform: sel.platform);
    final buckets = aggregateAdDays(
      days: days,
      range: eff.range,
      resolution: eff.resolution,
      provisionalDays: snap.provisional,
    );
    final prevBuckets = aggregateAdDays(
      days: days,
      range: eff.previous,
      resolution: eff.resolution,
      provisionalDays: snap.provisional,
    );
    final points = [
      for (final b in buckets)
        ChartPoint(b.start, b.value(metric), provisional: b.provisional, incomplete: b.coveredDays < b.totalDays),
    ];
    final previous = [
      for (var i = 0; i < points.length; i++) i < prevBuckets.length ? prevBuckets[i].value(metric) : null,
    ];
    // Kopf: Wert des ganzen Zeitraums aus den Summen (Quoten gewichtet).
    final cur = summarizeAdDays(days, eff.range).counts?.value(metric);
    final prev = summarizeAdDays(days, eff.previous).counts?.value(metric);
    final showDelta = !adMetricIsRate(metric) && cur != null && prev != null;
    final name = l.adMetric(metric);
    final st = chartStats(points);
    final labels = ChartLabels(
      metric: name,
      formatValue: fmt,
      formatAxis: (v) => unit == MetricUnit.currency
          ? f.currency(v, currency, compact: true)
          : unit == MetricUnit.percent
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
        min: fmt(st.min),
        max: fmt(st.max),
        last: fmt(st.last),
      ),
    );

    void exportCsv() {
      final demo = ref.read(demoModeProvider);
      shareCsv(
        context,
        fileName: csvFileName(area: 'admob', metricId: metric.name, range: eff.range, demo: demo),
        csv: buildCsv(
          rows: [for (final p in points) CsvRow(p.date, p.value, provisional: p.provisional)],
          metricId: metric.name,
          unit: unit == MetricUnit.currency ? currency : unit.name,
          resolution: eff.resolution,
          basis: adCsvBasis(eff.appId, sel.platform),
          demo: demo,
        ),
      );
    }

    final selectedApps = [
      for (final a in snap.apps)
        if (a.selected) a,
    ];
    final oldest = snap.oldestData;

    return ListView(
      key: const ValueKey('ad-analysis'),
      padding: dockListPadding(context),
      children: [
        ...leading,
        FilterChipRow(
          key: const ValueKey('ad-metrics'),
          children: [
            for (final m in adAnalysisMetricList)
              RwChip(
                key: ValueKey('ad-metric-${m.name}'),
                label: l.adMetric(m),
                accent: ChipAccent.ad,
                selected: m == metric,
                onTap: () => update(sel.copyWith(metric: m.name)),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.ads_click, size: 18, color: rw.adText),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$name · ${l.range(f.date(eff.range.start), f.date(eff.range.end))}',
                key: const ValueKey('ad-head-range'),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: rw.adText),
              ),
            ),
            if (points.any((p) => p.hasValue)) ShareButton(onPressed: exportCsv),
          ],
        ),
        Text(
          fmt(cur),
          key: const ValueKey('ad-head'),
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
            color: rw.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (showDelta)
          DeltaText(
            key: const ValueKey('ad-head-delta'),
            current: cur,
            previous: prev,
            unit: unit == MetricUnit.currency ? DeltaUnit.currency : DeltaUnit.count,
            currency: currency,
          ),
        const SizedBox(height: 14),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(12, 0, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RevenueChart(
                key: const ValueKey('ad-chart'),
                points: points,
                previous: sel.compare ? previous : null,
                labels: labels,
                color: rw.ad,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _LegendText(color: rw.ad, label: l.legendPeriod),
                  if (sel.compare) _LegendText(color: rw.text3, label: l.previousPeriod),
                  if (points.any((p) => p.provisional)) _LegendText(label: '○ ${l.provisional}'),
                ],
              ),
            ],
          ),
        ),
        SectionLabel(l.tabSettings),
        GlassCard(
          key: const ValueKey('ad-settings'),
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
                        key: ValueKey('ad-period-${p.name}'),
                        label: l.period(p),
                        compact: true,
                        accent: ChipAccent.ad,
                        selected: p == eff.period,
                        onTap: isPeriodAvailable(p, today) ? () => update(sel.copyWith(period: p)) : null,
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
                  enabled: (r) => allowedResolution(eff.period, r) == r,
                  onChanged: (r) => update(sel.copyWith(resolution: r)),
                ),
              ),
              if (selectedApps.length > 1)
                ControlRow(
                  label: l.filterApp,
                  child: FilterChipRow(
                    bleed: 0,
                    children: [
                      RwChip(
                        key: const ValueKey('ad-app-all'),
                        label: l.filterAll,
                        compact: true,
                        accent: ChipAccent.ad,
                        selected: eff.appId == null,
                        onTap: () => update(sel.copyWith(appId: () => null)),
                      ),
                      for (final a in selectedApps)
                        RwChip(
                          key: ValueKey('ad-app-${a.appId}'),
                          label: a.name,
                          compact: true,
                          accent: ChipAccent.ad,
                          selected: eff.appId == a.appId,
                          onTap: () => update(sel.copyWith(appId: () => a.appId)),
                        ),
                    ],
                  ),
                ),
              ControlRow(
                label: l.filterPlatform,
                child: InlineSegments<AdPlatformFilter>(
                  key: const ValueKey('ad-platform'),
                  values: AdPlatformFilter.values,
                  labels: [l.filterAll, 'Android', 'iOS'],
                  selected: sel.platform,
                  onChanged: (p) => update(sel.copyWith(platform: p)),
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
                      key: const ValueKey('ad-compare-switch'),
                      semanticLabel: '${l.compareLabel}: ${l.previousPeriod}',
                      value: sel.compare,
                      onChanged: (v) => update(sel.copyWith(compare: v)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SectionLabel(l.sectionByApp),
        AppShareList(key: const ValueKey('ad-by-app'), snap: snap, range: eff.range, currency: currency),
        if (oldest != null && eff.range.start.isBefore(oldest))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: StatusLine(icon: RwIcons.warning, text: l.historyUnavailable(f.date(oldest))),
          ),
        ...footer,
      ],
    );
  }
}

class _LegendText extends StatelessWidget {
  const _LegendText({this.color, required this.label});
  final Color? color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (color != null) ...[
        SizedBox(width: 14, height: 3, child: ColoredBox(color: color!)),
        const SizedBox(width: 6),
      ],
      Flexible(
        child: Text(label, style: TextStyle(fontSize: 12, color: context.rw.text2)),
      ),
    ],
  );
}
