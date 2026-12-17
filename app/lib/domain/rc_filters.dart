/// RevenueCat-Filter Store/Land/Produkt (design.md Entscheidung 6).
///
/// Die Filter-ID derselben Dimension hängt von der Chart ab (z. B. Land:
/// `country` bei Umsatz, `first_country` bei MRR). Die App bildet jede
/// Dimension auf die erste in den Options der Chart vorhandene ID ab und
/// sendet nur IDs aus den Options (sonst HTTP 400).
library;

import 'dart:convert';

enum RcFilterDimension { store, country, product }

/// Mögliche Filter-IDs je Dimension, in Vorrangreihenfolge.
const rcFilterIds = <RcFilterDimension, List<String>>{
  RcFilterDimension.store: ['store'],
  RcFilterDimension.country: ['country', 'first_country'],
  RcFilterDimension.product: ['product_id'],
};

class RcFilterValue {
  const RcFilterValue(this.id, this.displayName);

  /// Gesendeter Wert.
  final String id;

  /// Angezeigter Name.
  final String displayName;

  @override
  bool operator ==(Object other) => other is RcFilterValue && other.id == id && other.displayName == displayName;

  @override
  int get hashCode => Object.hash(id, displayName);
}

/// Unterstützter Filter einer Chart: Filter-ID und Werte.
class RcFilterSpec {
  const RcFilterSpec(this.filterId, this.values);
  final String filterId;
  final List<RcFilterValue> values;
}

/// Angebotene Filter einer Chart, gelesen aus `/charts/{name}/options`.
class RcChartFilterOptions {
  const RcChartFilterOptions(this.dimensions);

  static const empty = RcChartFilterOptions({});

  /// Nur unterstützte Dimensionen sind enthalten.
  final Map<RcFilterDimension, RcFilterSpec> dimensions;

  bool supports(RcFilterDimension d) => dimensions.containsKey(d);

  /// Liest die Options-Antwort; doppelte Filter-IDs werden zusammengeführt.
  factory RcChartFilterOptions.fromJson(Map<String, Object?> json) {
    final byId = <String, Map<String, String>>{};
    final raw = json['filters'];
    for (final f in raw is List ? raw : const <Object?>[]) {
      if (f is! Map || f['id'] is! String) continue;
      final values = byId.putIfAbsent(f['id']! as String, () => {});
      final opts = f['options'];
      for (final o in opts is List ? opts : const <Object?>[]) {
        if (o is! Map || o['id'] is! String) continue;
        final id = o['id']! as String;
        values[id] = (o['display_name'] as String?) ?? id;
      }
    }
    final dims = <RcFilterDimension, RcFilterSpec>{};
    for (final d in RcFilterDimension.values) {
      for (final id in rcFilterIds[d]!) {
        final values = byId[id];
        if (values == null || values.isEmpty) continue;
        dims[d] = RcFilterSpec(id, [for (final e in values.entries) RcFilterValue(e.key, e.value)]);
        break;
      }
    }
    return RcChartFilterOptions(dims);
  }
}

/// Gewählte Filter (je Dimension ein Wert). Leer = ungefiltert.
class RcFilterSelection {
  const RcFilterSelection([this.values = const {}]);

  static const none = RcFilterSelection();

  final Map<RcFilterDimension, String> values;

  bool get isEmpty => values.isEmpty;

  RcFilterSelection withValue(RcFilterDimension d, String? value) {
    final next = {...values};
    if (value == null) {
      next.remove(d);
    } else {
      next[d] = value;
    }
    return RcFilterSelection(next);
  }

  /// API-Parameter `filters` für eine Chart; nur unterstützte Dimensionen mit
  /// bekannten Werten. null = nichts zu filtern.
  List<Map<String, Object?>>? toApi(RcChartFilterOptions options) {
    final list = <Map<String, Object?>>[];
    for (final d in RcFilterDimension.values) {
      final v = values[d];
      final spec = options.dimensions[d];
      if (v == null || spec == null || !spec.values.any((x) => x.id == v)) continue;
      list.add({
        'name': spec.filterId,
        'values': [v],
      });
    }
    return list.isEmpty ? null : list;
  }

  @override
  bool operator ==(Object other) =>
      other is RcFilterSelection &&
      other.values.length == values.length &&
      values.entries.every((e) => other.values[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(values.entries.map((e) => Object.hash(e.key, e.value)));
}

/// Kanonischer Cache-Schlüssel der gesendeten Filter ('' = ungefiltert).
String rcFilterKey(List<Map<String, Object?>>? apiFilters) {
  if (apiFilters == null || apiFilters.isEmpty) return '';
  final sorted = [
    for (final f in apiFilters)
      {
        'name': f['name'],
        'values': ([...(f['values']! as List).map((e) => '$e')]..sort()),
      },
  ]..sort((a, b) => (a['name']! as String).compareTo(b['name']! as String));
  return jsonEncode(sorted);
}
