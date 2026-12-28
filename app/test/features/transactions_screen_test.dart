import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/sources/revenuecat/tx_sync.dart';
import 'package:revenuewatch/repositories/repositories.dart';
import 'package:revenuewatch/app/connectivity.dart';
import 'package:revenuewatch/app/app.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/app/tabs.dart';
import 'package:revenuewatch/data/database.dart';
import 'package:revenuewatch/data/tx_dao.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/features/transactions/transactions_screen.dart';
import 'package:revenuewatch/l10n/generated/app_localizations.dart';

import '../helpers/fake_connectivity.dart';
import '../helpers/fake_http.dart';
import '../helpers/fake_repos.dart';

TxRow txRow(
  String id,
  String date, {
  double? amount = 9.99,
  String currency = 'EUR',
  String? country = 'DE',
  String store = 'app_store',
  TxType type = TxType.renewal,
  TxStatus status = TxStatus.paid,
  String product = 'premium_monthly',
  Map<String, Object?> subscription = const {
    'status': 'active',
    'auto_renewal_status': 'will_renew',
    'gives_access': true,
  },
}) {
  final t = DateTime.parse('${date}T10:00:00Z');
  return TxRow(
    publicId: publicTxId(store, id),
    transactionId: id,
    customerRef: 'cust_ref_1',
    product: product,
    purchasedAt: t,
    store: store,
    type: type,
    country: country,
    amount: amount,
    currency: currency,
    amountReport: currency == 'EUR' ? amount : null,
    reportCurrency: 'EUR',
    status: status,
    subscriptionId: 'sub_1',
    expirationAt: t.add(const Duration(days: 30)),
    effectiveExpirationAt: null,
    gross: amount,
    tax: 1.6,
    commission: 1.5,
    proceeds: 6.89,
    subscription: subscription,
    event: null,
    updatedAt: t,
  );
}

/// Abdeckung je Projekt vorgegeben, Sync sofort fertig.
class _CoverageRepo extends IdleTxRepo {
  _CoverageRepo(this.complete);
  final Map<IncludedProject, bool> complete;

  @override
  Future<TxCoverage> coverage() async => TxCoverage.combine([
    for (final e in complete.entries)
      (
        e.key,
        TxCoverage(
          lastPayers: DateTime.utc(2026, 8, 15, 11, 59),
          lastComplete: e.value ? DateTime.utc(2026, 8, 15, 11) : null,
          complete: e.value,
          scanPending: false,
          scanChecked: 0,
          scanListed: 0,
          running: false,
        ),
      ),
  ]);
}

/// Der Sync steht im Schritt „Heute“: ein Kauf ist gefunden, der Rest läuft.
class _TodayRepo extends IdleTxRepo {
  _TodayRepo(this.dao);
  final TxDao dao;
  final gate = Completer<void>();

