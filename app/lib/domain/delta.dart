/// Vergleich mit einem Vergleichswert (period-comparison „Delta-Darstellung“).
library;

enum DeltaDirection { up, down, flat }

class Delta {
  const Delta({required this.direction, required this.absolute, required this.percent});

  final DeltaDirection direction;

  /// Betrag der Veränderung (immer ≥ 0).
  final double absolute;

  /// Betrag der Prozentveränderung (≥ 0); null, wenn der Vergleichswert 0 ist.
  final double? percent;

  /// Kein Prozentwert berechenbar → Darstellung „–“.
  bool get noBase => percent == null;

  @override
  bool operator ==(Object other) =>
      other is Delta && other.direction == direction && other.absolute == absolute && other.percent == percent;

  @override
  int get hashCode => Object.hash(direction, absolute, percent);

  @override
  String toString() => 'Delta($direction, $absolute, $percent)';
}

/// Veränderungen unter 0,5 % gelten als unverändert.
const flatThresholdPercent = 0.5;

/// Delta von [current] gegenüber [previous]. Prozent relativ zu |previous|.
Delta computeDelta(double current, double previous) {
  final diff = current - previous;
  if (previous == 0) {
    return Delta(
      direction: diff > 0
          ? DeltaDirection.up
          : diff < 0
          ? DeltaDirection.down
          : DeltaDirection.flat,
      absolute: diff.abs(),
      percent: null,
    );
  }
  final pct = diff / previous.abs() * 100;
  final direction = pct.abs() < flatThresholdPercent
      ? DeltaDirection.flat
      : pct > 0
      ? DeltaDirection.up
      : DeltaDirection.down;
  return Delta(direction: direction, absolute: diff.abs(), percent: pct.abs());
}
