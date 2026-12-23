/// RevenueCat „Heute“ (design.md Entscheidung 5): Wert aus der Echtzeit-Chart,
/// Rückfall und Delta aus dem Transaktions-Index.
library;

import 'delta.dart';

/// Herkunft des Heute-Werts.
enum RcTodaySource { api, transactionIndex }

class RcTodaySnapshot {
  const RcTodaySnapshot({
    required this.date,
    required this.value,
    required this.source,
    required this.fetchedAt,
    this.otherCurrencyPurchases = 0,
    this.delta,
    this.missing = const [],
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

  /// Veränderung ggü. gleichem Wochentag der Vorwoche bis zur gleichen
  /// UTC-Uhrzeit; null = nicht anzeigen.
  final Delta? delta;

  /// Projekte ohne Heute-Wert; [value] ist dann eine Teilsumme.
  final List<String> missing;
}

/// Index-Stand eines Projekts für das Heute-Delta.
class RcTodayIndex {
  const RcTodayIndex({required this.current, required this.previous, required this.complete, required this.lastPayers});

  /// Bezahlte Käufe heute bis jetzt bzw. vor sieben Tagen bis zur gleichen Uhrzeit.
  final PaidSum current;
  final PaidSum previous;
  final bool complete;
  final DateTime? lastPayers;
}

/// Höchstalter der Zahler-Aktualisierung für das Heute-Delta.
const todayDeltaMaxAge = Duration(minutes: 15);

/// Summen bezahlter Käufe in Berichtswährung aus dem Index.
class PaidSum {
  const PaidSum({required this.sum, required this.otherCurrency});
  final double sum;

  /// Bezahlte Käufe ohne Betrag in Berichtswährung.
  final int otherCurrency;
}

/// Heute-Delta: nur bei vollständig geprüftem Index, dessen Zahler höchstens
/// [todayDeltaMaxAge] alt sind. Nenner 0 → Delta ohne Prozent („–“).
Delta? todayDelta({
  required PaidSum? current,
  required PaidSum? previous,
  required bool indexComplete,
  required DateTime? lastPayers,
  required DateTime now,
}) {
  if (!indexComplete || lastPayers == null || current == null || previous == null) return null;
  if (now.difference(lastPayers) > todayDeltaMaxAge) return null;
  return computeDelta(current.sum, previous.sum);
}

/// Heute-Delta über alle einbezogenen Projekte; entfällt, sobald der Index
/// eines Projekts zu alt oder nicht vollständig geprüft ist.
Delta? todayDeltaOf(Iterable<RcTodayIndex> projects, DateTime now) {
  if (projects.isEmpty) return null;
  var current = 0.0;
  var previous = 0.0;
  DateTime? oldest;
  for (final p in projects) {
    if (!p.complete || p.lastPayers == null) return null;
    if (oldest == null || p.lastPayers!.isBefore(oldest)) oldest = p.lastPayers;
    current += p.current.sum;
    previous += p.previous.sum;
  }
  return todayDelta(
    current: PaidSum(sum: current, otherCurrency: 0),
    previous: PaidSum(sum: previous, otherCurrency: 0),
    indexComplete: true,
    lastPayers: oldest,
    now: now,
  );
}

/// Heute-Wert über mehrere Projekte (Projekt-ID → Stand; null = kein Wert).
/// „Stand“ ist der älteste Abruf der enthaltenen Projekte.
RcTodaySnapshot? sumToday(Map<String, RcTodaySnapshot?> byProject, {Delta? delta}) {
  final known = byProject.values.whereType<RcTodaySnapshot>().where((s) => s.value != null).toList();
  if (known.isEmpty) return null;
  return RcTodaySnapshot(
    date: known.first.date,
    value: known.fold<double>(0, (a, s) => a + s.value!),
    source: known.every((s) => s.source == RcTodaySource.api) ? RcTodaySource.api : RcTodaySource.transactionIndex,
    fetchedAt: known.map((s) => s.fetchedAt).reduce((a, b) => a.isBefore(b) ? a : b),
    otherCurrencyPurchases: known.fold(0, (a, s) => a + s.otherCurrencyPurchases),
    delta: delta,
    missing: [
      for (final e in byProject.entries)
        if (e.value?.value == null) e.key,
    ],
  );
}
