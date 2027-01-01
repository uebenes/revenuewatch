/// Deterministischer Demodaten-Generator (design.md D16, demo-mode).
///
/// Seed aus App-Version und UTC-Datum: dieselbe Version zeigt am selben Tag
/// dieselben Werte. Daten liegen nur im Speicher, nie in der Datenbank.
library;

import 'dart:math' as math;

import '../../domain/metrics.dart';
import '../../domain/periods.dart';
import '../../domain/rc_filters.dart';
import '../../domain/rc_metrics.dart';
import '../../domain/rc_projects.dart';
import '../../domain/customers.dart';
import '../../domain/transactions.dart';
import '../../domain/zone_day.dart';

/// Kleiner deterministischer PRNG (mulberry32).
class DemoRandom {
  DemoRandom(int seed) : _state = seed & 0xffffffff;
  int _state;

  double next() {
    _state = (_state + 0x6D2B79F5) & 0xffffffff;
    var t = _state;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= t + _imul(t ^ (t >>> 7), t | 61);
    t &= 0xffffffff;
    return ((t ^ (t >>> 14)) & 0xffffffff) / 4294967296.0;
  }

  static int _imul(int a, int b) => (a * b) & 0xffffffff;

  int nextInt(int max) => (next() * max).floor();

  double gaussian() {
    final u = math.max(next(), 1e-9);
    final v = next();
    return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * v);
  }
}

