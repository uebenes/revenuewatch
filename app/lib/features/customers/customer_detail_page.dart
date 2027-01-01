/// Kundendetail (revenuecat-customers „Kundendetail“): Kennung (kopierbar),
/// Zustand, Angaben zu Abo und Nutzung, gemeinsame Zeitleiste und der Link ins
/// RevenueCat-Dashboard. Keine E-Mail, keine Subscriber-Attribute, keine
/// Aktionen beim Anbieter.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/customers_dao.dart';
import '../../domain/customers.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/customers_repository.dart';
import '../common/cards.dart' show largeText;
import '../common/common_widgets.dart';
import '../common/dock_padding.dart';
import '../common/formatting.dart';
import '../common/glass.dart';
import '../common/header.dart';
import '../common/projects.dart';
import '../common/rw_icons.dart';
import '../transactions/transaction_detail_page.dart';
import '../transactions/transactions_screen.dart' show flagEmoji, storeLabel, txStatusLabel, txTypeLabel;
import 'customer_labels.dart';
import 'customer_timeline.dart';

final _customerDetailProvider = FutureProvider.autoDispose.family<CustomerDetail?, (String, String)>((ref, key) async {
  final repo = ref.watch(customersRepositoryProvider);
  return repo?.detail(key.$1, key.$2);
});

/// Abruf der Nutzungsdaten beim Öffnen der Seite.
enum _UsageLoad { idle, running, failed }

class CustomerDetailPage extends ConsumerStatefulWidget {
  const CustomerDetailPage({super.key, required this.project, required this.appUserId});

  /// Projekt-ID; bestimmt den Kunden zusammen mit der Kennung.
  final String project;
  final String appUserId;

