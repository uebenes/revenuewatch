/// AdMob-Übersicht (admob-reporting): Heute (vorläufig, Kontozeit) und die
/// Zeitraumkarten; jede Karte öffnet ein Detail-Sheet mit allen Kennzahlen
/// und der Aufteilung nach App.
library;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/ad_analysis.dart';
import '../../domain/metrics.dart';
import '../../domain/overview.dart';
import '../../domain/period_cards.dart';
import '../../domain/periods.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../repositories/repositories.dart';
import '../common/cards.dart';
import '../common/labels.dart';
import '../common/delta_text.dart';
import '../common/glass.dart';
import '../common/info_sheet.dart';
import '../common/rw_icons.dart';
import '../settings/connection_pages.dart';

String cardPeriodTitle(AppLocalizations l, CardPeriod p) => switch (p) {
  CardPeriod.today => l.cardToday,
  CardPeriod.yesterday => l.cardYesterday,
  CardPeriod.days7 => l.periodDays7,
  CardPeriod.thisMonth => l.cardThisMonth,
  CardPeriod.lastMonth => l.periodLastMonth,
  CardPeriod.thisYear => l.cardThisYear,
  CardPeriod.lastYear => l.cardLastYear,
};

String cardPeriodCompare(AppLocalizations l, CardPeriod p) => switch (p) {
  CardPeriod.today || CardPeriod.yesterday => l.cmpSameWeekday,
  CardPeriod.days7 => l.cmpPrev7,
  CardPeriod.thisMonth => l.cmpPrevMonthSame,
  CardPeriod.lastMonth => l.cmpPrevMonth,
  CardPeriod.thisYear => l.cmpPrevYearSame,
  CardPeriod.lastYear => l.cmpPrevYear,
};

/// Inhalt der AdMob-Übersicht (ohne Rahmen; [leading] steht oben).
List<Widget> adOverviewChildren(
  BuildContext context, {
  required AdMobSnapshot snap,
  required DateTime today,
  required String currency,
  required List<Widget> leading,
}) {
  final l = AppLocalizations.of(context);
  final f = formattersOf(context);
  final rw = context.rw;
  String money(double? v) => v == null ? l.unknownValue : f.currency(v, currency);
  final input = OverviewInput(
    rcConnected: false,
    adConnected: true,
    rcToday: today,
    adToday: today,
    rcDays: const {},
    adDays: {for (final e in snap.days.entries) e.key: e.value.earnings},
    adProvisional: snap.provisional,
    rcCurrency: currency,
    adCurrency: currency,
  );
  final cards = overviewCards(input);
  final todayValue = adTodayValue(input);
  final tz = snap.timeZone ?? 'America/Los_Angeles';

  void open(String title, DateRange range) =>
      showAdPeriodSheet(context, title: title, range: range, snap: snap, currency: currency);

  return [
    ...leading,
    GlassCard(
      key: const ValueKey('ad-today'),
      padding: const EdgeInsets.all(16),
      onTap: () => open(l.cardToday, DateRange(today, today)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.cardToday,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: rw.text),
          ),
          const SizedBox(height: 2),
          TodayValueRow(
            current: todayValue,
            previous: adPreviousUntil(input.adDays, today, zone: tz, asOf: snap.recentAt),
            currency: currency,
            deltaKey: const ValueKey('ad-today-delta'),
            value: Text(
              money(todayValue),
              key: const ValueKey('ad-today-value'),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                color: rw.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.adTodayProvisional(tz),
            key: const ValueKey('ad-today-provisional'),
            style: TextStyle(fontSize: 12.5, color: rw.adText),
          ),
        ],
      ),
    ),
    SectionLabel(l.sectionPeriods),
    for (final c in cards)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: PeriodCard(
          key: ValueKey('ad-period-${c.period.name}'),
          title: cardPeriodTitle(l, c.period),
          value: money(c.current.total),
          compareText: cardPeriodCompare(l, c.period),
          delta: c.delta == null
              ? null
              : DeltaText(current: c.current.total!, previous: c.previous.total!, currency: currency, fontSize: 12.5),
          note: c.incomplete
              ? l.incomplete
              : c.delta == null
              ? l.comparisonUnavailable
              : null,
          onTap: () => open(cardPeriodTitle(l, c.period), c.range),
        ),
      ),
  ];
}

