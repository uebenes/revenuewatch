/// Detail-Sheet der Übersicht (combined-overview „Detail-Sheet der Übersicht“):
/// Zeitraum, Summe und Vergleich, darunter je verbundener Quelle Betrag,
/// Vergleich und Zusammensetzung. Alle Werte stammen aus lokalen Daten; die
/// Beträge sind dieselben wie auf der Karte.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme.dart';
import '../../data/tx_dao.dart';
import '../../domain/metrics.dart';
import '../../domain/net_model.dart';
import '../../domain/overview.dart';
import '../../domain/period_cards.dart';
import '../../domain/periods.dart';
import '../../domain/rc_projects.dart';
import '../../domain/rc_today.dart';
import '../../domain/transactions.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../admob/admob_overview.dart' show AppShareList, cardPeriodCompare, cardPeriodTitle;
import '../common/cards.dart';
import '../common/delta_text.dart';
import '../common/formatting.dart';
import '../common/glass.dart';
import '../common/info_sheet.dart';
import '../common/labels.dart';
import '../common/projects.dart';

/// Zahl der letzten Käufe im Sheet der Heute-Karte.
const latestPurchaseCount = 5;

/// Stand der Übersicht beim Öffnen des Sheets.
class OverviewSheetData {
  const OverviewSheetData({
    required this.input,
    required this.projects,
    required this.net,
    required this.netModel,
    this.card,
    this.today,
    this.series,
    this.ads,
  });

  final OverviewInput input;

  /// Zeitraumkarte; null = Heute-Karte.
  final OverviewCard? card;
  final RcTodaySnapshot? today;

  /// Bruttowerte je Tag (auch je Projekt).
  final RcSeriesSnapshot? series;
  final AdMobSnapshot? ads;
  final List<IncludedProject> projects;

  /// Umsatzbasis Netto (Modell).
  final bool net;
  final NetModel netModel;

  bool get isToday => card == null;

  /// Zeitraum je Quelle (UTC bzw. Kontozeit).
  DateRange get rcRange => card?.rcRange?.range ?? DateRange(input.rcToday, input.rcToday);
  DateRange get adRange => card?.adRange?.range ?? DateRange(input.adToday, input.adToday);
  DateRange get range => input.rcConnected ? rcRange : adRange;

  /// Bruttobetrag in der gewählten Umsatzbasis.
  double? basis(double? gross) => net ? netModel.apply(gross) : gross;

  static double? _sum(RcSeriesSnapshot? s, DateRange range) => s == null
      ? null
      : sumDays({
          for (final p in s.points)
            if (p.value != null) p.date: p.value!,
        }, range).value;

  /// Bruttoumsatz des Zeitraums, optional eines Projekts.
  double? gross([String? project]) => isToday
      ? (project == null ? today : today?.byProject[project])?.value
      : _sum(project == null ? series : series?.byProject[project], rcRange);
}

/// Käufe und Produkte aus dem Transaktions-Index.
typedef _IndexData = ({TxPeriodSummary summary, List<TxRow> latest, bool complete});

/// Öffnet das Sheet einer Karte; [transactions] liefert Käufe und Produkte.
Future<void> showOverviewSheet(
  BuildContext context, {
  required OverviewSheetData data,
  required TransactionsRepository? transactions,
}) {
  final index = transactions == null ? null : _loadIndex(data, transactions);
  return showRwSheet<void>(
    context,
    builder: (_) => _OverviewSheet(data: data, index: index),
  );
}

Future<_IndexData> _loadIndex(OverviewSheetData d, TransactionsRepository repo) async {
  final filter = TxFilter(start: isoDate(d.rcRange.start), end: isoDate(d.rcRange.end));
  return (
    summary: await repo.summary(filter, d.input.rcCurrency),
    latest: d.isToday
        ? await repo.page(filter.copyWith(status: () => TxStatus.paid), limit: latestPurchaseCount)
        : const <TxRow>[],
    complete: (await repo.coverage()).complete,
  );
}

