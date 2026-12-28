/// Transaktions-Sync auf dem Gerät (design.md D7).
///
/// Die RevenueCat-API v2 hat keine projektweite Transaktionsliste. Transaktionen
/// gibt es nur pro Kunde, und die Kundenliste ist unsortiert und enthält keinen
/// Hinweis auf Käufe. Die Customer-Information-Endpunkte sind auf 480
/// Anfragen pro Minute begrenzt. Deshalb ein Vorlauf und zwei Phasen:
///
/// 0. **Heute** (revenuecat-fast-load-net-arr): Kunden, deren letzter Kauf
///    laut Audience-Abfrage heute war (auch Verlängerungen und neue Käufer),
///    danach Kunden, deren bekannte Abo-Periode gerade endete oder endet. Ohne
///    eigenen Checkpoint; hier geprüfte Kunden überspringen die Phasen danach.
/// 1. **Zahler** (schnell): bekannte zahlende Kunden, neueste Käufe zuerst.
///    Die Liste füllt sich nach jedem Block, ohne vorher alle Kunden zu laden.
///    Kunden ohne Kauf in den letzten [recentPayerWindow] werden hier
///    übersprungen; sie können nur durch einen neuen Kauf (App-Nutzung,
///    `last_seen_at`) neue Transaktionen haben und werden dann in Phase 2 erfasst.
///    Events und Transaktionen lädt diese Phase nur, wenn sich Abos oder Käufe
///    des Kunden geändert haben ([_canReuse]).
/// 2. **Vervollständigung** (Hintergrund), fortsetzbar über mehrere Läufe und
///    den Hintergrund-Task:
///    - **Audience-Abfrage** (audience-based-payer-sync D1–D5): zählt die
///      Zahler über `firstPurchaseAt`-Fenster auf, die halbiert werden, bis
///      jedes vollständig geliefert wird (Tagesfenster weiter nach Store und
///      Land). Details nur für neue Zahler, bei geändertem Status oder einer
///      letzten Prüfung älter als [payerRecheckAfter]. Checkpoint nach jeder
///      Preview-Antwort und jedem Zahler-Block.
///    - **Rückfall** ohne Audiences-Berechtigung, bei fehlendem Endpunkt,
///      unbrauchbarer Antwort oder gesetztem Flag [audienceDisabledSetting]:
///      Kundenliste Seite für Seite; die Kandidaten einer Seite werden sofort
///      geprüft. Checkpoint nach jedem Block (Cursor und offene Kunden der
///      aktuellen Seite). Nach einem vollständigen Durchlauf prüfen weitere
///      Durchläufe nur Kunden, die seit dessen Start aktiv waren
///      (`last_seen_at`/`first_seen_at`), spätestens alle [fullRecheckAfter]
///      wieder alle.
///
/// Exklusiver Lock über ein DB-Flag mit Lease. Kunden werden in Blöcken zu
/// [concurrency] abgefragt; solange das Minutenkontingent der Kunden-Endpunkte
/// Platz hat, laufen bis zu [burst] Blöcke gleichzeitig, sonst nur einer.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/log.dart';
import '../../core/rate_limiter.dart';
import '../../data/customers_dao.dart';
import '../../data/database.dart';
import '../../data/tx_dao.dart';
import '../../domain/customers.dart';
import '../../domain/rc_projects.dart';
import '../../domain/transactions.dart';
import 'audience.dart';
import 'rc_client.dart' hide Json;

enum TxSyncPhase {
  /// Heutige Käufe; gehört zur Aktualisierung der Zahler.
  today,
  payers,
  scan,
}

class TxSyncProgress {
  const TxSyncProgress({
    required this.phase,
    required this.done,
    required this.total,
    this.listingComplete = false,
    this.countsPayers = false,
    this.project,
  });
  final TxSyncPhase phase;

  /// Gerade bearbeitetes Projekt (ID); null, wenn unbekannt.
  final String? project;

  TxSyncProgress forProject(String id) => TxSyncProgress(
    phase: phase,
    done: done,
    total: total,
    listingComplete: listingComplete,
    countsPayers: countsPayers,
    project: id,
  );

  /// Vervollständigung über die Audience-Abfrage: [done]/[total] zählen Zahler.
  final bool countsPayers;

  /// Phasen Heute und Zahler: geprüfte Kunden. Phase Vervollständigung: in diesem
  /// Durchlauf gelistete Kunden, deren Prüfung abgeschlossen ist.
  final int done;

  /// Phase Heute: bisher gefundene Kunden. Phase Zahler: Anzahl Zahler. Phase Vervollständigung: bisher gelistete
  /// Kunden (die Gesamtzahl ist erst am Ende bekannt).
  final int total;
  final bool listingComplete;

  double? get fraction => total == 0 || (phase == TxSyncPhase.scan && !listingComplete) ? null : done / total;
}

enum TxSyncOutcome { completed, partial, cancelled, locked, failed }

class TxSyncResult {
  const TxSyncResult(this.outcome, {this.newTransactions = 0, this.error, this.errors = const {}, this.startedAt});
  final TxSyncOutcome outcome;
  final int newTransactions;
  final SourceException? error;

  /// Fehler je Projekt-ID; der Lauf kann trotzdem abgeschlossen sein.
  final Map<String, SourceException> errors;

  /// Beginn (ms) eines Laufs von [TxSync.run]; siehe dort `checkedSince`.
  final int? startedAt;
}

/// Fortsetzbarer Stand eines Vervollständigungs-Durchlaufs. Bewusst klein:
/// nur Cursor und die offenen Kunden der aktuellen Seite.
class TxScanCheckpoint {
  TxScanCheckpoint({
    required this.startedAt,
    required this.cutoff,
    required this.nextPage,
    List<String>? pending,
    this.listed = 0,
    this.failed = 0,
    this.audienceGap = false,
  }) : pending = pending ?? [];

  /// Rückfall-Scan wegen nicht vollständig aufzählbarer Audience-Fenster (D2);
  /// wird anders als ein alter Rückfall-Checkpoint nicht verworfen.
  final bool audienceGap;

  /// Start des Durchlaufs (ms); wird bei Erfolg zur Grenze des nächsten.
  final int startedAt;

  /// Nur Kunden prüfen, die seit diesem Zeitpunkt (ms) aktiv waren; null = alle.
  final int? cutoff;
  String? nextPage;
  List<String> pending;
  int listed;
  int failed;

  bool get listingComplete => nextPage == null;
  int get checked => listed - pending.length;

  Map<String, Object?> toJson() => {
    'v': 2,
    'started_at': startedAt,
    'cutoff': cutoff,
    'next_page': nextPage,
    'pending': pending,
    'listed': listed,
    'failed': failed,
    if (audienceGap) 'audience_gap': true,
  };

