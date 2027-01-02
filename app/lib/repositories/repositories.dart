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
import '../domain/rc_projects.dart';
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
    this.byProject = const {},
  });
  final String currency;
  final DateTime fetchedAt;
  final double? mrr;
  final double? activeSubscriptions;
  final double? activeCustomers28d;

  /// Mehrere Projekte: Stand je Projekt-ID (null = keiner).
  final Map<String, RcOverviewSnapshot?> byProject;
}

class RcSeriesSnapshot {
  const RcSeriesSnapshot({
    required this.range,
    required this.points,
    required this.excluded,
    required this.fetchedAt,
    required this.currency,
    this.byProject = const {},
  });

  /// Zeitraum der Punkte; bei [RevenueCatRepository.latestSeries] kann er vor
  /// dem angefragten enden.
  final DateRange range;
  final List<SeriesPoint> points;
  final int excluded;

  /// Bei einer Summe der älteste Stand der enthaltenen Projekte.
  final DateTime fetchedAt;
  final String currency;

  /// Summe über mehrere Projekte: Stand je Projekt-ID (null = keiner);
  /// leer für ein einzelnes Projekt.
  final Map<String, RcSeriesSnapshot?> byProject;
}

/// Gültigkeit der Filter-Optionen je Projekt und Kennzahl.
const rcOptionsMaxAge = Duration(hours: 24);

/// Lesen und Abrufen der RevenueCat-Kennzahlen. `project` (Projekt-ID)
/// beschränkt auf ein Projekt; null meint alle einbezogenen Projekte: Lesen
/// liefert dann die Summe, Abrufen betrifft alle Projekte mit gültigem Key.
abstract class RevenueCatRepository {
  /// Einbezogene Projekte in Anzeigereihenfolge.
  List<IncludedProject> get projects;

  Future<RcOverviewSnapshot?> cachedOverview({String? project});

  /// [onQueued] meldet je Projekt, dass die Anfrage eingereiht ist; spätere
  /// Abrufe desselben Projekts kommen dann erst danach an die Reihe.
  Future<void> fetchOverview({String? project, void Function()? onQueued});

  /// Gefilterte Reihen werden getrennt von ungefilterten gecacht. Nicht
  /// unterstützte Filterwerte werden ignoriert. Nicht summierbare Kennzahlen
  /// brauchen bei mehreren Projekten ein [project], sonst null.
  Future<RcSeriesSnapshot?> cachedSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  });

  /// Für Kennzahlkarten, ungefiltert: der Abruf für [range], sonst der jüngste
  /// gespeicherte mit gleich vielen Perioden und früherem Ende.
  ///
  /// Mehrere Projekte: der jüngste Zeitraum, den alle abrufbaren Projekte mit
  /// einem Stand gemeinsam haben, sonst je Projekt der jüngste. Ist der Abruf
  /// für [range] beendet ([settled]) und für mindestens ein Projekt gelungen,
  /// gilt [range]; die übrigen Projekte tragen ihre gespeicherten Tage bei.
  Future<RcSeriesSnapshot?> latestSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    String? project,
    bool settled = false,
  });
  Future<void> fetchSeries(
    RcMetric metric,
    DateRange range,
    Resolution resolution, {
    RcFilterSelection filter = RcFilterSelection.none,
    String? project,
  });

  /// Angebotene Filter einer Kennzahl; aus dem Cache, wenn jünger als
  /// [rcOptionsMaxAge], sonst neu abgerufen. Bei Fehler: letzter Stand bzw. leer.
  /// Für mehrere Projekte ohne [project] leer (Werte sind je Projekt verschieden).
  Future<RcChartFilterOptions> filterOptions(RcMetric metric, {String? project});

  /// Heute-Wert (vorläufig) mit Vergleichswerten der Vorwoche; null = für heute noch nicht abgerufen.
  Future<RcTodaySnapshot?> cachedToday({String? project});

  /// Ruft den Echtzeit-Punkt für heute ab (nie in die Kurven-Tabellen) und
  /// liefert je Projekt die Zahl heutiger Transaktionen laut API und im Index.
  /// [onQueued] meldet je Projekt, dass die Anfrage eingereiht ist; spätere
  /// Abrufe desselben Projekts kommen dann erst danach an die Reihe.
  Future<List<RcTodayCount>> fetchToday({String? project, void Function()? onQueued});
}

/// Transaktionen eines Projekts am UTC-Tag [day]: laut Echtzeit-Chart ([api],
/// null = unbekannt) und im Transaktions-Index ([index], jeder Status). Mehr in
/// der API als im Index heißt: Ein Kauf fehlt noch in der Liste.
class RcTodayCount {
  const RcTodayCount({required this.project, required this.day, required this.api, required this.index});
  final String project;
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
    this.currencyOutdated = false,
    this.timeZone,
    this.lastOk,
    this.lastCompleteDay,
    this.lastError,
    this.lastErrorAt,
    this.backfillDone = false,
    this.backfillCursor,
    this.oldestData,
    this.rows = const [],
    this.hasGaps = false,
    DateTime? recentAt,
  }) : recentAt = recentAt ?? lastOk;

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

  /// Die Berichtswährung wurde seit dem letzten Abruf geändert: unabhängig vom
  /// Alter neu abrufen.
  final bool currencyOutdated;
  final String? timeZone;
  final DateTime? lastOk;

  /// Stand der letzten Tage einschließlich heute, ersatzweise [lastOk] (den
  /// auch das Nachladen der Historie setzt).
  final DateTime? recentAt;

  /// Zwischen dem ältesten abgedeckten Tag und heute fehlen Tage.
  final bool hasGaps;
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

  /// Ein Schritt des Nachladens (Lücken, dann Historie); false, wenn abgeschlossen.
  Future<bool> backfillStep();
  Future<void> setSelection(Set<String> appIds);
}

abstract class TransactionsRepository {
  Future<List<TxRow>> page(TxFilter filter, {int offset = 0, int limit = 50});
  Future<List<TxDayGroup>> dayGroups(TxFilter filter);
  Future<TxAggregate> total(TxFilter filter);

  /// Zusammensetzung (Käufe nach Art, Top-Produkte) mit Umsatz in [currency].
  Future<TxPeriodSummary> summary(TxFilter filter, String currency);

  /// Filterwerte, optional nur eines Projekts.
  Future<TxFacets> facets({String? project});
  Future<TxRow?> detail(String publicId, {String? project});
  Future<TxCoverage> coverage();

  /// Phase „Zahler“ ([payers]) und/oder Vervollständigung ([scan]), siehe
  /// [TxSync.run]. Mehrere Projekte nacheinander: erst die heutigen Käufe
  /// aller, dann die Zahler aller, dann die Vervollständigung, jeweils
  /// ältester Stand zuerst. [projects]: nur diese (IDs).
  Future<TxSyncResult> sync({
    bool payers = true,
    bool scan = true,
    bool forceScan = false,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    Set<String>? projects,
  });
}
