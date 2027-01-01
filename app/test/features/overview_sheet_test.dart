// Detail-Sheets der Übersicht (combined-overview).
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/metrics.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/revenuecat/rc_detail_page.dart';
import 'package:revenuewatch/repositories/multi_project_repository.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';
import '../helpers/overview_harness.dart';

/// Index aus der Datenbank, ohne Sync.
class _IndexRepo extends IdleTxRepo {
  _IndexRepo(this.dao, {this.complete = true});
  final TxDao dao;
  final bool complete;

  @override
  Future<TxPeriodSummary> summary(TxFilter filter, String currency) => dao.summary(filter, currency);
  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) =>
      dao.page(filter, offset: offset, limit: limit);
  @override
  Future<TxCoverage> coverage() async => TxCoverage(
    lastPayers: null,
    lastComplete: null,
    complete: complete,
    scanPending: !complete,
    scanChecked: 0,
    scanListed: 0,
    running: false,
  );
}

void main() {
  late AppDatabase db;
  late FakeClock clock;
  // Mittwoch, 12:21 UTC.
  final now = DateTime.utc(2026, 8, 12, 12, 21);
  final today = DateTime.utc(2026, 8, 12);
  final yesterday = DateTime.utc(2026, 8, 11);
  String hm(DateTime t) => DateFormat.Hm('en').format(t.toLocal());

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock(now);
  });
  tearDown(() => db.close());

  var n = 0;
  Future<void> tx(TxType type, DateTime at, {String product = 'pro_month', double eur = 10, String status = 'paid'}) =>
      db
          .into(db.rcTransactions)
          .insert(
            RcTransactionsCompanion.insert(
              project: 'p',
              store: 'app_store',
              transactionId: 't${n++}',
              publicId: 'h$n',
              customerRef: 'c',
              product: Value(product),
              purchasedAt: at.toIso8601String(),
              date: isoDate(at),
              type: txTypeCode(type),
              amount: Value(eur),
              currency: const Value('EUR'),
              amountReport: Value(eur),
              reportCurrency: const Value('EUR'),
              status: status,
              updatedAt: at.toIso8601String(),
            ),
          );
  _IndexRepo index({bool complete = true}) => _IndexRepo(TxDao(db, 'p'), complete: complete);
  FakeAdRepo ads() => FakeAdRepo(
    days: adDaysOf(to: today),
    lastOk: now,
  )..provisional = {for (var i = 0; i < 7; i++) today.subtract(Duration(days: i))};
  FakeRcRepo rc() => FakeRcRepo(now)
    ..todayValue = 60
    ..todayPrevious = 50
    ..todayPreviousDay = 100
    ..valueOf = (_, d, _) => d == yesterday ? 119 : 10;

  Future<void> open(WidgetTester t, String key) async {
    await t.tap(find.byKey(ValueKey(key)));
    await t.pumpAndSettle();
    await settleOverview(t);
    expect(find.byKey(const ValueKey('overview-sheet')), findsOneWidget);
  }

  Finder sheet(Finder f) => inKey('overview-sheet', f);
  Finder row(String key, String value) => inKey(key, find.text(value));

  group('Zeitraumkarten', () {
    testWidgets('Karte Gestern antippen: Summe, Vergleich, je Quelle ein Abschnitt', (t) async {
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ads(), tx: index());
      await open(t, 'period-yesterday');
      expect(sheet(find.text('Yesterday')), findsOneWidget);
      expect(textOf(t, 'sheet-total'), '€120.00');
      expect(row('sheet-previous', '€11.00'), findsOneWidget);
      expect(textOf(t, 'source-value', within: 'sheet-rc'), '€119.00');
      expect(textOf(t, 'source-value', within: 'sheet-ad'), '€1.00');
      expect(inKey('sheet-rc', row('source-previous', '€10.00')), findsOneWidget);
      expect(inKey('sheet-ad', row('source-previous', '€1.00')), findsOneWidget);
      expect(row('sheet-other-basis', '€85.00'), findsOneWidget);
    });

    for (final basis in RcBasis.values) {
      testWidgets('Beträge im Sheet entsprechen jeder Karte: ${basis.name}', (t) async {
        await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ads(), tx: index(), basis: basis);
        for (final p in ['yesterday', 'days7', 'thisMonth', 'lastMonth', 'thisYear', 'lastYear']) {
          final card = 'period-$p';
          if (find.byKey(ValueKey(card)).evaluate().isEmpty) fail('Karte $card fehlt');
          final total = textOf(t, 'period-value', within: card);
          await open(t, card);
          expect(textOf(t, 'sheet-total'), total, reason: p);
          for (final part in ['sheet-rc', 'sheet-ad']) {
            expect(inKey(card, find.text(textOf(t, 'source-value', within: part))), findsWidgets, reason: '$p $part');
          }
          Navigator.of(t.element(find.byKey(const ValueKey('overview-sheet')))).pop();
          await t.pumpAndSettle();
        }
      });
    }

    testWidgets('1. Januar: „Letztes Jahr“ statt „Dieses Jahr“, Sheet mit demselben Betrag', (t) async {
      final newYear = DateTime.utc(2027, 1, 1, 12);
      await pumpOverview(
        t,
        db: db,
        clock: FakeClock(newYear),
        rc: FakeRcRepo(newYear),
        ad: FakeAdRepo(
          days: adDaysOf(to: DateTime.utc(2027, 1, 1)),
          lastOk: newYear,
        ),
        tx: index(),
      );
      expect(find.byKey(const ValueKey('period-thisYear')), findsNothing);
      // 365 × 10 € + 365 × 1 €, ebenso 2025 → Delta.
      expect(textOf(t, 'period-value', within: 'period-lastYear'), '€4,015.00');
      expect(inKey('period-lastYear', find.byKey(const ValueKey('delta'))), findsOneWidget);
      await open(t, 'period-lastYear');
      expect(sheet(find.text('Last year')), findsOneWidget);
      expect(textOf(t, 'sheet-total'), '€4,015.00');
      expect(row('sheet-previous', '€4,015.00'), findsOneWidget);
      expect(textOf(t, 'source-value', within: 'sheet-rc'), '€3,650.00');
      expect(textOf(t, 'source-value', within: 'sheet-ad'), '€365.00');
    });

    testWidgets('Nur eine Quelle: nur der Abschnitt AdMob', (t) async {
      await pumpOverview(t, db: db, clock: clock, ad: ads());
      await open(t, 'period-yesterday');
      expect(find.byKey(const ValueKey('sheet-ad')), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-rc')), findsNothing);
      expect(find.byKey(const ValueKey('sheet-index')), findsNothing);
    });

    testWidgets('Zusammensetzung: 3 neu, 5 Verlängerungen, 1 Erstattung; auch offline', (t) async {
      final at = DateTime.utc(2026, 8, 11, 9);
      await t.runAsync(() async {
        for (var i = 0; i < 3; i++) {
          await tx(TxType.initialPurchase, at, product: 'pro_year', eur: 30);
        }
        for (var i = 0; i < 5; i++) {
          await tx(TxType.renewal, at);
        }
        await tx(TxType.renewal, at, status: 'refunded', eur: 500);
        await tx(TxType.renewal, DateTime.utc(2026, 8, 10, 9)); // Vortag
      });
      final net = FakeConnectivity();
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ads(), tx: index(), connectivity: net);
      net.set(false);
      await settleOverview(t);
      await open(t, 'period-yesterday');
      expect(row('sheet-count-new', '3'), findsOneWidget);
      expect(row('sheet-count-renewal', '5'), findsOneWidget);
      expect(row('sheet-count-onetime', '0'), findsOneWidget);
      expect(row('sheet-count-refunded', '1'), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-count-other')), findsNothing);
      expect(row('sheet-product-pro_year', '€90.00'), findsOneWidget);
      expect(row('sheet-product-pro_month', '€50.00'), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-index-incomplete')), findsNothing);
      expect(sheet(find.textContaining(RegExp('from the transaction index', caseSensitive: false))), findsWidgets);
      expect(find.byKey(const ValueKey('sheet-purchase-0')), findsNothing);
    });

    testWidgets('Index unvollständig: gekennzeichnet, Umsatz bleibt der Wert der Karte', (t) async {
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ads(), tx: index(complete: false));
      final total = textOf(t, 'period-value', within: 'period-thisYear');
      await open(t, 'period-thisYear');
      expect(inKey('sheet-index', find.byKey(const ValueKey('sheet-index-incomplete'))), findsOneWidget);
      expect(textOf(t, 'sheet-total'), total);
    });

    testWidgets('Zwei Projekte: Umsatz je Projekt, zusammen der RevenueCat-Anteil', (t) async {
      final a = FakeRcPart(now, const IncludedProject(id: 'a', name: 'Alpha', maskedKey: 'sk_…1'))
        ..valueOf = (_, _, _) => 30;
      final b = FakeRcPart(now, const IncludedProject(id: 'b', name: 'Beta', maskedKey: 'sk_…2'))
        ..valueOf = (_, _, _) => 12;
      await pumpOverview(t, db: db, clock: clock, rc: MultiProjectRevenueCatRepository.of([a, b]), tx: index());
      await open(t, 'period-yesterday');
      expect(row('sheet-project-a', '€30.00'), findsOneWidget);
      expect(row('sheet-project-b', '€12.00'), findsOneWidget);
      expect(textOf(t, 'source-value', within: 'sheet-rc'), '€42.00');
    });

    testWidgets('Letzte 7 Tage: gewichtete Quoten, Einnahmen je App, vorläufig', (t) async {
      final ad = ads();
      // Ein Tag mit 1 von 100 Klicks und 10 €: das Mittel der Tagesquoten wäre falsch.
      ad.days[yesterday] = const AdCounts(
        earningsMicros: 10000000,
        impressions: 100,
        requests: 100,
        matched: 100,
        clicks: 1,
      );
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ad, tx: index());
      await open(t, 'period-days7');
      // 7 volle Tage bis gestern: 6 × (1 €, 500, 10) + (10 €, 100, 1).
      expect(textOf(t, 'source-value', within: 'sheet-ad'), '€16.00');
      expect(row('sheet-impressions', '3,100'), findsOneWidget);
      expect(row('sheet-clicks', '61'), findsOneWidget);
      expect(inKey('sheet-ecpm', find.textContaining('5.16')), findsOneWidget);
      // 61/3100 = 1,97 %; das Mittel der Tagesquoten wäre 1,86 %.
      expect(row('sheet-ctr', '2%'), findsOneWidget);
      expect(textOf0(t, 'sheet-ad-note'), contains('provisional'));
    });
  });

  group('Heute-Karte', () {
    testWidgets('Heute antippen: Vorwoche bis 12:21, ganzer Tag, letzte Käufe', (t) async {
      await t.runAsync(() async {
        for (var h = 1; h <= 6; h++) {
          await tx(TxType.renewal, DateTime.utc(2026, 8, 12, h), product: 'p$h', eur: h.toDouble());
        }
        await tx(TxType.renewal, DateTime.utc(2026, 8, 12, 11), product: 'zurueck', status: 'refunded');
      });
      await pumpOverview(t, db: db, clock: clock, rc: rc(), tx: index());
      await open(t, 'today-card');
      expect(textOf(t, 'sheet-total'), '€60.00');
      expect(row('sheet-previous', 'Last week until ${hm(now)}'), findsOneWidget);
      expect(row('sheet-previous', 'approx. €50.00'), findsOneWidget);
      expect(row('sheet-previous-day', '€100.00'), findsOneWidget);
      expect(row('sheet-purchase-0', '${hm(DateTime.utc(2026, 8, 12, 6))} · p6'), findsOneWidget);
      expect(row('sheet-purchase-0', '€6.00'), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-purchase-4')), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-purchase-5')), findsNothing);
      expect(sheet(find.textContaining('zurueck')), findsNothing);
    });

    testWidgets('Noch kein Kauf', (t) async {
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ads(), tx: index());
      await open(t, 'today-card');
      expect(sheet(find.text('No purchases yet today')), findsOneWidget);
    });

    testWidgets('Fehlender Vergleichswert ist nicht verfügbar, nicht 0', (t) async {
      final r = rc()
        ..todayPrevious = null
        ..todayPreviousDay = null;
      await pumpOverview(t, db: db, clock: clock, rc: r, ad: ads(), tx: index());
      await open(t, 'today-card');
      for (final k in ['sheet-previous', 'sheet-previous-day']) {
        expect(row(k, 'not available'), findsOneWidget, reason: k);
      }
      expect(inKey('sheet-rc', row('source-previous', 'not available')), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-delta')), findsNothing);
      // AdMob hat seine Grundlage.
      expect(inKey('sheet-ad', row('source-previous-day', '€1.00')), findsOneWidget);
    });

    testWidgets('Netto gilt auch für Vergleich und Käufe; andere Basis ist brutto', (t) async {
      await t.runAsync(() => tx(TxType.renewal, DateTime.utc(2026, 8, 12, 6), eur: 119));
      final r = rc()
        ..todayValue = 119
        ..todayPrevious = 59.5
        ..todayPreviousDay = 238;
      await pumpOverview(t, db: db, clock: clock, rc: r, tx: index(), basis: RcBasis.net);
      await open(t, 'today-card');
      expect(textOf(t, 'sheet-total'), textOf(t, 'today-total'));
      expect(textOf(t, 'sheet-total'), '€85.00');
      expect(row('sheet-previous', 'approx. €42.50'), findsOneWidget);
      expect(row('sheet-previous-day', '€170.00'), findsOneWidget);
      expect(row('sheet-other-basis', '€119.00'), findsOneWidget);
      expect(row('sheet-purchase-0', '€85.00'), findsOneWidget);
    });

    testWidgets('Info-Symbol öffnet das Info-Sheet, nicht das Detail-Sheet; Karten sind Schaltflächen', (t) async {
      final semantics = t.ensureSemantics();
      await pumpOverview(t, db: db, clock: clock, rc: rc(), ad: ads(), tx: index());
      for (final k in ['today-card', 'period-yesterday']) {
        expect(t.getSemantics(find.byKey(ValueKey(k))), isSemantics(isButton: true, hasTapAction: true), reason: k);
      }
      await t.tap(find.byKey(const ValueKey('today-info')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('overview-sheet')), findsNothing);
      expect(find.textContaining('not a payout'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('Demo-Modus', () {
    for (final basis in RcBasis.values) {
      testWidgets('Heute und Detail-Sheets: ${basis.name}', (t) async {
        await t.binding.setSurfaceSize(const Size(420, 2600));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(clock),
              initialSettingsProvider.overrideWithValue(AppSettings(demoMode: true, overviewBasis: basis)),
            ],
            child: const RevenueWatchApp(tabBuilder: buildTab),
          ),
        );
        await settleOverview(t);
        await t.pumpAndSettle();
        final delta = t.widget<Text>(inKey('today-delta', find.byKey(const ValueKey('approx-delta')))).data!;
        expect(delta, matches(r'^approx\. [▲▼] €[\d.,]+ \(\d+%\)$'));
        await open(t, 'today-card');
        expect(textOf(t, 'sheet-total'), textOf(t, 'today-total'));
        expect(row('sheet-previous', 'not available'), findsNothing);
        expect(row('sheet-previous-day', 'not available'), findsNothing);
        expect(find.byKey(const ValueKey('sheet-project-demo-tracker')), findsOneWidget);
        Navigator.of(t.element(find.byKey(const ValueKey('overview-sheet')))).pop();
        await t.pumpAndSettle();
        await open(t, 'period-lastMonth');
        expect(textOf(t, 'sheet-total'), textOf(t, 'period-value', within: 'period-lastMonth'));
        expect(row('sheet-count-renewal', '0'), findsNothing);
        expect(find.byKey(const ValueKey('sheet-index-incomplete')), findsNothing);
        expect(find.byWidgetPredicate((w) => w.key.toString().contains('sheet-product-')), findsWidgets);
        expect(find.byType(RcDetailPage), findsNothing);
      });
    }
  });
}

/// Text in einem Widget, dessen Key auf der Hülle sitzt.
String textOf0(WidgetTester t, String key) => t.widget<Text>(inKey(key, find.byType(Text)).first).data!;
