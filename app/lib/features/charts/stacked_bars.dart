/// Gestapelte Balken RevenueCat (unten) + AdMob (oben) für den 30-Tage- und
/// den 12-Monats-Verlauf der Übersicht (combined-overview). Ablesen per
/// Long-Press über [ChartScrubber]; Semantik je Balken.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme.dart';
import 'chart_scrubber.dart';

class StackedBar {
  const StackedBar(
    this.date, {
    this.rc,
    this.ad,
    this.total,
    this.adStacked = true,
    this.incomplete = false,
    this.note,
  });
  final DateTime date;
  final double? rc;
  final double? ad;

  /// AdMob in derselben Währung wie RevenueCat; sonst wird der Anteil nur
  /// abgelesen und nicht gezeichnet.
  final bool adStacked;

  /// Summe (nur vergleichbare Anteile); null = keine Summe bildbar.
  final double? total;
  final bool incomplete;

  /// Zusatz beim Ablesen („ohne Projekt B“).
  final String? note;

  bool get hasValue => rc != null || ad != null;
  double get stackTop => (rc ?? 0) + (adStacked ? ad ?? 0 : 0);
}

class StackedBarLabels {
  const StackedBarLabels({
    required this.formatValue,
    required this.formatAd,
    required this.formatAxis,
    required this.formatDate,
    required this.rcName,
    required this.adName,
    required this.incomplete,
    required this.unknown,
    required this.summary,
  });

  final String Function(double) formatValue;

  /// AdMob-Anteil in seiner eigenen Währung.
  final String Function(double) formatAd;
  final String Function(double) formatAxis;
  final String Function(DateTime) formatDate;
  final String rcName;
  final String adName;
  final String incomplete;
  final String unknown;
  final String summary;
}

class StackedBarChart extends StatefulWidget {
  const StackedBarChart({
    super.key,
    required this.bars,
    required this.labels,
    this.showRc = true,
    this.showAd = true,
    this.height = 180,
  });

  final List<StackedBar> bars;
  final StackedBarLabels labels;
  final bool showRc;
  final bool showAd;
  final double height;

  @override
  State<StackedBarChart> createState() => StackedBarChartState();
}

class StackedBarChartState extends State<StackedBarChart> {
  int? _selected;

  /// Index des abgelesenen Balkens (für Tests).
  int? get selectedIndex => _selected;