  /// Liefert null für Checkpoints älterer Versionen (sie werden verworfen).
  static TxScanCheckpoint? fromJson(Map<String, Object?> j) {
    if (j['v'] != 2) return null;
    return TxScanCheckpoint(
      startedAt: j['started_at']! as int,
      cutoff: j['cutoff'] as int?,
      nextPage: j['next_page'] as String?,
      pending: ((j['pending'] as List?) ?? const []).cast<String>(),
      listed: (j['listed'] as int?) ?? 0,
      failed: (j['failed'] as int?) ?? 0,
      audienceGap: j['audience_gap'] == true,
    );
  }
}

/// Ein aufgezählter Zahler, der im aktuellen Fenster noch zu bearbeiten ist.
/// Nur die erlaubten Felder der Audience-Abfrage (D7).
class AudiencePending {
  const AudiencePending(this.id, {this.status, this.totalSpent, this.currency});
  AudiencePending.of(AudienceMember m)
    : this(m.appUserId, status: m.status, totalSpent: m.totalSpent, currency: m.currency);
  final String id;
  final String? status;
  final double? totalSpent;
  final String? currency;

  Map<String, Object?> toJson() => {'id': id, 'status': status, 'spent': totalSpent, 'cur': currency};
  static AudiencePending fromJson(Map<String, Object?> j) => AudiencePending(
    j['id']! as String,
    status: j['status'] as String?,
    totalSpent: (j['spent'] as num?)?.toDouble(),
    currency: j['cur'] as String?,
  );
}

/// Fortsetzbarer Stand eines Durchlaufs über die Audience-Abfrage (D4):
/// offene Fenster (neueste zuletzt) und die offenen Zahler des aktuellen.
class TxAudienceCheckpoint {
  TxAudienceCheckpoint({
    required this.startedAt,
    required this.open,
    List<AudiencePending>? pending,
    this.found = 0,
    this.checked = 0,
    this.failed = 0,
    this.incomplete = 0,
  }) : pending = pending ?? [];

  final int startedAt;
  List<AudienceWindow> open;
  List<AudiencePending> pending;

  /// Aufgezählte Zahler bzw. davon bearbeitete (geprüft oder unverändert).
  int found;
  int checked;
  int failed;

  /// Fenster, die sich nicht vollständig aufzählen ließen (D2).
  int incomplete;

  bool get listingComplete => open.isEmpty;

  Map<String, Object?> toJson() => {
    'v': 3,
    'kind': 'audience',
    'started_at': startedAt,
    'open': [for (final w in open) w.toJson()],
    'pending': [for (final p in pending) p.toJson()],
    'found': found,
    'checked': checked,
    'failed': failed,
    'incomplete': incomplete,
  };

  static TxAudienceCheckpoint? fromJson(Map<String, Object?> j) {
    if (j['v'] != 3 || j['kind'] != 'audience') return null;
    return TxAudienceCheckpoint(
      startedAt: j['started_at']! as int,
      open: [for (final w in (j['open']! as List).cast<Map<Object?, Object?>>()) AudienceWindow.fromJson(w.cast())],
      pending: [
        for (final p in ((j['pending'] as List?) ?? const []).cast<Map<Object?, Object?>>())
          AudiencePending.fromJson(p.cast()),
      ],
      found: (j['found'] as int?) ?? 0,
      checked: (j['checked'] as int?) ?? 0,
      failed: (j['failed'] as int?) ?? 0,
      incomplete: (j['incomplete'] as int?) ?? 0,
    );
  }
}

/// Die Audience-Abfrage ist nicht verwendbar (D5); [result] wird gespeichert.
class _AudienceUnavailable implements Exception {
  const _AudienceUnavailable(this.result);
  final String result;
}

/// Beginn (ms) der letzten erfolgreichen Zahler-Aktualisierung aus der Zeile
/// `quick`; ohne gespeicherten Beginn (ältere App-Version) deren Ende.
int? payersStartedAt(RcSyncStateData quick) {
  final raw = quick.checkpointJson;
  if (raw == null) return quick.lastOk;
  final started = (jsonDecode(raw) as Map)['started_at'];
  return started is int ? started : quick.lastOk;
}

/// Setting-Schlüssel des internen Feature-Flags (ohne UI): `true` schaltet die
/// Audience-Abfrage ab und erzwingt den Rückfall auf die Kundenliste.
const audienceDisabledSetting = 'rc_audience_disabled';

/// So viele Audience-Fenster fragt die Vervollständigung gleichzeitig ab.
const previewsAhead = 4;
const _aheadMargin = Duration(seconds: 5);

/// Fehler, bei denen ein Lauf abbricht (statt den Kunden zu überspringen):
/// Ein späterer Lauf setzt an derselben Stelle fort.
bool _abortsRun(SourceException e) =>
    e.isAuthorization ||
    e.kind == ErrorKind.cancelled ||
    e.kind == ErrorKind.network ||
    e.kind == ErrorKind.server ||
    e.kind == ErrorKind.rateLimit;

class _Stop implements Exception {
  const _Stop();
}

/// Ergebnis der Detailprüfung eines Kunden: Indexzeilen und Kundenbestand
/// (customer-lifecycle-view D1).
class _CustomerResult {
  const _CustomerResult(this.rows, {this.key, this.subscriptions = const [], this.events = const []})
    : unchanged = false;

  /// Abos und Käufe wie beim letzten Laden: Die gespeicherten Daten gelten weiter.
  const _CustomerResult.unchanged()
    : unchanged = true,
      key = null,
      rows = const [],
      subscriptions = const [],
      events = const [];
  final bool unchanged;

  /// Fingerabdruck der Abos und Käufe ([TxSync._detailsKey]).
  final String? key;
  final List<TxRow> rows;
  final List<CustomerSubscription> subscriptions;
  final List<LifecycleEvent> events;
}

class TxSync {
  TxSync({
    required this.db,
    required this.client,
    required this.project,
    required this.reportCurrency,
    required this.owner,
    Clock? clock,
    this.lease = const Duration(minutes: 2),
    this.concurrency = 4,
    this.burst = 4,
    this.detailsSettle = const Duration(hours: 1),
    this.detailsRecheckAfter = const Duration(days: 7),
    this.recentPayerWindow = const Duration(days: 400),
    this.scanInterval = const Duration(hours: 1),
    this.fullRecheckAfter = const Duration(days: 30),
    this.activityMargin = const Duration(days: 1),
    this.payerRecheckAfter = const Duration(days: 30),
    this.audienceRetryAfter = const Duration(hours: 24),
    this.gapScanInterval = const Duration(days: 30),
    DateTime? projectStart,
  }) : clock = clock ?? const SystemClock(),
       projectStart = projectStart ?? DateTime.utc(2010),
       dao = TxDao(db, project),
       customers = CustomersDao(db, project, reportCurrency: reportCurrency.toUpperCase());

  final AppDatabase db;
  final RevenueCatClient client;
  final String project;
  final String reportCurrency;
  final String owner;
  final Clock clock;
  final Duration lease;

  /// Kunden je Block.
  final int concurrency;

  /// Höchstens so viele Blöcke gleichzeitig, solange das Kontingent reicht.
  final int burst;

