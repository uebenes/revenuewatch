/// AdMob-Synchronisierung (admob-reporting, design.md D8).
///
/// - Upsert je (Publisher, App, Plattform, Tag): Wiederholung ersetzt, addiert nie
/// - bei jedem Abruf die letzten 7 Tage neu (Korrekturen), dazu der gleiche
///   Wochentag der Vorwoche als Vergleichstag für heute
/// - Lücken nach längerer Pause vor dem Fortsetzen der Historie schließen
/// - Backfill rückwärts in Monatsblöcken bis zum 1. Januar des vorletzten
///   Jahres, Cursor in der DB
/// - leere Berichte löschen nie gespeicherte Werte
/// - andere Berichtswährung: Zeilen in der alten Währung entfallen, die Historie
///   wird in der neuen nachgeladen
/// - Fehler: letzter Stand bleibt, Fehlerklasse und Zeitpunkt werden gespeichert
library;

import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/rate_limiter.dart';
import '../../data/database.dart';
import '../../domain/periods.dart';
import '../../domain/zone_day.dart';
import 'admob_client.dart';

export '../../domain/zone_day.dart' show todayInZone;

const correctionDays = 7;

/// Ältester Tag, den Historie und Lückenschluss abrufen: 1. Januar des
/// vorletzten Jahres, Beginn des Vergleichs von „Letztes Jahr“ (24 bis 35 volle
/// Monate).
DateTime oldestReportDay(DateTime today) => DateTime.utc(today.year - 2, 1, 1);

/// So viele leere Monate in Folge beenden die Historie: Das Konto hat davor
/// keine Daten.
const _emptyMonthsToStop = 12;

/// Ob die Historie wirklich vollständig ist. Frühere App-Versionen beendeten
/// sie nach 24 Monaten; reicht sie nicht bis [oldestReportDay] und endete sie
/// nicht wegen leerer Monate, wird sie trotz [done] fortgesetzt.
bool historyComplete({
  required bool done,
  required DateTime? cursor,
  required DateTime? oldestData,
  required DateTime today,
}) {
  if (!done) return false;
  if (cursor == null || oldestData == null) return true;
  return !cursor.isAfter(oldestReportDay(today)) || monthsBetween(cursor, oldestData) >= _emptyMonthsToStop;
}

/// [historyComplete] für den gespeicherten Zustand [s].
bool storedHistoryComplete(AdmobSyncStateData s, DateTime today) {
  DateTime? day(String? v) => v == null ? null : parseIsoDate(v);
  return historyComplete(
    done: s.backfillDone,
    cursor: day(s.backfillCursor),
    oldestData: day(s.oldestData),
    today: today,
  );
}

/// Nicht abgedeckte Tage zwischen dem ältesten abgedeckten Tag und [today],
/// höchstens bis [oldestReportDay] zurück, aufsteigend.
List<DateTime> coverageGaps(Set<DateTime> covered, DateTime today) {
  if (covered.isEmpty) return const [];
  final oldest = covered.reduce((a, b) => a.isBefore(b) ? a : b);
  final limit = oldestReportDay(today);
  final start = oldest.isBefore(limit) ? limit : oldest;
  return [
    for (final d in daysIn(DateRange(start, today)))
      if (!covered.contains(d)) d,
  ];
}

/// Nächster Abruf zum Schließen von Lücken: die neueste Lücke in Monatsblöcken
/// rückwärts. Der letzte Block einer Lücke beginnt [correctionDays] Tage
/// früher, weil deren Werte beim letzten Abruf noch vorläufig waren; reicht er
/// damit in eine ältere Lücke, wird diese mit geschlossen. null = keine Lücke.
DateRange? nextGapRange(Set<DateTime> covered, DateTime today) {
  final gaps = coverageGaps(covered, today).toSet();
  if (gaps.isEmpty) return null;
  final oldest = covered.reduce((a, b) => a.isBefore(b) ? a : b);
  final limit = oldestReportDay(today);
  final floor = oldest.isBefore(limit) ? limit : oldest;
  const day = Duration(days: 1);
  DateTime gapStart(DateTime d) {
    while (gaps.contains(d.subtract(day))) {
      d = d.subtract(day);
    }
    return d;
  }

  final end = gaps.last;
  var start = gapStart(end);
  final month = DateTime.utc(end.year, end.month, 1);
  if (start.isBefore(month)) return DateRange(month, end);
  while (true) {
    var from = start.subtract(const Duration(days: correctionDays));
    if (from.isBefore(floor)) from = floor;
    final older = daysIn(DateRange(from, start.subtract(day))).where(gaps.contains).firstOrNull;
    if (older == null) return DateRange(from, end);
    start = gapStart(older);
  }
}

