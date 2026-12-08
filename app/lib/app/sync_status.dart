/// Sync-Status je Quelle (data-sync „Sync-Status je Quelle“): letzter
/// erfolgreicher Abruf, letzter Fehler (Klasse, Zeitpunkt) und ob gerade
/// synchronisiert wird. Persistiert in der Einstellungstabelle.
library;

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import 'providers.dart';

class SourceSync {
  const SourceSync({this.lastOk, this.lastError, this.lastErrorAt, this.running = 0});
  final DateTime? lastOk;
  final ErrorKind? lastError;
  final DateTime? lastErrorAt;

  /// Anzahl laufender Abrufe (mehrere Bereiche können gleichzeitig laden).
  final int running;

  bool get isRunning => running > 0;

  /// Letzter Fehler jünger als der letzte Erfolg?
  // Gleichzeitig (gleiche Uhrzeit) zählt der Fehler: er wurde später protokolliert.
  bool get failedLast => lastErrorAt != null && (lastOk == null || !lastErrorAt!.isBefore(lastOk!));

  SourceSync copyWith({DateTime? lastOk, ErrorKind? lastError, DateTime? lastErrorAt, int? running}) => SourceSync(
    lastOk: lastOk ?? this.lastOk,
    lastError: lastError ?? this.lastError,
    lastErrorAt: lastErrorAt ?? this.lastErrorAt,
    running: running ?? this.running,
  );

  String toJson() =>
      jsonEncode({'ok': lastOk?.toIso8601String(), 'err': lastError?.name, 'errAt': lastErrorAt?.toIso8601String()});

  static SourceSync fromJson(String? s) {
    if (s == null) return const SourceSync();
    try {
      final m = jsonDecode(s) as Map;
      DateTime? t(Object? v) => v == null ? null : DateTime.parse(v as String);
      return SourceSync(
        lastOk: t(m['ok']),
        lastError: ErrorKind.values.asNameMap()[m['err']],
        lastErrorAt: t(m['errAt']),
      );
    } catch (_) {
      return const SourceSync();
    }
  }
}

String _key(DataSource s) => 'sync_status_${s.name}';

class SyncStatusController extends Notifier<Map<DataSource, SourceSync>> {
  @override
  Map<DataSource, SourceSync> build() {
    _restore();
    return const {};
  }

  Future<void> _restore() async {
    final db = ref.read(databaseProvider);
    final restored = <DataSource, SourceSync>{};
    for (final s in [DataSource.revenueCat, DataSource.adMob]) {
      restored[s] = SourceSync.fromJson(await db.getSetting(_key(s)));
    }
    // Was in dieser Sitzung schon protokolliert wurde, ist neuer als der gespeicherte Stand.
    state = {...restored, ...state};
  }

  SourceSync of(DataSource s) => state[s] ?? const SourceSync();

  void _set(DataSource s, SourceSync v) => state = {...state, s: v};

  Future<void> _persist(DataSource s) => ref.read(databaseProvider).setSetting(_key(s), of(s).toJson());

  /// Führt [job] als Abruf der Quelle aus und protokolliert Erfolg oder Fehler.
  /// Fehler werden weitergereicht.
  Future<T> track<T>(DataSource source, Future<T> Function() job) async {
    _set(source, of(source).copyWith(running: of(source).running + 1));
    try {
      final r = await job();
      _set(source, of(source).copyWith(lastOk: ref.read(clockProvider).now()));
      return r;
    } on _ResultFailure<Object?> catch (e) {
      if (e.kind != ErrorKind.cancelled) {
        _set(source, of(source).copyWith(lastError: e.kind, lastErrorAt: ref.read(clockProvider).now()));
      }
      rethrow;
    } on SourceException catch (e) {
      if (e.kind != ErrorKind.cancelled) {
        _set(source, of(source).copyWith(lastError: e.kind, lastErrorAt: ref.read(clockProvider).now()));
      }
      rethrow;
    } catch (_) {
      _set(source, of(source).copyWith(lastError: ErrorKind.unknown, lastErrorAt: ref.read(clockProvider).now()));
      rethrow;
    } finally {
      final cur = of(source);
      _set(source, cur.copyWith(running: cur.running > 0 ? cur.running - 1 : 0));
      await _persist(source);
    }
  }

  /// Für Abläufe, die ihr Ergebnis zurückgeben statt zu werfen (Transaktions-Sync).
  Future<T> trackResult<T>(DataSource source, Future<T> Function() job, ErrorKind? Function(T) errorOf) =>
      track(source, () async {
        final r = await job();
        final kind = errorOf(r);
        if (kind != null) throw _ResultFailure(kind, r);
        return r;
      }).catchError((Object e) => e is _ResultFailure<T> ? e.result : throw e);

  /// Nach „Trennen + Daten löschen“ bzw. „Alle Daten löschen“.
  Future<void> clear(DataSource s) async {
    _set(s, const SourceSync());
    await ref.read(databaseProvider).deleteSetting(_key(s));
  }
}

final syncStatusProvider = NotifierProvider<SyncStatusController, Map<DataSource, SourceSync>>(
  SyncStatusController.new,
);

class _ResultFailure<T> implements Exception {
  const _ResultFailure(this.kind, this.result);
  final ErrorKind kind;
  final T result;
}
