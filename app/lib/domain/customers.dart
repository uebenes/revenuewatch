/// Kundensicht (customer-lifecycle-view D1, D3): Abos und Lebenszyklus-Events
/// eines Kunden parsen und daraus seinen Zustand ableiten.
///
/// - nur Production, nur app_store/play_store, ohne Family Sharing (wie der Index)
/// - nur die Felder aus D1; E-Mail, Subscriber-Attribute und sonstige
///   Event-Felder werden beim Parsen verworfen
/// - unbekannte Werte von `status` werden über `gives_access` eingeordnet,
///   nie als Fehler behandelt
library;

import 'transactions.dart';

/// Zustand eines Abos bzw. Kunden.
enum CustomerState { active, cancelled, billingIssue, paused, expired, oneTime }

String customerStateCode(CustomerState s) => s.name;

CustomerState customerStateFromCode(String code) =>
    CustomerState.values.firstWhere((s) => s.name == code, orElse: () => CustomerState.expired);

/// Grund eines Ablaufs.
enum ExpiryReason { voluntary, billingError, unknown }

ExpiryReason? expiryReasonFromCode(String? code) =>
    code == null ? null : ExpiryReason.values.firstWhere((r) => r.name == code, orElse: () => ExpiryReason.unknown);

/// Zuordnung eines `cancel_reason` bzw. `expiration_reason` (Spike 1.1).
ExpiryReason expiryReasonOf(String? raw) => switch ((raw ?? '').toUpperCase()) {
  'BILLING_ERROR' => ExpiryReason.billingError,
  'UNSUBSCRIBE' || 'PRICE_INCREASE' => ExpiryReason.voluntary,
  _ => ExpiryReason.unknown,
};

/// Lebenszyklus-Ereignisse, die gespeichert werden (D1).
enum LifecycleType { cancellation, uncancellation, expiration, billingIssue, productChange, paused }

String lifecycleTypeCode(LifecycleType t) => t.name;

LifecycleType? lifecycleTypeFromCode(String code) {
  for (final t in LifecycleType.values) {
    if (t.name == code) return t;
  }
  return null;
}

LifecycleType? lifecycleTypeFromEvent(Object? raw) =>
    switch ((raw ?? '').toString().toUpperCase().replaceFirst('PURCHASES_', '')) {
      'CANCELLATION' => LifecycleType.cancellation,
      'UNCANCELLATION' => LifecycleType.uncancellation,
      'EXPIRATION' => LifecycleType.expiration,
      'BILLING_ISSUE' => LifecycleType.billingIssue,
      'PRODUCT_CHANGE' => LifecycleType.productChange,
      'SUBSCRIPTION_PAUSED' => LifecycleType.paused,
      _ => null,
    };

/// Ein Production-Abo eines Kunden (nur die Felder aus D1).
class CustomerSubscription {
  const CustomerSubscription({
    required this.id,
    required this.productId,
    required this.store,
    required this.status,
    required this.startsAt,
    this.storeSubscriptionId,
    this.autoRenewalStatus,
    this.givesAccess,
    this.currentPeriodEndsAt,
    this.endsAt,
  });

  /// RevenueCat-Abo-ID (`sub…`).
  final String id;

  /// Store-Kennung des Abos (`store_subscription_identifier`), nur zur Zuordnung der Events.
  final String? storeSubscriptionId;

  /// Store-Produktkennung (aus den Transaktionen), sonst RevenueCat-Produkt-ID.
  final String productId;
  final String store;
  final String status;
  final String? autoRenewalStatus;
  final bool? givesAccess;
  final DateTime startsAt;
  final DateTime? currentPeriodEndsAt;
  final DateTime? endsAt;

  bool get trialing => status == 'trialing';

  /// Ende des Zeitraums: `ends_at`, sonst Ende der laufenden Periode.
  DateTime? get end => endsAt ?? currentPeriodEndsAt;