  /// Nach einer Änderung an Abos oder Käufen werden Events und Transaktionen
  /// noch einmal geladen, wenn seither mindestens diese Zeit vergangen ist.
  /// So fehlt nichts, was RevenueCat dort später nachträgt.
  final Duration detailsSettle;

  /// Sicherheitsnetz: Events und Transaktionen auch ohne Änderung so oft neu laden.
  final Duration detailsRecheckAfter;
  final Duration recentPayerWindow;
  final Duration scanInterval;
  final Duration fullRecheckAfter;
  final Duration activityMargin;

  /// Sicherheitsnetz: Details eines unveränderten Zahlers spätestens nach dieser Zeit erneut laden (D3).
  final Duration payerRecheckAfter;

  /// Nach „nicht verfügbar“ die Audience-Abfrage spätestens dann erneut versuchen (D5).
  final Duration audienceRetryAfter;

  /// Rückfall-Scan bei nicht vollständig aufzählbaren Fenstern höchstens so oft (D2).
  final Duration gapScanInterval;

  /// Beginn des ersten Fensters (D1).
  final DateTime projectStart;
  final TxDao dao;
  final CustomersDao customers;

  int get _now => clock.now().millisecondsSinceEpoch;

  // ---- Zustand in rc_sync_state ('lock', 'payers', 'quick' = Zahler, 'full' = Vervollständigung) ----

  /// Projektspalte der Sperre: Sie gilt für alle Projekte gemeinsam.
  static const _allProjects = '';

  String _scope(String mode) => mode == 'lock' ? _allProjects : project;

  Future<RcSyncStateData?> _row(String mode) =>
      (db.select(db.rcSyncState)..where((t) => t.project.equals(_scope(mode)) & t.mode.equals(mode))).getSingleOrNull();

  Future<void> _put(String mode, RcSyncStateCompanion c) async {
    final existing = await _row(mode);
    if (existing == null) {
      await db.into(db.rcSyncState).insert(c.copyWith(project: Value(_scope(mode)), mode: Value(mode)));
    } else {
      await (db.update(db.rcSyncState)..where((t) => t.project.equals(_scope(mode)) & t.mode.equals(mode))).write(c);
    }
  }

  // ---- Lock ----

  /// Versucht den exklusiven Lock (ein Sync zugleich über alle Projekte) zu erhalten. Ein abgelaufener Lease wird übernommen.
  Future<bool> tryLock() => db.transaction(() async {
    final row = await _row('lock');
    if (row != null && row.lockOwner != null && row.lockOwner != owner && (row.lockUntil ?? 0) > _now) {
      return false;
    }
    await _put('lock', RcSyncStateCompanion(lockOwner: Value(owner), lockUntil: Value(_now + lease.inMilliseconds)));
    return true;
  });

  Future<void> _renew() => _put('lock', RcSyncStateCompanion(lockUntil: Value(_now + lease.inMilliseconds)));

  Future<void> unlock() => db.transaction(() async {
    final row = await _row('lock');
    if (row?.lockOwner == owner) {
      await _put('lock', const RcSyncStateCompanion(lockOwner: Value(null), lockUntil: Value(null)));
    }
  });

  Future<bool> isLocked() async {
    final row = await _row('lock');
    return row?.lockOwner != null && (row?.lockUntil ?? 0) > _now;
  }

  // ---- Bekannte zahlende Kunden (ID → letzter Kauf in ms), Tabelle rc_payers ----

  Future<Map<String, int>> knownPayers() async {
    final rows = await (db.select(db.rcPayers)..where((t) => t.project.equals(project) & t.isPayer.equals(true))).get();
    return {for (final r in rows) r.customerId: r.lastPurchaseAt};
  }

  Future<Map<String, RcPayer>> _payerRows() async {
    final rows = await (db.select(db.rcPayers)..where((t) => t.project.equals(project))).get();
    return {for (final r in rows) r.customerId: r};
  }

  /// Zahler für Phase 1: neueste Käufe zuerst; unbekannter Zeitpunkt zählt als aktuell.
  List<String> _recentPayers(Map<String, int> payers) {
    final limit = _now - recentPayerWindow.inMilliseconds;
    final recent = payers.entries.where((e) => e.value == 0 || e.value >= limit).toList()
      ..sort((a, b) => (b.value == 0 ? 1 << 62 : b.value).compareTo(a.value == 0 ? 1 << 62 : a.value));
    return [for (final e in recent) e.key];
  }

  // ---- Checkpoint ----

  Future<Map<String, Object?>?> _rawCheckpoint() async {
    final r = await _row('full');
    if (r?.checkpointJson == null) return null;
    final raw = jsonDecode(r!.checkpointJson!);
    return raw is Map ? raw.cast<String, Object?>() : null;
  }

  /// Checkpoint eines Durchlaufs über die Kundenliste (Rückfall).
  Future<TxScanCheckpoint?> savedCheckpoint() async {
    final raw = await _rawCheckpoint();
    return raw == null ? null : TxScanCheckpoint.fromJson(raw);
  }

  /// Checkpoint eines Durchlaufs über die Audience-Abfrage.
  Future<TxAudienceCheckpoint?> savedAudienceCheckpoint() async {
    final raw = await _rawCheckpoint();
    return raw == null ? null : TxAudienceCheckpoint.fromJson(raw);
  }

  Future<void> _persistAudience(TxAudienceCheckpoint cp) async {
    await _put(
      'full',
      RcSyncStateCompanion(
        checkpointJson: Value(jsonEncode(cp.toJson())),
        progressDone: Value(cp.checked),
        progressTotal: Value(cp.found),
      ),
    );
    await _renew();
  }

  Future<void> _dropCheckpoint() => _put('full', const RcSyncStateCompanion(checkpointJson: Value(null)));

  // ---- Verfügbarkeit der Audience-Abfrage (D5) ----

  Future<RcAudienceStateData?> audienceState() =>
      (db.select(db.rcAudienceState)..where((t) => t.project.equals(project))).getSingleOrNull();

  Future<void> _putAudience(RcAudienceStateCompanion c) async {
    final existing = await audienceState();
    if (existing == null) {
      await db
          .into(db.rcAudienceState)
          .insert(
            c.copyWith(
              project: Value(project),
              checkedAt: c.checkedAt.present ? c.checkedAt : Value(_now),
              result: c.result.present ? c.result : const Value('available'),
            ),
          );
    } else {
      await (db.update(db.rcAudienceState)..where((t) => t.project.equals(project))).write(c);
    }
  }

  Future<void> _recordAvailability(String result) => _putAudience(
    RcAudienceStateCompanion(
      checkedAt: Value(_now),
      result: Value(result),
      keyFingerprint: Value(client.keyFingerprint),
    ),
  );

  /// Als nicht verfügbar gespeichert, für diesen Key und noch nicht erneut fällig.
  bool _audienceUnavailable(RcAudienceStateData? state) =>
      state != null &&
      state.result != 'available' &&
      state.keyFingerprint == client.keyFingerprint &&
      _now - state.checkedAt < audienceRetryAfter.inMilliseconds;

