/// Hilfen für Tests der Kundensicht: Indexzeilen und Kundeneinträge.
library;

import 'package:revenuewatch/data/customers_dao.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/customers.dart';
import 'package:revenuewatch/domain/transactions.dart';

TxRow customerTx(
  String appUserId,
  String id, {
  required DateTime at,
  double? amount = 9.99,
  String currency = 'EUR',
  TxStatus status = TxStatus.paid,
  TxType type = TxType.renewal,
  String subscriptionId = 'sub_1',
  String product = 'premium_monthly',
  String store = 'app_store',
  String reportCurrency = 'EUR',
  String? country = 'DE',
}) => TxRow(
  publicId: publicTxId(store, id),
  transactionId: id,
  customerRef: customerRef(appUserId),
  product: product,
  purchasedAt: at,
  store: store,
  type: type,
  country: country,
  amount: amount,
  currency: currency,
  amountReport: currency == reportCurrency ? amount : null,
  reportCurrency: reportCurrency,
  status: status,
  subscriptionId: subscriptionId,
  expirationAt: at.add(const Duration(days: 30)),
  effectiveExpirationAt: null,
  gross: amount,
  tax: null,
  commission: null,
  proceeds: null,
  subscription: {'status': 'active'},
  event: null,
  updatedAt: at,
);

CustomerSubscription customerSub(
  String id, {
  String status = 'active',
  String? renew = 'will_renew',
  bool? access = true,
  required DateTime start,
  DateTime? periodEnd,
  String product = 'premium_monthly',
  String store = 'app_store',
}) => CustomerSubscription(
  id: id,
  storeSubscriptionId: 'store-$id',
  productId: product,
  store: store,
  status: status,
  autoRenewalStatus: renew,
  givesAccess: access,
  startsAt: start,
  currentPeriodEndsAt: periodEnd,
  endsAt: periodEnd,
);

/// Schreibt Transaktionen und den abgeleiteten Kunden.
Future<void> putCustomer(
  CustomersDao dao,
  TxDao tx,
  String appUserId, {
  required List<CustomerSubscription> subs,
  List<LifecycleEvent> events = const [],
  List<TxRow> rows = const [],
  required DateTime now,
}) async {
  if (rows.isNotEmpty) await tx.upsertAll(rows);
  await dao.replaceCustomer(
    appUserId,
    subscriptions: subs,
    events: events,
    derived: deriveCustomer(subscriptions: subs, events: events, hasPurchases: rows.isNotEmpty, now: now),
    now: now,
  );
}
