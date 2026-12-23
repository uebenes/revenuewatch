/// Transaktionsindex: Speichern (dedupliziert), Filtern, Summen, Details.
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/rc_today.dart';
import '../domain/transactions.dart';
import 'database.dart';

class TxFilter {
  const TxFilter({
    this.start,
    this.end,
    this.store,
    this.type,
    this.country,
    this.status,
    this.product,
    this.project,
    this.query = '',
  });

  /// UTC-Kauftage (inklusive), ISO-Format.
  final String? start;
  final String? end;
  final String? store;
  final TxType? type;
  final String? country;
  final TxStatus? status;
  final String? product;

  /// Projekt-ID; null = alle einbezogenen Projekte.
  final String? project;
  final String query;

  TxFilter copyWith({
    String? start,
    String? end,
    String? Function()? store,
    TxType? Function()? type,
    String? Function()? country,
    TxStatus? Function()? status,
    String? Function()? product,
    String? Function()? project,
    String? query,
  }) => TxFilter(
    start: start ?? this.start,
    end: end ?? this.end,
    store: store == null ? this.store : store(),
    type: type == null ? this.type : type(),
    country: country == null ? this.country : country(),
    status: status == null ? this.status : status(),
    product: product == null ? this.product : product(),
    project: project == null ? this.project : project(),
    query: query ?? this.query,
  );
}

/// Summe einer Gruppe: Anzahl, Summe in Berichtswährung (nur explizit
/// gelieferte Beträge) und Fremdwährungsbeträge separat.
class TxAggregate {
  const TxAggregate({required this.count, required this.reportSum, required this.otherCurrencies});
  final int count;

  /// null, wenn keine Zeile einen Betrag in Berichtswährung hat.
  final double? reportSum;

  /// Währung → Summe der Beträge ohne Betrag in Berichtswährung.
  final Map<String, double> otherCurrencies;
}

/// Umsatz eines Produkts in Berichtswährung.
class TxProductSum {
  const TxProductSum(this.product, this.revenue);
  final String product;
  final double revenue;
}

/// Zusammensetzung eines Zeitraums laut Index: bezahlte Käufe nach Art,
/// erstattete Käufe und die umsatzstärksten Produkte.
class TxPeriodSummary {
  const TxPeriodSummary({
    this.newPurchases = 0,
    this.renewals = 0,
    this.oneTime = 0,
    this.other = 0,
    this.refunded = 0,
    this.products = const [],
  });

  /// Aus Gruppen (Art, Status, Anzahl); jede Transaktion zählt genau einmal.
  factory TxPeriodSummary.of(Iterable<(TxType, TxStatus, int)> groups, List<TxProductSum> products) {
    int paid(bool Function(TxType) match) =>
        groups.where((g) => g.$2 == TxStatus.paid && match(g.$1)).fold(0, (a, g) => a + g.$3);
    const named = {TxType.initialPurchase, TxType.renewal, TxType.nonRenewing};
    return TxPeriodSummary(
      newPurchases: paid((t) => t == TxType.initialPurchase),
      renewals: paid((t) => t == TxType.renewal),
      oneTime: paid((t) => t == TxType.nonRenewing),
      other: paid((t) => !named.contains(t)),
      refunded: groups.where((g) => g.$2 == TxStatus.refunded).fold(0, (a, g) => a + g.$3),
      products: products,
    );
  }

  final int newPurchases;
  final int renewals;
  final int oneTime;

  /// Bezahlt, aber Produktwechsel oder Art unbekannt.
  final int other;
  final int refunded;

  /// Höchster Umsatz zuerst; ohne Erstattungen und andere Währungen.
  final List<TxProductSum> products;
}

/// Zahl der Produkte in [TxPeriodSummary.products].
const topProductCount = 5;

class TxDayGroup {
  const TxDayGroup(this.date, this.aggregate);
  final String date;
  final TxAggregate aggregate;
}

class TxFacets {
  const TxFacets({required this.stores, required this.countries, required this.types, this.products = const []});
  final List<String> stores;

  /// Produkte, die im Index vorkommen.
  final List<String> products;
  final List<String> countries;
  final List<TxType> types;
}

class TxDao {
  TxDao(this.db, String project) : projects = [project];

