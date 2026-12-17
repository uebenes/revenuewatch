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
