/// Lokalisierte Bezeichnungen für Zeiträume, Auflösungen und Kennzahlen.
/// Kapselt die (alphabetische) Parameterreihenfolge generierter Methoden.
library;

import '../../domain/metrics.dart';
import '../../domain/periods.dart';
import '../../domain/rc_metrics.dart';
import '../../l10n/generated/app_localizations.dart';

extension Labels on AppLocalizations {
  String period(PeriodId p) => switch (p) {
    PeriodId.days7 => periodDays7,
    PeriodId.currentMonth => periodCurrentMonth,
    PeriodId.lastMonth => periodLastMonth,
    PeriodId.days30 => periodDays30,
    PeriodId.days90 => periodDays90,
    PeriodId.months12 => periodMonths(12),
    PeriodId.months24 => periodMonths(24),
  };

  String resolution(Resolution r) => switch (r) {
    Resolution.day => resolutionDay,
    Resolution.week => resolutionWeek,
    Resolution.month => resolutionMonth,
  };

  String rcMetric(RcMetric m) => switch (m) {
    RcMetric.gross => metricGross,
    RcMetric.net => metricNet,
    RcMetric.newCustomers => metricNewCustomers,
    RcMetric.activeCustomers => metricActiveCustomers,
    RcMetric.mrr => metricMrr,
    RcMetric.arr => metricArr,
    RcMetric.subscriptions => metricSubscriptions,
    RcMetric.churn => metricChurn,
    RcMetric.arpu => metricArpu,
  };

  String rcMetricDesc(RcMetric m) => switch (m) {
    RcMetric.gross => descGross,
    RcMetric.net => descNet,
    RcMetric.newCustomers => descNewCustomers,
    RcMetric.activeCustomers => descActiveCustomers,
    RcMetric.mrr => descMrr,
    RcMetric.arr => descArr,
    RcMetric.subscriptions => descSubscriptions,
    RcMetric.churn => descChurn,
    RcMetric.arpu => descArpu,
  };

  String adMetric(AdMetric m) => switch (m) {
    AdMetric.revenue => metricAdRevenue,
    AdMetric.ecpm => metricEcpm,
    AdMetric.impressions => metricImpressions,
    AdMetric.requests => metricRequests,
    AdMetric.matchRate => metricMatchRate,
    AdMetric.showRate => metricShowRate,
    AdMetric.ctr => metricCtr,
    AdMetric.androidRevenue => metricAndroidRevenue,
    AdMetric.iosRevenue => metricIosRevenue,
  };

  String adMetricDesc(AdMetric m) => switch (m) {
    AdMetric.revenue => descAdRevenue,
    AdMetric.ecpm => descEcpm,
    AdMetric.impressions => descImpressions,
    AdMetric.requests => descRequests,
    AdMetric.matchRate => descMatchRate,
    AdMetric.showRate => descShowRate,
    AdMetric.ctr => descCtr,
    AdMetric.androidRevenue => descAndroidRevenue,
    AdMetric.iosRevenue => descIosRevenue,
  };

  String range(String start, String end) => dateRange(end, start);

  String chartSummary({
    required String metric,
    required String start,
    required String end,
    required String min,
    required String max,
    required String last,
  }) => chartSemantics(end, last, max, metric, min, start);

  String netModel({required String vat, required String fee}) => netModelLabel(fee, vat);
}
