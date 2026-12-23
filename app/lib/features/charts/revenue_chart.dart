/// Eigenes Chart-Widget (design.md D10, revenue-charts).
///
/// - exakt die gelieferten Punkte, Lücken als Unterbrechung
/// - vorläufige/unvollständige Punkte gestrichelt
/// - gestapelte Flächen für die Gesamtsicht
/// - Long-Press (450 ms) mit Markierungslinie, Datum/Wert oberhalb, Drag zum
///   nächsten echten Punkt; vertikales Scrollen gewinnt vor der Aktivierung
/// - Semantik: Zusammenfassung und Punktnavigation
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/theme.dart';
import 'chart_scrubber.dart';

class ChartPoint {
  const ChartPoint(
    this.date,
    this.value, {
    this.secondary,
    this.provisional = false,
    this.incomplete = false,
    this.note,
  });
  final DateTime date;

  /// Hauptwert bzw. unterer Anteil (gestapelt); null = unbekannt.
  final double? value;

  /// Oberer Anteil (nur gestapelt); null = unbekannt.
  final double? secondary;
  final bool provisional;
  final bool incomplete;

  /// Zusatz beim Ablesen („ohne Projekt B“).
  final String? note;

  bool get hasValue => value != null || secondary != null;

  /// Gestapelt: Summe nur, wenn beide Anteile bekannt sind.
  double? get total => value != null && secondary != null ? value! + secondary! : null;

  /// Höhe für die Darstellung (bekannte Anteile).
  double get stackTop => (value ?? 0) + (secondary ?? 0);
}

class ChartLabels {
  const ChartLabels({
    required this.metric,
    required this.formatValue,
    required this.formatAxis,
    required this.formatDate,
    required this.provisional,
    required this.incomplete,
    required this.unknown,
    required this.summary,
    this.primaryName,
    this.secondaryName,
    this.previousName,
  });

  final String metric;
  final String Function(double) formatValue;
  final String Function(double) formatAxis;
  final String Function(DateTime) formatDate;
  final String provisional;
  final String incomplete;
  final String unknown;

  /// Screenreader-Zusammenfassung (Kennzahl, Zeitraum, Min, Max, letzter Wert).
  final String summary;
  final String? primaryName;
  final String? secondaryName;

  /// Beschriftung der Vergleichslinie („Vorperiode“).
  final String? previousName;
}

class RevenueChart extends StatefulWidget {
  const RevenueChart({
    super.key,
    required this.points,
    required this.labels,
    this.stacked = false,
    this.color,
    this.secondaryColor,
    this.height = 220,
    this.longPressDuration = const Duration(milliseconds: 450),
    this.previous,
  });

  /// Vorperiode, nach Position zu [points] ausgerichtet (gestrichelt, neutral).
  final List<double?>? previous;

  final List<ChartPoint> points;
  final ChartLabels labels;
  final bool stacked;

  /// Linien- bzw. unterer Stapelfarbe; Standard RevenueCat-Violett aus dem Theme.
  final Color? color;

  /// Oberer Stapelanteil; Standard AdMob-Amber aus dem Theme.
  final Color? secondaryColor;
  final double height;
  final Duration longPressDuration;

  @override
  State<RevenueChart> createState() => RevenueChartState();
}

class RevenueChartState extends State<RevenueChart> {
  int? _selected;

  /// Index des markierten Punkts (für Tests).
  int? get selectedIndex => _selected;

  List<int> get _real => [
    for (var i = 0; i < widget.points.length; i++)
      if (widget.points[i].hasValue) i,
  ];

  int? _nearest(double dx, double width) {
    final real = _real;
    if (real.isEmpty || widget.points.isEmpty) return null;
    final geo = ChartGeometry(widget.points.length, Size(width, widget.height));
    var best = real.first;
    var bestDist = double.infinity;
    for (final i in real) {
      final d = (geo.x(i) - dx).abs();
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    return best;
  }

  void _clear() {
    if (_selected != null) setState(() => _selected = null);
  }

  @override
  void didUpdateWidget(RevenueChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) _selected = null;
  }

  @override
  void deactivate() {
    _selected = null;
    super.deactivate();
  }