class _OverviewSheet extends StatelessWidget {
  const _OverviewSheet({required this.data, required this.index});
  final OverviewSheetData data;
  final Future<_IndexData>? index;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final i = data.input;
    String period(DateRange r) => r.start == r.end ? f.date(r.start) : l.range(f.date(r.start), f.date(r.end));
    return Column(
      key: const ValueKey('overview-sheet'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: cardPeriodTitle(l, data.card?.period ?? CardPeriod.today), trailing: period(data.range)),
        const SizedBox(height: 12),
        _Total(data: data, period: period),
        if (i.rcConnected) _RcSection(data: data, index: index),
        if (i.adConnected) _AdSection(data: data, period: data.adRange == data.range ? null : period(data.adRange)),
      ],
    );
  }
}

String _clock(BuildContext context, DateTime t) => DateFormat.Hm(formattersOf(context).locale).format(t.toLocal());

/// Bezeichnung links, Wert rechts; bricht bei großer Schrift um.
class _Row extends StatelessWidget {
  const _Row(this.name, this.value, {super.key});
  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final rw = context.rw;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(name, style: TextStyle(fontSize: 14, color: rw.text2)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: rw.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 4),
    child: Text(text, style: TextStyle(fontSize: 12.5, color: context.rw.text3)),
  );
}

/// Summe, Veränderung und Vergleichswerte wie auf der Karte.
class _Total extends StatelessWidget {
  const _Total({required this.data, required this.period});
  final OverviewSheetData data;
  final String Function(DateRange) period;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final i = data.input;
    final c = data.card;
    final cur = i.rcConnected ? i.rcCurrency : i.adCurrency;
    String money(double? v) => v == null ? l.notAvailable : f.currency(v, cur);
    final total = c == null ? todayTotal(i) : c.current.total;
    final List<Widget> compare;
    if (c == null) {
      final previous = todayPreviousTotal(i);
      final times = {
        if (i.rcConnected && data.today != null) _clock(context, data.today!.fetchedAt),
        if (i.adConnected && data.ads?.recentAt != null) _clock(context, data.ads!.recentAt!),
      };
      compare = [
        if (total != null && previous != null)
          ApproxDeltaText(key: const ValueKey('sheet-delta'), current: total, previous: previous, currency: cur),
        _Row(
          // Verschiedene Stände je Quelle: genaue Uhrzeiten stehen in den Abschnitten.
          times.length == 1 ? l.lastWeekUntil(times.single) : l.comparisonValue,
          previous == null ? l.notAvailable : l.approxValue(money(previous)),
          key: const ValueKey('sheet-previous'),
        ),
        _Row(l.lastWeekFullDay, money(todayPreviousDayTotal(i)), key: const ValueKey('sheet-previous-day')),
      ];
    } else {
      final without = withoutProjectsText(l, data.projects, c.current.missing);
      final compareRange = (c.rcRange ?? c.adRange)!.compare;
      compare = [
        if (c.delta != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DeltaText(current: total!, previous: c.previous.total!, currency: cur),
          ),
        if (c.incomplete)
          _Note([l.incomplete, ?without].join(' · '), key: const ValueKey('sheet-incomplete'))
        else if (c.delta == null)
          _Note(l.comparisonUnavailable),
        _Note('${cardPeriodCompare(l, c.period)} (${period(compareRange)})'),
        _Row(
          l.comparisonValue,
          money(c.previous.complete ? c.previous.total : null),
          key: const ValueKey('sheet-previous'),
        ),
      ];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          money(total),
          key: const ValueKey('sheet-total'),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            color: rw.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        ...compare,
      ],
    );
  }
}

