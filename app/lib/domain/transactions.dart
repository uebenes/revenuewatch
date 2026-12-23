/// Transaktions-Normalisierung und Deduplizierung, portiert aus
/// `poc/moneta/transactions.py`.
///
/// - nur Production, nur app_store/play_store, keine Familien-/Promo-Zugänge
/// - Ereignistyp nur bei explizitem Event-Match (Store + Transaktions-ID)
/// - keine Währungsumrechnung; Betrag in Berichtswährung nur, wenn er in
///   dieser Währung geliefert wurde
/// - keine E-Mail-Adressen oder Subscriber-Attribute
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

typedef Json = Map<String, Object?>;

enum TxType { initialPurchase, renewal, nonRenewing, productChange, refund, unknown }

enum TxStatus { paid, refunded, unknown }

TxType txTypeFromEvent(String? raw) {
  final t = (raw ?? '').replaceFirst('PURCHASES_', '').toUpperCase();
  return switch (t) {
    'INITIAL_PURCHASE' => TxType.initialPurchase,
    'RENEWAL' => TxType.renewal,
    'NON_RENEWING_PURCHASE' => TxType.nonRenewing,
    'PRODUCT_CHANGE' => TxType.productChange,
    'REFUND' => TxType.refund,
    _ => TxType.unknown,
  };
}

String txTypeCode(TxType t) => switch (t) {
  TxType.initialPurchase => 'INITIAL_PURCHASE',
  TxType.renewal => 'RENEWAL',
  TxType.nonRenewing => 'NON_RENEWING_PURCHASE',
  TxType.productChange => 'PRODUCT_CHANGE',
  TxType.refund => 'REFUND',
  TxType.unknown => 'UNKNOWN',
};

TxType txTypeFromCode(String code) =>
    TxType.values.firstWhere((t) => txTypeCode(t) == code, orElse: () => TxType.unknown);

/// Normalisierte Transaktion (Indexzeile).
class TxRow {
  const TxRow({
    required this.publicId,
    required this.transactionId,
    required this.customerRef,
    required this.product,
    required this.purchasedAt,
    required this.store,
    required this.type,
    required this.country,
    required this.amount,
    required this.currency,
    required this.amountReport,
    required this.reportCurrency,
    required this.status,
    required this.subscriptionId,
    required this.expirationAt,
    required this.effectiveExpirationAt,
    required this.gross,
    required this.tax,
    required this.commission,
    required this.proceeds,
    required this.subscription,
    required this.event,
    required this.updatedAt,
    this.project = '',
  });

  /// RevenueCat-Projekt (ID); beim Lesen aus dem Index gesetzt.
  final String project;
  final String publicId;
  final String transactionId;
  final String customerRef;
  final String product;
  final DateTime purchasedAt;
  final String store;
  final TxType type;
  final String? country;
  final double? amount;
  final String? currency;
  final double? amountReport;
  final String? reportCurrency;
  final TxStatus status;
  final String subscriptionId;
  final DateTime? expirationAt;
  final DateTime? effectiveExpirationAt;
  final double? gross;
  final double? tax;
  final double? commission;
  final double? proceeds;

  /// Aktueller Abo-Snapshot (status, auto_renewal_status, gives_access, current_period_ends_at).
  final Json subscription;

  /// Zugeordnetes Event (type, period_type, renewal_number) oder null.
  final Json? event;
  final DateTime updatedAt;

  String get date => purchasedAt.toIso8601String().substring(0, 10);

  TxRow copyWith({TxStatus? status, String? project, String? product}) => TxRow(
    project: project ?? this.project,
    publicId: publicId,
    transactionId: transactionId,
    customerRef: customerRef,
    product: product ?? this.product,
    purchasedAt: purchasedAt,
    store: store,
    type: type,
    country: country,
    amount: amount,
    currency: currency,
    amountReport: amountReport,
    reportCurrency: reportCurrency,
    status: status ?? this.status,
    subscriptionId: subscriptionId,
    expirationAt: expirationAt,
    effectiveExpirationAt: effectiveExpirationAt,
    gross: gross,
    tax: tax,
    commission: commission,
    proceeds: proceeds,
    subscription: subscription,
    event: event,
    updatedAt: updatedAt,
  );
}