  CustomerSubscription withProduct(String product) => CustomerSubscription(
    id: id,
    storeSubscriptionId: storeSubscriptionId,
    productId: product,
    store: store,
    status: status,
    autoRenewalStatus: autoRenewalStatus,
    givesAccess: givesAccess,
    startsAt: startsAt,
    currentPeriodEndsAt: currentPeriodEndsAt,
    endsAt: endsAt,
  );
}

/// Ein Lebenszyklus-Ereignis (nur die Felder aus D1).
class LifecycleEvent {
  const LifecycleEvent({
    required this.type,
    required this.at,
    this.subscriptionId,
    this.productId,
    this.newProductId,
    this.cancelReason,
    this.expirationReason,
  });
  final LifecycleType type;
  final DateTime at;

  /// Zugeordnetes Abo (RevenueCat-ID) oder null.
  final String? subscriptionId;
  final String? productId;
  final String? newProductId;
  final String? cancelReason;
  final String? expirationReason;
}

/// Abgeleiteter Zustand eines einzelnen Abos.
class SubscriptionView {
  const SubscriptionView({
    required this.subscription,
    required this.state,
    required this.trial,
    required this.hasAccess,
    this.cancelledAt,
    this.cancelReason,
    this.expiryReason,
  });
  final CustomerSubscription subscription;
  final CustomerState state;
  final bool trial;

  /// Gewährt Zugang (Grace Period zählt als Zugang).
  final bool hasAccess;
  final DateTime? cancelledAt;
  final String? cancelReason;

  /// Nur bei abgelaufenen Abos.
  final ExpiryReason? expiryReason;

  /// Zahlungsproblem mit Zugang (Grace Period) statt ohne (Billing Retry).
  bool get billingWithAccess => state == CustomerState.billingIssue && hasAccess;
}

/// Abgeleiteter Kunde (D3).
class DerivedCustomer {
  const DerivedCustomer({
    required this.state,
    required this.trial,
    required this.billingWithAccess,
    required this.activeDays,
    required this.subscriptionCount,
    this.product,
    this.store,
    this.cancelledAt,
    this.cancelReason,
    this.expiryReason,
    this.firstStart,
    this.endsAt,
  });
  final CustomerState state;
  final bool trial;
  final bool billingWithAccess;

  /// Zusammengelegte aktive Zeit in ganzen Tagen.
  final int activeDays;
  final int subscriptionCount;

  /// Produkt und Store des bestimmenden Abos.
  final String? product;
  final String? store;
  final DateTime? cancelledAt;
  final String? cancelReason;
  final ExpiryReason? expiryReason;
  final DateTime? firstStart;

  /// Ablaufdatum (gekündigt, läuft noch), Ende (abgelaufen) bzw. Ende der laufenden Periode.
  final DateTime? endsAt;
}

const _knownActive = {'active', 'trialing'};
const _willNotRenew = {'will_not_renew', 'requires_price_increase_consent'};