  @override
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  }) async {
    if (payers) {
      onProgress?.call(const TxSyncProgress(phase: TxSyncPhase.today, done: 0, total: 0));
      await dao.upsertAll([txRow('today1', '2026-08-15')]);
      onProgress?.call(const TxSyncProgress(phase: TxSyncPhase.today, done: 1, total: 2));
      await gate.future;
    }
    return super.sync(payers: payers, scan: scan);
  }

  @override
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50}) =>
      dao.page(filter, offset: offset, limit: limit);
  @override
  Future<List<TxDayGroup>> dayGroups(TxFilter filter) => dao.dayGroups(filter);
  @override
  Future<TxAggregate> total(TxFilter filter) => dao.total(filter);
}

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 8, 15, 12);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester t,
    List<TxRow> rows, {
    Map<String, List<TxRow>> more = const {},
    TransactionsRepository? repo,
    List<IncludedProject> projects = const [
      // Historisch: Index lesbar, kein automatischer Sync.
      IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.historical),
    ],
    bool pending = false,
  }) async {
    await t.runAsync(() async {
      await TxDao(db, 'proj').upsertAll(rows);
      for (final e in more.entries) {
        await TxDao(db, e.key).upsertAll(e.value);
      }
    });
    await t.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          connectivitySourceProvider.overrideWithValue(FakeConnectivity()),
          if (repo != null) transactionsRepositoryProvider.overrideWithValue(repo),
          if (repo != null) revenueCatRepositoryProvider.overrideWithValue(FakeRcRepo(now)),
          initialSettingsProvider.overrideWithValue(
            AppSettings(
              nav: const NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
              rcProjects: projects,
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    if (!pending) return settle(t);
    // Der Sync bleibt offen: Fortschrittsanzeigen laufen weiter.
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 800));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    }
    await t.pump();
  }

  Finder tile(String store, String id) => find.byKey(ValueKey('tx-${publicTxId(store, id)}'));
  Text inTile(WidgetTester t, Finder tile, String key) =>
      t.widget<Text>(find.descendant(of: tile, matching: find.byKey(ValueKey(key))));

  Future<void> choose(WidgetTester t, String chip, String option) async {
    await t.ensureVisible(find.byKey(ValueKey(chip)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(ValueKey(chip)));
    await t.pumpAndSettle();
    await t.tap(find.byKey(ValueKey('tx-option-$option')));
    await settle(t);
  }

  testWidgets('Tagesköpfe Heute/Gestern/Datum mit Anzahl und Summe, Zeilen, Abdeckung', (t) async {
    final handle = t.ensureSemantics();
    await pump(t, [
      txRow('a', '2026-08-15'),
      txRow('b', '2026-08-14', type: TxType.initialPurchase, store: 'play_store', country: 'US'),
      txRow('c', '2026-08-14', type: TxType.unknown, store: 'stripe', status: TxStatus.refunded),
      txRow('d', '2026-08-13', currency: 'USD', country: 'US'),
    ]);
    expect(t.widget<Text>(find.byKey(const ValueKey('tx-day-2026-08-15'))).data, 'Today');
    expect(t.widget<Text>(find.byKey(const ValueKey('tx-day-2026-08-14'))).data, 'Yesterday');
    expect(t.widget<Text>(find.byKey(const ValueKey('tx-day-2026-08-13'))).data, 'August 13');
    expect(find.text('2 payments · €19.98'), findsOneWidget);
    expect(find.text('1 payment · \$9.99'), findsOneWidget); // nur USD: keine 0,00 €
    expect(find.text('4 payments in total · €29.97 + \$9.99'), findsOneWidget);
    // Ereignis mit Textlabel, unbekannt grau, Store neutral mit geliefertem Namen.
    expect(find.text('First purchase'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    expect(inTile(t, tile('stripe', 'c'), 'tx-subtitle').data, '1 day ago · stripe');
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
    expect(find.byIcon(Icons.android), findsOneWidget);
    // Relative Zeit, Flagge, durchgestrichene Erstattung, Screenreader mit Land und Status.
    expect(inTile(t, tile('app_store', 'a'), 'tx-subtitle').data, '2 h ago · App Store');
    expect(inTile(t, tile('app_store', 'a'), 'tx-flag').data, '🇩🇪');
    expect(inTile(t, tile('stripe', 'c'), 'tx-amount').style!.decoration, TextDecoration.lineThrough);
    expect(inTile(t, tile('app_store', 'a'), 'tx-amount').style!.decoration, isNull);
    expect(find.bySemanticsLabel(RegExp(r'Refunded.*country DE')), findsOneWidget);
    expect(find.text('History not fully checked yet – completing in the background'), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-progress')), findsNothing); // historisch: kein Sync
    handle.dispose();
  });

  testWidgets('Fortschritt: heutige Käufe werden genannt, gefundene stehen schon in der Liste', (t) async {
    final repo = _TodayRepo(TxDao(db, 'proj'));
    await pump(
      t,
      [txRow('old', '2026-08-10')],
      repo: repo,
      projects: const [IncludedProject(id: 'proj', name: 'P', maskedKey: 'sk_…1', status: SourceStatus.connected)],
      pending: true,
    );
    expect(find.text("Loading today's purchases"), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-progress')), findsOneWidget);
    expect(tile('app_store', 'today1'), findsOneWidget);
    repo.gate.complete();
    await settle(t);
    expect(find.text("Loading today's purchases"), findsNothing);
    expect(find.byKey(const ValueKey('tx-progress')), findsNothing);
  });

  testWidgets('Filter Land: Summen über alle gefilterten Zeilen, nicht nur geladene', (t) async {
    await pump(t, [
      for (var i = 0; i < 60; i++) txRow('de$i', '2026-08-${(1 + i % 14).toString().padLeft(2, '0')}'),
      txRow('us1', '2026-08-10', country: 'US'),
    ]);
    expect(find.text('61 payments in total · €609.39'), findsOneWidget);
    await choose(t, 'tx-filter-country', 'DE');
    expect(find.text('Country: 🇩🇪 DE'), findsOneWidget); // aktiver Filter hervorgehoben
    expect(find.text('60 payments in total · €599.40'), findsOneWidget);
    // Liste lädt seitenweise (50), die Summen gelten trotzdem für alle 60.
    final more = find.byKey(const ValueKey('tx-more'));
    await t.scrollUntilVisible(more, 600, scrollable: find.byType(Scrollable).first);
    await t.tap(more);
    await settle(t);
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('tx-day-2026-08-01')),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('tx-more')), findsNothing);
  });

  testWidgets('Filter Status = Erstattet und Produkt (nur vorhandene Produkte)', (t) async {
    await pump(t, [
      txRow('p1', '2026-08-14'),
      txRow('r1', '2026-08-14', status: TxStatus.refunded),
      txRow('x1', '2026-08-13', store: 'play_store'),
    ]);
    await choose(t, 'tx-filter-status', 'refunded');
    expect(find.text('1 payment in total · €9.99'), findsOneWidget);
    expect(tile('app_store', 'r1'), findsOneWidget);
    expect(tile('app_store', 'p1'), findsNothing);
    await choose(t, 'tx-filter-status', 'all');
    expect(find.text('3 payments in total · €29.97'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('tx-filter-product')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('tx-filter-product')));
    await t.pumpAndSettle();
    // Auswahl: „Alle Produkte“ + die im Index vorhandenen.
    expect(find.byKey(const ValueKey('tx-option-premium_monthly')), findsOneWidget);
    expect(find.byKey(const ValueKey('tx-option-demo.annual')), findsNothing);
    await t.tap(find.byKey(const ValueKey('tx-option-premium_monthly')));
    await settle(t);
    expect(find.text('3 payments in total · €29.97'), findsOneWidget);
  });

  testWidgets('Suche nach Transaktions-ID', (t) async {
    await pump(t, [txRow('alpha1', '2026-08-14'), txRow('beta2', '2026-08-14')]);
    await t.tap(find.byKey(const ValueKey('tx-search-toggle')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('tx-search')), 'beta2');
    await t.pump(const Duration(milliseconds: 400));
    await settle(t);
    expect(find.text('1 payment in total · €9.99'), findsOneWidget);
  });

  testWidgets('Details: Originalkomponenten, Netto-Modell getrennt, keine Aktionen', (t) async {
    await pump(t, [txRow('a', '2026-08-15')]);
    await t.tap(find.byKey(ValueKey('tx-${publicTxId('app_store', 'a')}')));
    await settle(t);
    expect(find.text('Provider amounts (original currency)'), findsOneWidget);
    // Exakter Zeitpunkt (Datum und Uhrzeit) im Kopf.
    expect(t.widget<Text>(find.byKey(const ValueKey('tx-detail-time'))).data, contains(':'));
    for (final v in ['€9.99', '€1.60', '€1.50', '€6.89']) {
      expect(find.text(v), findsWidgets, reason: v);
    }
    // Netto-Modell: 9,99 / 1,19 × 0,85 = 7,14
    expect(find.text('€7.14'), findsOneWidget);
    expect(find.text('a'), findsOneWidget); // Transaktions-ID
    expect(find.text('cust_ref_1'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('Details eines Einmalkaufs: kein Abo-Zustand, keine Abo-ID, kein Ablauf', (t) async {
    await pump(t, [
      txRow(
        'GPA.1',
        '2026-08-15',
        store: 'play_store',
        type: TxType.nonRenewing,
        subscription: const {'kind': oneTimePurchaseKind, 'status': 'owned'},
      ),
    ]);
    await t.tap(find.byKey(ValueKey('tx-${publicTxId('play_store', 'GPA.1')}')));
    await settle(t);
    expect(find.text('One-time purchase'), findsWidgets);
    expect(find.text('Subscription (current snapshot)'), findsNothing);
    expect(find.text('Subscription ID'), findsNothing);
    expect(find.text('Expires'), findsNothing);
    expect(find.text('Provider amounts (original currency)'), findsOneWidget);
  });

  testWidgets('Relative Zeit: Minuten, Stunden, Tage', (t) async {
    await t.pumpWidget(const MaterialApp(home: SizedBox()));
    final l = await AppLocalizations.delegate.load(const Locale('de'));
    expect(relativeTime(l, now.subtract(const Duration(minutes: 40)), now), 'vor 40 Min');
    expect(relativeTime(l, now.subtract(const Duration(seconds: 10)), now), 'vor 1 Min');
    expect(relativeTime(l, now.subtract(const Duration(hours: 3)), now), 'vor 3 Std');
    expect(relativeTime(l, now.subtract(const Duration(days: 1)), now), 'vor 1 Tag');
    expect(relativeTime(l, now.subtract(const Duration(days: 2)), now), 'vor 2 Tagen');
    expect(flagEmoji('us'), '🇺🇸');
    expect(flagEmoji(null), '');
    expect(flagEmoji('XYZ'), '');
  });

  test('Listenzeiträume schließen heute ein', () {
    expect(txPeriodRange(TxPeriod.today, now).start, DateTime.utc(2026, 8, 15));
    expect(txPeriodRange(TxPeriod.days7, now).start, DateTime.utc(2026, 8, 9));
    expect(txPeriodRange(TxPeriod.currentMonth, now).end, DateTime.utc(2026, 8, 15));
  });

  group('Mehrere Projekte', () {
    const a = IncludedProject(id: 'proj', name: 'Alpha', status: SourceStatus.historical);
    const b = IncludedProject(id: 'b', name: 'Beta', status: SourceStatus.historical);
    Future<void> both(WidgetTester t) => pump(
      t,
      [txRow('a1', '2026-08-15'), txRow('a2', '2026-08-14')],
      more: {
        'b': [txRow('b1', '2026-08-15', product: 'beta_yearly')],
      },
      projects: const [a, b],
    );

    testWidgets('Zeilen beider Projekte mit Icon, Tagessumme und Projektname für Screenreader', (t) async {
      final handle = t.ensureSemantics();
      await both(t);
      expect(find.text('2 payments · €19.98'), findsOneWidget);
      expect(find.byKey(const ValueKey('row-project')), findsNWidgets(3));
      // Projekt-Icon groß, Store als kleine Plakette oben links.
      final icon = t.getRect(find.byKey(const ValueKey('row-project')).first);
      final store = t.getRect(find.byKey(const ValueKey('row-store')).first);
      expect(icon.width, greaterThan(store.width * 1.5));
      expect(store.left < icon.left && store.top < icon.top, isTrue);
      expect(find.bySemanticsLabel(RegExp('Project: Beta')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Filter Projekt: erster Chip, begrenzt Liste, Summe und Produktauswahl', (t) async {
      await both(t);
      final chip = find.byKey(const ValueKey('tx-filter-project'));
      expect(t.getTopLeft(chip).dx, lessThan(t.getTopLeft(find.byKey(const ValueKey('tx-filter-product'))).dx));
      await t.tap(chip);
      await settle(t);
      await t.tap(find.byKey(const ValueKey('project-option-b')));
      await settle(t);
      expect(tile('app_store', 'b1'), findsOneWidget);
      expect(tile('app_store', 'a1'), findsNothing);
      expect(find.text('1 payment in total · €9.99'), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('tx-filter-product')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('tx-filter-product')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('tx-option-beta_yearly')), findsOneWidget);
      expect(find.byKey(const ValueKey('tx-option-premium_monthly')), findsNothing);
    });

    testWidgets('Projekt in den Details', (t) async {
      await both(t);
      await t.tap(tile('app_store', 'b1'));
      await settle(t);
      expect(
        find.descendant(of: find.byKey(const ValueKey('tx-detail-project')), matching: find.text('Beta')),
        findsOneWidget,
      );
    });

    testWidgets('Ein Projekt noch nicht geprüft: Abdeckung nennt es', (t) async {
      const x = IncludedProject(id: 'proj', name: 'Alpha');
      const y = IncludedProject(id: 'b', name: 'Beta');
      await pump(t, const [], repo: _CoverageRepo({x: true, y: false}), projects: const [x, y]);
      expect(find.text('Still being checked: Beta'), findsOneWidget);
    });

    testWidgets('Key eines Projekts ungültig: Hinweis mit Namen, Zeilen bleiben', (t) async {
      await pump(
        t,
        [txRow('a1', '2026-08-15')],
        more: {
          'b': [txRow('b1', '2026-08-15')],
        },
        projects: [a, b.copyWith(status: SourceStatus.reauthRequired)],
      );
      expect(find.byKey(const ValueKey('project-reauth-b')).hitTestable(), findsOneWidget);
      expect(find.text('Beta: Key invalid – reconnect'), findsWidgets);
      expect(tile('app_store', 'b1'), findsOneWidget);
    });

    testWidgets('Ein Projekt einbezogen: keine Projektkennzeichnung', (t) async {
      await pump(t, [txRow('a1', '2026-08-15')]);
      expect(find.byKey(const ValueKey('row-project')), findsNothing);
      expect(find.byKey(const ValueKey('tx-filter-project')), findsNothing);
      await t.tap(tile('app_store', 'a1'));
      await settle(t);
      expect(find.byKey(const ValueKey('tx-detail-project')), findsNothing);
    });
  });

  testWidgets('Mehrere Projekte im Demo-Modus: Icon, Platzhalter und Projektfilter', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(FakeClock(now)),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(
              demoMode: true,
              nav: NavState(area: AppArea.revenueCat, rcView: RcView.transactions),
            ),
          ),
        ],
        child: const RevenueWatchApp(tabBuilder: buildTab),
      ),
    );
    await settle(t);
    expect(find.byKey(const ValueKey('project-icon')), findsWidgets);
    expect(find.byKey(const ValueKey('project-initials')), findsWidgets);
    expect(find.byKey(const ValueKey('tx-filter-project')), findsOneWidget);
  });
}
