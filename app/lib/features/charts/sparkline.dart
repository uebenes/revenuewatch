/// Sparkline der Kennzahlkarten (revenue-charts „Sparklines ohne
/// Interaktion“): keine Achsen, keine Gesten; Lücken unterbrechen die Linie.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, required this.color});

  /// Werte in Reihenfolge; null = Lücke.
  final List<double?> values;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(key: const ValueKey('sparkline'), painter: SparklinePainter(values, color), size: Size.infinite),
  );
}

class SparklinePainter extends CustomPainter {
  SparklinePainter(this.values, this.color);
  final List<double?> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final known = values.whereType<double>();
    if (known.isEmpty) return;
    var lo = known.reduce(math.min);
    var hi = known.reduce(math.max);
    if (hi == lo) {
      hi += hi == 0 ? 1 : hi.abs() * 0.1;
      lo -= lo == 0 ? 0 : lo.abs() * 0.1;
    }
    const pad = 3.0;
    final h = size.height - 2 * pad;
    double x(int i) => values.length <= 1 ? size.width / 2 : size.width * i / (values.length - 1);
    double y(double v) => pad + h * (1 - (v - lo) / (hi - lo));

    final line = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), [
        color.withValues(alpha: 0.22),
        color.withValues(alpha: 0),
      ]);

    // Zusammenhängende Abschnitte.
    var seg = <int>[];
    void flush() {
      if (seg.isEmpty) return;
      if (seg.length == 1) {
        canvas.drawCircle(Offset(x(seg.single), y(values[seg.single]!)), 1.8, Paint()..color = color);
      } else {
        final path = Path()..moveTo(x(seg.first), y(values[seg.first]!));
        for (final i in seg.skip(1)) {
          path.lineTo(x(i), y(values[i]!));
        }
        final area = Path.from(path)
          ..lineTo(x(seg.last), size.height)
          ..lineTo(x(seg.first), size.height)
          ..close();
        canvas.drawPath(area, fill);
        canvas.drawPath(path, line);
      }
      seg = [];
    }

    for (var i = 0; i < values.length; i++) {
      if (values[i] == null) {
        flush();
      } else {
        seg.add(i);
      }
    }
    flush();
  }

  @override
  bool shouldRepaint(SparklinePainter old) => old.values != values || old.color != color;
}
