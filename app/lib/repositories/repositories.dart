/// Repository-Schnittstellen (design.md D1): Demo und Echtdaten über dieselben
/// Schnittstellen. Die UI liest nur lokal (Cache bzw. Demodaten); `fetch…`
/// aktualisiert den Speicher.
library;

import 'package:dio/dio.dart';

import '../data/tx_dao.dart';
import '../domain/ad_analysis.dart';
import '../domain/metrics.dart';
import '../domain/periods.dart';
import '../domain/rc_filters.dart';
import '../domain/rc_metrics.dart';
import '../domain/rc_today.dart';
import '../domain/transactions.dart';
import '../sources/revenuecat/tx_sync.dart';

class RcOverviewSnapshot {
  const RcOverviewSnapshot({
    required this.currency,
    required this.fetchedAt,
    this.mrr,
    this.activeSubscriptions,
    this.activeCustomers28d,
  });
  final String currency;
  final DateTime fetchedAt;
  final double? mrr;
  final double? activeSubscriptions;
  final double? activeCustomers28d;
}

class RcSeriesSnapshot {
  const RcSeriesSnapshot({
    required this.points,
    required this.excluded,
    required this.fetchedAt,
    required this.currency,
  });
  final List<SeriesPoint> points;
  final int excluded;
  final DateTime fetchedAt;
  final String currency;
}

/// Chart-Kennzahl für den Abruf: Netto nutzt die Brutto-Chart.
RcMetric chartMetricFor(RcMetric m) => m == RcMetric.net ? RcMetric.gross : m;

/// Gültigkeit der Filter-Optionen je Projekt und Kennzahl.
const rcOptionsMaxAge = Duration(hours: 24);

abstract class RevenueCatRepository {
  Future<RcOverviewSnapshot?> cachedOverview();
  Future<void> fetchOverview();

  /// Gefilterte Reihen werden getrennt von ungefilterten gecacht. Nicht
  /// unterstützte Filterwerte werden ignoriert.
  Future<RcSeriesSnapshot?> cachedSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
  });
  Future<void> fetchSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
  });

  /// Angebotene Filter einer Kennzahl; aus dem Cache, wenn jünger als
  /// [rcOptionsMaxAge], sonst neu abgerufen. Bei Fehler: letzter Stand bzw. leer.
  Future<RcChartFilterOptions> filterOptions(RcMetric metric);

  /// Heute-Wert (vorläufig) mit Delta; null = für heute noch nicht abgerufen.
  Future<RcTodaySnapshot?> cachedToday();

  /// Ruft den Echtzeit-Punkt für heute ab (nie in die Kurven-Tabellen) und
  /// liefert die Zahl heutiger Transaktionen laut API und im Index.
  Future<RcTodayCount?> fetchToday();
}

/// Transaktionen des UTC-Tages [day]: laut Echtzeit-Chart ([api], null =
/// unbekannt) und im Transaktions-Index ([index], jeder Status). Mehr in der
/// API als im Index heißt: Ein Kauf fehlt noch in der Liste.
class RcTodayCount {
  const RcTodayCount({required this.day, required this.api, required this.index});
  final DateTime day;
  final int? api;
  final int index;
}

class AdMobApp {
  const AdMobApp({
    required this.appId,
    required this.name,
    required this.platform,
    required this.selected,
    required this.acknowledged,
  });
  final String appId;
  final String name;
  final String platform;
  final bool selected;
  final bool acknowledged;
}

class AdMobSnapshot {
  const AdMobSnapshot({
    required this.days,
    required this.provisional,
    required this.apps,
    required this.currency,
    required this.currencyMismatch,
    this.timeZone,
    this.lastOk,
    this.lastCompleteDay,
    this.lastError,
    this.lastErrorAt,
    this.backfillDone = false,
    this.backfillCursor,
    this.oldestData,
    this.rows = const [],
  });

  /// Tageswerte der ausgewählten Apps; fehlender Schlüssel = nicht abgedeckt.
  final Map<DateTime, AdCounts> days;

  /// Tageswerte je ausgewählter App und Plattform (abgedeckte Tage), für
  /// Filter und Aufteilung nach App.
  final List<AdRow> rows;
  final Set<DateTime> provisional;
  final List<AdMobApp> apps;
  final String currency;

  /// Gespeicherte Beträge liegen (teilweise) nicht in der Berichtswährung vor.
  final bool currencyMismatch;
  final String? timeZone;
  final DateTime? lastOk;
  final DateTime? lastCompleteDay;
  final String? lastError;
  final DateTime? lastErrorAt;
  final bool backfillDone;
  final DateTime? backfillCursor;
  final DateTime? oldestData;

  int get selectedCount => apps.where((a) => a.selected).length;
  bool get hasUnacknowledgedApps => apps.any((a) => !a.acknowledged);
  bool get stale => lastErrorAt != null && (lastOk == null || lastErrorAt!.isAfter(lastOk!));
}

abstract class AdMobRepository {
  Future<AdMobSnapshot> snapshot();
  Future<void> refresh();

  /// Ein Backfill-Schritt; false, wenn abgeschlossen.
  Future<bool> backfillStep();
  Future<void> setSelection(Set<String> appIds);
}

abstract class TransactionsRepository {
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50});
  Future<List<TxDayGroup>> dayGroups(TxFilter filter);
  Future<TxAggregate> total(TxFilter filter);
  Future<TxFacets> facets();
  Future<TxRow?> detail(String publicId);
  Future<TxCoverage> coverage();

  /// Phase „Zahler“ ([payers]) und/oder Vervollständigung ([scan]), siehe
  /// [TxSync.run].
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
  });
}
