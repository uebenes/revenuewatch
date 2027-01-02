import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/theme.dart';

/// Flächen, auf denen Text steht: Hintergrund, Glas, hervorgehobenes Glas,
/// Chip auf Glas und Sheet.
List<(String, Color)> _surfaces(RwColors c) {
  final glass = Color.alphaBlend(c.surface, c.bg);
  return [
    ('bg', c.bg),
    ('glass', glass),
    ('glass2', Color.alphaBlend(c.surface2, c.bg)),
    ('chip', Color.alphaBlend(c.chip, glass)),
    ('sheet', Color.alphaBlend(c.sheet, c.bg)),
  ];
}

void main() {
  for (final (name, c) in [('dunkel', RwColors.dark), ('hell', RwColors.light)]) {
    group('WCAG AA $name', () {
      final texts = <String, Color>{
        'text': c.text,
        'text2': c.text2,
        'text3': c.text3,
        'rcText': c.rcText,
        'adText': c.adText,
        'upText': c.upText,
        'downText': c.downText,
      };
      for (final s in _surfaces(c)) {
        for (final t in texts.entries) {
          test('${t.key} auf ${s.$1}', () {
            expect(contrastRatio(t.value, s.$2), greaterThanOrEqualTo(4.5));
          });
        }
      }

      test('Ereignis-Pills: Text auf getönter Fläche', () {
        final glass = Color.alphaBlend(c.surface, c.bg);
        for (final e in [c.evGreen, c.evBlue, c.evCyan, c.evPink, c.evRed, c.evGray]) {
          final pill = Color.alphaBlend(e.fill.withValues(alpha: 0.15), glass);
          expect(contrastRatio(e.text, pill), greaterThanOrEqualTo(4.5), reason: '$e');
        }
      });

      test('aktive Chips: Text auf gefüllter Fläche', () {
        expect(contrastRatio(c.bg, c.text), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(c.onRc, c.rc), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(c.onAd, c.ad), greaterThanOrEqualTo(4.5));
      });

      // Ungünstigster Fall: eine gefüllte Fläche liegt deckend unter dem Glas;
      // Weichzeichnung und Brechung mischen sie nur mit der Umgebung.
      test('Navigation über jedem Inhalt: Beschriftungen 4,5 : 1, Symbole 3 : 1', () {
        for (final content in [c.bg, c.text, c.rc, c.ad, c.up, c.down, c.evBlue.fill, c.evPink.fill]) {
          final glass = Color.alphaBlend(c.navCore, Color.alphaBlend(c.navEdge, content));
          for (final label in [c.text, c.text2]) {
            expect(contrastRatio(label, glass), greaterThanOrEqualTo(4.5), reason: '$label über $content');
          }
          final marked = Color.alphaBlend(c.chip, glass);
          for (final icon in [c.text, c.rcText, c.adText]) {
            expect(contrastRatio(icon, marked), greaterThanOrEqualTo(3), reason: '$icon über $content');
          }
        }
      });

      test('Banner-Text', () {
        expect(contrastRatio(c.bannerText, c.banner), greaterThanOrEqualTo(4.5));
      });
    });
  }

  test('Quellfarben aus dem Mockup', () {
    expect(RwColors.dark.rc, const Color(0xFFA394FF));
    expect(RwColors.dark.ad, const Color(0xFFFBBF24));
  });

  test('ThemeData trägt RwColors in beiden Modi', () {
    expect(buildTheme(Brightness.dark).extension<RwColors>(), RwColors.dark);
    expect(buildTheme(Brightness.light).extension<RwColors>(), RwColors.light);
    expect(buildTheme(Brightness.light).brightness, Brightness.light);
  });
}
