/// App-Marke (Katzen-„R“) – exakte Geometrie aus
/// `openspec/design/icons/RevenueWatch.svg` (viewBox 1024×1024).
library;

import 'package:flutter/material.dart';

import 'theme.dart';

/// Ausschnitt des SVGs, der die Marke ohne Kachelhintergrund umschließt
/// (quadratisch, um den Grafikmittelpunkt 512/492 zentriert).
const _markLeft = 132.0;
const _markTop = 112.0;
const _markSide = 760.0;

/// Anteil der Marke an der vollen Icon-Kachel (760 von 1024).
const logoMarkShare = _markSide / 1024;

/// Größter Abstand eines Markenpunkts vom Mittelpunkt (468 SVG-Einheiten),
/// relativ zur Kantenlänge der Marke – für die Adaptive-Icon-Sicherheitszone.
const logoMarkRadiusShare = 468 / _markSide;

/// Zeichnet die Marke in eine quadratische Fläche der Kantenlänge [side],
/// verschoben um [offset]. Mit [color] wird sie einfarbig gezeichnet
/// (z. B. für die Monochrom-Ebene des Android-Icons).
void paintLogoMark(Canvas canvas, {required double side, Offset offset = Offset.zero, Color? color}) {
  final s = side / _markSide;
  canvas
    ..save()
    ..translate(offset.dx, offset.dy)
    ..scale(s)
    ..translate(-_markLeft, -_markTop);
  Paint fill(Color c) => Paint()
    ..color = color ?? c
    ..isAntiAlias = true;

  final gold = Path()
    ..moveTo(512, 171)
    ..cubicTo(559, 170, 605, 180, 646, 197)
    ..cubicTo(689, 160, 744, 132, 783, 125.8)
    ..cubicTo(795, 123.8, 800, 127.6, 805, 139)
    ..cubicTo(824, 186, 827, 266, 805.7, 343.6)
    ..cubicTo(826, 385, 837, 428, 837, 471)
    ..cubicTo(837, 594, 736, 702, 610, 706.6)
    ..cubicTo(575.3, 707.9, 546.8, 682.7, 545.4, 649.1)
    ..cubicTo(543.9, 615, 569.1, 587.9, 601.8, 586.4)
    ..cubicTo(650, 584.2, 689.7, 555, 705.5, 511)
    ..cubicTo(745, 387, 652, 202, 512, 171)
    ..close();
  final red = Path()
    ..moveTo(183.2, 798)
    ..lineTo(183.2, 500)
    ..cubicTo(183.2, 446, 196.2, 395, 218.8, 348.2)
    ..cubicTo(198.8, 275, 198.2, 191, 218.4, 140.4)
    ..cubicTo(223.1, 128.3, 229, 123.1, 241.2, 125.6)
    ..cubicTo(288, 134.2, 340, 164.5, 379, 199.2)
    ..cubicTo(420.6, 181, 466, 170.8, 513, 170.8)
    ..cubicTo(539, 170.8, 590.8, 189, 624, 213.5)
    ..cubicTo(714, 277.4, 755, 413, 705.5, 511)
    ..cubicTo(715.3, 470.6, 706.6, 426.5, 684, 388.7)
    ..cubicTo(649, 331, 582.8, 294.2, 512, 294.2)
    ..cubicTo(399, 294.2, 307.2, 384.8, 307.2, 500)
    ..lineTo(307.2, 798)
    ..cubicTo(307.2, 832, 279.8, 859.3, 245.2, 859.3)
    ..cubicTo(210.7, 859.3, 183.2, 832, 183.2, 798)
    ..close();
  final coral = Path()
    ..moveTo(520.1, 394.9)
    ..cubicTo(545.1, 392.2, 566.8, 409.1, 569, 434.2)
    ..cubicTo(571.1, 458.5, 554.8, 479.8, 529, 482.2)
    ..cubicTo(478, 487, 450.5, 531, 452.2, 586.7)
    ..cubicTo(454.7, 688.4, 557, 775, 688.6, 752.1)
    ..cubicTo(671.6, 786.8, 675.5, 827.5, 699.7, 857.1)
    ..cubicTo(678, 857.8, 657, 858.4, 635, 856.5)
    ..cubicTo(475, 844, 364, 729.2, 364, 585)
    ..cubicTo(364, 484, 430.4, 404.9, 520.1, 394.9)
    ..close();

  canvas
    ..drawPath(gold, fill(logoGold))
    ..drawPath(red, fill(logoRed))
    ..drawPath(coral, fill(logoCoral))
    ..drawCircle(const Offset(780.1, 796.8), 61, fill(logoBlue))
    ..restore();
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    paintLogoMark(canvas, side: side, offset: Offset((size.width - side) / 2, (size.height - side) / 2));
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
                ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4, color: context.rw.text),
          ),
        ),
      ),
    ],
  );
}
