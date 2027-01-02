/// Lokalisierte Formatierer. Die Sprache ändert nur die Darstellung, nie die
/// Währung: Der Währungscode wird immer explizit übergeben.
library;

import 'package:intl/intl.dart';

import '../domain/metrics.dart';

class Formatters {
  Formatters(this.locale);

  /// intl-Locale-Name, z. B. `de`, `en`, `ja`, `pt_BR`, `zh_CN`.
  final String locale;

  String currency(double value, String currencyCode, {bool compact = false}) {
    if (compact && value.abs() >= 10000) {
      return NumberFormat.compactSimpleCurrency(locale: locale, name: currencyCode).format(value);
    }
    return NumberFormat.simpleCurrency(locale: locale, name: currencyCode).format(value);
  }

  /// Achsenbeschriftung: wie [currency] kompakt, ganze Beträge aber ohne
  /// Nachkommastellen, damit sie in den Achsenrand passen.
  String axisCurrency(double value, String currencyCode) {
    if (value.abs() >= 10000 || value != value.roundToDouble()) return currency(value, currencyCode, compact: true);
    return NumberFormat.simpleCurrency(locale: locale, name: currencyCode, decimalDigits: 0).format(value);
  }

  String number(num value, {int maxFractionDigits = 0}) {
    final f = NumberFormat.decimalPattern(locale)..maximumFractionDigits = maxFractionDigits;
    return f.format(value);
  }

  String compactNumber(num value) => NumberFormat.compact(locale: locale).format(value);

  /// [percentValue] ist bereits in Prozent (4,2 → „4,2 %“), wird also nicht
  /// erneut mit 100 multipliziert.
  String percent(double percentValue, {int fractionDigits = 1}) {
    final f = NumberFormat.percentPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = fractionDigits;
    return f.format(percentValue / 100);
  }

  String date(DateTime d) => DateFormat.yMMMd(locale).format(d);

  String shortDate(DateTime d) => DateFormat.MMMd(locale).format(d);

  String monthYear(DateTime d) => DateFormat.yMMM(locale).format(d);

  String dateTime(DateTime d) => DateFormat.yMMMd(locale).add_Hm().format(d.toLocal());

  /// Formatiert einen Kennzahlwert passend zur Einheit.
  String metric(double? value, MetricUnit unit, {String? currencyCode, String unknown = '–'}) {
    if (value == null) return unknown;
    return switch (unit) {
      MetricUnit.currency => currency(value, currencyCode ?? 'EUR'),
      MetricUnit.count => number(value, maxFractionDigits: value.abs() < 10 && value != value.roundToDouble() ? 2 : 0),
      MetricUnit.percent => percent(value),
    };
  }
}
