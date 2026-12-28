/// Audience-Preview von RevenueCat (audience-based-payer-sync, D1/D7).
///
/// `POST /projects/{id}/audiences/actions/preview` liefert für Bedingungen
/// (`rules.groups[].conditions[]`, innerhalb einer Gruppe UND-verknüpft) die
/// Gesamtzahl der Treffer und höchstens 50 Kunden. Aus der Antwort werden nur
/// die Felder übernommen, die die Vervollständigung braucht (D7): `email` und
/// alle weiteren Felder werden beim Parsen verworfen.
library;

import 'dart:convert';

import '../../core/errors.dart';
import 'rc_client.dart';

/// Eine Bedingung der Audience-Regeln. [value] ist immer ein String
/// (bei `between` ein JSON-String `{"from":"YYYY-MM-DD","to":"YYYY-MM-DD"}`).
class AudienceCondition {
  const AudienceCondition(this.field, this.operator, this.value);

  /// `firstPurchaseAt` zwischen zwei Tagen (beide inklusiv, UTC-Datum).
  factory AudienceCondition.firstPurchaseBetween(DateTime from, DateTime to) => AudienceCondition(
    'firstPurchaseAt',
    'between',
    jsonEncode({'from': audienceDay(from), 'to': audienceDay(to)}),
  );

  final String field;
  final String operator;
  final String value;

  Map<String, String> toJson() => {'field': field, 'operator': operator, 'value': value};

  static AudienceCondition fromJson(Map<String, Object?> j) =>
      AudienceCondition(j['field']! as String, j['operator']! as String, j['value']! as String);

  @override
  bool operator ==(Object other) =>
      other is AudienceCondition && other.field == field && other.operator == operator && other.value == value;

  @override
  int get hashCode => Object.hash(field, operator, value);
}

/// Datum im Format, das `between` erwartet (`YYYY-MM-DD`, UTC).
String audienceDay(DateTime d) {
  final u = d.toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-${two(u.day)}';
}

/// Ein Kunde aus `customer_sample`, auf die erlaubten Felder reduziert.
class AudienceMember {
  const AudienceMember({
    required this.appUserId,
    this.status,
    this.totalSpent,
    this.currency,
    this.firstSeenAt,
    this.lastSeenAt,
  });

  final String appUserId;
  final String? status;
  final double? totalSpent;
  final String? currency;

  /// ms seit Epoche.
  final int? firstSeenAt;
  final int? lastSeenAt;
}

class AudiencePreview {
  const AudiencePreview({required this.totalCustomers, required this.isApproximate, required this.members});

  final int totalCustomers;
  final bool isApproximate;
  final List<AudienceMember> members;

  /// Das Sample enthält alle Treffer (Fenster muss nicht geteilt werden).
  bool get complete => !isApproximate && totalCustomers <= members.length;
}

num? _num(Object? v) => v is num ? v : null;

/// Parst eine Preview-Antwort. Fehlen `stats.total_customers` oder
/// `customer_sample`, ist die Antwort unbrauchbar ([ErrorKind.invalidResponse]).
AudiencePreview parseAudiencePreview(Map<String, Object?> json) {
  SourceException bad() => const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);
  final stats = json['stats'];
  final sample = json['customer_sample'];
  if (stats is! Map || sample is! List) throw bad();
  final total = stats['total_customers'];
  if (total is! num) throw bad();
  final members = <AudienceMember>[];
  for (final raw in sample) {
    if (raw is! Map) throw bad();
    final id = raw['app_user_id'];
    if (id is! String || id.isEmpty) throw bad();
    members.add(
      AudienceMember(
        appUserId: id,
        status: raw['status'] is String ? raw['status']! as String : null,
        totalSpent: _num(raw['total_spent'])?.toDouble(),
        currency: raw['currency'] is String ? raw['currency']! as String : null,
        firstSeenAt: _num(raw['first_seen_at'])?.toInt(),
        lastSeenAt: _num(raw['last_seen_at'])?.toInt(),
      ),
    );
  }
  return AudiencePreview(
    totalCustomers: total.toInt(),
    isApproximate: stats['is_approximate'] == true,
    members: members,
  );
}

/// Ergebnis „nicht verfügbar“ für einen Fehler der Audience-Abfrage (D5):
/// `forbidden` (403), `missing` (404), `invalid` (andere 4xx außer 401/429
/// oder unbrauchbare Antwort). null: Fehler mit der üblichen Bedeutung
/// (401, 429, 5xx, Netzwerk).
String? audienceUnavailableResult(SourceException e) {
  final status = e.status;
  if (e.kind == ErrorKind.forbidden) return 'forbidden';
  if (status == 404) return 'missing';
  if (e.kind == ErrorKind.invalidResponse && status != 401 && status != 429) return 'invalid';
  return null;
}

