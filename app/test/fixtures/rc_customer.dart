/// Abo-Objekte und Events von `/customers/{id}/subscriptions` bzw. `/events`
/// nach der Live-Prüfung vom 22.12.2026 (customer-lifecycle-view, Spike 1.1).
/// Struktur echt, Werte synthetisch. E-Mail und Subscriber-Attribute dienen
/// Tests der Datenminimierung (D7).
library;

const fixtureCustomerEmail = 'kunde.mit.adresse@example.com';

int ms(DateTime d) => d.millisecondsSinceEpoch;

Map<String, Object?> rcSubscription(
  String id, {
  String status = 'active',
  String renew = 'will_renew',
  bool? access = true,
  required DateTime start,
  DateTime? periodEnd,
  DateTime? ends,
  String store = 'app_store',
  String environment = 'production',
  String ownership = 'purchased',
  String product = 'prod955322e051',
  String? storeId,
}) => {
  'object': 'subscription',
  'id': id,
  'customer_id': 'kunde-fixture',
  'original_customer_id': 'kunde-fixture',
  'product_id': product,
  'store': store,
  'store_subscription_identifier': storeId ?? 'store-$id',
  'environment': environment,
  'ownership': ownership,
  'status': status,
  'auto_renewal_status': renew,
  'gives_access': access,
  'starts_at': ms(start),
  'current_period_starts_at': ms(start),
  'current_period_ends_at': periodEnd == null ? null : ms(periodEnd),
  'ends_at': ends == null ? (periodEnd == null ? null : ms(periodEnd)) : ms(ends),
  'country': 'DE',
  'management_url': 'https://apps.apple.com/account/subscriptions',
  'pending_payment': false,
  'presented_offering_id': 'default',
  'total_revenue_in_usd': {'currency': 'USD', 'gross': 9.99},
  'entitlements': {'object': 'list', 'items': <Object?>[]},
};

Map<String, Object?> rcEvent(
  String type, {
  required DateTime at,
  String? originalTransactionId,
  String product = 'premium_monthly',
  String? newProduct,
  String? cancelReason,
  String? expirationReason,
  String environment = 'PRODUCTION',
}) => {
  'object': 'event',
  'id': 'ev-$type-${ms(at)}',
  'app_id': 'app-fixture',
  'type': 'PURCHASES_$type',
  'occurred_at': ms(at),
  'created_at': ms(at),
  'body': {
    'app_user_id': 'kunde-fixture',
    'original_app_user_id': 'kunde-fixture',
    'aliases': ['kunde-fixture', r'$RCAnonymousID:fixture'],
    'subscriber_attributes': {
      r'$email': {'value': fixtureCustomerEmail, 'updated_at_ms': ms(at)},
      'lieblingsfarbe': {'value': 'grün', 'updated_at_ms': ms(at)},
    },
    'environment': environment,
    'store': 'APP_STORE',
    'product_id': product,
    'new_product_id': newProduct,
    'cancel_reason': cancelReason,
    'expiration_reason': expirationReason,
    'original_transaction_id': originalTransactionId,
    'transaction_id': 'tx-${ms(at)}',
    'event_timestamp_ms': ms(at),
    'purchased_at_ms': ms(at),
    'expiration_at_ms': ms(at),
    'country_code': 'DE',
    'currency': 'EUR',
    'price': 9.99,
    'price_in_purchased_currency': 9.99,
    'period_type': 'NORMAL',
    'metadata': {'intern': 'x'},
  },
};

/// Kundenobjekt von `/customers/{id}` nach der Live-Prüfung vom 01.01.2027,
/// angereichert um Felder, die die App verwerfen muss.
Map<String, Object?> rcCustomer({
  DateTime? lastSeen,
  String? country = 'DE',
  String? appVersion = '2.2.8',
  String? platform = 'iOS',
  String? platformVersion = 'Version 27.2.1 (Build 24B156)',
}) => {
  'object': 'customer',
  'id': 'kunde-fixture',
  'project_id': 'proj1234ab',
  'first_seen_at': ms(DateTime.utc(2026, 10, 12)),
  'last_seen_at': lastSeen == null ? null : ms(lastSeen),
  'last_seen_country': country,
  'last_seen_app_version': appVersion,
  'last_seen_platform': platform,
  'last_seen_platform_version': platformVersion,
  'active_entitlements': {'object': 'list', 'items': <Object?>[]},
  'experiment': {'object': 'experiment_enrollment', 'id': 'exp-fixture', 'variant': 'b'},
  'attributes': {
    'object': 'list',
    'items': [
      {'object': 'customer.attribute', 'name': r'$email', 'value': fixtureCustomerEmail},
    ],
  },
};
