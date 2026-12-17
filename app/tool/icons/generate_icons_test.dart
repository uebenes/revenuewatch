// Erzeugt die Launcher-Icons aus der Logo-Geometrie (04A).
// Aufruf: flutter test tool/icons/generate_icons_test.dart
//
// - iOS: opak, Vollfläche ohne vorgerundete Ecken (iOS maskiert selbst)
// - Android: Adaptive Icon (Vordergrund transparent mit Marke in der
//   66-dp-Sicherheitszone, Hintergrund Verlauf, Monochrom-Ebene) plus
//   Legacy-PNG mit gerundeter Kachel wie logo.svg
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/logo.dart';
import 'package:revenuewatch/core/theme.dart';

Future<List<int>> _render(int px, void Function(Canvas c, double s) draw) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  draw(canvas, px.toDouble());
  final img = await rec.endRecording().toImage(px, px);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// Volle Kachel, Marke wie in logo.svg (Kachel 248 von 256 → wir füllen ganz).
void _iosIcon(Canvas c, double s) {
  final rect = Offset.zero & Size(s, s);
  c.drawRect(rect, logoTilePaint(rect));
  paintLogoMark(c, scale: s / 256);
}

/// Legacy-Android: gerundete Kachel mit Linie wie logo.svg.
void _legacyIcon(Canvas c, double s) {
  final k = s / 256;
  final tile = RRect.fromRectAndRadius(Rect.fromLTWH(4 * k, 4 * k, 248 * k, 248 * k), Radius.circular(57 * k));
  c.drawRRect(tile, logoTilePaint(tile.outerRect));
  c.drawRRect(
    tile,
    Paint()
      ..color = const Color(0xFF344357)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * k,
  );
  paintLogoMark(c, scale: k);
}

/// Adaptive-Vordergrund: 108-dp-Fläche, Marke 58 dp breit (Auge 180 Einheiten),
/// zentriert → liegt vollständig in der 66-dp-Sicherheitszone.
void _foreground(Canvas c, double s, {Color color = logoAccent}) {
  final dp = s / 108;
  final k = 58 * dp / 180;
  paintLogoMark(c, scale: k, offset: Offset(s / 2 - 128 * k, s / 2 - 128 * k), color: color);
}

void _background(Canvas c, double s) {
  final rect = Offset.zero & Size(s, s);
  c.drawRect(rect, logoTilePaint(rect));
}

void main() {
  test('Icons erzeugen', () async {
    await TestWidgetsFlutterBinding.ensureInitialized().runAsync(() async {
      // iOS
      final dir = Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset');
      final contents = jsonDecode(File('${dir.path}/Contents.json').readAsStringSync()) as Map<String, dynamic>;
      for (final img in (contents['images'] as List).cast<Map<String, dynamic>>()) {
        final size = double.parse((img['size'] as String).split('x').first);
        final scale = int.parse((img['scale'] as String).replaceAll('x', ''));
        final px = (size * scale).round();
        File('${dir.path}/${img['filename']}').writeAsBytesSync(await _render(px, _iosIcon));
      }
      // Android
      const densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};
      for (final e in densities.entries) {
        final res = 'android/app/src/main/res/mipmap-${e.key}';
        File('$res/ic_launcher.png').writeAsBytesSync(await _render((48 * e.value).round(), _legacyIcon));
        final adaptive = (108 * e.value).round();
        File('$res/ic_launcher_foreground.png').writeAsBytesSync(await _render(adaptive, _foreground));
        File('$res/ic_launcher_background.png').writeAsBytesSync(await _render(adaptive, _background));
        File('$res/ic_launcher_monochrome.png')
            .writeAsBytesSync(await _render(adaptive, (c, s) => _foreground(c, s, color: const Color(0xFFFFFFFF))));
      }
      final any = Directory('android/app/src/main/res/mipmap-anydpi-v26')..createSync(recursive: true);
      File('${any.path}/ic_launcher.xml').writeAsStringSync('''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
''');
      // Vorschau für die Dokumentation/Prüfung
      File('build/icon_preview_ios.png').writeAsBytesSync(await _render(512, _iosIcon));
      File('build/icon_preview_android_fg.png').writeAsBytesSync(
        await _render(432, (c, s) {
          _background(c, s);
          _foreground(c, s);
          // Sicherheitszone 66 dp zur Kontrolle
          c.drawCircle(
            Offset(s / 2, s / 2),
            33 * s / 108,
            Paint()
              ..color = const Color(0x55FF0000)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }),
      );
    });
  });
}