/// Zustand eines Abos nach der Tabelle in proposal.md („erste passende Regel“).
/// Ein gekündigtes Abo, dessen Periode vor [now] endete, gilt als abgelaufen
/// (Zustand zwischen zwei Abrufen).
SubscriptionView subscriptionView(CustomerSubscription s, List<LifecycleEvent> events, DateTime now) {
  final own = events.where((e) => e.subscriptionId == s.id).toList()..sort((a, b) => a.at.compareTo(b.at));
  // Letzte Kündigung, die nicht durch ein späteres Aufheben zurückgenommen ist.
  LifecycleEvent? cancellation;
  for (final e in own) {
    if (e.type == LifecycleType.cancellation) cancellation = e;
    if (e.type == LifecycleType.uncancellation) cancellation = null;
  }
  ExpiryReason reason() {
    final exp = own.lastWhereOrNull((e) => e.type == LifecycleType.expiration);
    if (exp != null) return expiryReasonOf(exp.expirationReason);
    if (cancellation != null) return expiryReasonOf(cancellation.cancelReason);
    return ExpiryReason.unknown;
  }

  final renew = s.autoRenewalStatus;
  final CustomerState state;
  final bool access;
  switch (s.status) {
    case 'in_grace_period':
      state = CustomerState.billingIssue;
      access = true;
    case 'in_billing_retry':
      state = CustomerState.billingIssue;
      access = false;
    case 'paused':
      state = CustomerState.paused;
      access = false;
    case final st when _knownActive.contains(st):
      final ends = s.currentPeriodEndsAt ?? s.endsAt;
      if (_willNotRenew.contains(renew)) {
        final over = ends != null && !ends.isAfter(now);
        state = over ? CustomerState.expired : CustomerState.cancelled;
        access = !over;
      } else {
        state = CustomerState.active;
        access = true;
      }
    case 'expired':
      state = CustomerState.expired;
      access = false;
    default:
      access = s.givesAccess ?? false;
      state = access ? CustomerState.active : CustomerState.expired;
  }
  final expired = state == CustomerState.expired;
  // Eine Kündigung zählt nur, solange das Abo nicht wieder verlängert (aktiv) ist.
  final showCancel = state != CustomerState.active && cancellation != null;
  return SubscriptionView(
    subscription: s,
    state: state,
    trial: s.trialing && !expired,
    hasAccess: access,
    cancelledAt: showCancel ? cancellation.at : null,
    cancelReason: showCancel ? cancellation.cancelReason : null,
    expiryReason: expired ? reason() : null,
  );
}

/// Ableitung eines Kunden. null, wenn er weder Production-Abos noch Käufe hat
/// (er erscheint dann nicht in der Kundensicht).
DerivedCustomer? deriveCustomer({
  required List<CustomerSubscription> subscriptions,
  required List<LifecycleEvent> events,
  required bool hasPurchases,
  required DateTime now,
}) {
  if (subscriptions.isEmpty) {
    if (!hasPurchases) return null;
    return const DerivedCustomer(
      state: CustomerState.oneTime,
      trial: false,
      billingWithAccess: false,
      activeDays: 0,
      subscriptionCount: 0,
    );
  }
  final views = [for (final s in subscriptions) subscriptionView(s, events, now)];
  int byStart(SubscriptionView a, SubscriptionView b) => a.subscription.startsAt.compareTo(b.subscription.startsAt);
  DateTime endOf(SubscriptionView v) => v.subscription.end ?? v.subscription.startsAt;

  final withAccess = views.where((v) => v.hasAccess).toList()..sort(byStart);
  final SubscriptionView lead;
  if (withAccess.isNotEmpty) {
    lead = withAccess.last;
  } else {
    // Kein Abo mit Zugang: das zuletzt beendete (bzw. zuletzt endende) bestimmt.
    final rest = [...views]
      ..sort((a, b) {
        final c = endOf(a).compareTo(endOf(b));
        return c != 0 ? c : byStart(a, b);
      });
    lead = rest.last;
  }
  final starts = [for (final s in subscriptions) s.startsAt]..sort();
  return DerivedCustomer(
    state: lead.state,
    trial: lead.trial,
    billingWithAccess: lead.billingWithAccess,
    activeDays: activeDays(views, now),
    subscriptionCount: subscriptions.length,
    product: lead.subscription.productId,
    store: lead.subscription.store,
    cancelledAt: lead.cancelledAt,
    cancelReason: lead.cancelReason,
    expiryReason: lead.expiryReason,
    firstStart: starts.first,
    endsAt: lead.state == CustomerState.expired
        ? endOf(lead)
        : lead.subscription.currentPeriodEndsAt ?? lead.subscription.endsAt,
  );
}

/// Abstand, bis zu dem zwei Zeiträume als direkt aneinander anschließend gelten.
const adjacencyTolerance = Duration(days: 1);