/// Einstellung mit der zuletzt angeforderten Berichtswährung.
String admobRequestedCurrencyKey(String publisherId) => 'admob_requested_currency:$publisherId';

class AdMobSyncResult {
  const AdMobSyncResult({required this.newRows, required this.currencyMismatch});
  final int newRows;
  final bool currencyMismatch;
}

class AdMobSync {
  AdMobSync({required this.db, required this.client, required this.publisherId, required this.currency, Clock? clock})
    : clock = clock ?? const SystemClock();

  final AppDatabase db;
  final AdMobClient client;
  final String publisherId;

  /// Angeforderte Berichtswährung.
  final String currency;
  final Clock clock;

  Future<AdmobSyncStateData?> state() =>
      (db.select(db.admobSyncState)..where((t) => t.publisher.equals(publisherId))).getSingleOrNull();

  Future<DateTime> _today() async => todayInZone((await state())?.timezone, clock.now());

  /// Lädt die letzten [correctionDays] Tage inklusive heute und den
  /// Vergleichstag der Vorwoche neu; App-Liste und Bericht parallel.
  Future<AdMobSyncResult> refreshRecent() async {
    final today = await _today();
    final range = DateRange(today.subtract(const Duration(days: correctionDays)), today);
    return _guard(() async {
      final apps = client.listApps(publisherId);
      final report = _fetch(range);
      await Future.wait<void>([apps, report]);
      // Erst die Apps: So gilt für neue Apps weiter die Regel der Auswahl.
      await _storeApps(await apps);
      final r = await _store(range, await report, today: today);
      final s = await state();
      await _updateState(
        AdmobSyncStateCompanion(
          lastOk: Value(clock.now().millisecondsSinceEpoch),
          lastError: const Value(null),
          lastErrorAt: const Value(null),
          lastCompleteDay: Value(isoDate(today.subtract(const Duration(days: 1)))),
          backfillCursor: s?.backfillCursor == null ? Value(isoDate(range.start)) : const Value.absent(),
        ),
      );
      return r;
    });
  }

  Future<Set<DateTime>> _covered() async {
    final rows = await (db.select(db.admobCoverage)..where((t) => t.publisher.equals(publisherId))).get();
    return {for (final r in rows) parseIsoDate(r.date)};
  }

  /// Ein Schritt des Nachladens: zuerst Lücken nach einer längeren Pause, dann
  /// die Historie (je ein Monatsblock rückwärts). Gibt false zurück, wenn
  /// nichts mehr nachzuladen ist.
  Future<bool> backfillStep() async {
    final s = await state();
    if (s == null) return false;
    final today = await _today();
    final complete = storedHistoryComplete(s, today);
    final gap = nextGapRange(await _covered(), today);
    if (gap != null) {
      return _guard(() async {
        // Regel des laufenden Kontos: neue Apps nicht automatisch einbeziehen.
        await _store(gap, await _fetch(gap), today: today);
        await _updateState(
          AdmobSyncStateCompanion(
            lastOk: Value(clock.now().millisecondsSinceEpoch),
            lastError: const Value(null),
            lastErrorAt: const Value(null),
          ),
        );
        // Neu lesen: Ein Wechsel der Währung setzt die Historie zurück.
        return !storedHistoryComplete((await state())!, today) || nextGapRange(await _covered(), today) != null;
      });
    }
    if (complete) return false;
    final limit = oldestReportDay(today);
    final cursor = s.backfillCursor == null ? today : parseIsoDate(s.backfillCursor!);
    if (!cursor.isAfter(limit)) {
      await _finishBackfill();
      return false;
    }
    final end = cursor.subtract(const Duration(days: 1));
    var start = DateTime.utc(end.year, end.month, 1);
    if (start.isBefore(limit)) start = limit;
    final range = DateRange(start, end);
    return _guard(() async {
      final r = await _store(range, await _fetch(range), today: today, backfill: true);
      final reachedLimit = !start.isAfter(limit);
      await _updateState(
        AdmobSyncStateCompanion(
          backfillCursor: Value(isoDate(start)),
          // Nach alter Grenze beendet: ab hier wieder eine laufende Historie.
          backfillDone: const Value(false),
          lastOk: Value(clock.now().millisecondsSinceEpoch),
          lastError: const Value(null),
          lastErrorAt: const Value(null),
        ),
      );
      if (reachedLimit || (r.newRows == 0 && await _emptyMonthsBefore(start) >= _emptyMonthsToStop)) {
        await _finishBackfill();
        // Nur nach einem Wechsel der Währung sind hier noch Lücken offen.
        return nextGapRange(await _covered(), today) != null;
      }
      return true;
    });
  }

