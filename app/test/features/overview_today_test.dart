// Vergleich der Heute-Summe und Umsatzbasis der Übersicht (period-comparison, combined-overview).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/net_model.dart';

import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import '../helpers/overview_harness.dart';

void main() {
  late AppDatabase db;
  late FakeClock clock;
  final now = DateTime.utc(2026, 8, 15, 12);
  final today = DateTime.utc(2026, 8, 15);
  final lastWeek = DateTime.utc(2026, 8, 8);
  final yesterday = DateTime.utc(2026, 8, 14);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock(now);
  });
  tearDown(() => db.close());

  FakeAdRepo ads({Map<DateTime, double> override = const {}, String timeZone = 'UTC'}) => FakeAdRepo(
    days: adDaysOf(to: today, override: override),
    lastOk: now,
    timeZone: timeZone,
  );
  String? delta(WidgetTester t) {
    final f = inKey('today-delta', find.byKey(const ValueKey('approx-delta')));
    return f.evaluate().isEmpty ? null : t.widget<Text>(f).data;
  }

  group('Vergleich der Heute-Summe', () {
    testWidgets('Vergleich am Mittag: 60 € gegen näherungsweise 50 €', (t) async {
      final semantics = t.ensureSemantics();
      // RevenueCat 50 gegen 45, AdMob 10 gegen die Hälfte von 10 (12:00 UTC).
      final rc = FakeRcRepo(now)
        ..todayValue = 50
        ..todayPrevious = 45;
      await pumpOverview(
        t,
        db: db,
        clock: clock,
        rc: rc,
        ad: ads(override: {today: 10, lastWeek: 10}),
      );
      expect(textOf(t, 'today-total'), '€60.00');
      expect(delta(t), 'approx. ▲ €10.00 (20%)');
      expect(inKey('today-delta', find.text('vs. last week, same time')), findsOneWidget);
      // Rechts neben der Summe, auf gleicher Höhe.
      final total = t.getRect(find.byKey(const ValueKey('today-total')));
      final cmp = t.getRect(find.byKey(const ValueKey('today-delta')));
      expect(cmp.left, greaterThan(total.right));
      expect(cmp.center.dy, closeTo(total.center.dy, 1));
      expect(
        find.bySemanticsLabel(RegExp(r'Up €10\.00 \(20%\), approximate, vs\. last week, same time')),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('Rückgang; RevenueCat-Prozent nutzt denselben Vergleichswert', (t) async {
      final rc = FakeRcRepo(now)
        ..todayValue = 30
        ..todayPrevious = 40;
      await pumpOverview(t, db: db, clock: clock, rc: rc);
      expect(delta(t), 'approx. ▼ €10.00 (25%)');
      expect(textOf(t, 'today-rc-delta'), '▼ 25%');
    });

    testWidgets('Vorwoche ohne Umsatz: Betrag ohne Prozent, Anteil weiter „–“', (t) async {
      final rc = FakeRcRepo(now)
        ..todayValue = 12
        ..todayPrevious = 0;
      await pumpOverview(t, db: db, clock: clock, rc: rc);
      expect(delta(t), 'approx. ▲ €12.00');
      expect(textOf(t, 'today-rc-delta'), '–');
    });

    testWidgets('Beide Werte null: unverändert', (t) async {
      final rc = FakeRcRepo(now)
        ..todayValue = 0
        ..todayPrevious = 0;
      await pumpOverview(t, db: db, clock: clock, rc: rc);
      expect(delta(t), 'unchanged');
    });

    testWidgets('Heute am Nachmittag: Stand je Quelle, AdMob vorläufig ohne eigenes Delta', (t) async {
      final rc = FakeRcRepo(now)..todayPrevious = 10;
      final ad = ads()..lastOk = now.subtract(const Duration(minutes: 10));
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad);
      expect(textOf(t, 'today-asof'), startsWith('As of '));
      expect(textOf(t, 'today-ad-asof'), startsWith('As of '));
      expect(textOf(t, 'today-ad-asof'), isNot(textOf(t, 'today-asof')));
      expect(inKey('today-ad', find.byKey(const ValueKey('today-provisional'))), findsOneWidget);
      expect(inKey('today-ad', find.textContaining('▲')), findsNothing);
      expect(delta(t), isNotNull);
    });

    testWidgets('Grundlage fehlt: kein AdMob-Wert der Vorwoche → kein Vergleich', (t) async {
      final rc = FakeRcRepo(now)..todayPrevious = 10;
      final ad = ads();
      ad.days.remove(lastWeek);
      await pumpOverview(t, db: db, clock: clock, rc: rc, ad: ad);
      expect(textOf(t, 'today-total'), '€13.50');
      expect(delta(t), isNull);
      expect(textOf(t, 'today-rc-delta'), '▲ 25%');
    });

    testWidgets('Näherung erklären: Info-Sheet nennt die Berechnung für AdMob nur mit AdMob', (t) async {
      await pumpOverview(t, db: db, clock: clock, rc: FakeRcRepo(now), ad: ads());
      await t.tap(find.byKey(const ValueKey('today-info')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('overview-sheet')), findsNothing);
      expect(find.textContaining('approximation'), findsOneWidget);
      expect(find.textContaining('AdMob does not provide hourly values'), findsOneWidget);
      expect(find.textContaining('not a payout'), findsOneWidget);
    });

    testWidgets('Info-Sheet ohne AdMob: keine Erklärung zu AdMob', (t) async {
      await pumpOverview(t, db: db, clock: clock, rc: FakeRcRepo(now));
      await t.tap(find.byKey(const ValueKey('today-info')));
      await t.pumpAndSettle();
      expect(find.textContaining('approximation'), findsOneWidget);
      expect(find.textContaining('hourly values'), findsNothing);
    });
  });

  group('Umsatzbasis', () {
    FakeRcRepo rc() => FakeRcRepo(now)
      ..todayValue = 119
      ..todayPrevious = 59.5
      ..valueOf = (_, d, _) => d == yesterday ? 119 : 10;
    FakeAdRepo ad() => ads(override: {yesterday: 5});
    String card(WidgetTester t) => textOf(t, 'period-value', within: 'period-yesterday');

    testWidgets('Auf Netto umstellen: 119 € brutto → 85 € + 5 € = 90 €, ohne Anfrage', (t) async {
      final (r, a) = (rc(), ad());
      final c = await pumpOverview(t, db: db, clock: clock, rc: r, ad: a);
      expect(card(t), '€124.00');
      expect(find.byKey(const ValueKey('today-basis')), findsNothing);
      final (n, refreshes) = (r.log.length, a.refreshes);
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(overviewBasis: RcBasis.net));
      await settleOverview(t);
      expect(card(t), '€90.00');
      expect(inKey('period-yesterday', find.text('€85.00')), findsOneWidget);
      expect(inKey('period-yesterday', find.text('€5.00')), findsOneWidget);
      // Heute: Wert und Vergleichswert netto, Prozent des Anteils unverändert.
      expect(textOf(t, 'today-total'), '€86.00');
      expect(delta(t), 'approx. ▲ €43.00 (100%)');
      expect(textOf(t, 'today-rc-delta'), '▲ 100%');
      expect(textOf(t, 'today-basis'), 'Net (model)');
      expect((r.log.length, a.refreshes), (n, refreshes));
    });

    testWidgets('Netto-Modell ändern wirkt sofort bei Netto, nicht bei Brutto', (t) async {
      final c = await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ad(), basis: RcBasis.net);
      expect(card(t), '€90.00');
      const model = NetModel(vatPercent: 19, storeFeePercent: 30);
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(netModel: model));
      await settleOverview(t);
      expect(card(t), '€75.00'); // 100 × 0,70 + 5
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(overviewBasis: RcBasis.gross));
      await settleOverview(t);
      expect(card(t), '€124.00');
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(netModel: NetModel.defaults));
      await settleOverview(t);
      expect(card(t), '€124.00');
    });

    testWidgets('Übersicht mit Umsatzbasis Netto: Info-Sheet nennt die Prozentsätze', (t) async {
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ad(), basis: RcBasis.net);
      await t.tap(find.byKey(const ValueKey('today-info')));
      await t.pumpAndSettle();
      expect(find.text('RevenueCat share: Net (model)'), findsOneWidget);
      expect(find.textContaining('VAT 19 % · store fee 15 %'), findsOneWidget);
    });

    testWidgets('Nur AdMob: keine Kennzeichnung als Netto', (t) async {
      final a = FakeAdRepo(days: {today: const AdCounts(earningsMicros: 1000000)}, lastOk: now);
      await pumpOverview(t, db: db, clock: clock, ad: a, basis: RcBasis.net);
      expect(find.byKey(const ValueKey('today-basis')), findsNothing);
      expect(textOf(t, 'today-total'), '€1.00');
    });
  });
}
