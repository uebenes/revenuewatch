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
import '../customers/customer_detail_page.dart';
import '../settings/connection_pages.dart';
import 'transactions_screen.dart';
import '../common/glass.dart';
import '../common/header.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../common/dock_padding.dart';

/// app_user_id zum Kunden der Transaktion, wenn er im Kundenbestand ist.
final _txCustomerProvider = FutureProvider.autoDispose.family<String?, (String, String)>((ref, key) async {
  final repo = ref.watch(customersRepositoryProvider);
  return repo?.appUserIdForRef(key.$1, key.$2);
});

final _txDetailProvider = FutureProvider.autoDispose.family<TxRow?, (String, String)>((ref, key) async {
  final repo = ref.watch(transactionsRepositoryProvider);
  return repo?.detail(key.$2, project: key.$1.isEmpty ? null : key.$1);
});

class TransactionDetailPage extends ConsumerWidget {
  const TransactionDetailPage({super.key, required this.publicId, this.project = ''});
  final String publicId;

  /// RevenueCat-Projekt der Transaktion (ID).
  final String project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tx = ref.watch(_txDetailProvider((project, publicId)));
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DetailHeader(title: l.txDetailTitle),
            ),
            Expanded(
              child: tx.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => Center(child: Text(l.txNotFound)),
                data: (row) => row == null ? Center(child: Text(l.txNotFound)) : _Detail(row: row),
              ),
            ),
          ],
        ),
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
    final rw = context.rw;
    String money(double? v, String? c) => v == null || c == null ? l.unknownValue : f.currency(v, c);
    String time(DateTime? d) => d == null ? '–' : f.dateTime(d);
    String flag(Object? v) => v == true
        ? l.yes
        : v == false
        ? l.no
        : l.unknownValue;

    Widget section(String title, List<(String, String)> rows, {Widget? trailing}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(title, uppercase: false),
        GlassList(
          children: [
            for (final (k, v) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(k, style: TextStyle(fontSize: 14, color: rw.text2)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: SelectableText(
                        v,
                        style: TextStyle(fontSize: 14, color: rw.text, fontWeight: FontWeight.w500),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            if (trailing != null) Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 10), child: trailing),
          ],
        ),
      ],
    );

    final sub = row.subscription;
    final oneTime = isOneTimePurchase(row);
    final netValue = row.amountReport == null ? null : net.apply(row.amountReport);
    final refunded = row.status == TxStatus.refunded;
    final projects = ref.watch(includedProjectsProvider);
    final project = projects.length < 2 ? null : projects.where((p) => p.id == row.project).firstOrNull;
    final countryFlag = flagEmoji(row.country);
    return ListView(
      padding: dockListPadding(context, top: 8),
      children: [
        // Kopf: Store-Symbol mit Flagge, Produkt, Betrag, Ereignis, exakter Zeitpunkt.
        GlassCard(
          key: const ValueKey('tx-detail-head'),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: rw.chip, borderRadius: BorderRadius.circular(12)),
                    child: Icon(storeIcon(row.store), size: 24, color: rw.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      row.product,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: rw.text),
                    ),
                  ),
                  if (countryFlag.isNotEmpty) Text(countryFlag, style: const TextStyle(fontSize: 22)),
                ],
              ),
              if (project != null) ...[
                const SizedBox(height: 10),
                ProjectLabel(
                  project,
                  key: const ValueKey('tx-detail-project'),
                  style: TextStyle(fontSize: 14, color: rw.text2),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                money(row.amount, row.currency),
                key: const ValueKey('tx-detail-amount'),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.8,
                  color: refunded ? rw.text3 : rw.text,
                  decoration: refunded ? TextDecoration.lineThrough : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  EventBadge(row.type),
                  Text(
                    time(row.purchasedAt),
                    key: const ValueKey('tx-detail-time'),
                    style: TextStyle(fontSize: 13, color: rw.text2),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Kunde im Kundenbestand: Sprung ins Kundendetail (revenuecat-transactions).
        ?_customerLink(context, ref),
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
            icon: RwIcons.calculate,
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
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
          child: Text(l.txIndexAsOf(f.dateTime(row.updatedAt)), style: TextStyle(fontSize: 12, color: rw.text3)),
        ),
      ],
    );
  }

  Widget? _customerLink(BuildContext context, WidgetRef ref) {
    final id = ref.watch(_txCustomerProvider((row.project, row.customerRef))).value;
    if (id == null) return null;
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GlassCard(
        key: const ValueKey('tx-customer'),
        padding: EdgeInsets.zero,
        clip: true,
        child: ListTile(
          minTileHeight: 48,
          leading: Icon(RwIcons.activeCustomers, color: rw.rcText),
          title: Text(
            l.txShowCustomer,
            style: TextStyle(color: rw.text, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            id,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: rw.text3),
          ),
          trailing: Icon(RwIcons.chevronRight, color: rw.text3),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => CustomerDetailPage(project: row.project, appUserId: id),
            ),
          ),
        ),
      ),
    );
  }
}