  /// Liest über mehrere Projekte; Schreiben braucht genau eines.
  TxDao.forProjects(this.db, this.projects);

  final AppDatabase db;
  final List<String> projects;
  String get project => projects.single;

  Expression<bool> _included($RcTransactionsTable t) =>
      projects.length == 1 ? t.project.equals(projects.single) : t.project.isIn(projects);

  // ---- Mapping ----

  static TxRow fromDb(RcTransaction t, RcTxDetail? d) {
    final sub = t.subscriptionJson == null
        ? <String, Object?>{}
        : (jsonDecode(t.subscriptionJson!) as Map).cast<String, Object?>();
    final event = d?.eventJson == null ? null : (jsonDecode(d!.eventJson!) as Map).cast<String, Object?>();
    return TxRow(
      project: t.project,
      publicId: t.publicId,
      transactionId: t.transactionId,
      customerRef: t.customerRef,
      product: t.product,
      purchasedAt: DateTime.parse(t.purchasedAt).toUtc(),
      store: t.store,
      type: txTypeFromCode(t.type),
      country: t.country,
      amount: t.amount,
      currency: t.currency,
      amountReport: t.amountReport,
      reportCurrency: t.reportCurrency,
      status: TxStatus.values.firstWhere((s) => s.name == t.status, orElse: () => TxStatus.unknown),
      subscriptionId: t.subscriptionId,
      expirationAt: t.expirationAt == null ? null : DateTime.parse(t.expirationAt!).toUtc(),
      effectiveExpirationAt: d?.effectiveExpirationAt == null
          ? null
          : DateTime.parse(d!.effectiveExpirationAt!).toUtc(),
      gross: d?.gross,
      tax: d?.tax,
      commission: d?.commission,
      proceeds: d?.proceeds,
      subscription: sub,
      event: event,
      updatedAt: DateTime.parse(t.updatedAt).toUtc(),
    );
  }

  Future<TxRow?> byKey(String store, String transactionId) async {
    final t =
        await (db.select(db.rcTransactions)
              ..where((r) => r.project.equals(project) & r.store.equals(store) & r.transactionId.equals(transactionId)))
            .getSingleOrNull();
    if (t == null) return null;
    final d =
        await (db.select(db.rcTxDetails)
              ..where((r) => r.project.equals(project) & r.store.equals(store) & r.transactionId.equals(transactionId)))
            .getSingleOrNull();
    return fromDb(t, d);
  }

  Future<TxRow?> byPublicId(String publicId, {String? project}) async {
    final t =
        await (db.select(db.rcTransactions)
              ..where(
                (r) =>
                    _included(r) &
                    r.publicId.equals(publicId) &
                    (project == null ? const Constant(true) : r.project.equals(project)),
              )
              ..orderBy([(r) => OrderingTerm.asc(r.project)])
              ..limit(1))
            .getSingleOrNull();
    return t == null ? null : TxDao(db, t.project).byKey(t.store, t.transactionId);
  }

  /// Speichert Zeilen; vorhandene werden gemäß Dedupe-Regeln zusammengeführt.
  Future<void> upsertAll(Iterable<TxRow> rows) => db.transaction(() async {
    for (final incoming in dedupeTransactions(rows)) {
      final existing = await byKey(incoming.store, incoming.transactionId);
      final row = existing == null ? incoming : dedupeTransactions([existing, incoming]).single;
      await db
          .into(db.rcTransactions)
          .insertOnConflictUpdate(
            RcTransactionsCompanion.insert(
              project: project,
              store: row.store,
              transactionId: row.transactionId,
              publicId: row.publicId,
              customerRef: row.customerRef,
              product: Value(row.product),
              purchasedAt: row.purchasedAt.toIso8601String(),
              date: row.date,
              type: txTypeCode(row.type),
              country: Value(row.country),
              amount: Value(row.amount),
              currency: Value(row.currency),
              amountReport: Value(row.amountReport),
              reportCurrency: Value(row.reportCurrency),
              status: row.status.name,
              subscriptionId: Value(row.subscriptionId),
              expirationAt: Value(row.expirationAt?.toIso8601String()),
              subscriptionJson: Value(jsonEncode(row.subscription)),
              updatedAt: row.updatedAt.toIso8601String(),
            ),
          );
      await db
          .into(db.rcTxDetails)
          .insertOnConflictUpdate(
            RcTxDetailsCompanion.insert(
              project: project,
              store: row.store,
              transactionId: row.transactionId,
              currency: Value(row.currency),
              gross: Value(row.gross),
              tax: Value(row.tax),
              commission: Value(row.commission),
              proceeds: Value(row.proceeds),
              eventJson: Value(row.event == null ? null : jsonEncode(row.event)),
              effectiveExpirationAt: Value(row.effectiveExpirationAt?.toIso8601String()),
            ),
          );
    }
  });