  Future<int> _emptyMonthsBefore(DateTime start) async {
    final oldest = await _oldestDataDay();
    if (oldest == null) return monthsBetween(start, await _today());
    return monthsBetween(start, oldest);
  }

  Future<DateTime?> _oldestDataDay() async {
    final q = db.selectOnly(db.admobDaily)
      ..addColumns([db.admobDaily.date.min()])
      ..where(db.admobDaily.publisher.equals(publisherId));
    final v = await q.map((r) => r.read(db.admobDaily.date.min())).getSingleOrNull();
    return v == null ? null : parseIsoDate(v);
  }

  /// Tage vor dem ersten Tag mit Daten gelten als „keine Daten verfügbar“.
  Future<void> _finishBackfill() async {
    final oldest = await _oldestDataDay();
    await db.transaction(() async {
      final del = db.delete(db.admobCoverage)..where((t) => t.publisher.equals(publisherId));
      if (oldest != null) del.where((t) => t.date.isSmallerThanValue(isoDate(oldest)));
      if (oldest != null) await del.go();
      await _updateState(
        AdmobSyncStateCompanion(
          backfillDone: const Value(true),
          oldestData: Value(oldest == null ? null : isoDate(oldest)),
        ),
      );
    });
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on SourceException catch (e) {
      if (e.kind != ErrorKind.cancelled) {
        await _updateState(
          AdmobSyncStateCompanion(
            lastError: Value(e.kind.name),
            lastErrorAt: Value(clock.now().millisecondsSinceEpoch),
          ),
        );
      }
      rethrow;
    }
  }

  Future<void> _updateState(AdmobSyncStateCompanion c) async {
    final existing = await state();
    if (existing == null) {
      await db.into(db.admobSyncState).insert(c.copyWith(publisher: Value(publisherId)));
    } else {
      await (db.update(db.admobSyncState)..where((t) => t.publisher.equals(publisherId))).write(c);
    }
  }

  /// Gleicht die App-Liste mit `accounts.apps.list` ab. Erstauswahl: alle
  /// Apps; später neu hinzugekommene Apps sind nicht ausgewählt und werden
  /// als Hinweis angezeigt (acknowledged = false).
  Future<void> _storeApps(List<AdMobAppInfo> apps) async {
    await db.transaction(() async {
      final existing = {
        for (final a in await (db.select(db.admobApps)..where((t) => t.publisher.equals(publisherId))).get())
          a.appId: a,
      };
      final initialized = existing.isNotEmpty || await db.getSetting('admob_apps_initialized:$publisherId') != null;
      for (final a in apps) {
        final known = existing[a.appId];
        if (known == null) {
          await db
              .into(db.admobApps)
              .insert(
                AdmobAppsCompanion.insert(
                  publisher: publisherId,
                  appId: a.appId,
                  name: a.name,
                  platform: a.platform,
                  selected: Value(!initialized),
                  acknowledged: Value(!initialized),
                ),
              );
        } else if (known.name != a.name || known.platform != a.platform) {
          await (db.update(db.admobApps)..where((t) => t.publisher.equals(publisherId) & t.appId.equals(a.appId)))
              .write(AdmobAppsCompanion(name: Value(a.name), platform: Value(a.platform)));
        }
      }
      if (apps.isNotEmpty) await db.setSetting('admob_apps_initialized:$publisherId', '1');
    });
  }

  Future<NetworkReport> _fetch(DateRange range) =>
      client.networkReport(publisherId: publisherId, range: range, currency: currency);