/// Kopf eines Quellabschnitts mit Betrag.
class _SourceHead extends StatelessWidget {
  const _SourceHead({required this.name, required this.color, required this.textColor, required this.value});
  final String name;
  final Color color;
  final Color textColor;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.rw.border)),
    ),
    child: Row(
      children: [
        SourceDot(color),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              name,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            key: const ValueKey('source-value'),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.rw.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Vergleichszeilen einer Quelle: für Heute bis zur gleichen Uhrzeit (Näherung)
/// und ganzer Tag, sonst der Vergleichszeitraum. Unbekannt ist nie 0.
List<Widget> _comparison(
  BuildContext context, {
  required bool isToday,
  required double? current,
  required double? previous,
  required double? fullDay,
  required DateTime? asOf,
  required String currency,
}) {
  final l = AppLocalizations.of(context);
  final f = formattersOf(context);
  String money(double? v) => v == null ? l.notAvailable : f.currency(v, currency);
  return [
    if (current != null && previous != null)
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: DeltaText(current: current, previous: previous, currency: currency, approx: isToday),
      ),
    if (isToday) ...[
      _Row(
        asOf == null ? l.comparisonValue : l.lastWeekUntil(_clock(context, asOf)),
        previous == null ? l.notAvailable : l.approxValue(money(previous)),
        key: const ValueKey('source-previous'),
      ),
      _Row(l.lastWeekFullDay, money(fullDay), key: const ValueKey('source-previous-day')),
    ] else
      _Row(l.comparisonValue, money(previous), key: const ValueKey('source-previous')),
  ];
}

class _RcSection extends StatelessWidget {
  const _RcSection({required this.data, required this.index});
  final OverviewSheetData data;
  final Future<_IndexData>? index;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final i = data.input;
    final c = data.card;
    String money(double? v, [String? currency]) => v == null ? l.notAvailable : f.currency(v, currency ?? i.rcCurrency);
    final value = c == null ? i.rcTodayValue : c.current.rc;
    final gross = data.gross();
    final without = withoutProjectsText(
      l,
      data.projects,
      c == null ? data.today?.missing ?? const [] : c.current.missing,
    );
    final incomplete = without != null || (c != null && !c.current.rcComplete);
    final m = data.netModel;
    return Column(
      key: const ValueKey('sheet-rc'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceHead(name: 'RevenueCat', color: rw.rc, textColor: rw.rcText, value: money(value)),
        if (incomplete) _Note([l.incomplete, ?without].join(' · ')),
        ..._comparison(
          context,
          isToday: c == null,
          current: c != null && !c.current.rcComplete ? null : value,
          previous: c == null
              ? i.rcTodayPrevious
              : c.previous.rcComplete
              ? c.previous.rc
              : null,
          fullDay: i.rcTodayPreviousDay,
          asOf: data.today?.fetchedAt,
          currency: i.rcCurrency,
        ),
        // Die jeweils andere Umsatzbasis.
        _Row(
          data.net ? l.basisGross : l.metricNet,
          money(data.net ? gross : m.apply(gross)),
          key: const ValueKey('sheet-other-basis'),
        ),
        _Note(
          '${l.metricNet}: ${l.netModel(vat: compactPercent(m.vatPercent), fee: compactPercent(m.storeFeePercent))}',
        ),
        if (index != null)
          FutureBuilder<_IndexData>(
            future: index,
            builder: (context, snap) {
              if (snap.hasError) return _Note(l.notAvailable);
              final d = snap.data;
              if (d == null) return _Note(l.loading);
              return _IndexPart(data: data, index: d);
            },
          ),
        if (data.projects.length > 1) ...[
          SectionLabel(l.sectionByProject),
          for (final p in data.projects)
            _Row(p.name, money(data.basis(data.gross(p.id))), key: ValueKey('sheet-project-${p.id}')),
        ],
      ],
    );
  }
}