int demoSeed(String appVersion, DateTime today) {
  var h = 0x811c9dc5;
  for (final c in '$appVersion|${isoDate(dateOnly(today))}'.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

/// Deterministische Anteile der Demo-Filterwerte je Dimension (Summe 1).
const demoFilterWeights = <RcFilterDimension, Map<String, double>>{
  RcFilterDimension.store: {'app_store': 0.58, 'play_store': 0.42},
  RcFilterDimension.country: {
    'DE': 0.34,
    'US': 0.22,
    'GB': 0.1,
    'FR': 0.09,
    'AT': 0.07,
    'CH': 0.06,
    'JP': 0.05,
    'NL': 0.04,
    'ES': 0.02,
    'IT': 0.01,
  },
  RcFilterDimension.product: {'demo.monthly': 0.46, 'demo.annual': 0.38, 'demo.lifetime': 0.16},
};

const demoFilterNames = {
  'app_store': 'App Store',
  'play_store': 'Play Store',
  'DE': 'Germany',
  'US': 'United States',
  'GB': 'United Kingdom',
  'FR': 'France',
  'AT': 'Austria',
  'CH': 'Switzerland',
  'JP': 'Japan',
  'NL': 'Netherlands',
  'ES': 'Spain',
  'IT': 'Italy',
};

class DemoAdApp {
  const DemoAdApp(this.appId, this.name, this.platform);
  final String appId;
  final String name;
  final String platform;
}

class DemoAdRow {
  const DemoAdRow(this.date, this.appId, this.platform, this.counts);
  final DateTime date;
  final String appId;
  final String platform;
  final AdCounts counts;
}

class DemoOverview {
  const DemoOverview({
    required this.mrr,
    required this.activeSubscriptions,
    required this.activeCustomers28d,
    required this.revenue28d,
  });
  final double mrr;
  final double activeSubscriptions;
  final double activeCustomers28d;
  final double revenue28d;
}

/// Produktkennung [product] (`demo.…`) mit dem Präfix eines Demo-Projekts.
String demoProduct(String product, String prefix) =>
    product.startsWith('demo.') ? '$prefix.${product.substring(5)}' : product;

/// Demo-Kennzahlen: der Gesamtstand ([DemoData]) oder ein Projekt ([DemoProject]).
mixin DemoRcData {
  DateTime get today;

  /// Tägliche Rohreihen je Kennzahl (UTC-Tage, Lücken = fehlender Schlüssel).
  Map<RcMetric, Map<DateTime, double>> get rcDaily;
  DemoOverview get overview;

  /// Präfix der Produktkennungen.
  String get productPrefix => 'demo';

  /// Verhältnis der Churn-Rate zur Grundrate.
  double get churnFactor => 1;

  String _generic(String value) =>
      value.startsWith('$productPrefix.') ? 'demo.${value.substring(productPrefix.length + 1)}' : value;

  /// RevenueCat-Reihe in nativer Auflösung (wie die API: Summen für
  /// Flussgrößen, Periodenende für Bestände, Rate je Periode).
  ///
  /// [filter]: deterministische Anteile je Store/Land/Produkt
  /// ([demoFilterWeights]); Summe über alle Werte einer Dimension = ungefiltert.
  /// Quoten (Churn, ARPU) bleiben unverändert.
  List<SeriesPoint> rcSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
  }) {
    final def = rcMetricDefs[metric]!;
    final options = filterOptions(metric);
    var share = 1.0;
    final rate = metric == RcMetric.churn || metric == RcMetric.arpu;
    for (final e in filter.values.entries) {
      if (!options.supports(e.key) || rate) continue;
      share *= demoFilterWeights[e.key]![_generic(e.value)] ?? 0;
    }
    final source = rcDaily[chartMetricFor(metric)]!;
    final yesterday = today.subtract(const Duration(days: 1));
    final points = <SeriesPoint>[];
    for (final start in bucketsIn(range, resolution)) {
      final end = switch (resolution) {
        Resolution.day => start,
        Resolution.week => start.add(const Duration(days: 6)),
        Resolution.month => lastDayOfMonth(start),
      };
      // Unvollständige Randperioden (Ende nach gestern) liefert RevenueCat als incomplete.
      if (end.isAfter(yesterday)) continue;
      final days = daysIn(DateRange(start, end)).where(source.containsKey).toList();
      if (days.isEmpty) continue;
      double value;
      switch (metric) {
        case RcMetric.churn:
          final rand = DemoRandom(start.millisecondsSinceEpoch ~/ 86400000);
          final base = switch (resolution) {
            Resolution.day => 0.16,
            Resolution.week => 1.1,
            Resolution.month => 4.3,
          };
          value = double.parse((base * churnFactor * (0.85 + rand.next() * 0.3)).toStringAsFixed(2));
        case RcMetric.arpu:
          if (!start.add(const Duration(days: 31)).isBefore(today)) continue;
          value = days.map((d) => source[d]!).reduce((a, b) => a + b) / days.length;
        default:
          value = def.aggregate == RcAggregate.last || def.aggregate == RcAggregate.none
              ? source[days.last]!
              : days.map((d) => source[d]!).reduce((a, b) => a + b);
      }
      final rounded = double.parse(value.toStringAsFixed(2));
      points.add(SeriesPoint(start, share == 1 ? rounded : rounded * share));
    }
    return points;
  }

  /// Angebotene Filter wie bei der API (Live-Prüfung 1.2): Neue/Aktive Kunden
  /// nur Land (`country`), MRR/Abos/Churn/ARPU Land über `first_country`.
  RcChartFilterOptions filterOptions(RcMetric metric) {
    final chart = rcMetricDefs[chartMetricFor(metric)]!.chart;
    List<RcFilterValue> values(RcFilterDimension d) => [
      for (final k in demoFilterWeights[d]!.keys)
        d == RcFilterDimension.product
            ? RcFilterValue(demoProduct(k, productPrefix), demoProduct(k, productPrefix))
            : RcFilterValue(k, demoFilterNames[k] ?? k),
    ];
    final countryOnly = chart == 'customers_new' || chart == 'customers_active';
    return RcChartFilterOptions({
      if (!countryOnly) RcFilterDimension.store: RcFilterSpec('store', values(RcFilterDimension.store)),
      RcFilterDimension.country: RcFilterSpec(
        chart == 'revenue' || countryOnly ? 'country' : 'first_country',
        values(RcFilterDimension.country),
      ),
      if (!countryOnly) RcFilterDimension.product: RcFilterSpec('product_id', values(RcFilterDimension.product)),
    });
  }

  /// Heute-Wert wie im Mockup (`todayFigures`): Vorwochentag × Tagesanteil ×
  /// deterministische Abweichung je Tag; Delta gegen den Vorwochenwert bis
  /// zur gleichen Uhrzeit.
  ({double value, double previous}) rcToday(DateTime now) {
    final t = today;
    final frac = (now.toUtc().difference(t).inMilliseconds / 86400000).clamp(0.0, 1.0);
    final rnd = DemoRandom((t.millisecondsSinceEpoch ~/ 86400000) ^ 0x5eed);
    final previous = (rcDaily[RcMetric.gross]![t.subtract(const Duration(days: 7))] ?? 0) * frac;
    return (value: previous * (0.85 + rnd.next() * 0.4), previous: previous);
  }
}

/// Ein RevenueCat-Projekt im Demo-Modus. Die Projekte zusammen ergeben genau
/// den Gesamtstand in [DemoData].
class DemoProject with DemoRcData {
  DemoProject({
    required this.included,
    required this.today,
    required this.rcDaily,
    required this.overview,
    required this.transactions,
    required this.customers,
    required this.productPrefix,
    required this.churnFactor,
  });