/// Detail-Sheet einer Karte: alle Kennzahlen des Zeitraums und je App
/// Einnahmen mit Anteilsbalken.
Future<void> showAdPeriodSheet(
  BuildContext context, {
  required String title,
  required DateRange range,
  required AdMobSnapshot snap,
  required String currency,
}) {
  final l = AppLocalizations.of(context);
  final f = formattersOf(context);
  final c = summarizeAdDays(snap.days, range).counts;
  String fmt(double? v, MetricUnit u) => f.metric(v, u, currencyCode: currency, unknown: l.unknownValue);
  final stats = <(String, String, String)>[
    ('revenue', l.metricAdRevenue, fmt(c?.earnings, MetricUnit.currency)),
    ('ecpm', l.metricEcpm, fmt(c?.ecpm, MetricUnit.currency)),
    ('requests', l.metricRequests, fmt(c?.requests.toDouble(), MetricUnit.count)),
    ('matched', l.metricMatched, fmt(c?.matched.toDouble(), MetricUnit.count)),
    ('impressions', l.metricImpressions, fmt(c?.impressions.toDouble(), MetricUnit.count)),
    ('clicks', l.metricClicks, fmt(c?.clicks.toDouble(), MetricUnit.count)),
    ('ctr', l.metricCtr, fmt(c?.ctr, MetricUnit.percent)),
    ('matchRate', l.metricMatchRate, fmt(c?.matchRate, MetricUnit.percent)),
    ('showRate', l.metricShowRate, fmt(c?.showRate, MetricUnit.percent)),
    ('cpc', l.metricCpc, fmt(c == null ? null : adCpc(c), MetricUnit.currency)),
  ];
  return showRwSheet<void>(
    context,
    builder: (ctx) {
      final rw = ctx.rw;
      return Column(
        key: const ValueKey('ad-sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(title: title),
          Text(l.range(f.date(range.start), f.date(range.end)), style: TextStyle(fontSize: 12.5, color: rw.text3)),
          const SizedBox(height: 8),
          for (final (key, name, value) in stats)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(name, style: TextStyle(fontSize: 14, color: rw.text2)),
                  ),
                  Text(
                    value,
                    key: ValueKey('ad-stat-$key'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: rw.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          SectionLabel(l.sectionByApp),
          AppShareList(snap: snap, range: range, currency: currency),
        ],
      );
    },
  );
}

/// Einnahmen je ausgewählter App mit Plattform, Betrag und Anteil.
class AppShareList extends StatelessWidget {
  const AppShareList({super.key, required this.snap, required this.range, required this.currency});
  final AdMobSnapshot snap;
  final DateRange range;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = formattersOf(context);
    final rw = context.rw;
    final apps = [
      for (final a in snap.apps)
        if (a.selected) a,
    ];
    final shares = {
      for (final s in appShares([for (final a in apps) a.appId], snap.rows, range)) s.appId: s,
    };
    return GlassList(
      children: [
        for (final a in apps)
          () {
            final s = shares[a.appId]!;
            final amount = f.currency(s.earnings, currency);
            final pct = s.share == null ? l.unknownValue : f.percent(s.share! * 100, fractionDigits: 0);
            final ios = a.platform.toUpperCase() == 'IOS';
            // Große Schrift: Betrag und Anteil unter dem Namen statt daneben.
            final stacked = largeText(context);
            final amounts = Column(
              crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: rw.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  pct,
                  key: const ValueKey('ad-share-pct'),
                  style: TextStyle(fontSize: 11.5, color: rw.text3),
                ),
              ],
            );
            return Semantics(
              label: l.appShareSemantics(a.name, amount, pct),
              excludeSemantics: true,
              child: Padding(
                key: ValueKey('ad-share-${a.appId}'),
                padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: rw.ad.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(ios ? Icons.phone_iphone : RwIcons.android, size: 19, color: rw.adText),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: rw.text),
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: s.share ?? 0,
                              minHeight: 5,
                              color: rw.ad,
                              backgroundColor: rw.chip,
                            ),
                          ),
                          if (stacked) ...[const SizedBox(height: 5), amounts],
                        ],
                      ),
                    ),
                    if (!stacked) ...[const SizedBox(width: 12), amounts],
                  ],
                ),
              ),
            );
          }(),
      ],
    );
  }
}