  Future<bool> _audienceDisabled() async => (await db.getSetting(audienceDisabledSetting)) == 'true';

  Future<void> _persist(TxScanCheckpoint cp) async {
    await _put(
      'full',
      RcSyncStateCompanion(
        checkpointJson: Value(jsonEncode(cp.toJson())),
        progressDone: Value(cp.checked),
        progressTotal: Value(cp.listed),
      ),
    );
    await _renew();
  }

  /// true, wenn ein Vervollständigungs-Durchlauf offen oder fällig ist.
  Future<bool> scanDue() async {
    if (await _rawCheckpoint() != null) return true;
    final full = await _row('full');
    final audienceRun = (await audienceState())?.lastRunAt;
    final started = [
      full?.lastOk,
      audienceRun,
    ].whereType<int>().fold<int?>(null, (a, b) => a == null ? b : math.max(a, b));
    return started == null || _now - started >= scanInterval.inMilliseconds;
  }

  // ---- Lauf ----

  /// Führt die Phasen aus. [payers]: bekannte Zahler aktualisieren.
  /// [today]: heutige Käufe vorziehen; gehört zu [payers] und läuft nur bei
  /// mehreren Projekten getrennt davon. [checkedSince]: Beginn (ms) dieses
  /// getrennten Laufs; seither geprüfte Kunden werden nicht erneut geprüft.
  /// [scan]: Vervollständigung fortsetzen bzw. starten, wenn fällig.
  /// [forceScan]: unabhängig vom Intervall; der Lauf endet erst nach einem
  /// Durchlauf, der nach diesem Aufruf begonnen hat. Ein angefangener (vor dem
  /// Aufruf begonnener) Durchlauf wird zu Ende geführt und, wenn er fehlerfrei
  /// war, sofort ein inkrementeller angehängt – sonst fehlten Käufer, deren
  /// Seite er schon hinter sich hatte.
  /// [deadline]: Lauf endet am nächsten Checkpoint danach mit `partial`.
  Future<TxSyncResult> run({
    bool payers = true,
    bool? today,
    bool scan = true,
    bool forceScan = false,
    int? checkedSince,
    DateTime? deadline,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
  }) async {
    if (!await tryLock()) return const TxSyncResult(TxSyncOutcome.locked);
    var newRows = 0;
    final startedAt = _now;
    final first = today ?? payers;
    var phase = payers || first ? 'quick' : 'full';
    void checkStop() {
      if (cancel?.isCancelled ?? false) {
        throw const SourceException(ErrorKind.cancelled, source: DataSource.revenueCat);
      }
      if (deadline != null && clock.now().isAfter(deadline)) throw const _Stop();
    }

    try {
      final known = await knownPayers();
      if (first) newRows += await _refreshToday(known, checkStop, onProgress);
      final since = first ? startedAt : checkedSince;
      final done = since == null ? const <String>{} : await _checkedSince(since);
      final recent = _recentPayers(known);
      final handled = {...recent, ...done};
      if (payers) {
        newRows += await _refreshPayers(
          [for (final id in recent) if (!done.contains(id)) id],
          known,
          checkStop,
          onProgress,
        );
        await _put(
          'quick',
          RcSyncStateCompanion(
            lastOk: Value(_now),
            lastError: const Value(null),
            checkpointJson: Value(jsonEncode({'started_at': since ?? startedAt})),
          ),
        );
      }
      if (scan && (forceScan || await scanDue())) {
        phase = 'full';
        final resumed = await _rawCheckpoint() != null;
        final lastOkBefore = (await _row('full'))?.lastOk;
        newRows += await _completion(handled, known, checkStop, cancel, onProgress, deadline);
        final cleanFinish = (await _row('full'))?.lastOk != lastOkBefore;
        if (forceScan && resumed && cleanFinish) {
          newRows += await _completion(handled, known, checkStop, cancel, onProgress, deadline);
        }
      }
      return TxSyncResult(TxSyncOutcome.completed, newTransactions: newRows, startedAt: startedAt);
    } on _Stop {
      return TxSyncResult(TxSyncOutcome.partial, newTransactions: newRows);
    } on SourceException catch (e) {
      if (e.kind == ErrorKind.cancelled) return TxSyncResult(TxSyncOutcome.cancelled, newTransactions: newRows);
      await _put(phase, RcSyncStateCompanion(lastError: Value(e.kind.name), lastErrorAt: Value(_now)));
      return TxSyncResult(TxSyncOutcome.failed, newTransactions: newRows, error: e);
    } finally {
      await unlock();
    }
  }

  /// Seit [since] (ms) geprüfte Kunden. Fehlgeschlagene behalten ihren alten
  /// Zeitpunkt und werden regulär nachgeholt.
  Future<Set<String>> _checkedSince(int since) async => {
    for (final r in (await _payerRows()).values)
      if ((r.checkedAt ?? -1) >= since) r.customerId,
  };

  /// Schritt „Heute“ (revenuecat-fast-load-net-arr, Entscheidung 7): zuerst die
  /// heutigen Käufer laut Audience-Abfrage, dann die lokal fälligen Abos,
  /// jeder Kunde einmal. Liefert die Zahl neuer Transaktionen.
  Future<int> _refreshToday(
    Map<String, int> payers,
    void Function() checkStop,
    void Function(TxSyncProgress)? onProgress,
  ) async {
    var added = 0;
    final now = clock.now().toUtc();
    final due = await customers.dueCustomers(now);
    final seen = <String>{};
    var done = 0;
    void progress() => onProgress?.call(
      TxSyncProgress(phase: TxSyncPhase.today, done: done, total: seen.union(due.toSet()).length, listingComplete: true),
    );

    Future<void> check(List<AudiencePending> members, {required bool audience}) async {
      final open = [for (final m in members) if (seen.add(m.id)) m];
      if (open.isNotEmpty) progress();
      for (var i = 0; i < open.length; i += concurrency) {
        checkStop();
        final batch = open.sublist(i, math.min(i + concurrency, open.length));
        final r = await _checkBatch(
          [for (final m in batch) m.id],
          payers,
          audience: audience ? {for (final m in batch) m.id: m} : null,
        );
        added += r.added;
        done += batch.length;
        await _renew();
        progress();
      }
    }

    progress();
    checkStop();
    if (!await _audienceDisabled() && !_audienceUnavailable(await audienceState())) {
      final windows = [AudienceWindow.lastPurchaseOn(now)];
      while (windows.isNotEmpty) {
        checkStop();
        final w = windows.removeLast();
        final res = await _previewToday(w);
        if (res == null) break;
        final parts = res.complete ? null : w.split();
        if (parts != null) {
          windows.addAll(parts);
        } else {
          // Nicht weiter teilbar: Den Rest finden die übrigen Phasen.
          await check([for (final m in res.members) AudiencePending.of(m)], audience: true);
        }
        await _renew();
      }
    }
    await check([for (final id in due) AudiencePending(id)], audience: false);
    return added;
  }