  final IncludedProject included;
  String get id => included.id;
  @override
  final DateTime today;
  @override
  final Map<RcMetric, Map<DateTime, double>> rcDaily;
  @override
  final DemoOverview overview;
  final List<TxRow> transactions;
  final List<DemoCustomer> customers;
  @override
  final String productPrefix;
  @override
  final double churnFactor;
}

/// Kennzeichnet das mitgelieferte Demo-Icon (kein Abruf).
const demoIconUrl = 'demo:icon';

class DemoData with DemoRcData {
  DemoData({
    required this.today,
    required this.rcDaily,
    required this.overview,
    required this.transactions,
    required this.adApps,
    required this.adRows,
    required this.adCoveredDays,
    required this.adProvisionalDays,
    this.customers = const [],
    this.projects = const [],
  });

  @override
  final DateTime today;

  /// RevenueCat-Projekte in Anzeigereihenfolge; [transactions], [customers]
  /// und [rcDaily] enthalten den Stand aller Projekte.
  final List<DemoProject> projects;

  /// Demo-Kunden (customer-lifecycle-view D8), passend zu [transactions]
  /// (gleiche `customerRef`).
  final List<DemoCustomer> customers;

  @override
  final Map<RcMetric, Map<DateTime, double>> rcDaily;
  @override
  final DemoOverview overview;
  final List<TxRow> transactions;
  final List<DemoAdApp> adApps;

  /// Werte ganzer Tage, auch für heute; den Stand zu einer Uhrzeit liefert [adAt].
  final List<DemoAdRow> adRows;
  final Set<DateTime> adCoveredDays;
  final Set<DateTime> adProvisionalDays;

  static const currency = 'EUR';
  static const publisherId = 'pub-0000000000000000';
  static const adTimeZone = 'America/Los_Angeles';

  /// AdMob-Stand zur Uhrzeit [now]: Der laufende Kontotag ([adTimeZone])
  /// wächst mit dem vergangenen Anteil des Tages, spätere Tage gibt es noch nicht.
  DemoAdState adAt(DateTime now) {
    final day = todayInZone(adTimeZone, now);
    final share = elapsedDayShare(adTimeZone, day, now);
    int part(int v) => (v * share).round();
    return DemoAdState(
      today: day,
      covered: {
        for (final d in adCoveredDays)
          if (!d.isAfter(day)) d,
      },
      provisional: {
        for (final d in adCoveredDays)
          if (!d.isAfter(day) && !d.isBefore(day.subtract(const Duration(days: 6)))) d,
      },
      rows: [
        for (final r in adRows)
          if (r.date.isBefore(day))
            r
          else if (r.date == day)
            DemoAdRow(
              r.date,
              r.appId,
              r.platform,
              AdCounts(
                earningsMicros: part(r.counts.earningsMicros),
                impressions: part(r.counts.impressions),
                requests: part(r.counts.requests),
                matched: part(r.counts.matched),
                clicks: part(r.counts.clicks),
              ),
            ),
      ],
    );
  }

  /// Tageswerte der gewählten Apps (ganze Tage), summiert über Apps und Plattformen.
  Map<DateTime, AdCounts> adDays(Set<String> selectedApps) => _sumAdDays(adRows, adCoveredDays, selectedApps);

  static Map<DateTime, AdCounts> _sumAdDays(List<DemoAdRow> rows, Set<DateTime> covered, Set<String> selectedApps) {
    final result = <DateTime, AdCounts>{for (final d in covered) d: AdCounts.zero};
    for (final r in rows) {
      if (!selectedApps.contains(r.appId)) continue;
      final c = r.counts;
      final platformCounts = AdCounts(
        earningsMicros: c.earningsMicros,
        androidMicros: r.platform == 'ANDROID' ? c.earningsMicros : 0,
        iosMicros: r.platform == 'IOS' ? c.earningsMicros : 0,
        impressions: c.impressions,
        requests: c.requests,
        matched: c.matched,
        clicks: c.clicks,
      );
      result[r.date] = (result[r.date] ?? AdCounts.zero) + platformCounts;
    }
    return result;
  }
}

/// AdMob-Demodaten zu einer Uhrzeit.
class DemoAdState {
  const DemoAdState({required this.today, required this.rows, required this.covered, required this.provisional});

  /// Laufender Tag in der Kontozeitzone.
  final DateTime today;
  final List<DemoAdRow> rows;
  final Set<DateTime> covered;
  final Set<DateTime> provisional;

  /// Tageswerte der gewählten Apps, summiert über Apps und Plattformen.
  Map<DateTime, AdCounts> days(Set<String> selectedApps) => DemoData._sumAdDays(rows, covered, selectedApps);
}

