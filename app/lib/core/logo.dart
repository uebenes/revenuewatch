/// Logo 04A „Observer Pure“ – exakte Geometrie aus
/// `poc/static/branding/revenuewatch/logo-mark.svg` (viewBox 256×256).
library;

import 'package:flutter/material.dart';

import 'theme.dart';

const logoAccent = Color(0xFF84E7CF);
const logoTileTop = Color(0xFF1C2A3E);
const logoTileBottom = Color(0xFF0A111D);

/// Zeichnet die Marke (Auge + drei Balken) im 256er-Koordinatensystem,
/// skaliert auf [scale] und verschoben um [offset].
void paintLogoMark(Canvas canvas, {required double scale, Offset offset = Offset.zero, Color color = logoAccent}) {
  canvas
    ..save()
    ..translate(offset.dx, offset.dy)
    ..scale(scale);
  final eye = Path()
    ..moveTo(38, 128)
    ..cubicTo(81, 65, 175, 65, 218, 128)
    ..cubicTo(175, 191, 81, 191, 38, 128)
    ..close();
  canvas.drawPath(
    eye,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true,
  );
  final bar = Paint()..color = color;
  for (final r in const [
    Rect.fromLTWH(103, 132, 12, 25),
    Rect.fromLTWH(122, 116, 12, 41),
    Rect.fromLTWH(141, 100, 12, 57),
  ]) {
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), bar);
  }
  canvas.restore();
}

/// Kachelhintergrund (Verlauf oben links → unten rechts).
Paint logoTilePaint(Rect rect) => Paint()
  ..shader = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [logoTileTop, logoTileBottom],
  ).createShader(rect);

class _MarkPainter extends CustomPainter {
  const _MarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 256;
    paintLogoMark(canvas, scale: s, offset: Offset((size.width - 256 * s) / 2, (size.height - 256 * s) / 2));
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}

/// Logo im App-Kopf: dekorativ, der Name wird nur über die Wortmarke gelesen.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _MarkPainter()),
  );
}

/// App-Kopf: Logo + lesbare Wortmarke („RevenueWatch“ wird genau einmal gelesen).
class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const LogoMark(size: 32),
      const SizedBox(width: 8),
      Flexible(
        child: Semantics(
          header: true,
          child: Text(
            'RevenueWatch',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4, color: Palette.ink),
          ),
        ),
      ),
    ],
  );
}
