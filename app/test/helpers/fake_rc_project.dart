import 'dart:convert';

import 'package:dio/dio.dart';

import 'fake_http.dart';

/// Ein Zahler, wie ihn die Audience-Abfrage führt.
class FakeAudienceMember {
  FakeAudienceMember({
    required this.firstPurchase,
    DateTime? lastPurchase,
    this.store = 'app_store',
    this.country = 'DE',
    this.status = 'active',
    this.totalSpent = 9.97,
    this.email,
  }) : lastPurchase = lastPurchase ?? firstPurchase;
  DateTime firstPurchase;

  /// Letzter Kauf, Verlängerungen eingeschlossen.
  DateTime lastPurchase;
  String store;
  String? country;
  String status;
  double? totalSpent;
  String? email;
}

/// Simuliertes Projekt mit [customers] Kunden auf Seiten zu je 2. Zahlende
/// Kunden ([payers]) haben ein Abo mit einer Transaktion, alle anderen keins.
class FakeProject {
  FakeProject(this.customers, {Set<int>? payers, Set<int>? oneTime, this.id = 'proj'})
    : payers = payers ?? {for (var i = 0; i < customers; i++) i},
      oneTime = oneTime ?? {};
  final int customers;

  /// Projekt-ID in den Pfaden.
  final String id;
  final Set<int> payers;

  /// Kunden mit einem Einmalkauf (z. B. „Werbung entfernen“).
  final Set<int> oneTime;
  final lastSeen = <int, DateTime>{};

  /// Abo-Objekte bzw. Events eines Kunden statt der Standardwerte
  /// (customer-lifecycle-view).
  final subscriptionsFor = <int, List<Map<String, Object?>>>{};
  final eventsFor = <int, List<Map<String, Object?>>>{};

  /// Verlängerungen (zweite Transaktion) und Periodenende statt der Standardwerte.
  final renewedAt = <int, DateTime>{};
  final periodEnd = <int, DateTime>{};

  /// Kunden mit erstattetem Kauf (Gesamtumsatz 0).
  final refunded = <int>{};

  /// Kunden, deren Abo-Abfrage mit einem nicht abbrechenden Fehler scheitert.
  final brokenCustomers = <int>{};

  /// Zahler laut Audience-Abfrage (Kunden-Nummer → Daten). Leer und
  /// [audienceStatus] null: Preview antwortet mit 404 (Endpunkt fehlt).
  final audience = <int, FakeAudienceMember>{};

  /// Statuscode der Preview statt einer Antwort (z. B. 403).
  int? audienceStatus;
  int previewCalls = 0;
  final previews = <List<Map<String, Object?>>>[];

  /// Kunden-IDs, für die Abos abgefragt wurden (mehrfach = mehrfach geprüft).
  int failAfterCustomerCalls = -1;
  int customerCalls = 0;
  int listCalls = 0;
  final checked = <String>[];

  /// Alle Kunden aus [payers] als Zahler der Audience-Abfrage führen,
  /// Erstkauf je nach Nummer über die Tage ab [start] verteilt.
  void audienceFromPayers({DateTime? start, int perDay = 1}) {
    final s = start ?? DateTime.utc(2025, 1, 1);
    var n = 0;
    for (final i in payers.toList()..sort()) {
      audience[i] = FakeAudienceMember(firstPurchase: s.add(Duration(days: n++ ~/ perDay)));
    }
  }

  bool _matches(FakeAudienceMember m, Map<String, Object?> c) {
    final field = c['field'];
    final op = c['operator'];
    final value = c['value']! as String;
    switch (field) {
      case 'firstPurchaseAt' || 'mostRecentPurchaseAt':
        if (op == 'isNotEmpty') return true;
        final range = jsonDecode(value) as Map;
        final day = (field == 'firstPurchaseAt' ? m.firstPurchase : m.lastPurchase).toIso8601String().substring(0, 10);
        return day.compareTo(range['from'] as String) >= 0 && day.compareTo(range['to'] as String) <= 0;
      case 'latestStore':
        final values = value.split(',');
        return op == 'is' ? m.store == value : !values.contains(m.store);
      case 'latestStoreCountry':
        final values = value.split(',');
        return op == 'isAnyOf' ? values.contains(m.country) : !values.contains(m.country);
    }
    throw StateError('Bedingung nicht simuliert: $c');
  }

