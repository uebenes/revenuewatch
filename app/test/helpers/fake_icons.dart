import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Icon-Server für Tests: Bilder und Weiterleitungen nach Adresse.
class FakeIconAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final replies = <String, ({int status, List<int> body, Map<String, List<String>> headers})>{};
  bool offline = false;

  void image(String url, [List<int> bytes = const [1, 2, 3]]) => replies[url] = (
    status: 200,
    body: bytes,
    headers: {
      'content-type': ['image/png'],
    },
  );

  void redirect(String from, String to) => replies[from] = (
    status: 302,
    body: const [],
    headers: {
      'location': [to],
    },
  );

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    requests.add(o);
    if (offline) throw const SocketException('offline');
    final r = replies['${o.uri}'] ?? (status: 404, body: const <int>[], headers: const <String, List<String>>{});
    return ResponseBody.fromBytes(r.body, r.status, headers: r.headers);
  }

  @override
  void close({bool force = false}) {}
}
