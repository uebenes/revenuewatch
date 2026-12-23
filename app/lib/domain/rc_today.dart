/// RevenueCat „Heute“: Wert aus der Echtzeit-Chart (Rückfall: Transaktions-
/// Index) und Vergleichswert „gleicher Wochentag der Vorwoche bis zur gleichen
/// Uhrzeit“ (period-comparison „Heute-Delta aus Transaktionen“).
library;

import 'delta.dart';
import 'zone_day.dart';

/// Herkunft des Heute-Werts.
enum RcTodaySource { api, transactionIndex }

class RcTodaySnapshot {
  const RcTodaySnapshot({
    required this.date,
    required this.value,
    required this.source,
    required this.fetchedAt,
    this.otherCurrencyPurchases = 0,
    this.previous,
    this.previousDay,
    this.missing = const [],
    this.byProject = const {},
  });

  /// UTC-Tag.
  final DateTime date;

  /// Vorläufiger Umsatz des Tages; null = unbekannt.
  final double? value;
  final RcTodaySource source;
  final DateTime fetchedAt;

  /// Nur Rückfall: bezahlte Käufe ohne Betrag in Berichtswährung
  /// („+ n Käufe in anderer Währung“).
  final int otherCurrencyPurchases;

  /// Näherung: Umsatz des Vorwochentags bis zur Uhrzeit von [fetchedAt];
  /// null = Grundlage fehlt.
  final double? previous;

  /// Umsatz des ganzen Vorwochentags; null = unbekannt.
  final double? previousDay;

  /// Projekte ohne Heute-Wert; [value] ist dann eine Teilsumme.
  final List<String> missing;

  /// Summe über mehrere Projekte: Stand je Projekt-ID (null = keiner);
  /// leer für ein einzelnes Projekt.
  final Map<String, RcTodaySnapshot?> byProject;

  /// Veränderung ggü. [previous]; null = nicht anzeigen.
  Delta? get delta => value == null || previous == null ? null : computeDelta(value!, previous!);
}

/// Summen bezahlter Käufe in Berichtswährung aus dem Index.
class PaidSum {
  const PaidSum({required this.sum, required this.otherCurrency});
  final double sum;

  /// Bezahlte Käufe ohne Betrag in Berichtswährung.
  final int otherCurrency;
}

/// Grundlage des Vergleichswerts eines Projekts.
class RcTodayBasis {
  const RcTodayBasis({
    required this.day,
    required this.dayRevenue,
    required this.indexUntil,
    required this.indexDay,
    required this.indexComplete,
    required this.payersSince,
    required this.scanSince,
  });

  /// Vergleichstag (UTC).
  final DateTime day;

  /// Umsatz des Vergleichstags laut Chart; null = unbekannt.
  final double? dayRevenue;

  /// Bezahlte Käufe laut Index: bis zur gleichen Uhrzeit und am ganzen Tag.
  final double indexUntil;
  final double indexDay;

  /// Die Historie wurde mindestens einmal vollständig geprüft.
  final bool indexComplete;

  /// Beginn der letzten Zahler-Aktualisierung bzw. des letzten fehlerfreien
  /// Durchlaufs der Vervollständigung.
  final DateTime? payersSince;
  final DateTime? scanSince;

  /// Der Index kennt alle Käufe des Vergleichstags. Der heutige Teil des
  /// Index spielt keine Rolle.
  bool get indexSufficient {
    final end = day.add(const Duration(days: 1));
    bool after(DateTime? t) => t != null && !t.isBefore(end);
    return indexComplete && after(payersSince) && after(scanSince);
  }
}

/// Umsatz des Vergleichstags bis zur Uhrzeit von [asOf]: Tagesumsatz mal
/// Anteil, der laut Index bis dahin angefallen war. Ohne Käufe in
/// Berichtswährung zählt der vergangene Anteil des UTC-Tages.
double? rcTodayPrevious(RcTodayBasis b, DateTime asOf) {
  final revenue = b.dayRevenue;
  if (revenue == null || !b.indexSufficient) return null;
  if (revenue == 0) return 0;
  final share = b.indexDay == 0
      ? elapsedDayShare('UTC', b.day, asOf.subtract(const Duration(days: 7)))
      : b.indexUntil / b.indexDay;
  return revenue * share;
}

/// Heute-Wert über mehrere Projekte (Projekt-ID → Stand; null = kein Wert).
/// „Stand“ ist der älteste Abruf der enthaltenen Projekte. Verglichen werden
/// nur Projekte mit Heute-Wert; fehlt einem davon der Vergleichswert, entfällt
/// er für die Summe.
RcTodaySnapshot? sumToday(Map<String, RcTodaySnapshot?> byProject) {
  final known = byProject.values.whereType<RcTodaySnapshot>().where((s) => s.value != null).toList();
  if (known.isEmpty) return null;
  double? sumAll(double? Function(RcTodaySnapshot) of) =>
      known.any((s) => of(s) == null) ? null : known.fold<double>(0, (a, s) => a + of(s)!);
  return RcTodaySnapshot(
    date: known.first.date,
    value: sumAll((s) => s.value),
    source: known.every((s) => s.source == RcTodaySource.api) ? RcTodaySource.api : RcTodaySource.transactionIndex,
    fetchedAt: known.map((s) => s.fetchedAt).reduce((a, b) => a.isBefore(b) ? a : b),
    otherCurrencyPurchases: known.fold(0, (a, s) => a + s.otherCurrencyPurchases),
    previous: sumAll((s) => s.previous),
    previousDay: sumAll((s) => s.previousDay),
    missing: [
      for (final e in byProject.entries)
        if (e.value?.value == null) e.key,
    ],
    byProject: byProject,
  );
}
