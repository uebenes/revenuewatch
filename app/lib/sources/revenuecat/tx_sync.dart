/// Transaktions-Sync auf dem Gerät (design.md D7), portiert aus
/// `poc/moneta/sync.py`.
///
/// - Quick-Sync: bekannte zahlende, aktive und neue Kunden, Request-Budget
/// - Full-Sync: alle Kunden, Checkpoint nach jeder Seite und jedem Kundenblock,
///   fortsetzbar; „vollständig geprüft“ erst nach komplettem Abschluss
/// - exklusiver Lock über ein DB-Flag mit Lease
/// - höchstens vier gleichzeitige Kunden-Abrufe
library;

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/errors.dart';
import '../../core/log.dart';
import '../../core/rate_limiter.dart';
import '../../data/database.dart';
import '../../data/tx_dao.dart';
import '../../domain/transactions.dart';
import 'rc_client.dart';

enum TxSyncMode { quick, full }

class TxSyncProgress {
  const TxSyncProgress({required this.mode, required this.done, required this.total, required this.listingComplete});
  final TxSyncMode mode;
  final int done;
  final int total;
  final bool listingComplete;

  double? get fraction => total == 0 ? null : done / total;
}

enum TxSyncOutcome { completed, partial, cancelled, locked, failed }

class TxSyncResult {
  const TxSyncResult(this.outcome, {this.newTransactions = 0, this.error});
  final TxSyncOutcome outcome;
  final int newTransactions;
  final SourceException? error;
}

class TxSyncCheckpoint {
  TxSyncCheckpoint({
    required this.mode,
    required this.startedAt,
    this.nextPage,
    List<Map<String, Object?>>? customers,
    Set<String>? done,
    this.listingComplete = false,
    List<String>? candidates,
    this.failed = 0,
  }) : customers = customers ?? [],
       done = done ?? {},
       candidates = candidates ?? [];

