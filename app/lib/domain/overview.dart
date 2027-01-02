/// Übersicht (combined-overview, period-comparison): Zeitraumkarten mit
/// Aufteilung nach Quelle, Heute-Karte, 30-Tage- und 12-Monats-Verlauf. Reine
/// Funktionen.
///
/// Regeln:
/// - RevenueCat-Tage in UTC, AdMob-Tage in der Reporting-Zeitzone; „heute“
///   gilt je Quelle (period-comparison „Tagesgrenzen je Quelle“).
/// - „Letzter Monat“, „Letztes Jahr“ und die Monate des 12-Monats-Verlaufs sind
///   für beide Quellen derselbe Kalenderzeitraum; maßgeblich ist der UTC-Tag,
///   solange RevenueCat verbunden ist. Ein darin noch laufender AdMob-Tag zählt
///   mit seinem vorläufigen Wert.
/// - Summe nur aus Anteilen derselben Währung; fehlt ein Anteil für einen Tag,
///   ist der Wert unvollständig und zeigt nur den vorhandenen Anteil
///   („Nur vergleichbare Perioden summieren“).
/// - Delta nur bei vollständigem aktuellem und Vergleichszeitraum; fehlende
///   Werte einzelner Projekte verhindern es nicht (Teilsumme).
/// - Vergleich für heute: Vorwoche bis zur Stand-Uhrzeit des angezeigten Werts,
///   nur wenn jede verbundene Quelle beide Werte hat.
library;

import 'delta.dart';
import 'load_plan.dart';
import 'period_cards.dart';
import 'periods.dart';
import 'zone_day.dart';

class OverviewInput {
  const OverviewInput({
    required this.rcConnected,
    required this.adConnected,
    required this.rcToday,
    required this.adToday,
    this.rcDays = const {},
    this.rcMissing = const {},
    this.adDays = const {},
    this.adProvisional = const {},
    this.rcCurrency = 'EUR',
    this.adCurrency = 'EUR',
    this.rcTodayValue,
    this.rcTodayPrevious,
    this.rcTodayPreviousDay,
    this.adTodayPrevious,
  });

  final bool rcConnected;
  final bool adConnected;

  /// Laufender UTC-Tag (RevenueCat).
  final DateTime rcToday;

  /// Laufender Tag in der AdMob-Reporting-Zeitzone.
  final DateTime adToday;

  /// Tageswerte in der gewählten Umsatzbasis; fehlender Schlüssel = unbekannt (nie 0).
  final Map<DateTime, double> rcDays;

  /// Tage, deren RevenueCat-Wert eine Teilsumme ist: IDs der fehlenden Projekte.
  final Map<DateTime, List<String>> rcMissing;

  /// AdMob-Einnahmen je Tag der ausgewählten Apps; fehlend = nicht abgedeckt.
  final Map<DateTime, double> adDays;
  final Set<DateTime> adProvisional;
  final String rcCurrency;
  final String adCurrency;

  /// RevenueCat heute bis jetzt sowie am Vorwochentag bis zur gleichen Uhrzeit
  /// (Näherung) und am ganzen Vorwochentag; null = unbekannt.
  final double? rcTodayValue;
  final double? rcTodayPrevious;
  final double? rcTodayPreviousDay;

  /// AdMob am Vorwochentag bis zur gleichen Uhrzeit (Näherung).
  final double? adTodayPrevious;

  bool get both => rcConnected && adConnected;
  bool get sameCurrency => !both || rcCurrency.toUpperCase() == adCurrency.toUpperCase();
}

/// Summe einer Quelle über einen Zeitraum.
class SourceSum {
  const SourceSum(this.value, {required this.complete});

  /// Summe der bekannten Tage; null, wenn kein Tag bekannt ist.
  final double? value;

  /// Jeder Tag des Zeitraums bekannt.
  final bool complete;
}

SourceSum sumDays(Map<DateTime, double> days, DateRange? range) {
  if (range == null) return const SourceSum(null, complete: false);
  double? sum;
  var complete = true;
  for (final d in daysIn(range)) {
    final v = days[d];
    if (v == null) {
      complete = false;
    } else {
      sum = (sum ?? 0) + v;
    }
  }
  return SourceSum(sum, complete: complete);
}

/// Gesamtwert aus den Anteilen der verbundenen Quellen.
class SplitValue {
  const SplitValue({
    this.rc,
    this.ad,
    this.total,
    required this.complete,
    this.rcComplete = false,
    this.adComplete = false,
    this.missing = const [],
  });
  final double? rc;
  final double? ad;