DateTime? parseRcTime(Object? v) {
  if (v == null) return null;
  if (v is num) {
    if (!v.isFinite) return null;
    return DateTime.fromMillisecondsSinceEpoch(v.toInt(), isUtc: true);
  }
  if (v is String) return DateTime.tryParse(v)?.toUtc();
  return null;
}

double? _number(Object? v) {
  if (v is bool) return null;
  if (v is num) return v.isFinite ? v.toDouble() : null;
  if (v is String) {
    final d = double.tryParse(v);
    return d != null && d.isFinite ? d : null;
  }
  return null;
}

String _lower(Object? v) => (v ?? '').toString().toLowerCase();

String publicTxId(String store, String transactionId) =>
    sha256.convert(utf8.encode('$store\u0000$transactionId')).toString();

String customerRef(String customerId) =>
    'customer_${sha256.convert(utf8.encode(customerId)).toString().substring(0, 16)}';

/// Normalisiert eine Transaktion. Gibt null zurück, wenn sie keine eigenständige
/// Production-Zahlung ist.
TxRow? normalizeTransaction({
  required Json transaction,
  required Json subscription,
  required List<Json> events,
  required String customerId,
  required DateTime updatedAt,
  required String reportCurrency,
}) {
  final s = subscription;
  final t = transaction;
  final store = _lower(s['store']);
  if (s['environment'] != 'production' || (store != 'app_store' && store != 'play_store')) return null;
  const family = {'family_shared', 'family_share'};
  if (family.contains(_lower(s['ownership']))) return null;
  if ((t['environment'] ?? 'production') != 'production') return null;
  if (family.contains(_lower(t['ownership'])) || t['is_family_share'] == true) return null;
  if (_lower(t['store'] ?? store) == 'promotional') return null;

  final tid = (t['store_transaction_identifier'] ?? t['transaction_id'] ?? t['id'] ?? '').toString();
  final purchased = parseRcTime(t['purchased_at']);
  if (tid.isEmpty || purchased == null) return null;

  final matching = <Json>[];
  for (final e in events) {
    final body = (e['body'] as Map?)?.cast<String, Object?>() ?? const {};
    if ((body['transaction_id'] ?? '').toString() == tid &&
        _lower(body['store'] ?? store) == store &&
        _lower(body['environment'] ?? 'production') == 'production') {
      matching.add(e);
    }
  }
  if (matching.any((e) => (e['body'] as Map?)?['is_family_share'] == true)) return null;

  String evType(Json e) => (e['type'] ?? '').toString().replaceFirst('PURCHASES_', '');
  const saleTypes = {'INITIAL_PURCHASE', 'RENEWAL', 'NON_RENEWING_PURCHASE', 'PRODUCT_CHANGE'};
  final sales = matching.where((e) => saleTypes.contains(evType(e))).toList()
    ..sort((a, b) => ((_number(a['occurred_at']) ?? 0)).compareTo(_number(b['occurred_at']) ?? 0));
  final sale = sales.isEmpty ? null : sales.last;
  final body = (sale?['body'] as Map?)?.cast<String, Object?>() ?? const <String, Object?>{};

  final revenue = (t['revenue_in_local_currency'] as Map?)?.cast<String, Object?>() ?? const <String, Object?>{};
  String? currency = revenue['currency'] as String?;
  var gross = _number(revenue['gross']);
  // Event-Betrag in Kaufwährung ist ein exakter historischer Preis, keine Schätzung.
  if (gross == null && body['currency'] != null) {
    currency = body['currency'].toString();
    gross = _number(body['price_in_purchased_currency']);
  }
  currency = currency?.toUpperCase();
  final report = reportCurrency.toUpperCase();
  final amountReport = currency == report ? gross : null;

  final refunded =
      t['refunded_at'] != null ||
      t['refund_date'] != null ||
      t['is_refunded'] == true ||
      _lower(t['status']) == 'refunded' ||
      matching.any((e) => evType(e) == 'REFUND');
  final status = refunded ? TxStatus.refunded : (gross != null && gross > 0 ? TxStatus.paid : TxStatus.unknown);
  final type = sale == null ? TxType.unknown : txTypeFromEvent(evType(sale));

  final product = (t['product_store_identifier'] ?? body['product_id'] ?? s['product_id'] ?? '').toString();
  final country = body['country_code'] as String?;

  return TxRow(
    publicId: publicTxId(store, tid),
    transactionId: tid,
    customerRef: customerRef(customerId),
    product: product,
    purchasedAt: purchased,
    store: store,
    type: type,
    country: country == null || country.isEmpty ? null : country.toUpperCase(),
    amount: gross,
    currency: currency,
    amountReport: amountReport,
    reportCurrency: report,
    status: status,
    subscriptionId: (s['id'] ?? '').toString(),
    expirationAt: parseRcTime(t['expiration_date'] ?? t['expires_at']),
    effectiveExpirationAt: parseRcTime(t['effective_expiration_date']),
    gross: _number(revenue['gross']) ?? (revenue.isEmpty ? gross : null),
    tax: _number(revenue['tax']),
    commission: _number(revenue['commission']),
    proceeds: _number(revenue['proceeds']),
    subscription: {
      'status': s['status'],
      'auto_renewal_status': s['auto_renewal_status'],
      'gives_access': s['gives_access'],
      'current_period_ends_at': parseRcTime(s['current_period_ends_at'])?.toIso8601String(),
      'snapshot_at': updatedAt.toIso8601String(),
    },
    event: sale == null
        ? null
        : {'type': txTypeCode(type), 'period_type': body['period_type'], 'renewal_number': body['renewal_number']},
    updatedAt: updatedAt,
  );
}