  /// Preview für den Schritt „Heute“. null: Die Abfrage ist nicht verwendbar;
  /// dann bleiben die lokal fälligen Abos, und der Lauf geht weiter. Nur
  /// fehlende Berechtigung und fehlender Endpunkt gelten für die
  /// Audience-Abfrage insgesamt und werden gespeichert.
  Future<AudiencePreview?> _previewToday(AudienceWindow w) async {
    try {
      return await _preview(w);
    } on _AudienceUnavailable catch (u) {
      AppLog.info('Heutige Käufe ohne Audience-Abfrage: ${u.result}');
      if (u.result == 'forbidden' || u.result == 'missing') await _recordAvailability(u.result);
      return null;
    } on SourceException catch (e) {
      if (e.kind != ErrorKind.server && e.kind != ErrorKind.rateLimit) rethrow;
      AppLog.error('Heutige Käufe', e.kind.name);
      return null;
    }
  }

  /// Phase 1. Liefert die Zahl neuer Transaktionen.
  Future<int> _refreshPayers(
    List<String> ids,
    Map<String, int> payers,
    void Function() checkStop,
    void Function(TxSyncProgress)? onProgress,
  ) async {
    var added = 0;
    var done = 0;
    var next = 0;
    (Object, StackTrace)? failure;
    onProgress?.call(TxSyncProgress(phase: TxSyncPhase.payers, done: 0, total: ids.length, listingComplete: true));

    /// Arbeitet Blöcke ab, bis keine mehr offen sind. Zusätzliche Reihen
    /// ([extra]) enden, sobald das Minutenkontingent fast verbraucht ist.
    Future<void> lane({required bool extra}) async {
      while (next < ids.length && failure == null) {
        if (extra && !_burstAllowed) return;
        try {
          checkStop();
          final batch = ids.sublist(next, math.min(next + concurrency, ids.length));
          next += batch.length;
          final r = await _checkBatch(batch, payers, reuse: true);
          added += r.added;
          done += batch.length;
          await _renew();
          onProgress?.call(
            TxSyncProgress(phase: TxSyncPhase.payers, done: done, total: ids.length, listingComplete: true),
          );
        } catch (e, s) {
          // Laufende Blöcke werden noch gespeichert, neue nicht mehr begonnen.
          failure ??= (e, s);
        }
      }
    }

    await Future.wait([for (var i = 0; i < burst; i++) lane(extra: i > 0)]);
    if (failure case (final e, final s)) Error.throwWithStackTrace(e, s);
    return added;
  }

  /// Hat das Minutenkontingent Platz für [burst] Blöcke mit vollen Details
  /// (Abos, Käufe, Events, Transaktionen je Kunde)?
  bool get _burstAllowed => client.customerRoom(burst * concurrency * 4);

  /// Phase 2: ein Durchlauf der Vervollständigung über die Audience-Abfrage
  /// oder, wenn sie nicht verfügbar ist, über die Kundenliste (D5).
  Future<int> _completion(
    Set<String> handledPayers,
    Map<String, int> payers,
    void Function() checkStop,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    DateTime? deadline,
  ) async {
    final raw = await _rawCheckpoint();
    final disabled = await _audienceDisabled();
    if (disabled) {
      if (raw != null && TxAudienceCheckpoint.fromJson(raw) != null) await _dropCheckpoint();
      return _scan(handledPayers, payers, checkStop, cancel, onProgress);
    }
    if (raw != null && TxAudienceCheckpoint.fromJson(raw) == null) {
      // Offener Rückfall-Durchlauf: ein D2-Rückfall wird zu Ende geführt, ein
      // gewöhnlicher nur, solange die Audience-Abfrage nicht verfügbar ist.
      if (TxScanCheckpoint.fromJson(raw)?.audienceGap ?? false) {
        return _scan(handledPayers, payers, checkStop, cancel, onProgress);
      }
    }
    final state = await audienceState();
    if (_audienceUnavailable(state)) return _scan(handledPayers, payers, checkStop, cancel, onProgress);
    if (raw == null &&
        state != null &&
        state.incomplete &&
        (state.lastFallbackScan == null || _now - state.lastFallbackScan! >= gapScanInterval.inMilliseconds)) {
      return _scan(handledPayers, payers, checkStop, cancel, onProgress, audienceGap: true);
    }
    try {
      return await _audienceScan(handledPayers, payers, checkStop, onProgress, deadline);
    } on _AudienceUnavailable catch (u) {
      AppLog.info('Audience-Abfrage nicht verfügbar: ${u.result}');
      await _recordAvailability(u.result);
      if (await savedAudienceCheckpoint() != null) await _dropCheckpoint();
      return _scan(handledPayers, payers, checkStop, cancel, onProgress);
    }
  }

  /// Preview für ein Fenster; Fehler, die „nicht verfügbar“ bedeuten, werden
  /// zu [_AudienceUnavailable] (403, 404, andere 4xx außer 401/429,
  /// unbrauchbare Antwort). 401, 429, 5xx und Netzwerkfehler brechen den Lauf
  /// wie bisher ab.
  Future<AudiencePreview> _preview(AudienceWindow w) async {
    try {
      return await client.audiencePreview(w.conditions);
    } on SourceException catch (e) {
      final result = audienceUnavailableResult(e);
      if (result != null) throw _AudienceUnavailable(result);
      rethrow;
    }
  }

  /// Details laden? (D3) Neue Zahler immer; Zahler der Zahler-Phase nie
  /// doppelt; sonst bei geändertem Status oder zu alter letzter Prüfung.
  bool _needsCheck(AudiencePending m, RcPayer? row, Set<String> handled) {
    if (row == null) return true;
    if (row.isPayer && handled.contains(m.id)) return false;
    if (row.status != m.status) return true;
    final checked = row.checkedAt;
    return checked == null || _now - checked >= payerRecheckAfter.inMilliseconds;
  }