  /// Summe der vorhandenen Anteile (gleiche Währung); null bei abweichender
  /// Währung oder ohne bekannten Anteil.
  final double? total;

  /// Alle verbundenen Anteile vollständig. Fehlende Werte einzelner Projekte
  /// ([missing]) zählen hier nicht: Ihre Teilsumme wird trotzdem verglichen.
  final bool complete;

  /// Jeder Tag des Anteils bekannt.
  final bool rcComplete;
  final bool adComplete;

  /// Projekte, die im RevenueCat-Anteil (teilweise) fehlen.
  final List<String> missing;
}

SplitValue _split(OverviewInput i, SourceSum? rc, SourceSum? ad, DateRange? rcRange) {
  final parts = [if (i.rcConnected) rc, if (i.adConnected) ad];
  final complete = parts.isNotEmpty && parts.every((p) => p != null && p.complete && p.value != null);
  final known = parts.map((p) => p?.value).whereType<double>().toList();
  final total = !i.sameCurrency || known.isEmpty ? null : known.fold<double>(0, (a, b) => a + b);
  return SplitValue(
    rc: i.rcConnected ? rc?.value : null,
    ad: i.adConnected ? ad?.value : null,
    total: total,
    complete: complete,
    rcComplete: i.rcConnected && (rc?.complete ?? false),
    adComplete: i.adConnected && (ad?.complete ?? false),
    missing: !i.rcConnected || rcRange == null || i.rcMissing.isEmpty
        ? const []
        : {for (final d in daysIn(rcRange)) ...?i.rcMissing[d]}.toList(),
  );
}

class OverviewCard {
  const OverviewCard({
    required this.period,
    required this.rcRange,
    required this.adRange,
    required this.current,
    required this.previous,
    this.delta,
  });

  final CardPeriod period;
  final PeriodCardRange? rcRange;
  final PeriodCardRange? adRange;
  final SplitValue current;
  final SplitValue previous;

  /// Nur bei vollständigem aktuellem und Vergleichszeitraum.
  final Delta? delta;

  /// Im aktuellen Zeitraum fehlen Tage oder Werte einzelner Projekte.
  bool get incomplete => !current.complete || current.missing.isNotEmpty;

  /// Vergleich nicht möglich (Vergleichszeitraum unvollständig oder Währung).
  bool get compareUnavailable => !incomplete && delta == null;

  /// Zeitraum für Beschriftungen (RevenueCat, sonst AdMob).
  DateRange get range => (rcRange ?? adRange)!.range;
}

/// Abgeschlossene Kalenderzeiträume: für alle Quellen derselbe Monat bzw.
/// dasselbe Jahr, auch wenn „heute“ je Quelle abweicht.
const _sharedPeriods = {CardPeriod.lastMonth, CardPeriod.lastYear};

/// Zeitraumkarten ohne Heute, in Anzeigereihenfolge.
List<OverviewCard> overviewCards(OverviewInput i) {
  final rcCards = {for (final c in comparisonCards(i.rcToday)) c.period: c};
  final adCards = {for (final c in comparisonCards(i.adToday)) c.period: c};
  final order = (i.rcConnected ? rcCards : adCards).keys.where((p) => p != CardPeriod.today);
  return [
    for (final p in order)
      () {
        final rc = i.rcConnected ? rcCards[p] : null;
        final ad = !i.adConnected
            ? null
            : i.rcConnected && _sharedPeriods.contains(p)
            ? rc
            : adCards[p];
        final cur = _split(i, sumDays(i.rcDays, rc?.range), sumDays(i.adDays, ad?.range), rc?.range);
        final prev = _split(i, sumDays(i.rcDays, rc?.compare), sumDays(i.adDays, ad?.compare), rc?.compare);
        final delta = cur.complete && prev.complete && cur.total != null && prev.total != null
            ? computeDelta(cur.total!, prev.total!)
            : null;
        return OverviewCard(period: p, rcRange: rc, adRange: ad, current: cur, previous: prev, delta: delta);
      }(),
  ];
}

/// AdMob-Anteil der Heute-Karte: vorläufiger Wert des laufenden AdMob-Tages.
double? adTodayValue(OverviewInput i) => i.adConnected ? i.adDays[i.adToday] : null;

