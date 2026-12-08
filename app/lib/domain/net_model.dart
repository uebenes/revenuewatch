/// Netto-Modell, portiert aus `poc/moneta/net_model.py`.
///
/// netto = brutto / (1 + USt/100) × (1 − Store-Gebühr/100)
/// Das Modell verändert nie Originalwerte der Anbieter.
library;

class NetModelValidationError implements Exception {
  const NetModelValidationError(this.field);

  /// `vat` oder `storeFee`.
  final String field;

  @override
  String toString() => 'NetModelValidationError($field): Wert zwischen 0 und 100 eingeben';
}

class NetModel {
  const NetModel({required this.vatPercent, required this.storeFeePercent});

  static const defaults = NetModel(vatPercent: 19, storeFeePercent: 15);

  final double vatPercent;
  final double storeFeePercent;

  /// Erzeugt ein validiertes Modell; wirft [NetModelValidationError].
  factory NetModel.validated({required num vatPercent, required num storeFeePercent}) {
    if (!isValidPercent(vatPercent)) throw const NetModelValidationError('vat');
    if (!isValidPercent(storeFeePercent)) throw const NetModelValidationError('storeFee');
    return NetModel(vatPercent: vatPercent.toDouble(), storeFeePercent: storeFeePercent.toDouble());
  }

  static bool isValidPercent(num? v) => v != null && v.isFinite && v >= 0 && v <= 100;

  /// Parst eine Eingabe wie „7,7“ oder „7.7“. Liefert null bei ungültigem Wert.
  static double? parsePercent(String input) {
    final normalized = input.trim().replaceAll(' ', '').replaceAll('%', '').replaceAll(',', '.');
    if (normalized.isEmpty || normalized.split('.').length > 2) return null;
    final v = double.tryParse(normalized);
    return isValidPercent(v) ? v : null;
  }

  double? apply(double? gross) {
    if (gross == null) return null;
    return gross / (1 + vatPercent / 100) * (1 - storeFeePercent / 100);
  }

  @override
  bool operator ==(Object other) =>
      other is NetModel && other.vatPercent == vatPercent && other.storeFeePercent == storeFeePercent;

  @override
  int get hashCode => Object.hash(vatPercent, storeFeePercent);

  @override
  String toString() => 'NetModel(vat: $vatPercent, fee: $storeFeePercent)';
}

/// Formatiert einen Prozentsatz ohne überflüssige Nachkommastellen (19, 7.7).
String compactPercent(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  var s = v.toStringAsFixed(4);
  while (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}
