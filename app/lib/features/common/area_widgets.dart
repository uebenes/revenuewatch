/// Bausteine der Datenbereiche: Auswahl (Kennzahl, Zeitraum, Auflösung),
/// Kacheln, Kurvenkarte und Statuszeilen.
library;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../charts/revenue_chart.dart';
import 'common_widgets.dart';
import 'labels.dart';

class MetricOption<M> {
  const MetricOption(this.value, this.label, this.description);
  final M value;
  final String label;
  final String description;
}

Future<void> showMetricInfo(BuildContext context, String title, String body) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (c) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(c).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(c).textTheme.bodyMedium),
        ],
      ),
    ),
  ),
);

/// Kennzahl-, Zeitraum- und Auflösungswahl samt tatsächlichem Zeitraum.
class SelectionBar<M> extends StatelessWidget {
  const SelectionBar({
    super.key,
    required this.metrics,
    required this.metric,
    required this.onMetric,
    required this.period,
    required this.onPeriod,
    required this.resolution,
    required this.onResolution,
    required this.rangeText,
    this.availablePeriods = PeriodId.values,
    this.disabledPeriods = const {},
    this.enabledResolutions = const {Resolution.day, Resolution.week, Resolution.month},
    this.periodsEnabled = true,
    this.note,
  });

  final List<MetricOption<M>> metrics;
  final M metric;
  final ValueChanged<M> onMetric;
  final PeriodId period;
  final ValueChanged<PeriodId> onPeriod;
  final Resolution resolution;
  final ValueChanged<Resolution> onResolution;
  final String rangeText;
  final List<PeriodId> availablePeriods;
  final Set<PeriodId> disabledPeriods;
  final Set<Resolution> enabledResolutions;
  final bool periodsEnabled;

  /// Zusätzlicher Hinweis (z. B. „28-Tage-Fenster“).
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final current = metrics.firstWhere((m) => m.value == metric, orElse: () => metrics.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (metrics.length > 1) ...[
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<M>(
                  key: const ValueKey('metric-select'),
                  initialValue: current.value,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.metricLabel, border: const OutlineInputBorder()),
                  items: [
                    for (final m in metrics)
                      DropdownMenuItem(
                        value: m.value,
                        child: Text(m.label, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (m) {
                    if (m != null) onMetric(m);
                  },
                ),
              ),
              IconButton(
                key: const ValueKey('metric-info'),
                tooltip: l.metricInfo,
                icon: const Icon(Icons.info_outline),
                onPressed: () => showMetricInfo(context, current.label, current.description),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Semantics(
          label: l.periodLabel,
          container: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final p in availablePeriods)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: ValueKey('period-${p.name}'),
                      label: Text(l.period(p)),
                      selected: p == period,
                      onSelected: !periodsEnabled || disabledPeriods.contains(p) ? null : (_) => onPeriod(p),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          label: l.resolutionLabel,
          container: true,
          child: SegmentedButton<Resolution>(
            key: const ValueKey('resolution-select'),
            showSelectedIcon: false,
            segments: [
              for (final r in Resolution.values)
                ButtonSegment(value: r, label: Text(l.resolution(r)), enabled: enabledResolutions.contains(r)),
            ],
            selected: {resolution},
            onSelectionChanged: (s) => onResolution(s.single),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          rangeText,
          key: const ValueKey('range-text'),
          style: t.bodySmall?.copyWith(color: Palette.muted),
        ),
        if (note != null) StatusLine(icon: Icons.date_range, text: note!),
      ],
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({super.key, required this.label, required this.value, this.sub, this.accent = Palette.mint});
  final String label;
  final String value;
  final String? sub;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: t.bodySmall?.copyWith(color: Palette.muted), maxLines: 2),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: t.titleLarge?.copyWith(color: accent, fontWeight: FontWeight.w700),
              ),
            ),
            if (sub != null) ...[
              const SizedBox(height: 4),
              Text(sub!, style: t.bodySmall?.copyWith(color: Palette.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kacheln in zwei Spalten (bei sehr schmaler Breite einspaltig).
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.tiles});
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final columns = c.maxWidth < 300 ? 1 : 2;
      const gap = 10.0;
      final w = (c.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [for (final t in tiles) SizedBox(width: w, child: t)],
      );
    },
  );
}

/// Kurve mit Lade-, Fehler- und Leerzustand.
class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.points,
    required this.labels,
    this.loading = false,
    this.error,
    this.onRetry,
    this.stacked = false,
    this.footer = const [],
  });

  final List<ChartPoint>? points;
  final ChartLabels? labels;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final bool stacked;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pts = points;
    final hasData = pts != null && pts.any((p) => p.hasValue);
    Widget body;
    if (hasData && labels != null) {
      body = RevenueChart(points: pts, labels: labels!, stacked: stacked);
    } else if (loading) {
      body = SizedBox(height: 220, child: Center(child: Text(l.loading)));
    } else if (error != null) {
      body = const SizedBox.shrink();
    } else {
      body = SizedBox(
        height: 120,
        child: Center(child: Text(pts == null ? l.loading : l.noData, textAlign: TextAlign.center)),
      );
    }
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (loading && hasData) const LinearProgressIndicator(minHeight: 2),
          body,
          if (error != null)
            StatusLine(
              key: const ValueKey('chart-error'),
              icon: Icons.error_outline,
              color: Palette.peach,
              text: error!,
              action: onRetry == null ? null : TextButton(onPressed: onRetry, child: Text(l.retry)),
            ),
          ...footer,
        ],
      ),
    );
  }
}