DemoData generateDemoData({required String appVersion, required DateTime now}) {
  final today = dateOnly(now);
  final seed = demoSeed(appVersion, today);
  final rand = DemoRandom(seed);
  // Eigene Zufallsfolge für die Tage vor den letzten 25 (AdMob: 24) Monaten:
  // Deren Zahl hängt vom Kalendermonat ab und soll die übrigen Werte nicht ändern.
  final earlyRand = DemoRandom(seed ^ 0x1a57);
  // Ab 1. Januar des vorletzten Jahres, damit „Letztes Jahr“ samt Vergleich
  // abgedeckt ist, mindestens aber 25 Monate.
  final yearStart = DateTime.utc(today.year - 2, 1, 1);
  final months25 = addMonths(DateTime.utc(today.year, today.month, 1), -25);
  final start = months25.isBefore(yearStart) ? months25 : yearStart;
  // Lücken im Dezember des vorletzten Jahres: immer in den letzten 24 Monaten
  // (Analyse), aber weder in „Letztes Jahr“ noch im Vergleich von „Dieses Jahr“.
  DateTime gapDay(int day) => DateTime.utc(today.year - 2, 12, day);
  final allDays = daysIn(DateRange(start, today.subtract(const Duration(days: 1)))).toList();
  // Tag 0 des Wachstums liegt 25 Monate zurück, frühere Tage zählen negativ.
  final early = months25.difference(start).inDays;
  final n = allDays.length - early;

  double season(DateTime d) => 1 + 0.12 * math.sin((d.month - 3) / 12 * 2 * math.pi) + (d.month == 12 ? 0.18 : 0);
  double weekday(DateTime d) => d.weekday >= DateTime.saturday ? 1.22 : (d.weekday == DateTime.monday ? 0.92 : 1.0);

  final gross = <DateTime, double>{};
  final mrr = <DateTime, double>{};
  final subs = <DateTime, double>{};
  final newCustomers = <DateTime, double>{};
  final arpu = <DateTime, double>{};
  final activeCustomers = <DateTime, double>{};
  // Zwei einzelne Lücken in der RevenueCat-Umsatzreihe.
  final rcGaps = {gapDay(9), gapDay(10)};

  for (var i = -early; i < n; i++) {
    final d = allDays[i + early];
    final r = i < 0 ? earlyRand : rand;
    final growth = 1 + i / n * 1.4;
    final noise = 1 + r.gaussian() * 0.12;
    final dayRevenue = math.max(0.0, 38 * growth * season(d) * weekday(d) * noise);
    if (!rcGaps.contains(d)) gross[d] = double.parse(dayRevenue.toStringAsFixed(2));
    mrr[d] = double.parse((620 * growth * (1 + r.gaussian() * 0.01)).toStringAsFixed(2));
    subs[d] = (140 * growth).roundToDouble();
    newCustomers[d] = math.max(0, (22 * growth * weekday(d) * (1 + r.gaussian() * 0.2)).roundToDouble());
    arpu[d] = double.parse((1.15 + 0.25 * (i / n) + r.gaussian() * 0.05).toStringAsFixed(2));
    if (i >= n - 28) activeCustomers[d] = (1350 * growth * weekday(d) * (1 + r.gaussian() * 0.04)).roundToDouble();
  }

  // AdMob: drei Apps (Android, iOS, eine Lite-App), Lücke von drei Tagen, vorläufige letzte 7 Tage.
  const apps = [
    DemoAdApp('ca-app-pub-0000000000000000~1000000001', 'Demo Tracker', 'ANDROID'),
    DemoAdApp('ca-app-pub-0000000000000000~1000000002', 'Demo Tracker', 'IOS'),
    DemoAdApp('ca-app-pub-0000000000000000~1000000003', 'Demo Lite', 'ANDROID'),
  ];
  final adRows = <DemoAdRow>[];
  final covered = <DateTime>{};
  final provisional = <DateTime>{};
  final adDaysAll = daysIn(DateRange(yearStart, today)).toList();
  final adGap = {gapDay(15), gapDay(16), gapDay(17)};
  final adEarly = addMonths(DateTime.utc(today.year, today.month, 1), -24).difference(yearStart).inDays;
  final adN = adDaysAll.length - adEarly;
  for (var i = -adEarly; i < adN; i++) {
    final d = adDaysAll[i + adEarly];
    final r = i < 0 ? earlyRand : rand;
    if (adGap.contains(d)) continue;
    covered.add(d);
    if (!d.isBefore(today.subtract(const Duration(days: 6)))) provisional.add(d);
    for (final (idx, app) in apps.indexed) {
      final scale = [1.0, 0.7, 0.25][idx] * (1 + i / adN * 0.9) * season(d);
      final requests = math.max(0, (5200 * scale * (1 + r.gaussian() * 0.08)).round());
      final matched = (requests * (0.86 + r.next() * 0.08)).round();
      final impressions = (matched * (0.62 + r.next() * 0.12)).round();
      final clicks = (impressions * (0.008 + r.next() * 0.006)).round();
      final ecpm = (app.platform == 'IOS' ? 2.1 : 1.45) * (1 + r.gaussian() * 0.1);
      final micros = math.max(0, (impressions / 1000 * ecpm * 1e6).round());
      adRows.add(
        DemoAdRow(
          d,
          app.appId,
          app.platform,
          AdCounts(
            earningsMicros: micros,
            impressions: impressions,
            requests: requests,
            matched: matched,
            clicks: clicks,
          ),
        ),
      );
    }
  }

  final baseTransactions = _transactions(rand, today);
  final baseCustomers = _customers(baseTransactions, today);
  final last28 = gross.entries
      .where((e) => !e.key.isBefore(today.subtract(const Duration(days: 28))))
      .map((e) => e.value);
  final daily = {
    RcMetric.gross: gross,
    RcMetric.newCustomers: newCustomers,
    RcMetric.activeCustomers: activeCustomers,
    RcMetric.mrr: mrr,
    RcMetric.subscriptions: subs,
    RcMetric.churn: {for (final d in allDays) d: 0.0},
    RcMetric.arpu: arpu,
  };
  final overview = DemoOverview(
    mrr: mrr[allDays.last]!,
    activeSubscriptions: subs[allDays.last]!,
    activeCustomers28d: (activeCustomers.values.fold<double>(0, (a, b) => a + b) / 28 * 2.6).roundToDouble(),
    revenue28d: double.parse(last28.fold<double>(0, (a, b) => a + b).toStringAsFixed(2)),
  );
  final projects = _projects(today, daily, overview, baseTransactions, baseCustomers);
  return DemoData(
    today: today,
    rcDaily: daily,
    overview: overview,
    transactions: [for (final p in projects) ...p.transactions]
      ..sort((a, b) {
        final byTime = b.purchasedAt.compareTo(a.purchasedAt);
        return byTime != 0 ? byTime : a.transactionId.compareTo(b.transactionId);
      }),
    adApps: apps,
    adRows: adRows,
    adCoveredDays: covered,
    adProvisionalDays: provisional,
    customers: [for (final p in projects) ...p.customers],
    projects: projects,
  );
}

