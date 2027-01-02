import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:revenuewatch/core/format.dart';
import 'package:revenuewatch/core/locale.dart';
import 'package:revenuewatch/domain/metrics.dart';

String _plain(String s) => s.replaceAll(' ', ' ').replaceAll(' ', ' ');

void main() {
  group('Locale-Auflösung', () {
    test('unterstützte Systemsprache', () {
      expect(resolveAppLocale(systemLocales: [const Locale('ja', 'JP')]), const Locale('ja'));
    });
    test('nicht unterstützte Sprache → Englisch', () {
      expect(resolveAppLocale(systemLocales: [const Locale('sv', 'SE')]), const Locale('en'));
      expect(resolveAppLocale(), const Locale('en'));
    });
    test('pt_* → pt_BR', () {
      expect(resolveAppLocale(systemLocales: [const Locale('pt', 'PT')]), const Locale('pt', 'BR'));
      expect(resolveAppLocale(systemLocales: [const Locale('pt')]), const Locale('pt', 'BR'));
    });
    test('zh → zh_Hans, zh_Hant → Englisch', () {
      const hans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
      expect(resolveAppLocale(systemLocales: [const Locale('zh', 'CN')]), hans);
      expect(
        resolveAppLocale(
          systemLocales: [const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'SG')],
        ),
        hans,
      );
      expect(
        resolveAppLocale(
          systemLocales: [const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW')],
        ),
        const Locale('en'),
      );
      expect(resolveAppLocale(systemLocales: [const Locale('zh', 'TW')]), const Locale('en'));
    });
    test('manuelle Wahl hat Vorrang und überlebt Neustart als Tag', () {
      final pl = resolveAppLocale(manualTag: 'pl', systemLocales: [const Locale('de')]);
      expect(pl, const Locale('pl'));
      expect(resolveAppLocale(manualTag: localeTag(pl)), const Locale('pl'));
      expect(localeTag(supportedAppLocales.last), 'zh_Hans');
      expect(localeFromTag('zh_Hans'), supportedAppLocales.last);
      expect(localeFromTag('pt_BR'), const Locale('pt', 'BR'));
    });
    test('zweite Systemsprache, wenn erste nicht unterstützt', () {
      expect(resolveAppLocale(systemLocales: [const Locale('sv'), const Locale('de')]), const Locale('de'));
    });
    test('genau zwölf Sprachen', () {
      expect(supportedAppLocales, hasLength(12));
    });
  });

  group('Formatierer', () {
    setUpAll(() async {
      for (final l in ['de', 'en', 'ja']) {
        await initializeDateFormatting(l);
      }
    });

    test('Währung de/en mit explizitem Code', () {
      expect(_plain(Formatters('de').currency(1234.5, 'EUR')), '1.234,50 €');
      expect(_plain(Formatters('en').currency(1234.5, 'EUR')), '€1,234.50');
      // Sprache ändert nie die Währung.
      expect(_plain(Formatters('de').currency(9.99, 'USD')), contains(r'$'));
      expect(_plain(Formatters('en').currency(9.99, 'USD')), r'$9.99');
    });

    test('Yen ohne Nachkommastellen', () {
      expect(_plain(Formatters('ja').currency(1200, 'JPY')), anyOf('￥1,200', '¥1,200'));
    });

    test('Achse: ganze Beträge ohne Nachkommastellen, kleine gebrochene ungerundet, große kompakt', () {
      final de = Formatters('de');
      expect(_plain(de.axisCurrency(5000, 'EUR')), '5.000 €');
      expect(_plain(de.axisCurrency(0, 'EUR')), '0 €');
      expect(_plain(de.axisCurrency(2.5, 'EUR')), '2,50 €');
      expect(de.axisCurrency(20000, 'EUR'), de.currency(20000, 'EUR', compact: true));
      final en = Formatters('en');
      expect(_plain(en.axisCurrency(5000, 'EUR')), '€5,000');
      expect(_plain(en.axisCurrency(2.5, 'EUR')), '€2.50');
      expect(_plain(en.axisCurrency(20000, 'EUR')), '€20K');
      expect(Formatters('ja').axisCurrency(5000, 'JPY'), Formatters('ja').currency(5000, 'JPY'));
    });

    test('Zahlen und Prozent', () {
      expect(Formatters('de').number(12345), '12.345');
      expect(Formatters('en').number(12345), '12,345');
      expect(_plain(Formatters('de').percent(4.2)), '4,2 %');
      expect(Formatters('en').percent(4.2), '4.2%');
      expect(Formatters('ja').percent(4.2), '4.2%');
    });

    test('Datum', () {
      final d = DateTime.utc(2026, 8, 15);
      expect(Formatters('de').date(d), '15. Aug. 2026');
      expect(Formatters('en').date(d), 'Aug 15, 2026');
      expect(Formatters('ja').date(d), '2026年8月15日');
    });

    test('Kennzahlformat: unbekannt ist kein 0', () {
      final f = Formatters('de');
      expect(f.metric(null, MetricUnit.currency, currencyCode: 'EUR'), '–');
      expect(_plain(f.metric(4.2, MetricUnit.percent)), '4,2 %');
    });
  });
}