extension AudienceQueries on RevenueCatClient {
  /// Lesende Prüfung, ob die Audience-Abfrage verwendbar ist: `available`
  /// oder ein Ergebnis von [audienceUnavailableResult]. Wirft bei 401, 429,
  /// 5xx und Netzwerkfehlern.
  Future<String> probeAudience(DateTime today) async {
    try {
      await audiencePreview([AudienceCondition.firstPurchaseBetween(today, today)]);
      return 'available';
    } on SourceException catch (e) {
      final result = audienceUnavailableResult(e);
      if (result == null) rethrow;
      return result;
    }
  }

  /// Preview für eine Gruppe UND-verknüpfter Bedingungen.
  Future<AudiencePreview> audiencePreview(List<AudienceCondition> conditions) async {
    final json = await post(projectPath('/audiences/actions/preview'), {
      'rules': {
        'groups': [
          {'conditions': [for (final c in conditions) c.toJson()]},
        ],
      },
    });
    return parseAudiencePreview(json);
  }
}

// ---- Fenster für die Aufzählung der Zahler (D1/D2) ----

/// Stores für die Teilung eines Tagesfensters (D2); alle übrigen fallen in
/// das Restfenster `latestStore isNotAnyOf …`.
const audienceSplitStores = ['app_store', 'play_store', 'amazon', 'stripe', 'rc_billing', 'paddle', 'promotional'];

/// ISO-3166-1-Alpha-2-Codes für die Teilung nach `latestStoreCountry` (D2).
/// Nicht enthaltene oder leere Länder fallen in das Restfenster.
const audienceSplitCountries = [
  'AD', 'AE', 'AF', 'AG', 'AI', 'AL', 'AM', 'AO', 'AQ', 'AR', 'AS', 'AT', 'AU', 'AW', 'AX', 'AZ', //
  'BA', 'BB', 'BD', 'BE', 'BF', 'BG', 'BH', 'BI', 'BJ', 'BL', 'BM', 'BN', 'BO', 'BQ', 'BR', 'BS', //
  'BT', 'BV', 'BW', 'BY', 'BZ', 'CA', 'CC', 'CD', 'CF', 'CG', 'CH', 'CI', 'CK', 'CL', 'CM', 'CN', //
  'CO', 'CR', 'CU', 'CV', 'CW', 'CX', 'CY', 'CZ', 'DE', 'DJ', 'DK', 'DM', 'DO', 'DZ', 'EC', 'EE', //
  'EG', 'EH', 'ER', 'ES', 'ET', 'FI', 'FJ', 'FK', 'FM', 'FO', 'FR', 'GA', 'GB', 'GD', 'GE', 'GF', //
  'GG', 'GH', 'GI', 'GL', 'GM', 'GN', 'GP', 'GQ', 'GR', 'GS', 'GT', 'GU', 'GW', 'GY', 'HK', 'HM', //
  'HN', 'HR', 'HT', 'HU', 'ID', 'IE', 'IL', 'IM', 'IN', 'IO', 'IQ', 'IR', 'IS', 'IT', 'JE', 'JM', //
  'JO', 'JP', 'KE', 'KG', 'KH', 'KI', 'KM', 'KN', 'KP', 'KR', 'KW', 'KY', 'KZ', 'LA', 'LB', 'LC', //
  'LI', 'LK', 'LR', 'LS', 'LT', 'LU', 'LV', 'LY', 'MA', 'MC', 'MD', 'ME', 'MF', 'MG', 'MH', 'MK', //
  'ML', 'MM', 'MN', 'MO', 'MP', 'MQ', 'MR', 'MS', 'MT', 'MU', 'MV', 'MW', 'MX', 'MY', 'MZ', 'NA', //
  'NC', 'NE', 'NF', 'NG', 'NI', 'NL', 'NO', 'NP', 'NR', 'NU', 'NZ', 'OM', 'PA', 'PE', 'PF', 'PG', //
  'PH', 'PK', 'PL', 'PM', 'PN', 'PR', 'PS', 'PT', 'PW', 'PY', 'QA', 'RE', 'RO', 'RS', 'RU', 'RW', //
  'SA', 'SB', 'SC', 'SD', 'SE', 'SG', 'SH', 'SI', 'SJ', 'SK', 'SL', 'SM', 'SN', 'SO', 'SR', 'SS', //
  'ST', 'SV', 'SX', 'SY', 'SZ', 'TC', 'TD', 'TF', 'TG', 'TH', 'TJ', 'TK', 'TL', 'TM', 'TN', 'TO', //
  'TR', 'TT', 'TV', 'TW', 'TZ', 'UA', 'UG', 'UM', 'US', 'UY', 'UZ', 'VA', 'VC', 'VE', 'VG', 'VI', //
  'VN', 'VU', 'WF', 'WS', 'XK', 'YE', 'YT', 'ZA', 'ZM', 'ZW',
];