  @override
  ConsumerState<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends ConsumerState<CustomerDetailPage> {
  _UsageLoad _usage = _UsageLoad.idle;

  (String, String) get _key => (widget.project, widget.appUserId);

  @override
  void initState() {
    super.initState();
    final repo = ref.read(customersRepositoryProvider);
    if (repo == null || repo.demo) return;
    _usage = _UsageLoad.running;
    unawaited(_refreshUsage(repo));
  }

  /// Ein Abruf je Öffnen; ein Fehler lässt den gespeicherten Stand stehen.
  Future<void> _refreshUsage(CustomersRepository repo) async {
    var result = _UsageLoad.idle;
    try {
      await repo.refreshUsage(widget.project, widget.appUserId);
      if (!mounted) return;
      ref.invalidate(_customerDetailProvider(_key));
      await ref.read(_customerDetailProvider(_key).future);
    } catch (_) {
      result = _UsageLoad.failed;
    }
    if (mounted) setState(() => _usage = result);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final detail = ref.watch(_customerDetailProvider(_key));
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
                data: (d) => d == null ? Center(child: Text(l.customersEmpty)) : _Detail(detail: d, usageLoad: _usage),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.detail, required this.usageLoad});
  final CustomerDetail detail;
  final _UsageLoad usageLoad;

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
    // Ortszeit wie in der Zeitleiste; `Formatters.date` rechnet nicht um.
    DateTime? at(int? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    final dashboard = repo?.dashboardUrl(r.project, r.appUserId);
    final projects = ref.watch(includedProjectsProvider);
    final project = projects.length < 2 ? null : projects.where((p) => p.id == r.project).firstOrNull;

    Widget row(String k, String v, {Key? key}) => _PropertyRow(
      k,
      Text(
        v,
        style: TextStyle(fontSize: 14, color: rw.text, fontWeight: FontWeight.w500),
        textAlign: TextAlign.end,
      ),
      key: key,
    );

    final usage = _usageRows(l, f, rw, row);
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
        SectionLabel(l.customerSectionSubscription, uppercase: false),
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
        if (usage.isNotEmpty) ...[
          SectionLabel(l.customerSectionUsage, uppercase: false),
          GlassList(key: const ValueKey('cust-detail-usage'), children: usage),
        ],
        const SizedBox(height: 12),
        _DashboardButton(url: dashboard),
        if (timeline.isNotEmpty) ...[
          SectionLabel(l.customerTimeline, uppercase: false),
          GlassCard(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, e) in timeline.indexed)
                  _TimelineTile(e, key: ValueKey('cust-timeline-$i'), first: i == 0, last: i == timeline.length - 1),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Zeilen des Blocks „Nutzung“. Fehlende Werte entfallen; beim ersten Laden
  /// stehen Platzhalter, damit die Seite nicht springt.
  List<Widget> _usageRows(
    AppLocalizations l,
    Formatters f,
    RwColors rw,
    Widget Function(String k, String v, {Key? key}) row,
  ) {
    String country(String code) => '${flagEmoji(code)} $code'.trim();
    final store = detail.storeCountry;
    final storeRow = [
      if (store != null) row(l.customerStoreCountry, country(store), key: const ValueKey('cust-usage-store-country')),
    ];
    final u = detail.usage;
    if (u == null) {
      switch (usageLoad) {
        case _UsageLoad.running:
          Widget pending(String label) => _PropertyRow(label, const _Placeholder());
          return [
            pending(l.customerLastOpened),
            pending(l.customerLastSeenCountry),
            ...storeRow,
            pending(l.customerAppVersion),
            pending(l.filterPlatform),
            pending(l.customerUsageAsOf),
          ];
        case _UsageLoad.failed:
          return [
            Padding(
              key: const ValueKey('cust-usage-failed'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: StatusLine(icon: RwIcons.offline, text: l.customerUsageFailed),
            ),
            ...storeRow,
          ];
        case _UsageLoad.idle:
          return storeRow;
      }
    }
    final (opened, seenIn, app, platform, fetched) = (
      u.lastSeenAt,
      u.country,
      u.appVersion,
      u.platformLabel,
      detail.usageFetchedAt,
    );
    return [
      if (opened != null) row(l.customerLastOpened, f.dateTime(opened), key: const ValueKey('cust-usage-opened')),
      if (seenIn != null) row(l.customerLastSeenCountry, country(seenIn), key: const ValueKey('cust-usage-country')),
      ...storeRow,
      if (app != null) row(l.customerAppVersion, app, key: const ValueKey('cust-usage-app')),
      if (platform != null) row(l.filterPlatform, platform, key: const ValueKey('cust-usage-platform')),
      if (fetched != null) row(l.customerUsageAsOf, f.dateTime(fetched), key: const ValueKey('cust-usage-asof')),
    ];
  }
}

/// Beschriftung links, Wert rechts.
class _PropertyRow extends StatelessWidget {
  const _PropertyRow(this.label, this.value, {super.key});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: TextStyle(fontSize: 14, color: context.rw.text2)),
        ),
        const SizedBox(width: 12),
        Expanded(flex: 3, child: value),
      ],
    ),
  );
}

/// Platzhalter eines Werts, der noch geladen wird.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Semantics(
      label: AppLocalizations.of(context).customerUsageLoading,
      child: Container(
        width: 96,
        height: 14,
        margin: const EdgeInsets.only(top: 2),
        decoration: BoxDecoration(color: context.rw.chip, borderRadius: BorderRadius.circular(7)),
      ),
    ),
  );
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

/// Zeile der Zeitleiste: Symbol auf der durchgehenden Linie, daneben Text und
/// Zeitpunkt; Zahlungen mit Betrag und Sprung zu den Transaktionsdetails.
class _TimelineTile extends StatelessWidget {
  const _TimelineTile(this.entry, {super.key, required this.first, required this.last});
  final TimelineEntry entry;
  final bool first;
  final bool last;

  static const _node = 28.0;
  static const _left = 12.0;
  static const _top = 10.0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final time = f.dateTime(entry.at);
    final detailStyle = TextStyle(fontSize: 12.5, color: rw.text3);

