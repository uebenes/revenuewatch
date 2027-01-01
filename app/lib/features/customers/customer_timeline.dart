/// Zeitleiste des Kundendetails (customer-detail-unified-timeline D4):
/// Abo-Ereignisse, Zahlungen und das letzte Öffnen der App in einer Liste.
library;

import 'package:flutter/widgets.dart';

import '../../data/customers_dao.dart';
import '../../domain/customers.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/rw_icons.dart';
import 'customer_labels.dart';

/// Eintrag der Zeitleiste.
sealed class TimelineEntry {
  const TimelineEntry(this.at);
  final DateTime at;

  /// Reihenfolge bei gleichem Zeitpunkt, kleinere zuerst (oben).
  int get _rank;
}

/// „Zuletzt geöffnet“, höchstens einmal: RevenueCat kennt nur den letzten Zeitpunkt.
class TimelineLastOpened extends TimelineEntry {
  const TimelineLastOpened(super.at, this.usage);
  final CustomerUsage usage;
  @override
  int get _rank => 0;
}

/// Ereignis ohne Zahlung.
class TimelineEvent extends TimelineEntry {
  const TimelineEvent(super.at, this.text, this.icon);
  final String text;
  final IconData icon;
  @override
  int get _rank => 1;
}

/// Transaktion; [change] beschreibt den Produktwechsel, den sie bezahlt.
class TimelinePayment extends TimelineEntry {
  TimelinePayment(this.tx, {this.change}) : super(tx.purchasedAt);
  final TxRow tx;
  final String? change;
  @override
  int get _rank => 2;
}

/// Abstand, bis zu dem Ereignis und Zahlung als derselbe Vorgang gelten.
const timelineMergeWindow = Duration(hours: 1);

/// Alle Einträge, neueste zuerst. Zusammengefasst werden nur der Abo-Beginn
/// mit der ersten Zahlung des Abos und ein Produktwechsel mit der Zahlung des
/// neuen Produkts; im Zweifel bleiben zwei Einträge.
List<TimelineEntry> customerTimeline(AppLocalizations l, CustomerDetail d, DateTime now) {
  final entries = <TimelineEntry>[];
  final products = {for (final s in d.subscriptions) s.id: s.productId};
  String reason(String? raw) => expiryReasonLabel(l, expiryReasonOf(raw));
  String changeText(LifecycleEvent e) =>
      l.timelineProductChange(e.productId ?? products[e.subscriptionId] ?? '–', e.newProductId ?? '–');

  for (final s in d.subscriptions) {
    final paid = [
      for (final t in d.transactions)
        if (t.subscriptionId == s.id) t.purchasedAt,
    ]..sort();
    if (paid.isEmpty || paid.first.difference(s.startsAt).abs() > timelineMergeWindow) {
      entries.add(TimelineEvent(s.startsAt, l.timelineStarted(s.productId), RwIcons.eventInitial));
    }
    final hasExpiration = d.events.any((e) => e.subscriptionId == s.id && e.type == LifecycleType.expiration);
    final end = s.end;
    if (!hasExpiration &&
        end != null &&
        !end.isAfter(now) &&
        subscriptionView(s, d.events, now).state == CustomerState.expired) {
      entries.add(TimelineEvent(end, l.timelineEnded(s.productId), RwIcons.schedule));
    }
  }

  final changes = _paidChanges(d);
  final merged = {for (final e in changes.entries) e.value: e.key};
  for (final e in d.events) {
    if (changes.containsKey(e)) continue;
    final (text, icon) = switch (e.type) {
      LifecycleType.cancellation => (l.timelineCancelled(reason(e.cancelReason)), RwIcons.linkOff),
      LifecycleType.uncancellation => (l.timelineUncancelled, RwIcons.retry),
      LifecycleType.expiration => (l.timelineExpired(reason(e.expirationReason)), RwIcons.schedule),
      LifecycleType.billingIssue => (l.timelineBillingIssue, RwIcons.warning),
      LifecycleType.productChange => (changeText(e), RwIcons.eventChange),
      LifecycleType.paused => (l.timelinePaused, RwIcons.schedule),
    };
    entries.add(TimelineEvent(e.at, text, icon));
  }

  for (final t in d.transactions) {
    final change = merged[t];
    entries.add(TimelinePayment(t, change: change == null ? null : changeText(change)));
  }

  final usage = d.usage;
  if (usage?.lastSeenAt case final at?) entries.add(TimelineLastOpened(at, usage!));

  // `List.sort` ist nicht stabil: Bei völligem Gleichstand entscheidet die Position.
  final order = [for (final (i, e) in entries.indexed) (i, e)]
    ..sort((a, b) {
      final time = b.$2.at.compareTo(a.$2.at);
      if (time != 0) return time;
      final rank = a.$2._rank.compareTo(b.$2._rank);
      return rank != 0 ? rank : a.$1.compareTo(b.$1);
    });
  return [for (final (_, e) in order) e];
}

/// Produktwechsel mit der Zahlung des neuen Produkts innerhalb von
/// [timelineMergeWindow]. Die zeitlich nächsten Paare zuerst, jede Zahlung
/// und jeder Wechsel höchstens einmal.
Map<LifecycleEvent, TxRow> _paidChanges(CustomerDetail d) {
  final pairs = <(Duration, LifecycleEvent, TxRow)>[
    for (final e in d.events)
      if (e.type == LifecycleType.productChange)
        for (final t in d.transactions)
          if (t.product == e.newProductId)
            if (t.purchasedAt.difference(e.at).abs() case final gap when gap <= timelineMergeWindow) (gap, e, t),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final result = <LifecycleEvent, TxRow>{};
  for (final (_, e, t) in pairs) {
    if (!result.containsKey(e) && !result.containsValue(t)) result[e] = t;
  }
  return result;
}