/// Käufe und Produkte „Laut Transaktions-Index“: Ihre Summe kann vom Umsatz der
/// Karte abweichen (Erstattungen, andere Währungen).
class _IndexPart extends StatelessWidget {
  const _IndexPart({required this.data, required this.index});
  final OverviewSheetData data;
  final _IndexData index;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final s = index.summary;
    String money(double? gross, String? currency) =>
        gross == null || currency == null ? l.notAvailable : f.currency(data.basis(gross)!, currency);
    return Column(
      key: const ValueKey('sheet-index'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.sectionFromIndex),
        if (!index.complete) _Note(l.indexIncompleteHint, key: const ValueKey('sheet-index-incomplete')),
        _Row(l.countNewPurchases, f.number(s.newPurchases), key: const ValueKey('sheet-count-new')),
        _Row(l.countRenewals, f.number(s.renewals), key: const ValueKey('sheet-count-renewal')),
        _Row(l.countOneTime, f.number(s.oneTime), key: const ValueKey('sheet-count-onetime')),
        if (s.other > 0) _Row(l.countOther, f.number(s.other), key: const ValueKey('sheet-count-other')),
        _Row(l.countRefunded, f.number(s.refunded), key: const ValueKey('sheet-count-refunded')),
        if (s.products.isNotEmpty) ...[
          SectionLabel(l.sectionTopProducts),
          for (final p in s.products)
            _Row(
              p.product.isEmpty ? l.unknownValue : p.product,
              money(p.revenue, data.input.rcCurrency),
              key: ValueKey('sheet-product-${p.product}'),
            ),
        ],
        if (data.isToday) ...[
          SectionLabel(l.sectionLatestPurchases),
          if (index.latest.isEmpty) _Note(l.noPurchasesToday, key: const ValueKey('sheet-no-purchases')),
          for (final (n, t) in index.latest.indexed)
            _Row(
              '${_clock(context, t.purchasedAt)} · ${t.product}',
              money(t.amount, t.currency),
              key: ValueKey('sheet-purchase-$n'),
            ),
        ],
      ],
    );
  }
}

class _AdSection extends StatelessWidget {
  const _AdSection({required this.data, required this.period});
  final OverviewSheetData data;

  /// Zeitraum in Kontozeit, wenn er vom Zeitraum des Sheets abweicht.
  final String? period;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final i = data.input;
    final c = data.card;
    final cur = i.adCurrency;
    final range = data.adRange;
    final value = c == null ? adTodayValue(i) : c.current.ad;
    final counts = data.ads == null ? null : summarizeAdDays(data.ads!.days, range).counts;
    String fmt(double? v, MetricUnit u) => f.metric(v, u, currencyCode: cur, unknown: l.unknownValue);
    final provisional = c == null || daysIn(range).any(i.adProvisional.contains);
    final incomplete = c != null && !c.current.adComplete;
    final notes = [?period, if (incomplete) l.incomplete, if (provisional) l.provisional];
    return Column(
      key: const ValueKey('sheet-ad'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SourceHead(
          name: 'AdMob',
          color: rw.ad,
          textColor: rw.adText,
          value: value == null ? l.notAvailable : f.currency(value, cur),
        ),
        if (notes.isNotEmpty) _Note(notes.join(' · '), key: const ValueKey('sheet-ad-note')),
        ..._comparison(
          context,
          isToday: c == null,
          current: incomplete ? null : value,
          previous: c == null
              ? i.adTodayPrevious
              : c.previous.adComplete
              ? c.previous.ad
              : null,
          fullDay: adPreviousDay(i),
          asOf: data.ads?.recentAt,
          currency: cur,
        ),
        _Row(l.metricEcpm, fmt(counts?.ecpm, MetricUnit.currency), key: const ValueKey('sheet-ecpm')),
        _Row(
          l.metricImpressions,
          fmt(counts?.impressions.toDouble(), MetricUnit.count),
          key: const ValueKey('sheet-impressions'),
        ),
        _Row(l.metricClicks, fmt(counts?.clicks.toDouble(), MetricUnit.count), key: const ValueKey('sheet-clicks')),
        _Row(l.metricCtr, fmt(counts?.ctr, MetricUnit.percent), key: const ValueKey('sheet-ctr')),
        if (data.ads != null) ...[
          SectionLabel(l.sectionByApp),
          AppShareList(snap: data.ads!, range: range, currency: cur),
        ],
      ],
    );
  }
}