  /// Durchlauf über die Audience-Abfrage (D1–D4).
  Future<int> _audienceScan(
    Set<String> handledPayers,
    Map<String, int> payers,
    void Function() checkStop,
    void Function(TxSyncProgress)? onProgress,
    DateTime? deadline,
  ) async {
    var cp = await savedAudienceCheckpoint();
    // Ein offener Rückfall-Checkpoint wird erst nach der ersten brauchbaren
    // Antwort überschrieben (verworfen); sonst wird der neue Durchlauf sofort
    // gespeichert, damit auch ein sofort unterbrochener Lauf offen bleibt.
    var confirmed = cp != null;
    if (cp == null) {
      cp = TxAudienceCheckpoint(
        startedAt: _now,
        open: [
          AudienceWindow(audienceDay(projectStart), audienceDay(clock.now().toUtc().add(const Duration(days: 1)))),
        ],
      );
      if (await _rawCheckpoint() == null) await _persistAudience(cp);
    }
    void progress() => onProgress?.call(
      TxSyncProgress(
        phase: TxSyncPhase.scan,
        done: cp!.checked,
        total: cp.found,
        listingComplete: cp.listingComplete,
        countsPayers: true,
      ),
    );
    if (confirmed) progress();
    final rows = await _payerRows();
    var added = 0;
    // Die nächsten offenen Fenster werden schon abgefragt, während das aktuelle
    // bearbeitet wird. Nur im Speicher; verarbeitet wird weiter der Reihe nach.
    final ahead = <String, Future<AudiencePreview>>{};
    Future<AudiencePreview> preview(AudienceWindow w) =>
        ahead.putIfAbsent(jsonEncode(w.toJson()), () => _preview(w)..ignore());
    void loadAhead() {
      // Kurz vor der Frist nicht mehr: Die Antworten würden verworfen.
      if (!confirmed || (deadline != null && deadline.difference(clock.now()) < _aheadMargin)) return;
      final open = cp!.open;
      for (final w in open.skip(math.max(0, open.length - previewsAhead)).toList().reversed) {
        unawaited(preview(w));
      }
    }

    while (true) {
      loadAhead();
      while (cp.pending.isNotEmpty) {
        checkStop();
        final size = _burstAllowed ? concurrency * burst : concurrency;
        final skipped = <AudiencePending>[];
        final batch = <AudiencePending>[];
        var taken = 0;
        for (final m in cp.pending) {
          if (batch.length >= size) break;
          taken++;
          (_needsCheck(m, rows[m.id], handledPayers) ? batch : skipped).add(m);
        }
        if (skipped.isNotEmpty) await _storeAudienceValues(skipped, rows);
        if (batch.isNotEmpty) {
          final r = await _checkBatch(
            [for (final m in batch) m.id],
            payers,
            audience: {for (final m in batch) m.id: m},
          );
          added += r.added;
          cp.failed += r.failed;
          rows.addAll(await _payerRowsFor(batch.map((m) => m.id)));
        }
        cp.checked += taken;
        cp.pending = cp.pending.skip(taken).toList();
        await _persistAudience(cp);
        progress();
      }
      if (cp.open.isEmpty) break;
      checkStop();
      final w = cp.open.last;
      final res = await preview(w);
      unawaited(ahead.remove(jsonEncode(w.toJson())));
      if (!confirmed) {
        confirmed = true;
        await _recordAvailability('available');
      }
      cp.open.removeLast();
      final parts = res.complete ? null : w.split();
      if (parts != null) {
        cp.open.addAll(parts); // ältere zuerst, das neueste wird als nächstes abgefragt
      } else {
        if (!res.complete) {
          cp.incomplete++;
          AppLog.info('Audience-Fenster nicht vollständig aufzählbar: ${res.totalCustomers} Treffer');
        }
        cp.found += res.members.length;
        cp.pending = [for (final m in res.members) AudiencePending.of(m)];
      }
      await _persistAudience(cp);
      progress();
    }

    final clean = cp.failed == 0 && cp.incomplete == 0;
    await _put(
      'full',
      RcSyncStateCompanion(
        lastOk: clean ? Value(cp.startedAt) : const Value.absent(),
        coverageComplete: clean ? const Value(true) : const Value.absent(),
        checkpointJson: const Value(null),
        progressDone: Value(cp.checked),
        progressTotal: Value(cp.found),
        lastError: const Value(null),
      ),
    );
    await _putAudience(RcAudienceStateCompanion(lastRunAt: Value(cp.startedAt), incomplete: Value(cp.incomplete > 0)));
    return added;
  }

  Future<Map<String, RcPayer>> _payerRowsFor(Iterable<String> ids) async {
    final list = ids.toList();
    final rows = await (db.select(
      db.rcPayers,
    )..where((t) => t.project.equals(project) & t.customerId.isIn(list))).get();
    return {for (final r in rows) r.customerId: r};
  }

  /// Speichert Status und Umsatz aufgezählter Zahler, deren Details nicht
  /// geladen werden (Prüfzeitpunkt bleibt).
  Future<void> _storeAudienceValues(List<AudiencePending> members, Map<String, RcPayer> rows) async {
    await db.batch((b) {
      for (final m in members) {
        if (rows[m.id] == null) continue;
        b.update(
          db.rcPayers,
          RcPayersCompanion(status: Value(m.status), totalSpent: Value(m.totalSpent), currency: Value(m.currency)),
          where: (t) => t.project.equals(project) & t.customerId.equals(m.id),
        );
      }
    });
    for (final m in members) {
      final r = rows[m.id];
      if (r != null) {
        rows[m.id] = r.copyWith(status: Value(m.status), totalSpent: Value(m.totalSpent), currency: Value(m.currency));
      }
    }
  }

  /// Phase 2. Liefert die Zahl neuer Transaktionen; ein unterbrochener
  /// Durchlauf endet über [checkStop] bzw. eine [SourceException].
  Future<int> _scan(
    Set<String> handledPayers,
    Map<String, int> payers,
    void Function() checkStop,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress, {
    bool audienceGap = false,
  }) async {
    var cp = await savedCheckpoint();
    if (cp == null) {
      final full = await _row('full');
      final lastStart = full?.lastOk;
      final incremental = !audienceGap && lastStart != null && _now - lastStart < fullRecheckAfter.inMilliseconds;
      cp = TxScanCheckpoint(
        startedAt: _now,
        cutoff: incremental ? lastStart - activityMargin.inMilliseconds : null,
        nextPage: client.projectPath('/customers?limit=100'),
        audienceGap: audienceGap,
      );
      await _persist(cp);
    }
    void progress() => onProgress?.call(
      TxSyncProgress(phase: TxSyncPhase.scan, done: cp!.checked, total: cp.listed, listingComplete: cp.listingComplete),
    );
    progress();
    var added = 0;
    final seen = <String>{};
    while (true) {
      // Offene Kunden der aktuellen Seite abarbeiten.
      while (cp.pending.isNotEmpty) {
        checkStop();
        final batch = cp.pending.take(concurrency).toList();
        final r = await _checkBatch(batch, payers);
        added += r.added;
        cp.failed += r.failed;
        cp.pending = cp.pending.skip(batch.length).toList();
        await _persist(cp);
        progress();
      }
      if (cp.nextPage == null) break;
      checkStop();
      final path = safeRevenueCatPath(cp.nextPage!, projectId: project);
      if (!seen.add(path)) throw const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);
      final page = await client.get(path, cancel: cancel);
      final items = ((page['items'] as List?) ?? const []).whereType<Map<Object?, Object?>>().toList();
      final cutoff = cp.cutoff;
      cp.pending = [
        for (final c in items)
          if (c['id'] is String &&
              !handledPayers.contains(c['id']) &&
              (cutoff == null ||
                  payers.containsKey(c['id']) ||
                  (parseRcTime(c['last_seen_at'])?.millisecondsSinceEpoch ?? _now) >= cutoff ||
                  (parseRcTime(c['first_seen_at'])?.millisecondsSinceEpoch ?? _now) >= cutoff))
            c['id']! as String,
      ];
      // Nicht ausgewählte Kunden der Seite gelten sofort als geprüft.
      cp.listed += items.length;
      cp.nextPage = page['next_page'] as String?;
      await _persist(cp);
      progress();
    }