/// Zeitfelder der Audience-Bedingungen. Der letzte Kauf schließt
/// Verlängerungen ein; `mostRecentRenewalAt` ist deshalb nicht nötig
/// (docs/VERIFICATION.md, revenuecat-fast-load-net-arr 3.1).
const audienceFirstPurchase = 'firstPurchaseAt';
const audienceLastPurchase = 'mostRecentPurchaseAt';

/// Ein Fenster der Aufzählung: [field] (Erstkauf oder letzter Kauf) zwischen
/// [from] und [to] (beide inklusiv, `YYYY-MM-DD`), bei Tagesfenstern optional eingeschränkt auf
/// einen Store bzw. eine Ländergruppe (D2). Die Teilfenster eines Fensters
/// schließen sich gegenseitig aus und decken es zusammen ab.
class AudienceWindow {
  const AudienceWindow(
    this.from,
    this.to, {
    this.field = audienceFirstPurchase,
    this.store,
    this.storeRest = false,
    this.countries,
    this.countryRest = false,
  });

  /// Kunden, deren letzter Kauf (auch eine Verlängerung) am UTC-Tag von [day] liegt.
  AudienceWindow.lastPurchaseOn(DateTime day) : this(audienceDay(day), audienceDay(day), field: audienceLastPurchase);

  final String from;
  final String to;
  final String field;

  /// `latestStore is <store>`.
  final String? store;

  /// `latestStore isNotAnyOf <audienceSplitStores>`.
  final bool storeRest;

  /// `latestStoreCountry isAnyOf <countries>`.
  final List<String>? countries;

  /// `latestStoreCountry isNotAnyOf <audienceSplitCountries>`.
  final bool countryRest;

  List<AudienceCondition> get conditions => [
    AudienceCondition(field, 'between', jsonEncode({'from': from, 'to': to})),
    if (store != null) AudienceCondition('latestStore', 'is', store!),
    if (storeRest) AudienceCondition('latestStore', 'isNotAnyOf', audienceSplitStores.join(',')),
    if (countries != null) AudienceCondition('latestStoreCountry', 'isAnyOf', countries!.join(',')),
    if (countryRest) AudienceCondition('latestStoreCountry', 'isNotAnyOf', audienceSplitCountries.join(',')),
  ];

  AudienceWindow _with({String? from, String? to, String? store, bool? storeRest, List<String>? countries, bool? countryRest}) =>
      AudienceWindow(
        from ?? this.from,
        to ?? this.to,
        field: field,
        store: store ?? this.store,
        storeRest: storeRest ?? this.storeRest,
        countries: countries ?? this.countries,
        countryRest: countryRest ?? this.countryRest,
      );

  /// Teilfenster, ältere zuerst; null, wenn das Fenster nicht weiter teilbar ist.
  List<AudienceWindow>? split() {
    if (from != to) {
      final a = DateTime.parse('${from}T00:00:00Z');
      final b = DateTime.parse('${to}T00:00:00Z');
      final mid = a.add(Duration(days: b.difference(a).inDays ~/ 2));
      return [_with(to: audienceDay(mid)), _with(from: audienceDay(mid.add(const Duration(days: 1))))];
    }
    if (store == null && !storeRest) {
      return [for (final s in audienceSplitStores) _with(store: s), _with(storeRest: true)];
    }
    if (countries == null && !countryRest) {
      const all = audienceSplitCountries;
      return [
        _with(countries: all.sublist(0, all.length ~/ 2)),
        _with(countries: all.sublist(all.length ~/ 2)),
        _with(countryRest: true),
      ];
    }
    final c = countries;
    if (c != null && c.length > 1) {
      return [_with(countries: c.sublist(0, c.length ~/ 2)), _with(countries: c.sublist(c.length ~/ 2))];
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'from': from,
    'to': to,
    if (field != audienceFirstPurchase) 'field': field,
    if (store != null) 'store': store,
    if (storeRest) 'store_rest': true,
    if (countries != null) 'countries': countries,
    if (countryRest) 'country_rest': true,
  };

  static AudienceWindow fromJson(Map<String, Object?> j) => AudienceWindow(
    j['from']! as String,
    j['to']! as String,
    field: (j['field'] as String?) ?? audienceFirstPurchase,
    store: j['store'] as String?,
    storeRest: j['store_rest'] == true,
    countries: (j['countries'] as List?)?.cast<String>(),
    countryRest: j['country_rest'] == true,
  );

  @override
  String toString() => jsonEncode(toJson());
}