/// Teilt den Gesamtstand auf zwei Projekte auf: „Demo Tracker“ mit Icon und
/// „Demo Lite“ ohne. Der zweite Anteil ist jeweils der Rest, damit die Summe
/// der Projekte den Gesamtstand ergibt. Kunden (und ihre Käufe) gehören fest
/// zu einem Projekt. Raten sind je Projekt eigene Werte.
List<DemoProject> _projects(
  DateTime today,
  Map<RcMetric, Map<DateTime, double>> total,
  DemoOverview overview,
  List<TxRow> transactions,
  List<DemoCustomer> customers,
) {
  const main = IncludedProject(
    id: 'demo-tracker',
    name: 'Demo Tracker',
    iconUrl: demoIconUrl,
    iconUrlLarge: demoIconUrl,
  );
  const second = IncludedProject(id: 'demo-lite', name: 'Demo Lite');
  double cents(double v) => double.parse(v.toStringAsFixed(2));
  final mainDaily = <RcMetric, Map<DateTime, double>>{};
  final secondDaily = <RcMetric, Map<DateTime, double>>{};
  for (final e in total.entries) {
    final a = mainDaily[e.key] = {};
    final b = secondDaily[e.key] = {};
    for (final d in e.value.entries) {
      final v = d.value;
      switch (chartMetricFor(e.key)) {
        case RcMetric.churn:
          a[d.key] = b[d.key] = v;
        case RcMetric.arpu:
          a[d.key] = cents(v * 1.08);
          b[d.key] = cents(v * 0.81);
        case RcMetric.gross || RcMetric.net:
          final share = 0.6 + 0.16 * DemoRandom((d.key.millisecondsSinceEpoch ~/ 86400000) ^ 0x2a11).next();
          a[d.key] = cents(v * share);
          b[d.key] = cents(v - a[d.key]!);
        case RcMetric.mrr || RcMetric.arr:
          a[d.key] = cents(v * 0.69);
          b[d.key] = cents(v - a[d.key]!);
        case RcMetric.newCustomers || RcMetric.activeCustomers || RcMetric.subscriptions:
          a[d.key] = (v * 0.64).roundToDouble();
          b[d.key] = v - a[d.key]!;
      }
    }
  }
  final mainOverview = DemoOverview(
    mrr: cents(overview.mrr * 0.69),
    activeSubscriptions: (overview.activeSubscriptions * 0.64).roundToDouble(),
    activeCustomers28d: (overview.activeCustomers28d * 0.64).roundToDouble(),
    revenue28d: cents(overview.revenue28d * 0.68),
  );
  final secondRefs = {for (var k = 2; k < demoCustomerCount; k += 3) customerRef(demoCustomerId(k))};
  const prefix = 'lite';
  String rename(String product) => demoProduct(product, prefix);
  return [
    DemoProject(
      included: second,
      today: today,
      rcDaily: secondDaily,
      overview: DemoOverview(
        mrr: cents(overview.mrr - mainOverview.mrr),
        activeSubscriptions: overview.activeSubscriptions - mainOverview.activeSubscriptions,
        activeCustomers28d: overview.activeCustomers28d - mainOverview.activeCustomers28d,
        revenue28d: cents(overview.revenue28d - mainOverview.revenue28d),
      ),
      transactions: [
        for (final t in transactions)
          if (secondRefs.contains(t.customerRef)) t.copyWith(project: second.id, product: rename(t.product)),
      ],
      customers: [
        for (final c in customers)
          if (secondRefs.contains(customerRef(c.appUserId)))
            DemoCustomer(
              c.appUserId,
              [for (final s in c.subscriptions) s.withProduct(rename(s.productId))],
              [
                for (final e in c.events)
                  LifecycleEvent(
                    type: e.type,
                    at: e.at,
                    subscriptionId: e.subscriptionId,
                    productId: e.productId == null ? null : rename(e.productId!),
                    newProductId: e.newProductId == null ? null : rename(e.newProductId!),
                    cancelReason: e.cancelReason,
                    expirationReason: e.expirationReason,
                  ),
              ],
              c.usage,
            ),
      ],
      productPrefix: prefix,
      churnFactor: 1.3,
    ),
    DemoProject(
      included: main,
      today: today,
      rcDaily: mainDaily,
      overview: mainOverview,
      transactions: [
        for (final t in transactions)
          if (!secondRefs.contains(t.customerRef)) t.copyWith(project: main.id),
      ],
      customers: [
        for (final c in customers)
          if (!secondRefs.contains(customerRef(c.appUserId))) c,
      ],
      productPrefix: 'demo',
      churnFactor: 0.9,
    ),
  ];
}