    final complete = cp.failed == 0;
    await _put(
      'full',
      RcSyncStateCompanion(
        // Nur ein fehlerfreier Durchlauf wird Grundlage für inkrementelle.
        lastOk: complete ? Value(cp.startedAt) : const Value.absent(),
        coverageComplete: complete ? const Value(true) : const Value.absent(),
        checkpointJson: const Value(null),
        progressDone: Value(cp.checked),
        progressTotal: Value(cp.listed),
        lastError: const Value(null),
      ),
    );
    if (cp.audienceGap && complete) await _putAudience(RcAudienceStateCompanion(lastFallbackScan: Value(cp.startedAt)));
    return added;
  }

  /// Prüft Kunden parallel, speichert Zeilen, pflegt die Zahlerliste und
  /// ersetzt den Kundenbestand – alles in einer Datenbanktransaktion, damit
  /// Index und Kundenbestand nie auseinanderlaufen (customer-lifecycle-view D1).
  /// [audience]: Werte der Audience-Abfrage für die geprüften Zahler; dann
  /// bleibt auch ein Kunde ohne berücksichtigten Kauf als „kein Zahler“
  /// gespeichert, damit ihn der nächste Durchlauf nicht als neu ansieht.
  /// [reuse]: Events und Transaktionen unveränderter Kunden nicht neu laden.
  Future<({int added, int failed})> _checkBatch(
    List<String> batch,
    Map<String, int> payers, {
    Map<String, AudiencePending>? audience,
    bool reuse = false,
  }) async {
    var failed = 0;
    final startedAt = _now;
    final before = {
      for (final d
          in await (db.select(
            db.rcPayerDetails,
          )..where((t) => t.project.equals(project) & t.customerId.isIn(batch))).get())
        d.customerId: d,
    };
    final results = await Future.wait(
      batch.map(
        (id) => _customer(id, reuse: reuse ? before[id] : null).then<_CustomerResult?>(
          (v) => v,
          onError: (Object e) {
            if (e is SourceException && _abortsRun(e)) throw e;
            AppLog.error('Kunden-Sync', e is SourceException ? e.kind.name : e.runtimeType);
            failed++;
            return null;
          },
        ),
      ),
    );
    final rows = <TxRow>[];
    final now = _now;
    final nowAt = clock.now().toUtc();
    // Letzter Kauf je Kunde, null = kein Zahler. Nur die Änderungen, weil
    // mehrere Blöcke gleichzeitig laufen können.
    final changes = <String, int?>{};
    final added = await db.transaction(() async {
      await db.batch((b) {
        for (var j = 0; j < batch.length; j++) {
          final result = results[j];
          if (result == null) continue;
          final id = batch[j];
          if (result.unchanged) {
            b.update(
              db.rcPayers,
              RcPayersCompanion(checkedAt: Value(now)),
              where: (t) => t.project.equals(project) & t.customerId.equals(id),
            );
            continue;
          }
          final r = result.rows;
          final a = audience?[id];
          final values = a == null
              ? const RcPayersCompanion()
              : RcPayersCompanion(
                  status: Value(a.status),
                  totalSpent: Value(a.totalSpent),
                  currency: Value(a.currency),
                );
          if (r.isEmpty) {
            changes[id] = null;
            b.deleteWhere(db.rcPayerDetails, (t) => t.project.equals(project) & t.customerId.equals(id));
            if (a != null) {
              b.insert(
                db.rcPayers,
                values.copyWith(
                  project: Value(project),
                  customerId: Value(id),
                  isPayer: const Value(false),
                  lastPurchaseAt: const Value(0),
                  checkedAt: Value(now),
                ),
                mode: InsertMode.insertOrReplace,
              );
            } else {
              b.deleteWhere(db.rcPayers, (t) => t.project.equals(project) & t.customerId.equals(id));
            }
          } else {
            final last = r.map((t) => t.purchasedAt.millisecondsSinceEpoch).reduce(math.max);
            changes[id] = last;
            final old = before[id];
            // [values] ist ohne Audience-Werte leer, vorhandene bleiben dann erhalten.
            final row = values.copyWith(
              isPayer: const Value(true),
              lastPurchaseAt: Value(last),
              checkedAt: Value(now),
            );
            b.insert(
              db.rcPayers,
              row.copyWith(project: Value(project), customerId: Value(id)),
              onConflict: DoUpdate((_) => row),
            );
            b.insert(
              db.rcPayerDetails,
              RcPayerDetailsCompanion.insert(
                project: project,
                customerId: id,
                stateKey: result.key!,
                since: old != null && old.stateKey == result.key ? old.since : startedAt,
                loadedAt: startedAt,
              ),
              mode: InsertMode.insertOrReplace,
            );
          }
          rows.addAll(r);
        }
      });
      final count = rows.isEmpty ? 0 : await _count();
      if (rows.isNotEmpty) await dao.upsertAll(rows);
      final added = rows.isEmpty ? 0 : await _count() - count;
      // Kundenbestand nach den Indexzeilen, damit der Umsatz sie enthält.
      for (var j = 0; j < batch.length; j++) {
        final c = results[j];
        if (c == null) continue;
        if (c.unchanged) {
          await customers.refreshCustomer(batch[j], now: nowAt);
          continue;
        }
        await customers.replaceCustomer(
          batch[j],
          subscriptions: c.subscriptions,
          events: c.events,
          // Kunden ohne berücksichtigten Kauf erscheinen nicht.
          derived: c.rows.isEmpty
              ? null
              : deriveCustomer(subscriptions: c.subscriptions, events: c.events, hasPurchases: true, now: nowAt),
          now: nowAt,
        );
      }
      return added;
    });
    // Erst nach erfolgreichem Schreiben übernehmen.
    for (final MapEntry(key: id, value: last) in changes.entries) {
      last == null ? payers.remove(id) : payers[id] = last;
    }
    return (added: added, failed: failed);
  }

  Future<int> _count() async {
    final c = db.rcTransactions.publicId.count();
    final q = db.selectOnly(db.rcTransactions)
      ..addColumns([c])
      ..where(db.rcTransactions.project.equals(project));
    return (await q.map((r) => r.read(c)).getSingle()) ?? 0;
  }

  /// Abos und Einmalkäufe eines Kunden (beide Abfragen parallel); Events und
  /// Abo-Transaktionen nur, wenn der Kunde überhaupt gekauft hat. Liefert
  /// außerdem Abos und Lebenszyklus-Events für den Kundenbestand (D1).
  /// [reuse]: gespeicherter Stand; gilt er noch, entfallen die Details.
  Future<_CustomerResult> _customer(String id, {RcPayerDetail? reuse}) async {
    final prefix = client.projectPath('/customers/${Uri.encodeComponent(id)}');
    bool storeOk(Json x) =>
        x['environment'] == 'production' &&
        (x['store'] == 'app_store' || x['store'] == 'play_store') &&
        x['ownership'] != 'family_shared';
    final lists = await Future.wait([
      client.pages('$prefix/subscriptions?environment=production&limit=100'),
      client.pages('$prefix/purchases?environment=production&limit=100'),
    ]);
    final subs = lists[0].where(storeOk).toList();
    final purchases = lists[1].where(storeOk).toList();
    if (subs.isEmpty && purchases.isEmpty) return const _CustomerResult([]);
    final key = _detailsKey(subs, purchases);
    if (reuse != null && _canReuse(reuse, key)) return const _CustomerResult.unchanged();
    final events = await client.pages('$prefix/events?environment=production&limit=100');
    final stamp = clock.now().toUtc();
    final rows = <TxRow>[];
    for (final p in purchases) {
      final row = normalizePurchase(
        purchase: p,
        events: events,
        customerId: id,
        updatedAt: stamp,
        reportCurrency: reportCurrency,
      );
      if (row != null) rows.add(row);
    }
    final parsedSubs = <CustomerSubscription>[];
    for (final s in subs) {
      final txs = await client.pages(
        client.projectPath('/subscriptions/${Uri.encodeComponent(s['id'].toString())}/transactions?limit=100'),
      );
      String? storeProduct;
      for (final t in txs) {
        final row = normalizeTransaction(
          transaction: t,
          subscription: s,
          events: events,
          customerId: id,
          updatedAt: stamp,
          reportCurrency: reportCurrency,
        );
        if (row != null) {
          rows.add(row);
          if (row.product.isNotEmpty) storeProduct ??= row.product;
        }
      }
      final parsed = parseSubscription(s, storeProduct: storeProduct);
      if (parsed != null) parsedSubs.add(parsed);
    }
    return _CustomerResult(
      rows,
      key: key,
      subscriptions: parsedSubs,
      events: [for (final e in events) ?parseLifecycleEvent(e, parsedSubs)],
    );
  }

  /// Fingerabdruck der Abos und Käufe eines Kunden. Verlängerung, Kündigung,
  /// Erstattung (Gesamtumsatz) und Produktwechsel ändern ihn. Ausgenommen sind
  /// Felder ohne Bezug zum Kunden; die Berichtswährung gehört dazu, weil die
  /// Beträge des Index darauf beruhen.
  String _detailsKey(List<Map<String, Object?>> subs, List<Map<String, Object?>> purchases) {
    List<Object?> stable(List<Map<String, Object?>> items) => [
      for (final x in [...items]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}')))
        [
          for (final k in x.keys.toList()..sort())
            if (k != 'entitlements' && k != 'management_url') [k, x[k]],
        ],
    ];
    final source = jsonEncode([1, reportCurrency.toUpperCase(), stable(subs), stable(purchases)]);
    return sha256.convert(utf8.encode(source)).toString();
  }

  /// Gelten die gespeicherten Events und Transaktionen noch? Nur bei gleichem
  /// Fingerabdruck, wenn sie nach [detailsSettle] noch einmal geladen wurden
  /// und nicht älter als [detailsRecheckAfter] sind.
  bool _canReuse(RcPayerDetail row, String key) =>
      row.stateKey == key &&
      row.loadedAt - row.since >= detailsSettle.inMilliseconds &&
      _now - row.loadedAt < detailsRecheckAfter.inMilliseconds;

  // ---- Status ----

  Future<TxCoverage> coverage() async {
    final quick = await _row('quick');
    final full = await _row('full');
    final cp = await savedCheckpoint();
    final acp = await savedAudienceCheckpoint();
    final state = await audienceState();
    final disabled = await _audienceDisabled();
    DateTime? at(int? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    return TxCoverage(
      lastPayers: at(quick?.lastOk),
      lastComplete: at(full?.lastOk),
      complete: full?.coverageComplete ?? false,
      scanPending: cp != null || acp != null,
      scanChecked: acp?.checked ?? cp?.checked ?? 0,
      scanListed: acp?.found ?? cp?.listed ?? 0,
      countsPayers: acp != null || (cp == null && !disabled && state?.result == 'available'),
      audienceForbidden: !disabled && state?.result == 'forbidden',
      running: await isLocked(),
      lastError: quick?.lastError ?? full?.lastError,
    );
  }
}