  // ---- Abfragen ----

  Expression<bool> _where($RcTransactionsTable t, TxFilter f) {
    Expression<bool> e = _included(t);
    if (f.project != null) e = e & t.project.equals(f.project!);
    if (f.start != null) e = e & t.date.isBiggerOrEqualValue(f.start!);
    if (f.end != null) e = e & t.date.isSmallerOrEqualValue(f.end!);
    if (f.store != null) e = e & t.store.equals(f.store!);
    if (f.type != null) e = e & t.type.equals(txTypeCode(f.type!));
    if (f.country != null) e = e & t.country.equals(f.country!);
    if (f.status != null) e = e & t.status.equals(f.status!.name);
    if (f.product != null) e = e & t.product.equals(f.product!);
    final q = f.query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final like = '%${q.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
      e =
          e &
          (t.product.lower().like(like, escapeChar: r'\') |
              t.transactionId.lower().like(like, escapeChar: r'\') |
              t.customerRef.lower().like(like, escapeChar: r'\') |
              t.publicId.lower().like(like, escapeChar: r'\'));
    }
    return e;
  }

  /// Eine Seite der gefilterten Liste, neueste zuerst.
  Future<List<TxRow>> page(TxFilter f, {int offset = 0, int limit = 50}) async {
    final rows =
        await (db.select(db.rcTransactions)
              ..where((t) => _where(t, f))
              ..orderBy([
                (t) => OrderingTerm.desc(t.purchasedAt),
                (t) => OrderingTerm.desc(t.publicId),
                (t) => OrderingTerm.asc(t.project),
              ])
              ..limit(limit, offset: offset))
            .get();
    return [for (final r in rows) fromDb(r, null)];
  }

  Stream<int> watchCount(TxFilter f) {
    final c = db.rcTransactions.publicId.count();
    final q = db.selectOnly(db.rcTransactions)
      ..addColumns([c])
      ..where(_where(db.rcTransactions, f));
    return q.map((r) => r.read(c) ?? 0).watchSingle();
  }

  /// Tagesgruppen über alle gefilterten Zeilen (nicht nur geladene).
  Future<List<TxDayGroup>> dayGroups(TxFilter f) async {
    final t = db.rcTransactions;
    final count = t.publicId.count();
    final report = t.amountReport.sum();
    final q = db.selectOnly(t)
      ..addColumns([t.date, count, report])
      ..where(_where(t, f))
      ..groupBy([t.date])
      ..orderBy([OrderingTerm.desc(t.date)]);
    final base = await q.map((r) => (r.read(t.date)!, r.read(count) ?? 0, r.read(report))).get();
    final others = await _otherCurrencies(f, byDay: true);
    return [
      for (final (date, n, sum) in base)
        TxDayGroup(date, TxAggregate(count: n, reportSum: sum, otherCurrencies: others[date] ?? const {})),
    ];
  }

  /// Bezahlte Käufe mit Zeitpunkt in [from, to) (UTC): Summe der Beträge in
  /// [currency] und Anzahl ohne Betrag in dieser Währung (Heute-Wert/-Delta).
  /// Zahl der Transaktionen mit Kaufzeit in [from, to), jeder Status.
  Future<int> countPurchased(DateTime from, DateTime to) async {
    final t = db.rcTransactions;
    final count = t.publicId.count();
    final row =
        await (db.selectOnly(t)
              ..addColumns([count])
              ..where(
                _included(t) &
                    t.purchasedAt.isBiggerOrEqualValue(from.toUtc().toIso8601String()) &
                    t.purchasedAt.isSmallerThanValue(to.toUtc().toIso8601String()),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<PaidSum> paidSum(DateTime from, DateTime to, String currency) async {
    final t = db.rcTransactions;
    final inRange =
        _included(t) &
        t.status.equals('paid') &
        t.purchasedAt.isBiggerOrEqualValue(from.toUtc().toIso8601String()) &
        t.purchasedAt.isSmallerThanValue(to.toUtc().toIso8601String());
    final reported = t.amountReport.isNotNull() & t.reportCurrency.equals(currency);
    final sum = t.amountReport.sum();
    final known =
        await (db.selectOnly(t)
              ..addColumns([sum])
              ..where(inRange & reported))
            .getSingle();
    final count = t.publicId.count();
    final other =
        await (db.selectOnly(t)
              ..addColumns([count])
              ..where(
                inRange &
                    (t.amountReport.isNull() | t.reportCurrency.isNull() | t.reportCurrency.equals(currency).not()),
              ))
            .getSingle();
    return PaidSum(sum: known.read(sum) ?? 0, otherCurrency: other.read(count) ?? 0);
  }

  Future<TxAggregate> total(TxFilter f) async {
    final t = db.rcTransactions;
    final count = t.publicId.count();
    final report = t.amountReport.sum();
    final q = db.selectOnly(t)
      ..addColumns([count, report])
      ..where(_where(t, f));
    final r = await q.getSingle();
    final others = await _otherCurrencies(f, byDay: false);
    return TxAggregate(count: r.read(count) ?? 0, reportSum: r.read(report), otherCurrencies: others[''] ?? const {});
  }

  /// Zusammensetzung der gefilterten Käufe; Produktumsatz in [currency].
  Future<TxPeriodSummary> summary(TxFilter f, String currency) async {
    final t = db.rcTransactions;
    final count = t.publicId.count();
    final groups =
        await (db.selectOnly(t)
              ..addColumns([t.type, t.status, count])
              ..where(_where(t, f))
              ..groupBy([t.type, t.status]))
            .map(
              (r) => (
                txTypeFromCode(r.read(t.type)!),
                TxStatus.values.asNameMap()[r.read(t.status)] ?? TxStatus.unknown,
                r.read(count) ?? 0,
              ),
            )
            .get();
    final sum = t.amountReport.sum();
    final products =
        await (db.selectOnly(t)
              ..addColumns([t.product, sum])
              ..where(
                _where(t, f) & t.status.equals('paid') & t.amountReport.isNotNull() & t.reportCurrency.equals(currency),
              )
              ..groupBy([t.product])
              ..orderBy([OrderingTerm.desc(sum), OrderingTerm.asc(t.product)])
              ..limit(topProductCount))
            .map((r) => TxProductSum(r.read(t.product) ?? '', r.read(sum) ?? 0))
            .get();
    return TxPeriodSummary.of(groups, products);
  }

  Future<Map<String, Map<String, double>>> _otherCurrencies(TxFilter f, {required bool byDay}) async {
    final t = db.rcTransactions;
    final sum = t.amount.sum();
    final q = db.selectOnly(t)
      ..addColumns([if (byDay) t.date, t.currency, sum])
      ..where(_where(t, f) & t.amountReport.isNull() & t.amount.isNotNull() & t.currency.isNotNull())
      ..groupBy([if (byDay) t.date, t.currency]);
    final result = <String, Map<String, double>>{};
    for (final r in await q.get()) {
      final key = byDay ? r.read(t.date)! : '';
      (result[key] ??= {})[r.read(t.currency)!] = r.read(sum) ?? 0;
    }
    return result;
  }

  Future<TxFacets> facets({String? project}) async {
    final scope =
        _included(db.rcTransactions) &
        (project == null ? const Constant(true) : db.rcTransactions.project.equals(project));
    final t = db.rcTransactions;
    Future<List<String>> distinct(GeneratedColumn<String> c) async {
      final q = db.selectOnly(t, distinct: true)
        ..addColumns([c])
        ..where(scope & c.isNotNull())
        ..orderBy([OrderingTerm.asc(c)]);
      return q.map((r) => r.read(c)!).get();
    }

    return TxFacets(
      stores: await distinct(t.store),
      countries: await distinct(t.country),
      types: (await distinct(t.type)).map(txTypeFromCode).toList(),
      products: await distinct(t.product),
    );
  }
}