/// Aktive Zeit in ganzen Tagen: Zeiträume aller Abos (Beginn bis Ende bzw.
/// heute) zusammengelegt, wo sie sich überschneiden oder direkt anschließen.
int activeDays(List<SubscriptionView> views, DateTime now) {
  final spans = <(DateTime, DateTime)>[];
  for (final v in views) {
    final s = v.subscription;
    var end = v.hasAccess || v.state == CustomerState.active ? now : (s.end ?? now);
    if (end.isAfter(now)) end = now;
    if (end.isBefore(s.startsAt)) continue;
    spans.add((s.startsAt, end));
  }
  if (spans.isEmpty) return 0;
  spans.sort((a, b) => a.$1.compareTo(b.$1));
  var total = Duration.zero;
  var (curStart, curEnd) = spans.first;
  for (final (start, end) in spans.skip(1)) {
    if (!start.isAfter(curEnd.add(adjacencyTolerance))) {
      if (end.isAfter(curEnd)) curEnd = end;
    } else {
      total += curEnd.difference(curStart);
      (curStart, curEnd) = (start, end);
    }
  }
  total += curEnd.difference(curStart);
  return total.inDays;
}

/// Klassen der Verteilung der aktiven Zeit (D6).
enum ActiveBucket { underOneMonth, oneToThree, threeToTwelve, overTwelve }

/// Grenzen in Tagen (ein Monat = 30 Tage, ein Jahr = 365 Tage).
ActiveBucket activeBucketOf(int days) {
  if (days < 30) return ActiveBucket.underOneMonth;
  if (days < 91) return ActiveBucket.oneToThree;
  if (days < 365) return ActiveBucket.threeToTwelve;
  return ActiveBucket.overTwelve;
}

/// Tagesgrenzen [min, max) einer Klasse; max null = offen.
(int, int?) activeBucketRange(ActiveBucket b) => switch (b) {
  ActiveBucket.underOneMonth => (0, 30),
  ActiveBucket.oneToThree => (30, 91),
  ActiveBucket.threeToTwelve => (91, 365),
  ActiveBucket.overTwelve => (365, null),
};

// ---- Parser (D1, D7) ----

bool _storeOk(Json x) {
  final store = (x['store'] ?? '').toString().toLowerCase();
  const family = {'family_shared', 'family_share'};
  return (x['environment'] ?? 'production').toString().toLowerCase() == 'production' &&
      (store == 'app_store' || store == 'play_store') &&
      !family.contains((x['ownership'] ?? '').toString().toLowerCase());
}

/// Parst ein Abo-Objekt (`/customers/{id}/subscriptions`). null für Sandbox,
/// andere Stores (z. B. promotional), Family Sharing oder fehlende Pflichtfelder.
/// [storeProduct]: Store-Produktkennung aus den Transaktionen des Abos.
CustomerSubscription? parseSubscription(Json s, {String? storeProduct}) {
  if (!_storeOk(s)) return null;
  final id = s['id'];
  final start = parseRcTime(s['starts_at']);
  if (id is! String || id.isEmpty || start == null) return null;
  final access = s['gives_access'];
  final sid = s['store_subscription_identifier'];
  return CustomerSubscription(
    id: id,
    storeSubscriptionId: sid == null ? null : '$sid',
    productId: (storeProduct != null && storeProduct.isNotEmpty ? storeProduct : (s['product_id'] ?? '')).toString(),
    store: s['store'].toString().toLowerCase(),
    status: (s['status'] ?? 'unknown').toString(),
    autoRenewalStatus: s['auto_renewal_status']?.toString(),
    givesAccess: access is bool ? access : null,
    startsAt: start,
    currentPeriodEndsAt: parseRcTime(s['current_period_ends_at']),
    endsAt: parseRcTime(s['ends_at']),
  );
}

/// Ordnet ein Ereignis einem Abo zu: erst über die Store-Kennung, sonst über
/// das Zeitfenster (Beginn − 5 min bis Ende + 2 Tage), bei mehreren das zuletzt begonnene.
String? assignSubscription(List<CustomerSubscription> subs, {String? originalTransactionId, required DateTime at}) {
  if (originalTransactionId != null && originalTransactionId.isNotEmpty) {
    final byId = subs.where((s) => s.storeSubscriptionId == originalTransactionId).toList();
    if (byId.length == 1) return byId.single.id;
  }
  CustomerSubscription? best;
  for (final s in subs) {
    final from = s.startsAt.subtract(const Duration(minutes: 5));
    final to = (s.end ?? at).add(const Duration(days: 2));
    if (at.isBefore(from) || at.isAfter(to)) continue;
    if (best == null || s.startsAt.isAfter(best.startsAt)) best = s;
  }
  return best?.id;
}

