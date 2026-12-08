import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:revenuewatch/core/rate_limiter.dart';

class FakeReply {
  const FakeReply(this.status, [this.body = const <String, Object?>{}, this.headers = const {}]);
  final int status;
  final Object? body;
  final Map<String, String> headers;
}

/// Skriptbarer dio-Adapter: Antworten nach URL-Präfix, protokolliert Anfragen.
class FakeAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final List<(bool Function(Uri), FakeReply)> _routes = [];
  final Map<String, List<FakeReply>> _queues = {};

  /// Optionaler dynamischer Handler; hat Vorrang, wenn er eine Antwort liefert.
  FakeReply? Function(RequestOptions options)? handler;

  /// Optional: Antwort zurückhalten, bis die gelieferte Future fertig ist.
  Future<void>? Function(RequestOptions options)? hold;

  void on(bool Function(Uri uri) match, FakeReply reply) => _routes.add((match, reply));

  void path(String pathPart, FakeReply reply) => on((u) => u.path.contains(pathPart), reply);

  /// Antworten nacheinander für einen Pfadteil.
  void sequence(String pathPart, List<FakeReply> replies) => _queues[pathPart] = [...replies];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    await hold?.call(options);
    final uri = options.uri;
    FakeReply? reply = handler?.call(options);
    if (reply == null) {
      for (final e in _queues.entries) {
        if (uri.path.contains(e.key) && e.value.isNotEmpty) {
          reply = e.value.length == 1 ? e.value.first : e.value.removeAt(0);
          break;
        }
      }
      if (reply == null) {
        for (final r in _routes.reversed) {
          if (r.$1(uri)) {
            reply = r.$2;
            break;
          }
        }
      }
    }
    reply ??= const FakeReply(404);
    final bytes = utf8.encode(reply.body is String ? reply.body! as String : jsonEncode(reply.body));
    return ResponseBody.fromBytes(
      bytes,
      reply.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        for (final h in reply.headers.entries) h.key: [h.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(FakeAdapter adapter) {
  final dio = Dio(BaseOptions(followRedirects: false, validateStatus: (_) => true));
  dio.httpClientAdapter = adapter;
  return dio;
}

/// Uhr ohne echtes Warten; protokolliert Wartezeiten.
class FakeClock implements Clock {
  FakeClock([DateTime? start]) : _now = start ?? DateTime.utc(2026, 8, 15, 12);
  DateTime _now;
  final List<Duration> sleeps = [];

  @override
  DateTime now() => _now;

  @override
  Future<void> sleep(Duration d) async {
    sleeps.add(d);
    _now = _now.add(d);
  }

  void advance(Duration d) => _now = _now.add(d);
}
