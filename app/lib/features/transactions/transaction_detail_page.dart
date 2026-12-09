/// Transaktionsdetails: Kennungen, Zeiten, Originalkomponenten, getrennt
/// davon das Netto-Modell, Abo-Zustand und Indexstand. Keine E-Mail, keine
/// Subscriber-Attribute, keine Aktionen beim Anbieter.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../../domain/net_model.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/common_widgets.dart';
import '../common/labels.dart';
import '../settings/connection_pages.dart';
import 'transactions_screen.dart';

final _txDetailProvider = FutureProvider.autoDispose.family<TxRow?, String>((ref, id) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo?.detail(id);
});

class TransactionDetailPage extends ConsumerWidget {
  const TransactionDetailPage({super.key, required this.publicId});
  final String publicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tx = ref.watch(_txDetailProvider(publicId));
    return Scaffold(
      appBar: RwAppBar(title: l.txDetailTitle),
      body: tx.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.txNotFound)),
        data: (row) => row == null ? Center(child: Text(l.txNotFound)) : _Detail(row: row),
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.row});
  final TxRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final net = ref.watch(netModelProvider);
    final t = Theme.of(context).textTheme;
    String money(double? v, String? c) => v == null || c == null ? l.unknownValue : f.currency(v, c);
    String time(DateTime? d) => d == null ? '–' : f.dateTime(d);
    String flag(Object? v) => v == true
        ? l.yes
        : v == false
        ? l.no
        : l.unknownValue;

    Widget section(String title, List<(String, String)> rows, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: t.titleSmall?.copyWith(color: Palette.mint)),
            ),
            const SizedBox(height: 8),
            for (final (k, v) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(k, style: t.bodyMedium?.copyWith(color: Palette.muted)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: SelectableText(v, style: t.bodyMedium, textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
            ?trailing,
          ],
        ),
      ),
    );

    final sub = row.subscription;
    final oneTime = isOneTimePurchase(row);
    final netValue = row.amountReport == null ? null : net.apply(row.amountReport);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Icon(storeIcon(row.store)),
            const SizedBox(width: 8),
            Expanded(child: Text(row.product, style: t.titleMedium)),
            EventBadge(row.type),
          ],
        ),
        const SizedBox(height: 16),
        section(l.txIdentifiers, [
          (l.txId, row.transactionId),
          (l.txCustomer, row.customerRef),
          (l.txProduct, row.product),
          if (!oneTime) (l.txSubscription, row.subscriptionId.isEmpty ? '–' : row.subscriptionId),
          (l.txStore, storeLabel(l, row.store)),
          (l.txCountry, row.country ?? '–'),
        ]),
        section(l.txDetailTitle, [
          (l.txPurchasedAt, time(row.purchasedAt)),
          if (!oneTime) (l.txExpiresAt, time(row.effectiveExpirationAt ?? row.expirationAt)),
          (l.txType, txTypeLabel(l, row.type)),
          (l.txPaymentStatus, txStatusLabel(l, row.status)),
          (l.txAmount, money(row.amount, row.currency)),
          if (row.amountReport != null) (l.txReportAmount, money(row.amountReport, row.reportCurrency)),
        ]),
        section(l.txComponents, [
          (l.txGross, money(row.gross, row.currency)),
          (l.txTax, money(row.tax, row.currency)),
          (l.txCommission, money(row.commission, row.currency)),
          (l.txProceeds, money(row.proceeds, row.currency)),
        ]),
        section(
          l.txNetModel,
          [(l.txNetModel, netValue == null ? l.txNetModelUnavailable : money(netValue, row.reportCurrency))],
          trailing: StatusLine(
            icon: Icons.calculate_outlined,
            text:
                '${l.netModel(vat: compactPercent(net.vatPercent), fee: compactPercent(net.storeFeePercent))}. '
                '${l.netModelDisclaimer}',
          ),
        ),
        // Einmalkäufe haben keinen Abo-Zustand.
        if (!oneTime)
          section(l.txSubscriptionState, [
          (l.txSubStatus, '${sub['status'] ?? l.unknownValue}'),
          (l.txAutoRenew, '${sub['auto_renewal_status'] ?? l.unknownValue}'),
          (l.txAccess, flag(sub['gives_access'])),
        ]),
        Text(l.txIndexAsOf(f.dateTime(row.updatedAt)), style: t.bodySmall?.copyWith(color: Palette.muted)),
      ],
    );
  }
}
