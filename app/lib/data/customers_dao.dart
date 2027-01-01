/// Kundenbestand (customer-lifecycle-view D1–D4, D6): Kunde ersetzen, Liste
/// mit Filtern und Sortierung, Kacheln, Auswertungen, Kundendetail.
///
/// Kacheln, Liste und Auswertungen lesen alle aus `rc_customers`, damit die
/// Zahlen übereinstimmen (D4). Umsatz nur aus explizit gelieferten Beträgen
/// in der Berichtswährung, andere Währungen separat, ohne Erstattungen.
library;

import 'package:drift/drift.dart';

import '../domain/customers.dart';
import '../domain/transactions.dart';
import 'database.dart';
import 'tx_dao.dart';

/// Sortierung der Kundenliste.
enum CustomerSort { revenue, activeTime, lastPurchase, endsAt }

class CustomerFilter {
  const CustomerFilter({
    this.state,
    this.product,
    this.store,
    this.project,
    this.trial = false,
    this.query = '',
    this.expiryReason,
    this.expiredSince,
    this.activeBucket,
    this.endingWithin,
  });
  final CustomerState? state;
  final String? product;
  final String? store;

  /// Projekt-ID; null = alle einbezogenen Projekte.
  final String? project;

  /// Nur Kunden in der Testphase.
  final bool trial;
  final String query;

  /// Auswertung Kündigungsgründe: abgelaufen mit diesem Grund seit [expiredSince].
  final ExpiryReason? expiryReason;
  final DateTime? expiredSince;

  /// Auswertung aktive Zeit.
  final ActiveBucket? activeBucket;

  /// Kachel „endet in 7 Tagen“: gekündigt, Ende innerhalb dieser Zeit ab jetzt.
  final Duration? endingWithin;

  bool get isEmpty =>
      state == null &&
      product == null &&
      store == null &&
      project == null &&
      !trial &&
      query.trim().isEmpty &&
      expiryReason == null &&
      activeBucket == null &&
      endingWithin == null;

  /// Standardsortierung: nur „gekündigt, läuft noch“ → nach nächstem Ablaufdatum.
  CustomerSort get defaultSort =>
      state == CustomerState.cancelled || endingWithin != null ? CustomerSort.endsAt : CustomerSort.revenue;

  CustomerFilter copyWith({
    CustomerState? Function()? state,
    String? Function()? product,
    String? Function()? store,
    String? Function()? project,
    bool? trial,
    String? query,
    ExpiryReason? Function()? expiryReason,
    DateTime? Function()? expiredSince,
    ActiveBucket? Function()? activeBucket,
    Duration? Function()? endingWithin,
  }) => CustomerFilter(
    state: state == null ? this.state : state(),
    product: product == null ? this.product : product(),
    store: store == null ? this.store : store(),
    project: project == null ? this.project : project(),
    trial: trial ?? this.trial,
    query: query ?? this.query,
    expiryReason: expiryReason == null ? this.expiryReason : expiryReason(),
    expiredSince: expiredSince == null ? this.expiredSince : expiredSince(),
    activeBucket: activeBucket == null ? this.activeBucket : activeBucket(),
    endingWithin: endingWithin == null ? this.endingWithin : endingWithin(),
  );

  /// Nur die dauerhaften Filter (Zustand, Produkt, Store, Projekt, Testphase) für die
  /// Einstellungen; Suche und Auswertungsfilter gelten nur für die Sitzung.
  Map<String, Object?> toJson() => {
    if (state != null) 'state': state!.name,
    if (product != null) 'product': product,
    if (store != null) 'store': store,
    if (project != null) 'project': project,
    if (trial) 'trial': true,
  };

  static CustomerFilter fromJson(Map<String, Object?> j) => CustomerFilter(
    state: j['state'] is String ? CustomerState.values.where((s) => s.name == j['state']).firstOrNull : null,
    product: j['product'] as String?,
    store: j['store'] as String?,
    project: j['project'] as String?,
    trial: j['trial'] == true,
  );
}

