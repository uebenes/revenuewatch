// Live-Probe Projektliste und Icons (multi-project-revenuecat Task 1.1), auch
// mit zwei Keys (`RC_API_KEY`, `RC_API_KEY_2`).
//
// Nur mit `./do test --live test/live/rc_projects_probe_test.dart`;
// Zugangsdaten aus `.secrets/live_test.json`. Nur lesende Abrufe, der Key wird
// nie ausgegeben und nie an den Icon-Host gesendet.
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/periods.dart';
import 'package:revenuewatch/domain/rc_metrics.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

// ignore: avoid_print
void _out(String s) => print(s);

void main() {
  final key = _config()['RC_API_KEY'] ?? '';
  final skip = !_live
      ? 'nur mit LIVE_TESTS=true'
      : key.isEmpty
      ? 'RC_API_KEY fehlt in .secrets/live_test.json'
      : null;

  // Das Test-Binding (flutter_test_config.dart) blockiert echtes HTTP; Live-Tests brauchen es.
  setUpAll(() => HttpOverrides.global = null);

  test('Projektliste mit Icons, Icon ohne Anmeldung, Charts zweier Projekte', () async {
    final items = await RevenueCatClient(apiKey: key).pages('/projects');
    expect(items, isNotEmpty);
    _out('${items.length} Projekte; Felder: ${items.first.keys.join(', ')}');
    final icons = <String>[];
    for (final p in items) {
      final small = p['icon_url'];
      final large = p['icon_url_large'];
      final hosts = {for (final u in [small, large]) if (u is String) Uri.parse(u).host};
      _out('${p['id']} "${p['name']}": icon_url=${small != null}, icon_url_large=${large != null}, Host=$hosts');
      icons.addAll([small, large].whereType<String>());
    }

    if (icons.isEmpty) {
      _out('Kein Projekt hat ein Icon.');
    } else {
      // Eigener Client ohne Authorization-Header.
      final dio = Dio(BaseOptions(responseType: ResponseType.bytes, validateStatus: (_) => true));
      for (final url in icons.take(2)) {
        // Weiterleitungen einzeln folgen, um Host und Schema jeder Station zu sehen.
        var next = Uri.parse(url);
        for (var hop = 0; hop < 5; hop++) {
          final r = await dio.getUri<Uint8List>(next, options: Options(followRedirects: false));
          final location = r.headers.value('location');
          _out(
            'Icon ohne Anmeldung, Station $hop: ${next.scheme}://${next.host}, HTTP ${r.statusCode}, '
            '${r.headers.value('content-type')}, ${r.data?.length ?? 0} Bytes',
          );
          if (location == null) break;
          next = next.resolve(location);
        }
      }
    }

    final range = periodRange(PeriodId.days7, DateTime.now().toUtc());
    for (final p in items.take(2)) {
      final id = p['id']! as String;
      final json = await RevenueCatClient(apiKey: key, projectId: id).chart(
        'revenue',
        start: isoDate(range.start),
        end: isoDate(range.end),
        resolution: rcResolutionCode(Resolution.day),
        currency: 'EUR',
      );
      final s = extractRcPoints(json, 'Revenue', range, today: DateTime.now().toUtc());
      _out('$id: ${s.points.length} Umsatzpunkte, ${s.excluded} ausgeschlossen');
      expect(json['values'], isA<List<Object?>>());
    }
  }, skip: skip);

  final key2 = _config()['RC_API_KEY_2'] ?? '';
  test(
    'Zwei Keys: Projektliste und Chart parallel, verschiedene Projekte',
    () async {
      final range = periodRange(PeriodId.days7, DateTime.now().toUtc());
      Future<List<String>> probe(String label, String k) async {
        final items = await RevenueCatClient(apiKey: k).pages('/projects');
        expect(items, isNotEmpty, reason: '$label ohne Projekt');
        for (final p in items) {
          _out('$label: ${p['id']}, icon_url=${p['icon_url'] != null}, icon_url_large=${p['icon_url_large'] != null}');
        }
        final id = items.first['id']! as String;
        final json = await RevenueCatClient(apiKey: k, projectId: id).chart(
          'revenue',
          start: isoDate(range.start),
          end: isoDate(range.end),
          resolution: rcResolutionCode(Resolution.day),
          currency: 'EUR',
        );
        expect(json['values'], isA<List<Object?>>());
        final s = extractRcPoints(json, 'Revenue', range, today: DateTime.now().toUtc());
        _out('$label: $id, ${s.points.length} Umsatzpunkte, ${s.excluded} ausgeschlossen');
        return [for (final p in items) p['id']! as String];
      }

      final ids = await Future.wait([probe('Key 1', key), probe('Key 2', key2)]);
      expect(ids[0].toSet().intersection(ids[1].toSet()), isEmpty, reason: 'beide Keys gehören zum selben Projekt');
    },
    skip: skip ?? (key2.isEmpty ? 'RC_API_KEY_2 fehlt in .secrets/live_test.json' : null),
  );
}