class TxCoverage {
  const TxCoverage({
    required this.lastPayers,
    required this.lastComplete,
    required this.complete,
    required this.scanPending,
    required this.scanChecked,
    required this.scanListed,
    required this.running,
    this.countsPayers = false,
    this.audienceForbidden = false,
    this.lastError,
    this.projects = const [],
  });

  /// Gemeinsame Abdeckung: vollständig nur, wenn es jedes Projekt ist. Stand
  /// und Fortschritt stammen aus den Projekten mit gültigem Key; ohne ein
  /// solches aus allen.
  factory TxCoverage.combine(List<(IncludedProject, TxCoverage)> parts) {
    if (parts.length == 1) return parts.single.$2;
    final usable = [
      for (final (p, c) in parts)
        if (p.usable) c,
    ];
    final shown = usable.isEmpty ? [for (final (_, c) in parts) c] : usable;
    DateTime? oldest(DateTime? Function(TxCoverage) at) {
      DateTime? min;
      for (final c in shown) {
        final t = at(c);
        if (t == null) return null;
        if (min == null || t.isBefore(min)) min = t;
      }
      return min;
    }

    final open = shown.where((c) => c.scanPending).firstOrNull;
    return TxCoverage(
      lastPayers: oldest((c) => c.lastPayers),
      lastComplete: oldest((c) => c.lastComplete),
      complete: parts.isNotEmpty && parts.every((e) => e.$2.complete),
      scanPending: open != null,
      scanChecked: open?.scanChecked ?? 0,
      scanListed: open?.scanListed ?? 0,
      countsPayers: open?.countsPayers ?? false,
      audienceForbidden: usable.any((c) => c.audienceForbidden),
      running: parts.any((e) => e.$2.running),
      lastError: shown.map((c) => c.lastError).whereType<String>().firstOrNull,
      projects: [for (final (p, c) in parts) (project: p.id, coverage: c)],
    );
  }

  /// Mehrere Projekte: Abdeckung je Projekt; sonst leer.
  final List<({String project, TxCoverage coverage})> projects;

  /// Fortschritt zählt Zahler (Audience-Abfrage) statt Kunden (Rückfall).
  final bool countsPayers;

  /// Der Key hat keine Audiences-Berechtigung; die Vervollständigung läuft im Rückfall.
  final bool audienceForbidden;

  /// Letzte erfolgreiche Aktualisierung der Zahler („Stand“).
  final DateTime? lastPayers;

  /// Start des letzten vollständigen Durchlaufs.
  final DateTime? lastComplete;
  final bool complete;

  /// Ein Durchlauf ist begonnen und wird fortgesetzt.
  final bool scanPending;
  final int scanChecked;
  final int scanListed;
  final bool running;
  final String? lastError;
}