/// Umsatz eines Kunden: Summe in der Berichtswährung und Fremdwährungen separat.
class CustomerRevenue {
  const CustomerRevenue({this.report, this.other = const {}});
  final double? report;
  final Map<String, double> other;
}

/// Zeile der Kundenliste.
class CustomerListItem {
  const CustomerListItem({required this.row, required this.revenue});
  final RcCustomer row;
  final CustomerRevenue revenue;

  String get project => row.project;
  String get appUserId => row.appUserId;
  CustomerState get state => customerStateFromCode(row.state);
  DateTime? get endsAt => _at(row.endsAt);
  DateTime? get lastPurchaseAt => _at(row.lastPurchaseAt);
}

DateTime? _at(int? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

/// Zahlen der Kacheln (D4).
class CustomerCounts {
  const CustomerCounts({required this.byState, required this.endingSoon});
  final Map<CustomerState, int> byState;

  /// Gekündigte Abos, die in den nächsten 7 Tagen enden.
  final int endingSoon;
  int get total => byState.values.fold(0, (a, b) => a + b);
}

/// Kundendetail (Kopf, Zeitleiste, Transaktionen).
class CustomerDetail {
  const CustomerDetail({
    required this.row,
    required this.subscriptions,
    required this.events,
    required this.transactions,
    required this.revenue,
    required this.renewals,
    this.usage,
    this.usageFetchedAt,
  });
  final RcCustomer row;
  final List<CustomerSubscription> subscriptions;
  final List<LifecycleEvent> events;

  /// Transaktionen des Kunden aus dem Index, neueste zuerst.
  final List<TxRow> transactions;
  final CustomerRevenue revenue;
  final int renewals;

  /// Letzte Nutzung der App und Zeitpunkt des Abrufs; null = nie geladen.
  final CustomerUsage? usage;
  final DateTime? usageFetchedAt;

  /// Land der neuesten Transaktion mit bekanntem Land.
  String? get storeCountry => transactions.map((t) => t.country).nonNulls.firstOrNull;

  CustomerState get state => customerStateFromCode(row.state);
}

/// Verlängerungen: nicht erstattete Abo-Transaktionen nach der ersten
/// Transaktion desselben Abos (der App Store meldet den ersten Kauf eines
/// erneuten Abos als RENEWAL, Spike 1.1).
int countRenewals(Iterable<TxRow> rows) {
  final bySub = <String, List<TxRow>>{};
  for (final r in rows) {
    if (isOneTimePurchase(r) || r.type == TxType.nonRenewing || r.subscriptionId.isEmpty) continue;
    (bySub[r.subscriptionId] ??= []).add(r);
  }
  var n = 0;
  for (final list in bySub.values) {
    final first = list.map((r) => r.purchasedAt).reduce((a, b) => a.isBefore(b) ? a : b);
    n += list.where((r) => r.status != TxStatus.refunded && r.purchasedAt.isAfter(first)).length;
  }
  return n;
}

class CustomersDao {
  CustomersDao(this.db, String project, {required this.reportCurrency}) : projects = [project];

  /// Liest über mehrere Projekte; Schreiben und Einzelkunden brauchen genau
  /// eines ([forProject]).
  CustomersDao.forProjects(this.db, this.projects, {required this.reportCurrency});

  final AppDatabase db;
  final List<String> projects;
  String get project => projects.single;

  CustomersDao forProject(String id) => CustomersDao(db, id, reportCurrency: reportCurrency);

  final String reportCurrency;

  $RcCustomersTable get _c => db.rcCustomers;

  Expression<bool> _included($RcCustomersTable t) =>
      projects.length == 1 ? t.project.equals(projects.single) : t.project.isIn(projects);

  /// Einbezogene Projekte, eingeschränkt durch den Projektfilter.
  Expression<bool> _scope($RcCustomersTable t, String? project) =>
      project == null ? _included(t) : _included(t) & t.project.equals(project);

  /// Meldet jede Änderung am Kundenbestand (für laufende Aktualisierung).
  Stream<void> changes() => db.tableUpdates(TableUpdateQuery.onAllTables([db.rcCustomers, db.rcTransactions]));

  /// Kunden, deren Abo-Periode seit ihrer letzten Prüfung endete oder
  /// innerhalb von [within] endet: Dort ist eine Verlängerung zu erwarten.
  /// Periodenende am nächsten bei [now] zuerst, damit heutige Verlängerungen
  /// auch nach langer Pause vorne stehen.
  Future<List<String>> dueCustomers(DateTime now, {Duration within = const Duration(hours: 24)}) async {
    final at = now.millisecondsSinceEpoch;
    final t = db.rcSubscriptions;
    final rows =
        await (db.select(t)..where(
              (t) =>
                  t.project.equals(project) &
                  t.currentPeriodEndsAt.isBiggerThan(t.snapshotAt) &
                  t.currentPeriodEndsAt.isSmallerOrEqualValue(at + within.inMilliseconds),
            ))
            .get();
    int distance(RcSubscription s) => (s.currentPeriodEndsAt! - at).abs();
    rows.sort((a, b) => distance(a).compareTo(distance(b)));
    return {for (final s in rows) s.appUserId}.toList();
  }

  // ---- Schreiben ----

  /// Ersetzt den Kunden vollständig (Abos und Events löschen und neu
  /// schreiben); die Nutzungsdaten bleiben. [derived] null entfernt ihn. Läuft in einer Transaktion; vom
  /// Sync innerhalb derselben Transaktion wie die Indexzeilen aufgerufen.
  Future<void> replaceCustomer(
    String appUserId, {
    required List<CustomerSubscription> subscriptions,
    required List<LifecycleEvent> events,
    required DerivedCustomer? derived,
    required DateTime now,
  }) => db.transaction(() async {
    if (derived == null) return removeCustomer(appUserId);
    await _deleteRows(appUserId);
    final ref = customerRef(appUserId);
    final stamp = now.millisecondsSinceEpoch;
    await db.batch((b) {
      b.insertAll(db.rcSubscriptions, [
        for (final s in subscriptions)
          RcSubscriptionsCompanion.insert(
            project: project,
            id: s.id,
            appUserId: appUserId,
            storeSubscriptionId: Value(s.storeSubscriptionId),
            productId: s.productId,
            store: s.store,
            status: s.status,
            autoRenewalStatus: Value(s.autoRenewalStatus),
            givesAccess: Value(s.givesAccess),
            startsAt: s.startsAt.millisecondsSinceEpoch,
            currentPeriodEndsAt: Value(s.currentPeriodEndsAt?.millisecondsSinceEpoch),
            endsAt: Value(s.endsAt?.millisecondsSinceEpoch),
            trialing: Value(s.trialing),
            snapshotAt: stamp,
          ),
      ], mode: InsertMode.insertOrReplace);
      b.insertAll(db.rcLifecycleEvents, [
        for (final e in events)
          RcLifecycleEventsCompanion.insert(
            project: project,
            appUserId: appUserId,
            type: lifecycleTypeCode(e.type),
            at: e.at.millisecondsSinceEpoch,
            subscriptionId: Value(e.subscriptionId),
            productId: Value(e.productId),
            newProductId: Value(e.newProductId),
            cancelReason: Value(e.cancelReason),
            expirationReason: Value(e.expirationReason),
          ),
      ]);
    });
    final revenue = await _revenueReport(ref);
    await db
        .into(db.rcCustomers)
        .insert(
          _companion(
            appUserId,
            ref,
            derived,
            stamp,
          ).copyWith(revenueReport: Value(revenue.$1), lastPurchaseAt: Value(revenue.$2)),
          mode: InsertMode.insertOrReplace,
        );
  });

  /// Leitet einen Kunden, dessen Daten sich nicht geändert haben, zum
  /// Zeitpunkt [now] neu ab (Zustand und aktive Tage hängen davon ab).
  Future<void> refreshCustomer(String appUserId, {required DateTime now}) => db.transaction(() async {
    final subscriptions = await _subscriptions(project, appUserId);
    final events = await _events(project, appUserId);
    await replaceCustomer(
      appUserId,
      subscriptions: subscriptions,
      events: events,
      derived: deriveCustomer(subscriptions: subscriptions, events: events, hasPurchases: true, now: now),
      now: now,
    );
  });

  RcCustomersCompanion _companion(String appUserId, String ref, DerivedCustomer d, int checkedAt, {String? project}) =>
      RcCustomersCompanion.insert(
        project: project ?? this.project,
        appUserId: appUserId,
        customerRef: ref,
        state: customerStateCode(d.state),
        trial: Value(d.trial),
        billingWithAccess: Value(d.billingWithAccess),
        product: Value(d.product),
        store: Value(d.store),
        cancelledAt: Value(d.cancelledAt?.millisecondsSinceEpoch),
        cancelReason: Value(d.cancelReason),
        expiryReason: Value(d.expiryReason?.name),
        firstStart: Value(d.firstStart?.millisecondsSinceEpoch),
        endsAt: Value(d.endsAt?.millisecondsSinceEpoch),
        activeDays: Value(d.activeDays),
        subscriptionCount: Value(d.subscriptionCount),
        checkedAt: checkedAt,
      );

  /// Entfernt den Kunden samt Nutzungsdaten.
  Future<void> removeCustomer(String appUserId) => db.transaction(() async {
    await _deleteRows(appUserId);
    await (db.delete(db.rcCustomerUsage)..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).go();
  });

  /// Speichert die Nutzungsdaten, sofern der Kunde noch im Bestand ist: Das
  /// Projekt kann während des Abrufs entfernt worden sein.
  Future<void> saveUsage(String appUserId, CustomerUsage usage, {required DateTime fetchedAt}) =>
      db.transaction(() async {
        final known = await (db.select(
          _c,
        )..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).getSingleOrNull();
        if (known == null) return;
        await db
            .into(db.rcCustomerUsage)
            .insertOnConflictUpdate(
              RcCustomerUsageCompanion.insert(
                project: project,
                appUserId: appUserId,
                lastSeenAt: Value(usage.lastSeenAt?.millisecondsSinceEpoch),
                country: Value(usage.country),
                appVersion: Value(usage.appVersion),
                platform: Value(usage.platform),
                platformVersion: Value(usage.platformVersion),
                fetchedAt: fetchedAt.millisecondsSinceEpoch,
              ),
            );
      });

  Future<void> _deleteRows(String appUserId) => db.transaction(() async {
    await (db.delete(db.rcSubscriptions)..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).go();
    await (db.delete(
      db.rcLifecycleEvents,
    )..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).go();
    await (db.delete(_c)..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).go();
  });

  /// Bezahlter Umsatz in Berichtswährung und letzter Kauf (ms) aus dem Index.
  Future<(double?, int?)> _revenueReport(String ref) async {
    final t = db.rcTransactions;
    final sum = t.amountReport.sum();
    final last = t.purchasedAt.max();
    final r =
        await (db.selectOnly(t)
              ..addColumns([sum])
              ..where(_paid(t, ref) & t.amountReport.isNotNull() & t.reportCurrency.equals(reportCurrency)))
            .getSingle();
    final l =
        await (db.selectOnly(t)
              ..addColumns([last])
              ..where(t.project.equals(project) & t.customerRef.equals(ref)))
            .getSingle();
    final lastAt = l.read(last);
    return (r.read(sum), lastAt == null ? null : DateTime.parse(lastAt).millisecondsSinceEpoch);
  }

  /// Berechnet den Umsatz in der Berichtswährung aller Kunden neu (nach einem
  /// Wechsel der Berichtswährung).
  Future<void> refreshRevenue() => db.customStatement(
    'UPDATE rc_customers SET revenue_report = (SELECT SUM(t.amount_report) FROM rc_transactions t '
    'WHERE t.project = rc_customers.project AND t.customer_ref = rc_customers.customer_ref '
    "AND t.status = 'paid' AND t.amount_report IS NOT NULL AND t.report_currency = ?) "
    'WHERE project IN (${projects.map((_) => '?').join(', ')})',
    [reportCurrency, ...projects],
  );

  Expression<bool> _paid($RcTransactionsTable t, String ref) =>
      t.project.equals(project) & t.customerRef.equals(ref) & t.status.equals(TxStatus.paid.name);

  /// Ordnet Kunden ohne Netzwerk neu ein, deren gespeichertes Ende vor [now]
  /// liegt (Zustand zwischen zwei Abrufen). Liefert die Zahl geänderter Kunden.
  Future<int> rederiveExpired(DateTime now) => db.transaction(() async {
    final ms = now.millisecondsSinceEpoch;
    final due =
        await (db.select(_c)..where(
              (t) =>
                  _included(t) &
                  t.endsAt.isSmallerThanValue(ms) &
                  t.state.isNotIn([customerStateCode(CustomerState.expired), customerStateCode(CustomerState.oneTime)]),
            ))
            .get();
    var changed = 0;
    for (final row in due) {
      final subs = await _subscriptions(row.project, row.appUserId);
      final events = await _events(row.project, row.appUserId);
      final d = deriveCustomer(subscriptions: subs, events: events, hasPurchases: true, now: now);
      if (d == null || customerStateCode(d.state) == row.state && d.endsAt?.millisecondsSinceEpoch == row.endsAt) {
        continue;
      }
      changed++;
      await (db.update(_c)..where((t) => t.project.equals(row.project) & t.appUserId.equals(row.appUserId))).write(
        _companion(
          row.appUserId,
          row.customerRef,
          d,
          row.checkedAt,
          project: row.project,
        ).copyWith(revenueReport: Value(row.revenueReport), lastPurchaseAt: Value(row.lastPurchaseAt)),
      );
    }
    return changed;
  });

  // ---- Lesen ----

  Expression<bool> _where($RcCustomersTable t, CustomerFilter f, DateTime now, {bool withState = true}) {
    Expression<bool> e = _scope(t, f.project);
    if (withState && f.state != null) e = e & t.state.equals(customerStateCode(f.state!));
    if (f.product != null) e = e & t.product.equals(f.product!);
    if (f.store != null) e = e & t.store.equals(f.store!);
    if (f.trial) e = e & t.trial.equals(true);
    if (f.expiryReason != null) {
      e = e & t.state.equals(customerStateCode(CustomerState.expired)) & t.expiryReason.equals(f.expiryReason!.name);
      if (f.expiredSince != null) e = e & t.endsAt.isBiggerOrEqualValue(f.expiredSince!.millisecondsSinceEpoch);
    }
    if (f.activeBucket != null) {
      final (min, max) = activeBucketRange(f.activeBucket!);
      e = e & t.subscriptionCount.isBiggerThanValue(0) & t.activeDays.isBiggerOrEqualValue(min);
      if (max != null) e = e & t.activeDays.isSmallerThanValue(max);
    }
    if (f.endingWithin != null) {
      e = e & _endingSoon(t, now, f.endingWithin!);
    }
    final q = f.query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final like = '%${q.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
      e = e & t.appUserId.lower().like(like, escapeChar: r'\');
    }
    return e;
  }

  Expression<bool> _endingSoon($RcCustomersTable t, DateTime now, Duration within) =>
      t.state.equals(customerStateCode(CustomerState.cancelled)) &
      t.endsAt.isBiggerOrEqualValue(now.millisecondsSinceEpoch) &
      t.endsAt.isSmallerOrEqualValue(now.add(within).millisecondsSinceEpoch);

  /// Eine Seite der Liste.
  Future<List<CustomerListItem>> page(
    CustomerFilter f, {
    required DateTime now,
    CustomerSort? sort,
    int offset = 0,
    int limit = 50,
  }) async {
    final by = sort ?? f.defaultSort;
    final rows =
        await (db.select(_c)
              ..where((t) => _where(t, f, now))
              ..orderBy([
                (t) => switch (by) {
                  CustomerSort.revenue => OrderingTerm(
                    expression: t.revenueReport,
                    mode: OrderingMode.desc,
                    nulls: NullsOrder.last,
                  ),
                  CustomerSort.activeTime => OrderingTerm.desc(t.activeDays),
                  CustomerSort.lastPurchase => OrderingTerm(
                    expression: t.lastPurchaseAt,
                    mode: OrderingMode.desc,
                    nulls: NullsOrder.last,
                  ),
                  CustomerSort.endsAt => OrderingTerm(
                    expression: t.endsAt,
                    mode: OrderingMode.asc,
                    nulls: NullsOrder.last,
                  ),
                },
                (t) => OrderingTerm.asc(t.appUserId),
                (t) => OrderingTerm.asc(t.project),
              ])
              ..limit(limit, offset: offset))
            .get();
    final other = await _otherCurrencies([for (final r in rows) (r.project, r.customerRef)]);
    return [
      for (final r in rows)
        CustomerListItem(
          row: r,
          revenue: CustomerRevenue(report: r.revenueReport, other: other[(r.project, r.customerRef)] ?? const {}),
        ),
    ];
  }

  Future<int> count(CustomerFilter f, {required DateTime now}) async {
    final c = _c.appUserId.count();
    final r =
        await (db.selectOnly(_c)
              ..addColumns([c])
              ..where(_where(_c, f, now)))
            .getSingle();
    return r.read(c) ?? 0;
  }

  /// Fremdwährungsbeträge je Kunde (bezahlt, ohne Betrag in Berichtswährung).
  /// Kunden sind durch Projekt und Kennung bestimmt: Dieselbe Kennung hat in
  /// zwei Projekten denselben Hash.
  Future<Map<(String, String), Map<String, double>>> _otherCurrencies(List<(String, String)> customers) async {
    if (customers.isEmpty) return const {};
    final t = db.rcTransactions;
    final sum = t.amount.sum();
    final q = db.selectOnly(t)
      ..addColumns([t.project, t.customerRef, t.currency, sum])
      ..where(
        t.project.isIn({for (final c in customers) c.$1}) &
            t.customerRef.isIn({for (final c in customers) c.$2}) &
            t.status.equals(TxStatus.paid.name) &
            (t.amountReport.isNull() | t.reportCurrency.equals(reportCurrency).not()) &
            t.amount.isNotNull() &
            t.currency.isNotNull(),
      )
      ..groupBy([t.project, t.customerRef, t.currency]);
    final result = <(String, String), Map<String, double>>{};
    for (final r in await q.get()) {
      final key = (r.read(t.project)!, r.read(t.customerRef)!);
      (result[key] ??= {})[r.read(t.currency)!] = r.read(sum) ?? 0;
    }
    return result;
  }

  /// Kacheln: Kunden je Zustand mit denselben Filtern wie die Liste (ohne den
  /// Zustandsfilter) und gekündigte Abos, die in den nächsten 7 Tagen enden.
  Future<CustomerCounts> counts(CustomerFilter f, {required DateTime now}) async {
    final c = _c.appUserId.count();
    final base = f.copyWith(state: () => null, endingWithin: () => null);
    final rows =
        await (db.selectOnly(_c)
              ..addColumns([_c.state, c])
              ..where(_where(_c, base, now))
              ..groupBy([_c.state]))
            .get();
    final byState = {for (final s in CustomerState.values) s: 0};
    for (final r in rows) {
      byState[customerStateFromCode(r.read(_c.state)!)] = r.read(c) ?? 0;
    }
    final soon =
        await (db.selectOnly(_c)
              ..addColumns([c])
              ..where(_where(_c, base, now) & _endingSoon(_c, now, const Duration(days: 7))))
            .getSingle();
    return CustomerCounts(byState: byState, endingSoon: soon.read(c) ?? 0);
  }

  /// Auswertung: abgelaufene Kunden nach Grund mit Ende seit [since].
  Future<Map<ExpiryReason, int>> expiryReasons(DateTime since, {String? project}) async {
    final c = _c.appUserId.count();
    final rows =
        await (db.selectOnly(_c)
              ..addColumns([_c.expiryReason, c])
              ..where(
                _scope(_c, project) &
                    _c.state.equals(customerStateCode(CustomerState.expired)) &
                    _c.endsAt.isBiggerOrEqualValue(since.millisecondsSinceEpoch),
              )
              ..groupBy([_c.expiryReason]))
            .get();
    final result = {for (final r in ExpiryReason.values) r: 0};
    for (final r in rows) {
      final reason = expiryReasonFromCode(r.read(_c.expiryReason)) ?? ExpiryReason.unknown;
      result[reason] = result[reason]! + (r.read(c) ?? 0);
    }
    return result;
  }

  /// Auswertung: Verteilung der aktiven Zeit über alle Kunden mit Abo.
  Future<Map<ActiveBucket, int>> activeDistribution({String? project}) async {
    final rows =
        await (db.selectOnly(_c)
              ..addColumns([_c.activeDays])
              ..where(_scope(_c, project) & _c.subscriptionCount.isBiggerThanValue(0)))
            .get();
    final result = {for (final b in ActiveBucket.values) b: 0};
    for (final r in rows) {
      final b = activeBucketOf(r.read(_c.activeDays) ?? 0);
      result[b] = result[b]! + 1;
    }
    return result;
  }

  /// Produkte und Stores im Bestand (Filterzeile).
  Future<({List<String> products, List<String> stores})> facets({String? project}) async {
    Future<List<String>> distinct(GeneratedColumn<String> col) async {
      final q = db.selectOnly(_c, distinct: true)
        ..addColumns([col])
        ..where(_scope(_c, project) & col.isNotNull())
        ..orderBy([OrderingTerm.asc(col)]);
      return q.map((r) => r.read(col)!).get();
    }

    return (products: await distinct(_c.product), stores: await distinct(_c.store));
  }

  /// Zahl der Kunden im Bestand.
  Future<int> total() => count(const CustomerFilter(), now: DateTime.now().toUtc());

  /// app_user_id zu einem gehashten Kunden aus dem Index, wenn er im Bestand ist.
  Future<String?> appUserIdForRef(String ref) async =>
      (await (db.select(_c)
                ..where((t) => t.project.equals(project) & t.customerRef.equals(ref))
                ..limit(1))
              .getSingleOrNull())
          ?.appUserId;

  Future<List<CustomerSubscription>> _subscriptions(String project, String appUserId) async {
    final rows =
        await (db.select(db.rcSubscriptions)
              ..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))
              ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]))
            .get();
    return [
      for (final r in rows)
        CustomerSubscription(
          id: r.id,
          storeSubscriptionId: r.storeSubscriptionId,
          productId: r.productId,
          store: r.store,
          status: r.status,
          autoRenewalStatus: r.autoRenewalStatus,
          givesAccess: r.givesAccess,
          startsAt: _at(r.startsAt)!,
          currentPeriodEndsAt: _at(r.currentPeriodEndsAt),
          endsAt: _at(r.endsAt),
        ),
    ];
  }

  Future<List<LifecycleEvent>> _events(String project, String appUserId) async {
    final rows =
        await (db.select(db.rcLifecycleEvents)
              ..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))
              ..orderBy([(t) => OrderingTerm.asc(t.at)]))
            .get();
    return [
      for (final r in rows)
        if (lifecycleTypeFromCode(r.type) case final type?)
          LifecycleEvent(
            type: type,
            at: _at(r.at)!,
            subscriptionId: r.subscriptionId,
            productId: r.productId,
            newProductId: r.newProductId,
            cancelReason: r.cancelReason,
            expirationReason: r.expirationReason,
          ),
    ];
  }

  /// Kunde mit Abos, Events, Nutzungsdaten und Transaktionen über `customer_ref`.
  Future<CustomerDetail?> detail(String appUserId) async {
    final row = await (db.select(
      _c,
    )..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).getSingleOrNull();
    if (row == null) return null;
    final txs =
        await (db.select(db.rcTransactions)
              ..where((t) => t.project.equals(project) & t.customerRef.equals(row.customerRef))
              ..orderBy([(t) => OrderingTerm.desc(t.purchasedAt), (t) => OrderingTerm.desc(t.publicId)]))
            .get();
    final rows = [for (final t in txs) TxDao.fromDb(t, null)];
    final usage = await (db.select(
      db.rcCustomerUsage,
    )..where((t) => t.project.equals(project) & t.appUserId.equals(appUserId))).getSingleOrNull();
    final other = await _otherCurrencies([(project, row.customerRef)]);
    final report = rows
        .where((r) => r.status == TxStatus.paid && r.amountReport != null && r.reportCurrency == reportCurrency)
        .fold<double?>(null, (a, r) => (a ?? 0) + r.amountReport!);
    return CustomerDetail(
      row: row,
      subscriptions: await _subscriptions(project, appUserId),
      events: await _events(project, appUserId),
      transactions: rows,
      revenue: CustomerRevenue(report: report, other: other[(project, row.customerRef)] ?? const {}),
      renewals: countRenewals(rows),
      usage: usage == null
          ? null
          : CustomerUsage(
              lastSeenAt: _at(usage.lastSeenAt),
              country: usage.country,
              appVersion: usage.appVersion,
              platform: usage.platform,
              platformVersion: usage.platformVersion,
            ),
      usageFetchedAt: _at(usage?.fetchedAt),
    );
  }

  // ---- Nachladen (D2) ----

  /// Fortschritt des Nachladens: bekannte Zahler und davon solche mit
  /// Kundeneintrag. Fehlt für mindestens einen Zahler der Eintrag und wurde er
  /// seit der Migration noch nicht geprüft, läuft das Nachladen.
  Future<CustomerBackfill> backfill() async {
    final rows = await db
        .customSelect(
          'SELECT COUNT(*) AS total, '
          'SUM(CASE WHEN p.checked_at IS NOT NULL THEN 1 ELSE 0 END) AS checked '
          'FROM rc_payers p WHERE p.project IN (${projects.map((_) => '?').join(', ')}) AND p.is_payer = 1',
          variables: [for (final p in projects) Variable.withString(p)],
          readsFrom: {db.rcPayers},
        )
        .getSingle();
    return CustomerBackfill(total: rows.read<int>('total'), checked: rows.read<int?>('checked') ?? 0);
  }
}

/// Fortschritt des Nachladens nach dem Update (D2): geprüfte von bekannten Zahlern.
class CustomerBackfill {
  const CustomerBackfill({required this.total, required this.checked});
  final int total;
  final int checked;

  /// Solange nicht alle bekannten Zahler geprüft sind, zeigt die Kunden-Seite
  /// den Fortschritt statt Endwerten.
  bool get loading => checked < total;
}