  String _readout(ChartPoint p) {
    final l = widget.labels;
    final parts = <String>[l.formatDate(p.date)];
    if (widget.stacked) {
      final total = p.total;
      parts.add(total != null ? l.formatValue(total) : l.unknown);
      if (l.primaryName != null) parts.add('${l.primaryName} ${p.value == null ? l.unknown : l.formatValue(p.value!)}');
      if (l.secondaryName != null) {
        parts.add('${l.secondaryName} ${p.secondary == null ? l.unknown : l.formatValue(p.secondary!)}');
      }
    } else {
      parts.add(p.value == null ? l.unknown : l.formatValue(p.value!));
    }
    if (p.provisional) parts.add(l.provisional);
    if (p.incomplete || (widget.stacked && p.total == null)) parts.add(l.incomplete);
    if (p.note != null) parts.add(p.note!);
    final text = parts.join(' · ');
    final prev = widget.previous;
    if (prev == null || l.previousName == null) return text;
    final i = widget.points.indexOf(p);
    final pv = i >= 0 && i < prev.length ? prev[i] : null;
    return '$text\n${l.previousName} ${pv == null ? l.unknown : l.formatValue(pv)}';
  }

  @override
  Widget build(BuildContext context) {
    // Wechsel des Bereichs (TickerMode aus) entfernt die Markierung.
    if (!TickerMode.valuesOf(context).enabled && _selected != null) _selected = null;
    final selected = _selected == null || _selected! >= widget.points.length ? null : widget.points[_selected!];
    final rw = context.rw;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChartReadout(selected == null ? null : _readout(selected)),
        ChartScrubber(
          duration: widget.longPressDuration,
          nearest: _nearest,
          selected: _selected,
          onSelected: (i) {
            if (i == null) return _clear();
            setState(() => _selected = i);
          },
          builder: (context, width) => Semantics(
            label: widget.labels.summary,
            container: true,
            explicitChildNodes: true,
            child: CustomPaint(
              key: const ValueKey('revenue-chart'),
              size: Size(width, widget.height),
              painter: ChartPainter(
                points: widget.points,
                labels: widget.labels,
                stacked: widget.stacked,
                previous: widget.previous,
                color: widget.color ?? rw.rc,
                secondaryColor: widget.secondaryColor ?? rw.ad,
                colors: rw,
                selected: _selected,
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

/// Gemeinsame Geometrie für Painter und Gestenerkennung.
class ChartGeometry {
  ChartGeometry(this.count, this.size);
  final int count;
  final Size size;
  static const leftPad = 4.0;
  static const rightPad = 52.0; // Platz für Achsenbeschriftung rechts
  static const topPad = 8.0;
  static const bottomPad = 22.0;

  double get plotWidth => size.width - leftPad - rightPad;
  double get plotHeight => size.height - topPad - bottomPad;

  double x(int i) => count <= 1 ? leftPad + plotWidth / 2 : leftPad + plotWidth * i / (count - 1);
}

class ChartPainter extends CustomPainter {
  ChartPainter({
    required this.points,
    required this.labels,
    required this.stacked,
    required this.color,
    required this.secondaryColor,
    required this.colors,
    required this.selected,
    required this.textStyle,
    required this.textScaler,
    this.previous,
  });

  final List<ChartPoint> points;
  final List<double?>? previous;
  final ChartLabels labels;
  final bool stacked;
  final Color color;
  final Color secondaryColor;
  final RwColors colors;
  final int? selected;
  final TextStyle textStyle;
  final TextScaler textScaler;

  ({double min, double max}) _bounds() {
    final values = <double>[
      for (final p in points)
        if (stacked) ...[if (p.hasValue) p.stackTop, if (p.hasValue) 0] else if (p.value != null) p.value!,
      ...?previous?.whereType<double>(),
    ];
    if (values.isEmpty) return (min: 0, max: 1);
    var lo = values.reduce(math.min);
    var hi = values.reduce(math.max);
    if (lo > 0 && (hi - lo) / hi > 0.35) lo = 0; // Umsatzkurven ab 0, wenn sinnvoll
    if (hi == lo) {
      hi = hi == 0 ? 1 : hi * 1.1;
      lo = lo == 0 ? 0 : lo * 0.9;
    }
    final pad = (hi - lo) * 0.08;
    return (min: lo < 0 ? lo - pad : lo, max: hi + pad);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final geo = ChartGeometry(points.length, size);
    final b = _bounds();
    double y(double v) => ChartGeometry.topPad + geo.plotHeight * (1 - (v - b.min) / (b.max - b.min));

    // Gitter und y-Achse (3 Linien) rechts.
    final grid = Paint()
      ..color = colors.grid
      ..strokeWidth = 1;
    for (var k = 0; k <= 2; k++) {
      final v = b.min + (b.max - b.min) * k / 2;
      final yy = y(v);
      canvas.drawLine(Offset(ChartGeometry.leftPad, yy), Offset(ChartGeometry.leftPad + geo.plotWidth, yy), grid);
      _text(canvas, labels.formatAxis(v), Offset(size.width - ChartGeometry.rightPad + 6, yy - 7), size.width);
    }
    if (points.isEmpty) return;
    // x-Achse: Start- und Enddatum.
    _text(canvas, labels.formatDate(points.first.date), Offset(ChartGeometry.leftPad, size.height - 16), size.width);
    final endLabel = labels.formatDate(points.last.date);
    _text(
      canvas,
      endLabel,
      Offset(ChartGeometry.leftPad + geo.plotWidth - _measure(endLabel).width, size.height - 16),
      size.width,
    );

    if (stacked) {
      _paintStack(canvas, geo, y, (p) => p.value, color, base: (_) => 0);
      _paintStack(canvas, geo, y, (p) => p.secondary, secondaryColor, base: (p) => p.value ?? 0);
    } else {
      _paintPrevious(canvas, geo, y);
      _paintLine(canvas, geo, y);
    }

    if (selected != null && selected! < points.length) {
      final sx = geo.x(selected!);
      canvas.drawLine(
        Offset(sx, ChartGeometry.topPad),
        Offset(sx, ChartGeometry.topPad + geo.plotHeight),
        Paint()
          ..color = colors.text2
          ..strokeWidth = 1.2,
      );
      final p = points[selected!];
      final v = stacked ? p.stackTop : p.value;
      if (v != null) {
        canvas.drawCircle(Offset(sx, y(v)), 4.5, Paint()..color = stacked ? colors.text : color);
      }
    }
  }

  /// Segmente zusammenhängender bekannter Punkte.
  List<List<int>> _segments(bool Function(ChartPoint) known) {
    final segs = <List<int>>[];
    var cur = <int>[];
    for (var i = 0; i < points.length; i++) {
      if (known(points[i])) {
        cur.add(i);
      } else if (cur.isNotEmpty) {
        segs.add(cur);
        cur = [];
      }
    }
    if (cur.isNotEmpty) segs.add(cur);
    return segs;
  }

  void _paintLine(Canvas canvas, ChartGeometry geo, double Function(double) y) {
    final solid = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, ChartGeometry.topPad),
        Offset(0, ChartGeometry.topPad + geo.plotHeight),
        [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
      );
    for (final seg in _segments((p) => p.value != null)) {
      if (seg.length == 1) {
        final i = seg.single;
        final p = points[i];
        _dot(canvas, Offset(geo.x(i), y(p.value!)), dashed: p.provisional || p.incomplete);
        continue;
      }
      final area = Path()..moveTo(geo.x(seg.first), ChartGeometry.topPad + geo.plotHeight);
      for (final i in seg) {
        area.lineTo(geo.x(i), y(points[i].value!));
      }
      area
        ..lineTo(geo.x(seg.last), ChartGeometry.topPad + geo.plotHeight)
        ..close();
      canvas.drawPath(area, fill);
      for (var k = 1; k < seg.length; k++) {
        final a = seg[k - 1];
        final c = seg[k];
        final from = Offset(geo.x(a), y(points[a].value!));
        final to = Offset(geo.x(c), y(points[c].value!));
        final dashed = points[c].provisional || points[c].incomplete;
        if (dashed) {
          _dash(canvas, from, to, solid);
        } else {
          canvas.drawLine(from, to, solid);
        }
      }
      for (final i in seg) {
        final p = points[i];
        if (p.provisional || p.incomplete) _dot(canvas, Offset(geo.x(i), y(p.value!)), dashed: true);
      }
    }
  }

  /// Vorperiode: gestrichelt in neutraler Farbe, Lücken unterbrechen.
  void _paintPrevious(Canvas canvas, ChartGeometry geo, double Function(double) y) {
    final prev = previous;
    if (prev == null) return;
    final paint = Paint()
      ..color = colors.text3
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final n = math.min(prev.length, points.length);
    for (var i = 1; i < n; i++) {
      final a = prev[i - 1];
      final b = prev[i];
      if (a == null || b == null) continue;
      _dash(canvas, Offset(geo.x(i - 1), y(a)), Offset(geo.x(i), y(b)), paint);
    }
    for (var i = 0; i < n; i++) {
      final v = prev[i];
      final isolated = v != null && (i == 0 || prev[i - 1] == null) && (i == n - 1 || prev[i + 1] == null);
      if (isolated) canvas.drawCircle(Offset(geo.x(i), y(v)), 1.8, Paint()..color = colors.text3);
    }
  }

  void _paintStack(
    Canvas canvas,
    ChartGeometry geo,
    double Function(double) y,
    double? Function(ChartPoint) part,
    Color c, {
    required double Function(ChartPoint) base,
  }) {
    final paint = Paint()..color = c.withValues(alpha: 0.55);
    final line = Paint()
      ..color = c
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final dashPaint = Paint()
      ..color = colors.text2
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (final seg in _segments((p) => part(p) != null)) {
      final path = Path();
      if (seg.length == 1) {
        final i = seg.single;
        final w = math.max(4.0, geo.plotWidth / math.max(points.length, 1) * 0.6);
        final p = points[i];
        canvas.drawRect(Rect.fromLTRB(geo.x(i) - w / 2, y(base(p) + part(p)!), geo.x(i) + w / 2, y(base(p))), paint);
        continue;
      }
      path.moveTo(geo.x(seg.first), y(base(points[seg.first])));
      for (final i in seg) {
        path.lineTo(geo.x(i), y(base(points[i]) + part(points[i])!));
      }
      for (final i in seg.reversed) {
        path.lineTo(geo.x(i), y(base(points[i])));
      }
      path.close();
      canvas.drawPath(path, paint);
      for (var k = 1; k < seg.length; k++) {
        final a = points[seg[k - 1]];
        final b = points[seg[k]];
        canvas.drawLine(
          Offset(geo.x(seg[k - 1]), y(base(a) + part(a)!)),
          Offset(geo.x(seg[k]), y(base(b) + part(b)!)),
          line,
        );
      }
    }
    // Unvollständige Punkte (fehlender Anteil, vorläufig) gestrichelt markieren.
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      if (!p.hasValue) continue;
      if (p.total == null || p.provisional || p.incomplete) {
        _dash(
          canvas,
          Offset(geo.x(i), y(p.stackTop)),
          Offset(geo.x(i), ChartGeometry.topPad + geo.plotHeight),
          dashPaint,
        );
      }
    }
  }

  void _dot(Canvas canvas, Offset o, {required bool dashed}) {
    canvas.drawCircle(o, 3.2, Paint()..color = dashed ? colors.bg : color);
    canvas.drawCircle(
      o,
      3.2,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  void _dash(Canvas canvas, Offset a, Offset b, Paint p) {
    const dash = 4.0;
    const gap = 3.0;
    final total = (b - a).distance;
    if (total == 0) return;
    final dir = (b - a) / total;
    var d = 0.0;
    while (d < total) {
      final e = math.min(d + dash, total);
      canvas.drawLine(a + dir * d, a + dir * e, p);
      d = e + gap;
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

  /// Punktnavigation für Screenreader: ein Knoten je bekanntem Punkt.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final geo = ChartGeometry(points.length, size);
    final nodes = <CustomPainterSemantics>[];
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      if (!p.hasValue) continue;
      final v = stacked ? p.total : p.value;
      final suffix = [if (p.provisional) labels.provisional, if (p.incomplete) labels.incomplete].join(', ');
      final pv = previous != null && i < previous!.length ? previous![i] : null;
      final prevText = previous == null || labels.previousName == null
          ? ''
          : '; ${labels.previousName} ${pv == null ? labels.unknown : labels.formatValue(pv)}';
      nodes.add(
        CustomPainterSemantics(
          rect: Rect.fromCenter(center: Offset(geo.x(i), size.height / 2), width: 8, height: size.height),
          properties: SemanticsProperties(
            label:
                '${labels.formatDate(p.date)}: ${v == null ? labels.unknown : labels.formatValue(v)}'
                '${suffix.isEmpty ? '' : ', $suffix'}$prevText',
            textDirection: TextDirection.ltr,
            sortKey: OrdinalSortKey(i.toDouble()),
          ),
        ),
      );
    }
    return nodes;
  };

  @override
  bool shouldRebuildSemantics(ChartPainter oldDelegate) => oldDelegate.points != points || oldDelegate.labels != labels;

  @override
  bool shouldRepaint(ChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.previous != previous ||
      oldDelegate.selected != selected ||
      oldDelegate.stacked != stacked ||
      oldDelegate.color != color ||
      oldDelegate.colors != colors;
}

/// Zusammenfassung für Screenreader.
({double? min, double? max, double? last}) chartStats(List<ChartPoint> points, {bool stacked = false}) {
  final values = [
    for (final p in points)
      if ((stacked ? p.total : p.value) != null) (stacked ? p.total : p.value)!,
  ];
  if (values.isEmpty) return (min: null, max: null, last: null);
  return (min: values.reduce(math.min), max: values.reduce(math.max), last: values.last);
}