List<TxRow> _transactions(DemoRandom rand, DateTime today) {
  const products = [
    ('demo.monthly', 4.99, 'EUR'),
    ('demo.annual', 39.99, 'EUR'),
    ('demo.monthly', 5.49, 'USD'),
    ('demo.annual', 6000.0, 'JPY'),
    ('demo.lifetime', 79.99, 'EUR'),
  ];
  const countries = ['DE', 'AT', 'CH', 'FR', 'US', 'GB', 'JP', 'NL', 'ES', 'IT'];
  const stores = ['app_store', 'play_store'];
  final rows = <TxRow>[];
  for (var i = 0; i < 420; i++) {
    final daysAgo = (math.pow(rand.next(), 1.6) * 400).floor();
    final t = today.subtract(Duration(days: daysAgo, minutes: rand.nextInt(1440))).add(const Duration(hours: 0));
    final purchased = daysAgo == 0 ? today.add(Duration(minutes: rand.nextInt(600))) : t;
    final (product, price, currency) = products[rand.nextInt(products.length)];
    final roll = rand.next();
    final type = product == 'demo.lifetime'
        ? TxType.nonRenewing
        : roll < 0.55
        ? TxType.renewal
        : roll < 0.85
        ? TxType.initialPurchase
        : roll < 0.92
        ? TxType.productChange
        : TxType.unknown;
    final refunded = rand.next() < 0.04;
    final store = stores[rand.nextInt(2)];
    final country = currency == 'JPY' ? 'JP' : (currency == 'USD' ? 'US' : countries[rand.nextInt(4)]);
    final id = 'demo-${i.toString().padLeft(4, '0')}';
    final tax = currency == 'EUR' ? double.parse((price - price / 1.19).toStringAsFixed(2)) : null;
    final commission = double.parse((price * 0.15).toStringAsFixed(2));
    rows.add(
      TxRow(
        publicId: publicTxId(store, id),
        transactionId: id,
        customerRef: customerRef(demoCustomerId(i % demoCustomerCount)),
        product: product,
        purchasedAt: purchased,
        store: store,
        type: refunded ? TxType.refund : type,
        country: country,
        amount: price,
        currency: currency,
        amountReport: currency == 'EUR' ? price : null,
        reportCurrency: 'EUR',
        status: refunded ? TxStatus.refunded : TxStatus.paid,
        subscriptionId: product == 'demo.lifetime' ? 'demo-purchase-$i' : 'demo-sub-${i % demoCustomerCount}-$product',
        expirationAt: product == 'demo.lifetime'
            ? null
            : purchased.add(Duration(days: product == 'demo.annual' ? 365 : 30)),
        effectiveExpirationAt: null,
        gross: price,
        tax: tax,
        commission: commission,
        proceeds: double.parse((price - (tax ?? 0) - commission).toStringAsFixed(2)),
        subscription: {
          'status': daysAgo < 30 ? 'active' : 'expired',
          'auto_renewal_status': daysAgo < 30 ? 'will_renew' : 'will_not_renew',
          'gives_access': daysAgo < 30,
        },
        event: type == TxType.unknown ? null : {'type': txTypeCode(type)},
        updatedAt: today,
      ),
    );
  }
  rows.sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));
  return rows;
}