/// Kennzeichen im `subscription`-Feld einer Zeile, die aus einem Einmalkauf stammt.
const oneTimePurchaseKind = 'one_time';

bool isOneTimePurchase(TxRow row) => row.subscription['kind'] == oneTimePurchaseKind;

/// Normalisiert einen Einmalkauf aus `/customers/{id}/purchases` (Werbung
/// entfernen, Freischaltungen, Verbrauchsartikel). Der Typ ist immer
/// „Einmalkauf“, weil die Quelle das eindeutig festlegt. Der Betrag kommt
/// bevorzugt aus dem passenden Event in Kaufwährung; sonst gilt der von
/// RevenueCat gelieferte USD-Betrag (`revenue_in_usd`) samt Komponenten.
/// Gibt null zurück, wenn der Kauf keine eigenständige Production-Zahlung ist.
TxRow? normalizePurchase({
  required Json purchase,
  required List<Json> events,
  required String customerId,
  required DateTime updatedAt,
  required String reportCurrency,
}) {
  final p = purchase;
  final store = _lower(p['store']);
  if (_lower(p['environment'] ?? 'production') != 'production' || (store != 'app_store' && store != 'play_store')) {
    return null;
  }
  const family = {'family_shared', 'family_share'};
  if (family.contains(_lower(p['ownership']))) return null;

  final tid = (p['store_purchase_identifier'] ?? '').toString();
  final purchased = parseRcTime(p['purchased_at']);
  if (tid.isEmpty || purchased == null) return null;

  final matching = <Json>[];
  for (final e in events) {
    final body = (e['body'] as Map?)?.cast<String, Object?>() ?? const {};
    if ((body['transaction_id'] ?? '').toString() == tid &&
        _lower(body['store'] ?? store) == store &&
        _lower(body['environment'] ?? 'production') == 'production') {
      matching.add(e);
    }
  }
  if (matching.any((e) => (e['body'] as Map?)?['is_family_share'] == true)) return null;
  String evType(Json e) => (e['type'] ?? '').toString().replaceFirst('PURCHASES_', '');
  final sales = matching.where((e) => evType(e) == 'NON_RENEWING_PURCHASE').toList()
    ..sort((a, b) => ((_number(a['occurred_at']) ?? 0)).compareTo(_number(b['occurred_at']) ?? 0));
  final sale = sales.isEmpty ? null : sales.last;
  final body = (sale?['body'] as Map?)?.cast<String, Object?>() ?? const <String, Object?>{};

  final usd = (p['revenue_in_usd'] as Map?)?.cast<String, Object?>() ?? const <String, Object?>{};
  final eventGross = _number(body['price_in_purchased_currency']);
  final fromEvent = eventGross != null && body['currency'] != null;
  final currency = (fromEvent ? body['currency'] : usd['currency'] ?? (usd.isEmpty ? null : 'USD'))
      ?.toString()
      .toUpperCase();
  final gross = fromEvent ? eventGross : _number(usd['gross']);
  final report = reportCurrency.toUpperCase();

  final refunded = _lower(p['status']) == 'refunded' || matching.any((e) => evType(e) == 'REFUND');
  final status = refunded ? TxStatus.refunded : (gross != null && gross > 0 ? TxStatus.paid : TxStatus.unknown);

  // Store-Produktkennung aus den mitgelieferten Entitlements, sonst Event bzw. RevenueCat-ID.
  String? storeProduct;
  final ents = ((p['entitlements'] as Map?)?['items'] as List?) ?? const [];
  for (final ent in ents.whereType<Map<Object?, Object?>>()) {
    final products = ((ent['products'] as Map?)?['items'] as List?) ?? const [];
    for (final prod in products.whereType<Map<Object?, Object?>>()) {
      if (prod['id'] == p['product_id'] && prod['store_identifier'] != null) {
        storeProduct = prod['store_identifier'].toString();
      }
    }
  }
  final product = (storeProduct ?? body['product_id'] ?? p['product_id'] ?? '').toString();
  final country = (body['country_code'] ?? p['country']) as String?;

  return TxRow(
    publicId: publicTxId(store, tid),
    transactionId: tid,
    customerRef: customerRef(customerId),
    product: product,
    purchasedAt: purchased,
    store: store,
    type: TxType.nonRenewing,
    country: country == null || country.isEmpty ? null : country.toUpperCase(),
    amount: gross,
    currency: currency,
    amountReport: currency == report ? gross : null,
    reportCurrency: report,
    status: status,
    subscriptionId: (p['id'] ?? '').toString(),
    expirationAt: null,
    effectiveExpirationAt: null,
    gross: gross,
    // Komponenten liegen nur in USD vor; zur Kaufwährung des Events passen sie nicht.
    tax: fromEvent ? null : _number(usd['tax']),
    commission: fromEvent ? null : _number(usd['commission']),
    proceeds: fromEvent ? null : _number(usd['proceeds']),
    subscription: {
      'kind': oneTimePurchaseKind,
      'status': p['status'],
      'quantity': p['quantity'],
      'snapshot_at': updatedAt.toIso8601String(),
    },
    event: {'type': txTypeCode(TxType.nonRenewing), 'source': sale == null ? 'purchase' : 'event'},
    updatedAt: updatedAt,
  );
}

/// Dedupliziert nach (Store, Transaktions-ID). Bevorzugt Zeilen mit bekanntem
/// Ereignistyp, dann den neueren Stand. Eine eindeutig zugeordnete Erstattung
/// bleibt erhalten.
List<TxRow> dedupeTransactions(Iterable<TxRow> rows) {
  final result = <String, TxRow>{};
  for (final row in rows) {
    final previous = result[row.publicId];
    if (previous == null) {
      result[row.publicId] = row;
      continue;
    }
    int rank(TxRow r) => r.type != TxType.unknown ? 1 : 0;
    final rowBetter =
        rank(row) > rank(previous) || (rank(row) == rank(previous) && !row.updatedAt.isBefore(previous.updatedAt));
    var best = rowBetter ? row : previous;
    final other = rowBetter ? previous : row;
    if (other.status == TxStatus.refunded) best = best.copyWith(status: TxStatus.refunded);
    result[row.publicId] = best;
  }
  final list = result.values.toList()
    ..sort((a, b) {
      final c = b.purchasedAt.compareTo(a.purchasedAt);
      return c != 0 ? c : b.publicId.compareTo(a.publicId);
    });
  return list;
}
