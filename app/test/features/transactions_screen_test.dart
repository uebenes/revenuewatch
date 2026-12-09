import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/transactions/transactions_screen.dart';

import '../helpers/fake_http.dart';

TxRow txRow(
  String id,
  String date, {
  double? amount = 9.99,
  String currency = 'EUR',
  String? country = 'DE',
  String store = 'app_store',
  TxType type = TxType.renewal,
  TxStatus status = TxStatus.paid,
  Map<String, Object?> subscription = const {
    'status': 'active',
    'auto_renewal_status': 'will_renew',
    'gives_access': true,
  },
}) {
  final t = DateTime.parse('${date}T10:00:00Z');
  return TxRow(
    publicId: publicTxId(store, id),
    transactionId: id,
    customerRef: 'cust_ref_1',
    product: 'premium_monthly',
    purchasedAt: t,
    store: store,
    type: type,
    country: country,
    amount: amount,
    currency: currency,
    amountReport: currency == 'EUR' ? amount : null,
    reportCurrency: 'EUR',
    status: status,
    subscriptionId: 'sub_1',
    expirationAt: t.add(const Duration(days: 30)),
    effectiveExpirationAt: null,
    gross: amount,
    tax: 1.6,
    commission: 1.5,
    proceeds: 6.89,
    subscription: subscription,
    event: null,
    updatedAt: t,
  );
}

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 8, 15, 12);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pumpAndSettle();
  }

  Future<void> pump(WidgetTester t, List<TxRow> rows) async {
    await t.runAsync(() async {
      await TxDao(db, 'proj').upsertAll(rows);
    });
    await t.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(
              area: AppArea.transactions,
              rc: RcConnection(projectId: 'proj', projectName: 'P', maskedKey: 'sk_…1'),
              // Historisch: Index lesbar, kein automatischer Sync.
              rcStatus: SourceStatus.historical,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
  }

  testWidgets('Tagesgruppen (neueste zuerst, heute eingeschlossen), Zeilen, Abdeckung', (t) async {
    await pump(t, [
      txRow('a', '2026-08-15'),
      txRow('b', '2026-08-14', type: TxType.initialPurchase, store: 'play_store', country: 'US'),
      txRow('c', '2026-08-14', type: TxType.unknown, store: 'stripe', status: TxStatus.refunded),
      txRow('d', '2026-08-13', currency: 'USD', country: 'US'),
    ]);
    final headers = find.textContaining(RegExp(r'^Aug 1[345], 2026$'));
    expect(t.widgetList<Text>(headers).map((w) => w.data), ['Aug 15, 2026', 'Aug 14, 2026', 'Aug 13, 2026']);
    expect(find.text('2 payments · €19.98'), findsOneWidget);
    expect(find.text('1 payment · \$9.99'), findsOneWidget); // nur USD: keine 0,00 €
    expect(find.text('4 payments in total · €29.97 + \$9.99'), findsOneWidget);
    // Ereignis mit Textlabel, unbekannt grau, Store neutral.
    expect(find.text('First purchase'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    expect(find.textContaining('stripe · DE · Refunded'), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    expect(find.byIcon(Icons.android), findsOneWidget);
    expect(find.text('History not fully checked yet – completing in the background'), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-progress')), findsNothing); // historisch: kein Sync
  });

  testWidgets('Filter Land: Summen über alle gefilterten Zeilen, nicht nur geladene', (t) async {
    await pump(t, [
      for (var i = 0; i < 60; i++) txRow('de$i', '2026-08-${(1 + i % 14).toString().padLeft(2, '0')}'),
      txRow('us1', '2026-08-10', country: 'US'),
    ]);
    expect(find.text('61 payments in total · €609.39'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('tx-country')));
    await t.pumpAndSettle();
    await t.tap(find.text('DE').last);
    await settle(t);
    expect(find.text('60 payments in total · €599.40'), findsOneWidget);
    // Liste lädt seitenweise (50), die Summen gelten trotzdem für alle 60.
    final more = find.byKey(const ValueKey('tx-more'));
    await t.scrollUntilVisible(more, 600, scrollable: find.byType(Scrollable).first);
    await t.tap(more);
    await settle(t);
    await t.scrollUntilVisible(find.text('Aug 1, 2026'), 600, scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('tx-more')), findsNothing);
  });

  testWidgets('Suche nach Transaktions-ID', (t) async {
    await pump(t, [txRow('alpha1', '2026-08-14'), txRow('beta2', '2026-08-14')]);
    await t.enterText(find.byKey(const ValueKey('tx-search')), 'beta2');
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(find.text('1 payment in total · €9.99'), findsOneWidget);
  });

  testWidgets('Details: Originalkomponenten, Netto-Modell getrennt, keine Aktionen', (t) async {
    await pump(t, [txRow('a', '2026-08-15')]);
    await t.tap(find.byKey(ValueKey('tx-${publicTxId('app_store', 'a')}')));
    await settle(t);
    expect(find.text('Provider amounts (original currency)'), findsOneWidget);
    for (final v in ['€9.99', '€1.60', '€1.50', '€6.89']) {
      expect(find.text(v), findsWidgets, reason: v);
    }
    // Netto-Modell: 9,99 / 1,19 × 0,85 = 7,14
    expect(find.text('€7.14'), findsOneWidget);
    expect(find.text('a'), findsOneWidget); // Transaktions-ID
    expect(find.text('cust_ref_1'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('Details eines Einmalkaufs: kein Abo-Zustand, keine Abo-ID, kein Ablauf', (t) async {
    await pump(t, [
      txRow(
        'GPA.1',
        '2026-08-15',
        store: 'play_store',
        type: TxType.nonRenewing,
        subscription: const {'kind': oneTimePurchaseKind, 'status': 'owned'},
      ),
    ]);
    await t.tap(find.byKey(ValueKey('tx-${publicTxId('play_store', 'GPA.1')}')));
    await settle(t);
    expect(find.text('One-time purchase'), findsWidgets);
    expect(find.text('Subscription (current snapshot)'), findsNothing);
    expect(find.text('Subscription ID'), findsNothing);
    expect(find.text('Expires'), findsNothing);
    expect(find.text('Provider amounts (original currency)'), findsOneWidget);
  });

  test('Listenzeiträume schließen heute ein', () {
    expect(txPeriodRange(TxPeriod.today, now).start, DateTime.utc(2026, 8, 15));
    expect(txPeriodRange(TxPeriod.days7, now).start, DateTime.utc(2026, 8, 9));
    expect(txPeriodRange(TxPeriod.currentMonth, now).end, DateTime.utc(2026, 8, 15));
  });
}