/// Zahl der Demo-Kunden (D8).
const demoCustomerCount = 300;

/// Kennung des Demo-Kunden [k]; einige im Format anonymer RevenueCat-IDs.
String demoCustomerId(int k) => k % 4 == 3
    ? '\$RCAnonymousID:demo${(k * 7919 % 100000).toString().padLeft(5, '0')}'
    : 'demo_user_${k.toString().padLeft(3, '0')}';

/// Ein Demo-Kunde mit Abos, Lebenszyklus-Events und letzter Nutzung.
class DemoCustomer {
  const DemoCustomer(this.appUserId, this.subscriptions, this.events, this.usage);
  final String appUserId;
  final List<CustomerSubscription> subscriptions;
  final List<LifecycleEvent> events;

  /// null: keine Nutzungsdaten bekannt.
  final CustomerUsage? usage;
}

/// Letzte Nutzung des Demo-Kunden [k], nur abhängig von Kunde und Tag. [rows]
/// sind seine Käufe, älteste zuerst. Wer erst heute gekauft hat, bekommt keine:
/// Der Kauf kann später am Tag liegen als die aktuelle Uhrzeit.
CustomerUsage? _usage(int k, List<TxRow> rows, String store, DateTime today) {
  final first = rows.first.purchasedAt;
  if (k % 11 == 10 || !first.isBefore(today)) return null;
  final rand = DemoRandom(k ^ 0x15ea);
  final from = rows.lastWhere((r) => r.purchasedAt.isBefore(today)).purchasedAt;
  // Meist kurz vor heute, selten schon kurz nach dem letzten Kauf.
  final back = today.difference(from).inMinutes * math.pow(rand.next(), 3);
  final home = rows.lastWhere((r) => r.country != null, orElse: () => rows.last).country;
  const travel = ['ES', 'IT', 'FR', 'PT'];
  final ios = store == 'app_store';
  return CustomerUsage(
    lastSeenAt: today.subtract(Duration(minutes: back.floor())),
    country: k % 7 == 6 ? travel.firstWhere((c) => c != home) : home,
    appVersion: const ['2.4.0', '2.4.0', '2.3.1', '2.2.8'][rand.nextInt(4)],
    platform: ios ? 'iOS' : 'android',
    platformVersion: ios
        ? const ['Version 27.2.1 (Build 24B156)', 'Version 27.1 (Build 24A335)', 'Version 26.5 (Build 23F79)'][rand
              .nextInt(3)]
        : const ['37', '36', '35'][rand.nextInt(3)],
  );
}

