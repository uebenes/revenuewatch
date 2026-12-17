import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/format.dart';
import 'package:revenuewatch/domain/delta.dart';
import 'package:revenuewatch/features/common/delta_text.dart';

void main() {
  final de = Formatters('de');

  test('Anstieg 120 gegen 100: ▲ 20,00 € (20 %)', () {
    final d = computeDelta(120, 100);
    expect(d.direction, DeltaDirection.up);
    expect(d.absolute, 20);
    expect(d.percent, closeTo(20, 1e-9));
    expect(deltaLabel(d, de, DeltaUnit.currency), '▲ 20,00 € (20 %)');
  });

  test('Rückgang mit Anzahl', () {
    final d = computeDelta(90, 100);
    expect(d.direction, DeltaDirection.down);
    expect(deltaLabel(d, de, DeltaUnit.count), '▼ 10 (10 %)');
  });

  test('unter 0,5 % gilt als unverändert', () {
    expect(computeDelta(100.4, 100).direction, DeltaDirection.flat);
    expect(computeDelta(99.6, 100).direction, DeltaDirection.flat);
    expect(computeDelta(100.5, 100).direction, DeltaDirection.up);
    expect(deltaLabel(computeDelta(100.4, 100), de, DeltaUnit.percentOnly), '• 0 %');
  });

  test('Vergleichswert 0 → „–“', () {
    final d = computeDelta(50, 0);
    expect(d.noBase, isTrue);
    expect(deltaLabel(d, de, DeltaUnit.currency), '–');
    expect(computeDelta(0, 0).direction, DeltaDirection.flat);
  });

  test('negativer Vergleichswert: Prozent relativ zum Betrag', () {
    final d = computeDelta(-50, -100);
    expect(d.direction, DeltaDirection.up);
    expect(d.percent, closeTo(50, 1e-9));
  });

  test('nur Prozent (Heute-Delta)', () {
    expect(deltaLabel(computeDelta(60, 50), de, DeltaUnit.percentOnly), '▲ 20 %');
  });
}