  FakeReply _preview(RequestOptions o) {
    previewCalls++;
    if (audienceStatus != null) return FakeReply(audienceStatus!, {'type': 'error'});
    if (audience.isEmpty) return const FakeReply(404);
    final body = o.data as Map;
    final conditions = [
      for (final c in (((body['rules'] as Map)['groups'] as List).single as Map)['conditions'] as List)
        (c as Map).cast<String, Object?>(),
    ];
    previews.add(conditions);
    final hits = audience.entries.where((e) => conditions.every((c) => _matches(e.value, c))).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return FakeReply(200, {
      'object': 'audience_preview',
      'stats': {'total_customers': hits.length, 'is_approximate': false, 'currency': 'EUR'},
      'customer_sample': [
        for (final e in hits.take(50))
          {
            'object': 'audience_member',
            'app_user_id': 'c${e.key}',
            'app_uuid': 'x',
            'email': e.value.email,
            'status': e.value.status,
            'total_spent': e.value.totalSpent,
            'currency': 'EUR',
            'first_seen_at': e.value.firstPurchase.millisecondsSinceEpoch,
            'last_seen_at': e.value.firstPurchase.millisecondsSinceEpoch,
            'latest_product_name': 'monthly',
          },
      ],
    });
  }

  FakeReply? handle(RequestOptions o) {
    final p = o.uri.path;
    if (p.endsWith('/audiences/actions/preview')) return _preview(o);
    if (p.endsWith('/projects/$id/customers')) {
      listCalls++;
      final after = int.tryParse(o.uri.queryParameters['after'] ?? '0') ?? 0;
      final items = [
        for (var i = after; i < (after + 2).clamp(0, customers); i++)
          {
            'id': 'c$i',
            'first_seen_at': DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
            'last_seen_at': (lastSeen[i] ?? DateTime.utc(2026, 1, 2)).millisecondsSinceEpoch,
          },
      ];
      final next = after + 2 < customers ? '/v2/projects/$id/customers?limit=100&after=${after + 2}' : null;
      return FakeReply(200, {'items': items, 'next_page': next});
    }
    final sub = RegExp(r'/customers/c(\d+)/subscriptions').firstMatch(p);
    if (sub != null) {
      customerCalls++;
      if (failAfterCustomerCalls >= 0 && customerCalls > failAfterCustomerCalls) return const FakeReply(503);
      final i = int.parse(sub.group(1)!);
      checked.add('c$i');
      if (brokenCustomers.contains(i)) return const FakeReply(404);
      return FakeReply(200, {
        'items':
            subscriptionsFor[i] ??
            [
              if (payers.contains(i))
                {
                  'id': 'sub-c$i',
                  'store': 'app_store',
                  'environment': 'production',
                  'ownership': 'purchased',
                  'product_id': 'prod-monthly',
                  'status': 'active',
                  'auto_renewal_status': 'will_renew',
                  'gives_access': true,
                  'starts_at': DateTime.utc(2026, 8, 1).add(Duration(hours: i)).millisecondsSinceEpoch,
                  'current_period_ends_at': (periodEnd[i] ?? DateTime.utc(2027, 8, 1)).millisecondsSinceEpoch,
                  'ends_at': DateTime.utc(2027, 8, 1).millisecondsSinceEpoch,
                  // Wie bei RevenueCat: Summe der Transaktionen nach Erstattungen.
                  'total_revenue_in_usd': {
                    'currency': 'USD',
                    'gross': refunded.contains(i) ? 0 : 9.99 * (renewedAt[i] == null ? 1 : 2),
                  },
                },
            ],
      });
    }
    final purchases = RegExp(r'/customers/c(\d+)/purchases').firstMatch(p);
    if (purchases != null) {
      final i = int.parse(purchases.group(1)!);
      return FakeReply(200, {
        'items': [
          if (oneTime.contains(i))
            {
              'id': 'purch-c$i',
              'product_id': 'prod1',
              'purchased_at': DateTime.utc(2026, 8, 3).add(Duration(hours: i)).millisecondsSinceEpoch,
              'revenue_in_usd': {'currency': 'USD', 'gross': 5.49},
              'status': 'owned',
              'environment': 'production',
              'store': 'play_store',
              'store_purchase_identifier': 'GPA.c$i',
              'ownership': 'purchased',
            },
        ],
      });
    }
    final ev = RegExp(r'/customers/c(\d+)/events').firstMatch(p);
    if (ev != null) return FakeReply(200, {'items': eventsFor[int.parse(ev.group(1)!)] ?? <Object>[]});
    final tx = RegExp(r'/subscriptions/sub-(c(\d+)[^/]*)/transactions').firstMatch(p);
    if (tx != null) {
      final i = int.parse(tx.group(2)!);
      return FakeReply(200, {
        'items': [
          {
            'id': 'tx-${tx.group(1)}',
            'product_store_identifier': 'premium_monthly',
            // Jüngere Kunden-Nummer = jüngerer Kauf.
            'purchased_at': DateTime.utc(2026, 8, 1).add(Duration(hours: i)).millisecondsSinceEpoch,
            'revenue_in_local_currency': {'currency': 'EUR', 'gross': 9.99},
          },
          if (renewedAt[i] case final at?)
            {
              'id': 'tx-${tx.group(1)}-r',
              'product_store_identifier': 'premium_monthly',
              'purchased_at': at.millisecondsSinceEpoch,
              'revenue_in_local_currency': {'currency': 'EUR', 'gross': 9.99},
            },
        ],
      });
    }
    return null;
  }
}