  /// Schreibt den Bericht über [range] in einer Transaktion.
  Future<AdMobSyncResult> _store(
    DateRange range,
    NetworkReport report, {
    required DateTime today,
    bool backfill = false,
  }) async {
    final now = clock.now().millisecondsSinceEpoch;
    final provisionalFrom = today.subtract(const Duration(days: correctionDays - 1));
    var newRows = 0;
    await db.transaction(() async {
      final existingApps = {
        for (final a in await (db.select(db.admobApps)..where((t) => t.publisher.equals(publisherId))).get())
          a.appId: a,
      };
      final initialized = existingApps.isNotEmpty || await db.getSetting('admob_apps_initialized:$publisherId') != null;
      final customized = await db.getSetting('admob_selection_custom:$publisherId') != null;
      // Neue Apps im laufenden Konto werden nicht automatisch einbezogen; im
      // Backfill gefundene ältere Apps gelten als Teil der Erstauswahl, solange
      // der Nutzer die Auswahl nicht angepasst hat.
      final autoSelect = backfill ? !customized : !initialized;
      for (final r in report.rows) {
        final key = isoDate(r.date);
        final before =
            await (db.select(db.admobDaily)..where(
                  (t) =>
                      t.publisher.equals(publisherId) &
                      t.appId.equals(r.appId) &
                      t.platform.equals(r.platform) &
                      t.date.equals(key),
                ))
                .getSingleOrNull();
        if (before == null) newRows++;
        await db
            .into(db.admobDaily)
            .insertOnConflictUpdate(
              AdmobDailyCompanion.insert(
                publisher: publisherId,
                appId: r.appId,
                platform: r.platform,
                date: key,
                earningsMicros: Value(r.earningsMicros),
                currency: report.currency,
                impressions: Value(r.impressions),
                requests: Value(r.requests),
                matched: Value(r.matched),
                clicks: Value(r.clicks),
                provisional: Value(!r.date.isBefore(provisionalFrom)),
                fetchedAt: now,
              ),
            );
        final known = existingApps[r.appId];
        if (known == null) {
          final app = AdmobAppsCompanion.insert(
            publisher: publisherId,
            appId: r.appId,
            name: r.appName,
            platform: r.platform,
            selected: Value(autoSelect),
            acknowledged: Value(autoSelect),
          );
          await db.into(db.admobApps).insert(app);
          existingApps[r.appId] = AdmobApp(
            publisher: publisherId,
            appId: r.appId,
            name: r.appName,
            platform: r.platform,
            selected: autoSelect,
            acknowledged: autoSelect,
          );
        } else if (known.name == known.appId && r.appName != r.appId) {
          await (db.update(db.admobApps)..where((t) => t.publisher.equals(publisherId) & t.appId.equals(r.appId)))
              .write(AdmobAppsCompanion(name: Value(r.appName)));
        }
      }
      await _dropOtherCurrency(range, report.currency);
      // Ältere Tage werden endgültig, sobald sie aus der Korrekturfrist fallen.
      await (db.update(db.admobDaily)
            ..where((t) => t.publisher.equals(publisherId) & t.date.isSmallerThanValue(isoDate(provisionalFrom))))
          .write(const AdmobDailyCompanion(provisional: Value(false)));
      for (final d in daysIn(range)) {
        await db
            .into(db.admobCoverage)
            .insertOnConflictUpdate(
              AdmobCoverageCompanion.insert(
                publisher: publisherId,
                date: isoDate(d),
                provisional: Value(!d.isBefore(provisionalFrom)),
              ),
            );
      }
      await (db.update(db.admobCoverage)
            ..where((t) => t.publisher.equals(publisherId) & t.date.isSmallerThanValue(isoDate(provisionalFrom))))
          .write(const AdmobCoverageCompanion(provisional: Value(false)));
      if (report.rows.isNotEmpty) {
        await db.setSetting('admob_apps_initialized:$publisherId', '1');
      }
      await db.setSetting(admobRequestedCurrencyKey(publisherId), report.requestedCurrency);
      await _updateState(AdmobSyncStateCompanion(currency: Value(report.currency)));
    });
    return AdMobSyncResult(newRows: newRows, currencyMismatch: report.currencyMismatch);
  }

  /// Entfernt Zeilen in einer anderen Währung als [currency]. Gab es welche,
  /// gilt nur noch [range] als abgedeckt, und die Historie beginnt dort neu.
  Future<void> _dropOtherCurrency(DateRange range, String currency) async {
    final dropped = await (db.delete(
      db.admobDaily,
    )..where((t) => t.publisher.equals(publisherId) & t.currency.equals(currency).not())).go();
    if (dropped == 0) return;
    await (db.delete(db.admobCoverage)..where(
          (t) =>
              t.publisher.equals(publisherId) &
              (t.date.isSmallerThanValue(isoDate(range.start)) | t.date.isBiggerThanValue(isoDate(range.end))),
        ))
        .go();
    await _updateState(
      AdmobSyncStateCompanion(
        backfillCursor: Value(isoDate(range.start)),
        backfillDone: const Value(false),
        oldestData: const Value(null),
      ),
    );
  }
}