/// Parst ein Event (`/customers/{id}/events`). null, wenn es kein
/// Lebenszyklus-Ereignis aus Production ist. Übernimmt nur die Felder aus D1.
LifecycleEvent? parseLifecycleEvent(Json e, List<CustomerSubscription> subs) {
  final type = lifecycleTypeFromEvent(e['type']);
  if (type == null) return null;
  final body = (e['body'] as Map?)?.cast<String, Object?>() ?? const <String, Object?>{};
  final env = (body['environment'] ?? 'production').toString().toLowerCase();
  if (env != 'production' || body['is_family_share'] == true) return null;
  final at = parseRcTime(e['occurred_at'] ?? body['event_timestamp_ms']);
  if (at == null) return null;
  String? str(Object? v) => v == null || '$v'.isEmpty ? null : '$v';
  return LifecycleEvent(
    type: type,
    at: at,
    subscriptionId: assignSubscription(subs, originalTransactionId: str(body['original_transaction_id']), at: at),
    productId: str(body['product_id']),
    newProductId: str(body['new_product_id']),
    cancelReason: str(body['cancel_reason']),
    expirationReason: str(body['expiration_reason']),
  );
}

/// Letzte Nutzung der App durch einen Kunden (`/customers/{id}`). Übernommen
/// werden nur diese fünf Felder, als Rohwerte; jedes kann fehlen.
class CustomerUsage {
  const CustomerUsage({this.lastSeenAt, this.country, this.appVersion, this.platform, this.platformVersion});
  final DateTime? lastSeenAt;

  /// Zweistelliger Ländercode, nie genauer als das Land.
  final String? country;
  final String? appVersion;
  final String? platform;
  final String? platformVersion;

  /// Plattform mit Systemversion für die Anzeige, ohne Build-Nummer. Unter
  /// Android meldet das SDK das API-Level (`Build.VERSION.SDK_INT`).
  String? get platformLabel {
    final raw = platform;
    if (raw == null) return null;
    final android = raw.toLowerCase() == 'android';
    final name = android ? 'Android' : (raw.toLowerCase() == 'ios' ? 'iOS' : raw);
    final version = (platformVersion ?? '')
        .replaceFirst(RegExp(r'^\s*Version\s+', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*\(Build[^)]*\)\s*$', caseSensitive: false), '')
        .trim();
    if (version.isEmpty) return name;
    return android && RegExp(r'^\d+$').hasMatch(version) ? '$name (API $version)' : '$name $version';
  }
}

/// Parst das Kundenobjekt (`/customers/{id}`); alle übrigen Felder werden verworfen.
CustomerUsage parseCustomerUsage(Json c) {
  String? str(Object? v) {
    final s = v == null ? '' : '$v'.trim();
    return s.isEmpty ? null : s;
  }

  return CustomerUsage(
    lastSeenAt: parseRcTime(c['last_seen_at']),
    country: str(c['last_seen_country'])?.toUpperCase(),
    appVersion: str(c['last_seen_app_version']),
    platform: str(c['last_seen_platform']),
    platformVersion: str(c['last_seen_platform_version']),
  );
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}

/// Link zur Kundenseite im RevenueCat-Dashboard (D5). Die einzige Stelle, an
/// der die `app_user_id` das Gerät verlassen kann – und nur, wenn der Nutzer
/// den Link selbst öffnet.
Uri customerDashboardUrl(String projectId, String appUserId) => Uri.parse(
  'https://app.revenuecat.com/customers/${Uri.encodeComponent(projectId)}/${Uri.encodeComponent(appUserId)}',
);
