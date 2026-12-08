import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/net_model.dart';

void main() {
  test('Standardwerte: 119 € → 85 € bei 19 %/15 %', () {
    expect(NetModel.defaults.apply(119), closeTo(85, 1e-9));
  });

  test('Grenzwerte (PoC test_defaults_and_edges)', () {
    expect(NetModel.validated(vatPercent: 0, storeFeePercent: 0).apply(119), 119);
    expect(NetModel.validated(vatPercent: 20, storeFeePercent: 30).apply(120), closeTo(70, 1e-9));
    expect(NetModel.defaults.apply(null), isNull);
    expect(NetModel.validated(vatPercent: 0, storeFeePercent: 100).apply(100), 0);
  });

  test('Validierung 0–100 (PoC test_validation)', () {
    for (final bad in [-1, 101, double.nan, double.infinity, 120]) {
      expect(() => NetModel.validated(vatPercent: bad, storeFeePercent: 15), throwsA(isA<NetModelValidationError>()));
      expect(() => NetModel.validated(vatPercent: 19, storeFeePercent: bad), throwsA(isA<NetModelValidationError>()));
    }
  });

  test('Eingabe mit Dezimalkomma', () {
    expect(NetModel.parsePercent('7,7'), 7.7);
    expect(NetModel.parsePercent('7.7 %'), 7.7);
    expect(NetModel.parsePercent('120'), isNull);
    expect(NetModel.parsePercent('abc'), isNull);
    expect(NetModel.parsePercent('1,2,3'), isNull);
    expect(NetModel.parsePercent(''), isNull);
  });

  test('kompakte Prozentdarstellung', () {
    expect(compactPercent(19), '19');
    expect(compactPercent(7.7), '7.7');
  });
}
