/// Lokaler Speicher der Projekt-Icons (revenuecat-connection „Projekt-Icons“,
/// design.md Entscheidung 6). Lädt die von RevenueCat gelieferte Adresse ohne
/// Anmeldung und ohne jede weitere Angabe, nur über HTTPS; danach ist das Icon
/// offline verfügbar.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import 'log.dart';

class ProjectIconStore {
  ProjectIconStore({required this.directory, Dio? dio}) : _dio = dio ?? createIconDio();

  /// Verzeichnis der Icons (unter App-Support), wird bei Bedarf angelegt.
  final Future<Directory> Function() directory;
  final Dio _dio;

  static const maxRedirects = 5;
  static const _maxBytes = 2 * 1024 * 1024;

  /// Eigener Client ohne Auth-Header, unabhängig vom RevenueCat-Client.
  static Dio createIconDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      followRedirects: false,
      maxRedirects: 0,
      responseType: ResponseType.bytes,
      validateStatus: (_) => true,
    ),
  );

  static String _prefix(String projectId) => '${Uri.encodeComponent(projectId)}~';

  /// Dateiname aus Projekt-ID und Adresse: Eine geänderte Adresse ist eine
  /// andere Datei, eine unveränderte braucht keinen neuen Abruf.
  static String _name(String projectId, String url) =>
      '${_prefix(projectId)}${sha256.convert(utf8.encode(url)).toString().substring(0, 16)}';

  Future<File> _file(String projectId, String url) async =>
      File('${(await directory()).path}/${_name(projectId, url)}');

  /// Gespeichertes Icon; null, wenn es noch nicht geladen wurde.
  Future<File?> cached(String projectId, String url) async {
    final file = await _file(projectId, url);
    return await file.exists() ? file : null;
  }

  /// Lädt fehlende Icons des Projekts und entfernt überholte. Liefert true,
  /// wenn sich etwas geändert hat. Fehler sind unkritisch (Platzhalter).
  Future<bool> ensure(String projectId, Iterable<String?> urls) async {
    final wanted = urls.whereType<String>().toSet();
    var changed = false;
    try {
      for (final url in wanted) {
        if (await cached(projectId, url) != null) continue;
        final bytes = await _download(url);
        if (bytes == null) continue;
        final file = await _file(projectId, url);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);
        changed = true;
      }
      final keep = {for (final u in wanted) _name(projectId, u)};
      // Überholte Icons erst entfernen, wenn alle aktuellen vorliegen.
      for (final url in wanted) {
        if (await cached(projectId, url) == null) return changed;
      }
      changed = await _deleteWhere((n) => n.startsWith(_prefix(projectId)) && !keep.contains(n)) || changed;
    } catch (e) {
      AppLog.error('Projekt-Icon laden', e);
    }
    return changed;
  }

  /// Folgt Weiterleitungen selbst: höchstens [maxRedirects], jede nur auf HTTPS.
  Future<Uint8List?> _download(String url) async {
    var next = Uri.tryParse(url);
    for (var hop = 0; hop <= maxRedirects; hop++) {
      if (next == null || next.scheme != 'https' || next.host.isEmpty || next.userInfo.isNotEmpty) return null;
      final r = await _dio.getUri<Object?>(next);
      final status = r.statusCode ?? 0;
      if (status >= 300 && status < 400) {
        final location = r.headers.value('location');
        final target = location == null ? null : Uri.tryParse(location);
        next = target == null ? null : next.resolveUri(target);
        continue;
      }
      final data = r.data;
      if (status != 200 || data is! List<int> || data.isEmpty || data.length > _maxBytes) return null;
      final type = r.headers.value('content-type');
      if (type != null && !type.startsWith('image/')) return null;
      return Uint8List.fromList(data);
    }
    return null;
  }

  Future<bool> _deleteWhere(bool Function(String name) test) async {
    final dir = await directory();
    if (!await dir.exists()) return false;
    var deleted = false;
    await for (final e in dir.list()) {
      if (e is File && test(e.path.split(RegExp(r'[/\\]')).last)) {
        await e.delete();
        deleted = true;
      }
    }
    return deleted;
  }

  Future<void> delete(String projectId) async {
    try {
      await _deleteWhere((n) => n.startsWith(_prefix(projectId)));
    } catch (e) {
      AppLog.error('Projekt-Icon löschen', e);
    }
  }

  /// Entfernt alle Icons („Alle lokalen Daten löschen“).
  Future<void> deleteAll() async {
    try {
      await _deleteWhere((_) => true);
    } catch (e) {
      AppLog.error('Projekt-Icons löschen', e);
    }
  }
}