  final TxSyncMode mode;
  final String startedAt;
  String? nextPage;
  final List<Map<String, Object?>> customers;
  final Set<String> done;
  bool listingComplete;
  List<String> candidates;
  int failed;

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'started_at': startedAt,
    'next_page': nextPage,
    'customers': customers,
    'done': done.toList(),
    'listing_complete': listingComplete,
    'candidates': candidates,
    'failed': failed,
  };

  static TxSyncCheckpoint fromJson(Map<String, Object?> j) => TxSyncCheckpoint(
    mode: TxSyncMode.values.byName(j['mode']! as String),
    startedAt: j['started_at']! as String,
    nextPage: j['next_page'] as String?,
    customers: ((j['customers'] as List?) ?? const []).map((e) => (e as Map).cast<String, Object?>()).toList(),
    done: ((j['done'] as List?) ?? const []).cast<String>().toSet(),
    listingComplete: j['listing_complete'] == true,
    candidates: ((j['candidates'] as List?) ?? const []).cast<String>(),
    failed: (j['failed'] as int?) ?? 0,
  );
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
    this.quickBudget = 300,
    this.concurrency = 4,
  }) : clock = clock ?? const SystemClock(),
       dao = TxDao(db, project);

  final AppDatabase db;
  final RevenueCatClient client;
  final String project;
  final String reportCurrency;
  final String owner;
  final Clock clock;
  final Duration lease;
  final int quickBudget;
  final int concurrency;
  final TxDao dao;

  int get _now => clock.now().millisecondsSinceEpoch;

  // ---- Lock ----

  Future<RcSyncStateData?> _row(String mode) =>
      (db.select(db.rcSyncState)..where((t) => t.project.equals(project) & t.mode.equals(mode))).getSingleOrNull();

  Future<void> _put(String mode, RcSyncStateCompanion c) async {
    final existing = await _row(mode);
    if (existing == null) {
      await db.into(db.rcSyncState).insert(c.copyWith(project: Value(project), mode: Value(mode)));
    } else {
      await (db.update(db.rcSyncState)..where((t) => t.project.equals(project) & t.mode.equals(mode))).write(c);
    }
  }

  /// Versucht den exklusiven Lock zu erhalten. Ein abgelaufener Lease wird übernommen.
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

  // ---- Bekannte zahlende Kunden ----

  Future<Set<String>> _knownPayers() async {
    final r = await _row('payers');
    return r?.checkpointJson == null ? {} : (jsonDecode(r!.checkpointJson!) as List).cast<String>().toSet();
  }

  Future<void> _savePayers(Set<String> ids) =>
      _put('payers', RcSyncStateCompanion(checkpointJson: Value(jsonEncode(ids.toList()..sort()))));

  // ---- Checkpoint ----

  Future<TxSyncCheckpoint?> savedCheckpoint(TxSyncMode mode) async {
    final r = await _row(mode.name);
    if (r?.checkpointJson == null) return null;
    return TxSyncCheckpoint.fromJson((jsonDecode(r!.checkpointJson!) as Map).cast<String, Object?>());
  }

  Future<void> _persist(TxSyncCheckpoint cp) async {
    await _put(
      cp.mode.name,
      RcSyncStateCompanion(
        checkpointJson: Value(jsonEncode(cp.toJson())),
        progressDone: Value(cp.done.length),
        progressTotal: Value(cp.candidates.isEmpty ? cp.customers.length : cp.candidates.length),
      ),
    );
    await _renew();
  }

  /// Startet oder setzt einen Sync fort.
  Future<TxSyncResult> run(
    TxSyncMode mode, {
    bool resume = true,
    CancelToken? cancel,
    void Function(TxSyncProgress)? onProgress,
    String? since,
  }) async {
    if (!await tryLock()) return const TxSyncResult(TxSyncOutcome.locked);
    final startCalls = client.calls;
    var cp = resume ? await savedCheckpoint(mode) : null;
    cp ??= TxSyncCheckpoint(
      mode: mode,
      startedAt: clock.now().toUtc().toIso8601String(),
      nextPage: client.projectPath('/customers?limit=100'),
    );
    var newRows = 0;
    void progress() => onProgress?.call(
      TxSyncProgress(
        mode: mode,
        done: cp!.done.length,
        total: cp.candidates.isEmpty ? cp.customers.length : cp.candidates.length,
        listingComplete: cp.listingComplete,
      ),
    );
    bool budgetLeft() => mode == TxSyncMode.full || client.calls - startCalls < quickBudget;

    try {
      await _persist(cp);
      // 1. Kundenliste, Seite für Seite mit Checkpoint.
      final seen = <String>{};
      while (cp.nextPage != null && !cp.listingComplete) {
        _checkCancel(cancel);
        final path = safeRevenueCatPath(cp.nextPage!, projectId: project);
        if (!seen.add(path)) throw const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);
        final page = await client.get(path, cancel: cancel);
        for (final c in (page['items'] as List?) ?? const []) {
          if (c is! Map || c['id'] is! String) continue;
          final ent = c['active_entitlements'];
          final active = ent is Map ? ((ent['items'] as List?)?.isNotEmpty ?? false) : (ent is List && ent.isNotEmpty);
          cp.customers.add({'id': c['id'], 'first_seen_at': c['first_seen_at'], 'active': active});
        }
        cp.nextPage = page['next_page'] as String?;
        if (cp.nextPage == null) cp.listingComplete = true;
        await _persist(cp);
        progress();
        if (mode == TxSyncMode.quick && client.calls - startCalls >= quickBudget ~/ 3) break;
      }

      // 2. Kandidaten.
      if (cp.candidates.isEmpty) {
        final known = await _knownPayers();
        final customers = {for (final c in cp.customers) c['id']! as String: c};
        if (mode == TxSyncMode.full) {
          cp.candidates = customers.keys.toList();
        } else {
          final quickState = await _row('quick');
          final cutoff =
              since ??
              (quickState?.lastOk == null
                  ? ''
                  : DateTime.fromMillisecondsSinceEpoch(quickState!.lastOk!, isUtc: true).toIso8601String());
          final active = customers.entries
              .where((e) => e.value['active'] == true && !known.contains(e.key))
              .map((e) => e.key);
          final fresh = customers.entries
              .where((e) {
                final seenAt = parseRcTime(e.value['first_seen_at'])?.toIso8601String() ?? '';
                return seenAt.compareTo(cutoff) >= 0 && !known.contains(e.key) && e.value['active'] != true;
              })
              .map((e) => e.key);
          cp.candidates = {...known, ...active, ...fresh}.toList();
        }
        await _persist(cp);
      }

      // 3. Kunden abarbeiten, höchstens [concurrency] parallel.
      cp.failed = 0; // Fehlgeschlagene Kunden werden beim Fortsetzen erneut versucht (PoC).
      final pending = cp.candidates.where((c) => !cp!.done.contains(c)).toList();
      final payers = await _knownPayers();
      for (var i = 0; i < pending.length && budgetLeft(); i += concurrency) {
        _checkCancel(cancel);
        final batch = pending.sublist(i, (i + concurrency).clamp(0, pending.length));
        final results = await Future.wait(
          batch.map(
            (id) => _customer(id, cancel).then<List<TxRow>?>(
              (v) => v,
              onError: (Object e) {
                if (e is SourceException && (e.isAuthorization || e.kind == ErrorKind.cancelled)) throw e;
                AppLog.error('Kunden-Sync', e);
                cp!.failed++;
                return null;
              },
            ),
          ),
        );
        final rows = <TxRow>[];
        for (var j = 0; j < batch.length; j++) {
          final r = results[j];
          if (r == null) continue;
          cp.done.add(batch[j]);
          if (r.isNotEmpty) payers.add(batch[j]);
          rows.addAll(r);
        }
        final before = await _count();
        await dao.upsertAll(rows);
        newRows += await _count() - before;
        await _savePayers(payers);
        await _persist(cp);
        progress();
      }

      final unfinished = cp.done.length < cp.candidates.length;
      final complete = !unfinished && cp.listingComplete && cp.failed == 0;
      final stamp = _now;
      if (mode == TxSyncMode.full) {
        await _put(
          'full',
          RcSyncStateCompanion(
            coverageComplete: complete ? const Value(true) : const Value.absent(),
            lastOk: complete ? Value(stamp) : const Value.absent(),
            checkpointJson: complete ? const Value(null) : const Value.absent(),
          ),
        );
      } else {
        // Quick-Sync startet beim nächsten Mal neu (PoC: nur gleicher Lauf mit --resume).
        await _put(
          'quick',
          RcSyncStateCompanion(lastOk: Value(stamp), checkpointJson: const Value(null), lastError: const Value(null)),
        );
      }
      return TxSyncResult(
        complete || mode == TxSyncMode.quick ? TxSyncOutcome.completed : TxSyncOutcome.partial,
        newTransactions: newRows,
      );
    } on SourceException catch (e) {
      if (e.kind == ErrorKind.cancelled) {
        await _persist(cp);
        return TxSyncResult(TxSyncOutcome.cancelled, newTransactions: newRows);
      }
      await _put(mode.name, RcSyncStateCompanion(lastError: Value(e.kind.name), lastErrorAt: Value(_now)));
      return TxSyncResult(TxSyncOutcome.failed, newTransactions: newRows, error: e);
    } finally {
      await unlock();
    }
  }

  static void _checkCancel(CancelToken? cancel) {
    if (cancel?.isCancelled ?? false) {
      throw const SourceException(ErrorKind.cancelled, source: DataSource.revenueCat);
    }
  }

  Future<int> _count() async {
    final c = db.rcTransactions.publicId.count();
    final q = db.selectOnly(db.rcTransactions)
      ..addColumns([c])
      ..where(db.rcTransactions.project.equals(project));
    return (await q.map((r) => r.read(c)).getSingle()) ?? 0;
  }

  Future<List<TxRow>> _customer(String id, CancelToken? cancel) async {
    final prefix = client.projectPath('/customers/${Uri.encodeComponent(id)}');
    final subs = (await client.pages('$prefix/subscriptions?environment=production&limit=100', cancel: cancel))
        .where(
          (s) =>
              s['environment'] == 'production' &&
              (s['store'] == 'app_store' || s['store'] == 'play_store') &&
              s['ownership'] != 'family_shared',
        )
        .toList();
    if (subs.isEmpty) return const [];
    final events = await client.pages('$prefix/events?environment=production&limit=100', cancel: cancel);
    final stamp = clock.now().toUtc();
    final rows = <TxRow>[];
    for (final s in subs) {
      final txs = await client.pages(
        client.projectPath('/subscriptions/${Uri.encodeComponent(s['id'].toString())}/transactions?limit=100'),
        cancel: cancel,
      );
      for (final t in txs) {
        final row = normalizeTransaction(
          transaction: t,
          subscription: s,
          events: events,
          customerId: id,
          updatedAt: stamp,
          reportCurrency: reportCurrency,
        );
        if (row != null) rows.add(row);
      }
    }
    return rows;
  }

  // ---- Status ----

  Future<TxCoverage> coverage() async {
    final quick = await _row('quick');
    final full = await _row('full');
    return TxCoverage(
      lastQuick: quick?.lastOk == null ? null : DateTime.fromMillisecondsSinceEpoch(quick!.lastOk!, isUtc: true),
      lastFull: full?.lastOk == null ? null : DateTime.fromMillisecondsSinceEpoch(full!.lastOk!, isUtc: true),
      complete: full?.coverageComplete ?? false,
      resumableFull: full?.checkpointJson != null,
      fullDone: full?.progressDone ?? 0,
      fullTotal: full?.progressTotal ?? 0,
      running: await isLocked(),
      lastError: quick?.lastError ?? full?.lastError,
    );
  }
}

class TxCoverage {
  const TxCoverage({
    required this.lastQuick,
    required this.lastFull,
    required this.complete,
    required this.resumableFull,
    required this.fullDone,
    required this.fullTotal,
    required this.running,
    this.lastError,
  });
  final DateTime? lastQuick;
  final DateTime? lastFull;
  final bool complete;
  final bool resumableFull;
  final int fullDone;
  final int fullTotal;
  final bool running;
  final String? lastError;
}