    switch (entry) {
      case TimelineLastOpened(:final usage):
        final details = [?usage.platformLabel, if (usage.appVersion case final v?) l.timelineApp(v), ?usage.country];
        return Semantics(
          label: l.customerTimelineSemantics(time, [l.customerLastOpened, ...details].join(', ')),
          excludeSemantics: true,
          child: _rail(
            context,
            icon: RwIcons.lastOpened,
            color: rw.rcText,
            title: l.customerLastOpened,
            lines: [
              if (details.isNotEmpty) Text(details.join(' · '), style: detailStyle),
              Text(time, style: detailStyle),
            ],
          ),
        );
      case TimelineEvent(:final text, :final icon):
        return Semantics(
          label: l.customerTimelineSemantics(time, text),
          excludeSemantics: true,
          child: _rail(
            context,
            icon: icon,
            color: rw.rcText,
            title: text,
            lines: [Text(time, style: detailStyle)],
          ),
        );
      case TimelinePayment(:final tx, :final change):
        final refunded = tx.status == TxStatus.refunded;
        final type = txTypeLabel(l, change == null ? tx.type : TxType.productChange);
        // „Erstattet“ steht auch als Text da, nicht nur als Streichung.
        final status = refunded ? txStatusLabel(l, tx.status) : null;
        final amount = tx.amount == null || tx.currency == null ? l.unknownValue : f.currency(tx.amount!, tx.currency!);
        void open() => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TransactionDetailPage(publicId: tx.publicId, project: tx.project),
          ),
        );
        return Semantics(
          button: true,
          label: l.customerTimelinePaymentSemantics(time, [change ?? type, ?status].join(', '), tx.product, amount),
          excludeSemantics: true,
          onTap: open,
          child: InkWell(
            key: ValueKey('cust-tx-${tx.publicId}'),
            onTap: open,
            child: _rail(
              context,
              icon: eventIcon(change == null ? tx.type : TxType.productChange),
              color: eventColor(rw, change == null ? tx.type : TxType.productChange).text,
              title: change ?? type,
              lines: [
                Text([if (change == null) tx.product else type, ?status].join(' · '), style: detailStyle),
                Text(time, style: detailStyle),
              ],
              amount: Text(
                amount,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: refunded ? rw.text3 : rw.text,
                  decoration: refunded ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ),
        );
    }
  }

  Widget _rail(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required List<Widget> lines,
    Widget? amount,
  }) {
    final rw = context.rw;
    // Bei großer Schrift steht der Betrag unter dem Text statt daneben.
    final stacked = largeText(context);
    return Stack(
      children: [
        if (!first || !last)
          PositionedDirectional(
            start: _left + _node / 2 - 1,
            top: first ? _top + _node / 2 : 0,
            bottom: last ? null : 0,
            height: last ? _top + _node / 2 : null,
            width: 2,
            child: ColoredBox(color: rw.borderStrong),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(_left, _top, 8, _top),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: _node,
                height: _node,
                // Deckend, damit die Linie nicht durch das Symbol läuft.
                decoration: BoxDecoration(
                  color: Color.alphaBlend(rw.chip, Color.alphaBlend(rw.surface2, rw.bg)),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        color: rw.text,
                        fontWeight: amount == null ? FontWeight.w500 : FontWeight.w600,
                      ),
                    ),
                    for (final line in lines) Padding(padding: const EdgeInsets.only(top: 2), child: line),
                    if (amount != null && stacked) Padding(padding: const EdgeInsets.only(top: 2), child: amount),
                  ],
                ),
              ),
              if (amount != null) ...[
                if (!stacked) ...[const SizedBox(width: 8), amount],
                Icon(RwIcons.chevronRight, size: 18, color: rw.text3),
              ] else
                const SizedBox(width: 4),
            ],
          ),
        ),
      ],
    );
  }
}