  @override
  void didUpdateWidget(StackedBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bars != widget.bars) _selected = null;
  }

  int? _nearest(double dx, double width) {
    final n = widget.bars.length;
    if (n == 0) return null;
    final geo = BarGeometry(n, Size(width, widget.height));
    final i = geo.indexAt(dx);
    if (widget.bars[i].hasValue) return i;
    // Nächster Balken mit Wert.
    int? best;
    for (var k = 0; k < n; k++) {
      if (widget.bars[k].hasValue && (best == null || (k - i).abs() < (best - i).abs())) best = k;
    }
    return best;
  }

  String _readout(StackedBar b) {
    final l = widget.labels;
    String v(double? x, String Function(double) format) => x == null ? l.unknown : format(x);
    return [
      l.formatDate(b.date),
      v(b.total, l.formatValue),
      if (widget.showRc) '${l.rcName} ${v(b.rc, l.formatValue)}',
      if (widget.showAd) '${l.adName} ${v(b.ad, l.formatAd)}',
      if (b.incomplete) l.incomplete,
      ?b.note,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    if (!TickerMode.valuesOf(context).enabled && _selected != null) _selected = null;
    final sel = _selected == null || _selected! >= widget.bars.length ? null : widget.bars[_selected!];
    final rw = context.rw;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChartReadout(sel == null ? null : _readout(sel)),
        ChartScrubber(
          nearest: _nearest,
          selected: _selected,
          onSelected: (i) => setState(() => _selected = i),
          builder: (context, width) => Semantics(
            label: widget.labels.summary,
            container: true,
            explicitChildNodes: true,
            child: CustomPaint(
              key: const ValueKey('stacked-bars'),
              size: Size(width, widget.height),
              painter: StackedBarPainter(
                bars: widget.bars,
                labels: widget.labels,
                colors: rw,
                selected: _selected,
                readout: _readout,
                textStyle: Theme.of(context).textTheme.labelSmall!.copyWith(color: rw.text3, fontSize: 10.5),
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BarGeometry {
  BarGeometry(this.count, this.size);
  final int count;
  final Size size;
  static const leftPad = 4.0;
  static const rightPad = 52.0;
  static const topPad = 8.0;
  static const bottomPad = 22.0;

  double get plotWidth => size.width - leftPad - rightPad;
  double get plotHeight => size.height - topPad - bottomPad;
  double get slot => count == 0 ? plotWidth : plotWidth / count;
  double x(int i) => leftPad + slot * (i + 0.5);
  int indexAt(double dx) => ((dx - leftPad) / slot).floor().clamp(0, math.max(0, count - 1));
}

/// Runde Achsenobergrenze mit zwei gleichen Schritten (1, 2, 2,5, 5 × 10^k).
double niceAxisMax(double max) {
  if (max <= 0) return 1;
  final raw = max / 2;
  final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final step = [1.0, 2.0, 2.5, 5.0, 10.0].map((m) => m * mag).firstWhere((v) => v >= raw);
  return step * 2;
}

class StackedBarPainter extends CustomPainter {
  StackedBarPainter({
    required this.bars,
    required this.labels,
    required this.colors,
    required this.selected,
    required this.readout,
    required this.textStyle,
    required this.textScaler,
  });

  final List<StackedBar> bars;
  final StackedBarLabels labels;
  final RwColors colors;
  final int? selected;
  final String Function(StackedBar) readout;
  final TextStyle textStyle;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    final geo = BarGeometry(bars.length, size);
    final hi = niceAxisMax(bars.fold<double>(0, (m, b) => math.max(m, b.stackTop)));
    final base = BarGeometry.topPad + geo.plotHeight;
    double y(double v) => base - geo.plotHeight * v / hi;

    final grid = Paint()
      ..color = colors.grid
      ..strokeWidth = 1;
    for (var k = 0; k <= 2; k++) {
      final v = hi * k / 2;
      canvas.drawLine(Offset(BarGeometry.leftPad, y(v)), Offset(BarGeometry.leftPad + geo.plotWidth, y(v)), grid);
      _text(canvas, labels.formatAxis(v), Offset(size.width - BarGeometry.rightPad + 6, y(v) - 7), size.width);
    }
    if (bars.isEmpty) return;
    _text(canvas, labels.formatDate(bars.first.date), Offset(BarGeometry.leftPad, size.height - 16), size.width);
    final end = labels.formatDate(bars.last.date);
    _text(canvas, end, Offset(BarGeometry.leftPad + geo.plotWidth - _measure(end).width, size.height - 16), size.width);

    final w = geo.slot * 0.64;
    final dim = selected != null;
    for (var i = 0; i < bars.length; i++) {
      final b = bars[i];
      final alpha = dim && i != selected ? 0.45 : 1.0;
      final left = geo.x(i) - w / 2;
      const r = Radius.circular(1.5);
      if (b.rc != null && b.rc! > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(left, y(b.rc!), left + w, base), r),
          Paint()..color = colors.rc.withValues(alpha: alpha),
        );
      }
      if (b.adStacked && b.ad != null && b.ad! > 0) {
        final bottom = y(b.rc ?? 0) - (b.rc != null && b.rc! > 0 ? 1 : 0);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(left, y(b.stackTop), left + w, math.max(y(b.stackTop), bottom)), r),
          Paint()..color = colors.ad.withValues(alpha: alpha),
        );
      }
      if (b.incomplete) {
        // Fehlender Anteil: gestrichelte Kontur über dem vorhandenen Anteil.
        final top = y(b.stackTop) - 10;
        _dash(
          canvas,
          Offset(geo.x(i), top),
          Offset(geo.x(i), y(b.stackTop)),
          Paint()
            ..color = colors.text3
            ..strokeWidth = 1.2,
        );
      }
    }
    if (selected != null && selected! < bars.length) {
      final sx = geo.x(selected!);
      canvas.drawLine(
        Offset(sx, BarGeometry.topPad),
        Offset(sx, base),
        Paint()
          ..color = colors.text2.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
    }
  }

  void _dash(Canvas canvas, Offset a, Offset b, Paint p) {
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    var d = 0.0;
    while (d < total) {
      final e = math.min(d + 3, total);
      canvas.drawLine(a + dir * d, a + dir * e, p);
      d = e + 2;
    }
  }

  Size _measure(String s) => (TextPainter(
    text: TextSpan(text: s, style: textStyle),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout()).size;

  void _text(Canvas canvas, String s, Offset o, double maxWidth) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: math.max(0, maxWidth - o.dx));
    tp.paint(canvas, o);
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final geo = BarGeometry(bars.length, size);
    return [
      for (var i = 0; i < bars.length; i++)
        if (bars[i].hasValue)
          CustomPainterSemantics(
            rect: Rect.fromCenter(center: Offset(geo.x(i), size.height / 2), width: geo.slot, height: size.height),
            properties: SemanticsProperties(
              label: readout(bars[i]),
              textDirection: TextDirection.ltr,
              sortKey: OrdinalSortKey(i.toDouble()),
            ),
          ),
    ];
  };

  @override
  bool shouldRebuildSemantics(StackedBarPainter oldDelegate) => oldDelegate.bars != bars;

  @override
  bool shouldRepaint(StackedBarPainter oldDelegate) =>
      oldDelegate.bars != bars || oldDelegate.selected != selected || oldDelegate.colors != colors;
}