/// Summe der Heute-Karte: vorhandene Anteile derselben Währung.
double? todayTotal(OverviewInput i) {
  final parts = [if (i.rcConnected) i.rcTodayValue, if (i.adConnected) adTodayValue(i)].whereType<double>().toList();
  if (!i.sameCurrency || parts.isEmpty) return null;
  return parts.fold<double>(0, (a, b) => a + b);
}

/// AdMob-Vergleichswert für heute: Einnahmen des Vorwochentags mal dem Anteil
/// des laufenden Kontotags, der beim Stand [asOf] vergangen war (AdMob liefert
/// keine Stundenwerte). null = Grundlage fehlt.
double? adPreviousUntil(Map<DateTime, double> days, DateTime adToday, {required String? zone, DateTime? asOf}) {
  final day = days[_weekBefore(adToday)];
  return day == null || asOf == null ? null : day * elapsedDayShare(zone, adToday, asOf);
}

/// AdMob-Einnahmen des ganzen Vorwochentags; null = nicht abgedeckt.
double? adPreviousDay(OverviewInput i) => i.adConnected ? i.adDays[_weekBefore(i.adToday)] : null;

DateTime _weekBefore(DateTime day) => day.subtract(const Duration(days: 7));

/// Summe über die verbundenen Quellen; null, wenn ein Anteil fehlt oder die
/// Währungen abweichen.
double? _sumConnected(OverviewInput i, double? rc, double? ad) {
  final parts = [if (i.rcConnected) rc, if (i.adConnected) ad];
  if (!i.sameCurrency || parts.isEmpty || parts.contains(null)) return null;
  return parts.fold<double>(0, (a, b) => a + b!);
}

/// Vergleichswert der Heute-Summe bis zur gleichen Uhrzeit (Näherung); null,
/// wenn einer verbundenen Quelle der heutige oder der Vergleichswert fehlt.
double? todayPreviousTotal(OverviewInput i) => _sumConnected(i, i.rcTodayValue, adTodayValue(i)) == null
    ? null
    : _sumConnected(i, i.rcTodayPrevious, i.adTodayPrevious);

/// Summe des ganzen Vorwochentags.
double? todayPreviousDayTotal(OverviewInput i) => _sumConnected(i, i.rcTodayPreviousDay, adPreviousDay(i));

/// Balken eines Verlaufs: ein Tag oder ein Monat.
class OverviewBar {
  const OverviewBar(this.date, {this.rc, this.ad, this.total, required this.incomplete, this.missing = const []});

  /// Tag bzw. Monatserster.
  final DateTime date;
  final double? rc;
  final double? ad;
  final double? total;

  /// Ein verbundener Anteil fehlt ganz oder teilweise (Summe zeigt nur den
  /// vorhandenen Anteil).
  final bool incomplete;

  /// Projekte ohne Wert an (mindestens) einem Tag.
  final List<String> missing;
}

/// 30 abgeschlossene Tage bis gestern (je Quelle deren Tag gleichen Datums).
List<OverviewBar> overviewBars(OverviewInput i) => [
  for (final d in daysIn(overviewHistoryRange(i.rcConnected ? i.rcToday : i.adToday)))
    () {
      final rc = i.rcConnected ? i.rcDays[d] : null;
      final ad = i.adConnected ? i.adDays[d] : null;
      final missing = i.rcConnected ? i.rcMissing[d] ?? const <String>[] : const <String>[];
      final incomplete = (i.rcConnected && rc == null) || (i.adConnected && ad == null) || missing.isNotEmpty;
      final known = [?rc, ?ad];
      return OverviewBar(
        d,
        rc: rc,
        ad: ad,
        total: !i.sameCurrency || known.isEmpty ? null : known.fold<double>(0, (a, b) => a + b),
        incomplete: incomplete,
        missing: missing,
      );
    }(),
];

/// Die letzten 12 abgeschlossenen Monate, ältester zuerst; dieselbe Summe wie
/// die Karte „Letzter Monat“.
List<OverviewBar> overviewMonthBars(OverviewInput i) => [
  for (final m in bucketsIn(overviewMonthsRange(i.rcConnected ? i.rcToday : i.adToday), Resolution.month))
    () {
      final range = DateRange(m, lastDayOfMonth(m));
      final v = _split(i, sumDays(i.rcDays, range), sumDays(i.adDays, range), range);
      return OverviewBar(
        m,
        rc: v.rc,
        ad: v.ad,
        total: v.total,
        incomplete: !v.complete || v.missing.isNotEmpty,
        missing: v.missing,
      );
    }(),
];