/// Leitet aus den Demo-Transaktionen je Kunde Abos ab und weist ihnen
/// deterministisch Zustände zu, sodass jeder Zustand vorkommt (Testphase,
/// gekündigt, Grace Period, Billing Retry, Pause, Ablauf aus beiden Gründen,
/// Produktwechsel, Wiederaufnahme, nur Einmalkauf).
List<DemoCustomer> _customers(List<TxRow> transactions, DateTime today) {
  final byRef = <String, List<TxRow>>{};
  for (final t in transactions) {
    (byRef[t.customerRef] ??= []).add(t);
  }
  final result = <DemoCustomer>[];
  for (var k = 0; k < demoCustomerCount; k++) {
    final id = demoCustomerId(k);
    final rows = [...?byRef[customerRef(id)]]..sort((a, b) => a.purchasedAt.compareTo(b.purchasedAt));
    if (rows.isEmpty) continue;
    final subs = <CustomerSubscription>[];
    final events = <LifecycleEvent>[];
    // Abo-Zeiträume: je Produkt, neues Abo nach einer Lücke (Wiederaufnahme).
    final spans = <(String product, String store, DateTime start, DateTime last, Duration period)>[];
    for (final r in rows.where((r) => r.type != TxType.nonRenewing && r.product != 'demo.lifetime')) {
      final period = Duration(days: r.product == 'demo.annual' ? 365 : 30);
      final i = spans.lastIndexWhere((s) => s.$1 == r.product);
      if (i >= 0 && r.purchasedAt.difference(spans[i].$4) <= period + const Duration(days: 15)) {
        spans[i] = (spans[i].$1, spans[i].$2, spans[i].$3, r.purchasedAt, period);
      } else {
        spans.add((r.product, r.store, r.purchasedAt, r.purchasedAt, period));
      }
    }
    spans.sort((a, b) => a.$3.compareTo(b.$3));
    for (var j = 0; j < spans.length; j++) {
      final (product, store, start, last, period) = spans[j];
      final subId = 'demo-sub-$k-$product${j == 0 ? '' : '-$j'}';
      final latest = j == spans.length - 1;
      var end = last.add(period);
      // Ein späteres Abo beendet das frühere: Produktwechsel.
      if (!latest && spans[j + 1].$3.isBefore(end)) {
        end = spans[j + 1].$3;
        events.add(
          LifecycleEvent(
            type: LifecycleType.productChange,
            at: end,
            subscriptionId: subId,
            productId: product,
            newProductId: spans[j + 1].$1,
          ),
        );
      }
      var status = 'active';
      var renew = 'will_renew';
      var access = true;
      if (!end.isAfter(today)) {
        status = 'expired';
        renew = 'will_not_renew';
        access = false;
        final reason = switch (k % 3) {
          0 => 'UNSUBSCRIBE',
          1 => 'BILLING_ERROR',
          _ => null,
        };
        if (reason != null && !events.any((e) => e.subscriptionId == subId)) {
          events
            ..add(
              LifecycleEvent(
                type: LifecycleType.cancellation,
                at: end.subtract(Duration(days: 3 + k % 9)),
                subscriptionId: subId,
                productId: product,
                cancelReason: reason,
              ),
            )
            ..add(
              LifecycleEvent(
                type: LifecycleType.expiration,
                at: end,
                subscriptionId: subId,
                productId: product,
                expirationReason: reason,
              ),
            );
        }
      } else if (latest) {
        switch (k % 13) {
          case 1 || 6:
            renew = 'will_not_renew';
            events.add(
              LifecycleEvent(
                type: LifecycleType.cancellation,
                at: today.subtract(Duration(days: 1 + k % 5)),
                subscriptionId: subId,
                productId: product,
                cancelReason: 'UNSUBSCRIBE',
              ),
            );
          case 2:
            status = 'in_grace_period';
            events.add(
              LifecycleEvent(
                type: LifecycleType.billingIssue,
                at: today.subtract(const Duration(days: 2)),
                subscriptionId: subId,
              ),
            );
          case 3:
            status = 'in_billing_retry';
            access = false;
            events.add(
              LifecycleEvent(
                type: LifecycleType.billingIssue,
                at: today.subtract(const Duration(days: 9)),
                subscriptionId: subId,
              ),
            );
          case 4:
            status = 'paused';
            access = false;
            events.add(
              LifecycleEvent(
                type: LifecycleType.paused,
                at: today.subtract(const Duration(days: 12)),
                subscriptionId: subId,
              ),
            );
          case 5:
            status = 'trialing';
          case 7:
            // Kündigung zurückgenommen.
            events
              ..add(
                LifecycleEvent(
                  type: LifecycleType.cancellation,
                  at: today.subtract(const Duration(days: 8)),
                  subscriptionId: subId,
                  cancelReason: 'UNSUBSCRIBE',
                ),
              )
              ..add(
                LifecycleEvent(
                  type: LifecycleType.uncancellation,
                  at: today.subtract(const Duration(days: 6)),
                  subscriptionId: subId,
                ),
              );
        }
      }
      subs.add(
        CustomerSubscription(
          id: subId,
          storeSubscriptionId: subId,
          productId: product,
          store: store,
          status: status,
          autoRenewalStatus: renew,
          givesAccess: access,
          startsAt: start,
          currentPeriodEndsAt: end,
          endsAt: end,
        ),
      );
    }
    events.sort((a, b) => a.at.compareTo(b.at));
    // Store des Kunden wie im Kundenbestand; ohne Abo der des letzten Kaufs.
    final store = deriveCustomer(subscriptions: subs, events: events, hasPurchases: true, now: today)?.store;
    result.add(DemoCustomer(id, subs, events, _usage(k, rows, store ?? rows.last.store, today)));
  }
  return result;
}
