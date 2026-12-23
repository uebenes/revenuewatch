/// Kundendetail (revenuecat-customers „Kundendetail“): Kennung (kopierbar),
/// Zustand, Kennzahlen, Zeitleiste aller Abos und Lebenszyklus-Ereignisse,
/// Transaktionen und der Link ins RevenueCat-Dashboard. Keine E-Mail, keine
/// Subscriber-Attribute, keine Aktionen beim Anbieter.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme.dart';
import '../../data/customers_dao.dart';
import '../../domain/customers.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/common_widgets.dart';
import '../common/dock_padding.dart';
import '../common/formatting.dart';
import '../common/glass.dart';
import '../common/header.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../transactions/transaction_detail_page.dart';
import '../transactions/transactions_screen.dart' show EventBadge, storeIcon, storeLabel;
import 'customer_labels.dart';

final _customerDetailProvider = FutureProvider.autoDispose.family<CustomerDetail?, (String, String)>((ref, key) async {
  final repo = ref.watch(customersRepositoryProvider);
  return repo?.detail(key.$1, key.$2);
});

class CustomerDetailPage extends ConsumerWidget {
  const CustomerDetailPage({super.key, required this.project, required this.appUserId});

  /// Projekt-ID; bestimmt den Kunden zusammen mit der Kennung.
  final String project;
  final String appUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final detail = ref.watch(_customerDetailProvider((project, appUserId)));
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DetailHeader(title: l.customerDetailTitle),
            ),
            Expanded(
              child: detail.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => Center(child: Text(l.customersEmpty)),
                data: (d) => d == null ? Center(child: Text(l.customersEmpty)) : _Detail(detail: d),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eintrag der Zeitleiste.
class TimelineEntry {
  const TimelineEntry(this.at, this.text, this.icon);
  final DateTime at;
  final String text;
  final IconData icon;
}

/// Zeitleiste: Beginn und Ende jedes Abos und alle Lebenszyklus-Ereignisse,
/// neueste zuerst.
List<TimelineEntry> customerTimeline(AppLocalizations l, CustomerDetail d, DateTime now) {
  final entries = <TimelineEntry>[];
  final products = {for (final s in d.subscriptions) s.id: s.productId};
  String reason(String? raw) => expiryReasonLabel(l, expiryReasonOf(raw));
  for (final s in d.subscriptions) {
    entries.add(TimelineEntry(s.startsAt, l.timelineStarted(s.productId), RwIcons.eventInitial));
    final hasExpiration = d.events.any((e) => e.subscriptionId == s.id && e.type == LifecycleType.expiration);
    final end = s.end;
    if (!hasExpiration &&
        end != null &&
        !end.isAfter(now) &&
        subscriptionView(s, d.events, now).state == CustomerState.expired) {
      entries.add(TimelineEntry(end, l.timelineEnded(s.productId), RwIcons.schedule));
    }
  }
  for (final e in d.events) {
    final (text, icon) = switch (e.type) {
      LifecycleType.cancellation => (l.timelineCancelled(reason(e.cancelReason)), RwIcons.linkOff),
      LifecycleType.uncancellation => (l.timelineUncancelled, RwIcons.retry),
      LifecycleType.expiration => (l.timelineExpired(reason(e.expirationReason)), RwIcons.schedule),
      LifecycleType.billingIssue => (l.timelineBillingIssue, RwIcons.warning),
      LifecycleType.productChange => (
        l.timelineProductChange(e.productId ?? products[e.subscriptionId] ?? '–', e.newProductId ?? '–'),
        RwIcons.eventChange,
      ),
      LifecycleType.paused => (l.timelinePaused, RwIcons.schedule),
    };
    entries.add(TimelineEntry(e.at, text, icon));
  }
  entries.sort((a, b) => b.at.compareTo(a.at));
  return entries;
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.detail});
  final CustomerDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final s = ref.watch(settingsProvider);
    final repo = ref.watch(customersRepositoryProvider);
    final now = ref.read(clockProvider).now().toUtc();
    final r = detail.row;
    final state = detail.state;
    final stateText = customerStateDetail(
      l,
      state,
      reason: expiryReasonFromCode(r.expiryReason),
      trial: r.trial,
      billingWithAccess: r.billingWithAccess,
    );
    DateTime? at(int? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    final dashboard = repo?.dashboardUrl(r.project, r.appUserId);
    final projects = ref.watch(includedProjectsProvider);
    final project = projects.length < 2 ? null : projects.where((p) => p.id == r.project).firstOrNull;

    Widget row(String k, String v, {Key? key}) => Padding(
      key: key,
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
            child: Text(
              v,
              style: TextStyle(fontSize: 14, color: rw.text, fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );

    final timeline = customerTimeline(l, detail, now);
    return ListView(
      key: const ValueKey('cust-detail'),
      padding: dockListPadding(context, top: 8),
      children: [
        GlassCard(
          key: const ValueKey('cust-detail-head'),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (project != null) ...[
                ProjectLabel(
                  project,
                  key: const ValueKey('cust-detail-project'),
                  style: TextStyle(fontSize: 14, color: rw.text2),
                ),
                const SizedBox(height: 10),
              ],
              Text(l.customerIdLabel, style: TextStyle(fontSize: 12.5, color: rw.text3)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      r.appUserId,
                      key: const ValueKey('cust-detail-id'),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: rw.text),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('cust-copy'),
                    tooltip: l.customerCopyId,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                    icon: Icon(Icons.copy_rounded, size: 20, color: rw.text2),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: r.appUserId));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.customerIdCopied)));
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Semantics(
                label: '${l.customerStatus}: $stateText',
                excludeSemantics: true,
                child: CustomerStateLabel(stateText, state, fontSize: 14, maxLines: 3),
              ),
            ],
          ),
        ),
        SectionLabel(l.customerStatus, uppercase: false),
        GlassList(
          children: [
            row(l.customerActiveTime, activeTimeLabel(l, r.activeDays), key: const ValueKey('cust-detail-active')),
            row(
              l.customerRevenue,
              customerRevenueLabel(l, f, detail.revenue, s.reportCurrency),
              key: const ValueKey('cust-detail-revenue'),
            ),
            row(l.customerRenewals, f.number(detail.renewals), key: const ValueKey('cust-detail-renewals')),
            if (r.product != null) row(l.txProduct, r.product!),
            if (r.store != null) row(l.txStore, storeLabel(l, r.store!)),
            if (at(r.firstStart) != null) row(l.customerSince, f.date(at(r.firstStart)!)),
            if (at(r.cancelledAt) != null) row(l.customerCancelledAt, f.date(at(r.cancelledAt)!)),
            if (at(r.endsAt) != null && state != CustomerState.oneTime) row(l.customerEndsAt, f.date(at(r.endsAt)!)),
          ],
        ),
        const SizedBox(height: 12),
        _DashboardButton(url: dashboard),
        if (timeline.isNotEmpty) ...[
          SectionLabel(l.customerTimeline, uppercase: false),
          GlassList(
            children: [
              for (final (i, e) in timeline.indexed)
                Semantics(
                  label: l.customerTimelineSemantics(f.date(e.at), e.text),
                  excludeSemantics: true,
                  child: Padding(
                    key: ValueKey('cust-timeline-$i'),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(e.icon, size: 18, color: rw.rcText),
                        const SizedBox(width: 10),
                        // Datum unter dem Ereignis: kein Überlauf bei großer Schrift.
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.text, style: TextStyle(fontSize: 14, color: rw.text)),
                              const SizedBox(height: 2),
                              Text(f.date(e.at), style: TextStyle(fontSize: 12.5, color: rw.text3)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (detail.transactions.isNotEmpty) ...[
          SectionLabel(l.customerTransactions, uppercase: false),
          GlassList(children: [for (final t in detail.transactions) _TxRowTile(row: t)]),
        ],
      ],
    );
  }
}

class _DashboardButton extends ConsumerWidget {
  const _DashboardButton({required this.url});

  /// null im Demo-Modus: Aktion deaktiviert.
  final Uri? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rw = context.rw;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('cust-dashboard'),
          style: OutlinedButton.styleFrom(minimumSize: const Size(44, 48)),
          onPressed: url == null
              ? null
              : () async {
                  final ok = await ref.read(urlLauncherProvider)(url!);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.customerDashboardFailed)));
                  }
                },
          icon: const Icon(RwIcons.link),
          label: Text(l.customerOpenDashboard),
        ),
        if (url == null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: StatusLine(icon: RwIcons.info, color: rw.text3, text: l.customerDashboardDemo),
          ),
      ],
    );
  }
}

class _TxRowTile extends StatelessWidget {
  const _TxRowTile({required this.row});
  final TxRow row;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final refunded = row.status == TxStatus.refunded;
    final amount = row.amount == null || row.currency == null ? l.unknownValue : f.currency(row.amount!, row.currency!);
    return InkWell(
      key: ValueKey('cust-tx-${row.publicId}'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TransactionDetailPage(publicId: row.publicId, project: row.project),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            Icon(storeIcon(row.store), size: 20, color: rw.text2),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.product,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: rw.text),
                  ),
                  const SizedBox(height: 2),
                  Text(f.date(row.purchasedAt), style: TextStyle(fontSize: 12.5, color: rw.text3)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: refunded ? rw.text3 : rw.text,
                      decoration: refunded ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  EventBadge(row.type),
                ],
              ),
            ),
            Icon(RwIcons.chevronRight, size: 18, color: rw.text3),
          ],
        ),
      ),
    );
  }
}
