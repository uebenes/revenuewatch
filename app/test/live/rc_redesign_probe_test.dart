// Live-Prüfung für redesign-v2 (Tasks 1.1 und 1.2): Echtzeit-Tag und Filter der
// RevenueCat Charts API. Rohantworten landen in `build/redesign_probe/` (nicht
// eingecheckt), die Auswertung in `docs/VERIFICATION.md`. Ausgaben ohne Keys.
//
//   ./do test --live test/live/rc_redesign_probe_test.dart
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

String _d(DateTime t) => t.toIso8601String().substring(0, 10);

void main() {
  final cfg = _config();
  final key = cfg['RC_API_KEY'] ?? '';
  final skip = !_live
      ? 'nur mit LIVE_TESTS=true'
      : key.isEmpty
      ? 'RC_API_KEY fehlt in .secrets/live_test.json'
      : null;

  setUpAll(() => HttpOverrides.global = null);

  late RevenueCatClient client;
  final out = Directory('build/redesign_probe');
  final report = StringBuffer();

  void save(String name, Object? json) {
    File('${out.path}/$name.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
  }

  void note(String line) {
    report.writeln(line);
    // ignore: avoid_print
    print(line);
  }

  Future<Object?> probe(String name, String path, Map<String, Object?> query) async {
    try {
      final json = await client.get(client.projectPath(path), query: query);
      save(name, json);
      return json;
    } on SourceException catch (e) {
      note('$name: FEHLER ${e.kind.name} status=${e.status}');
      save(name, {'error': e.kind.name, 'status': e.status});
      return null;
    }
  }

  String summarize(Object? json) {
    if (json is! Map) return 'keine Daten';
    final values = (json['values'] as List?) ?? const [];
    final byCohort = <String, List<String>>{};
    for (final v in values) {
      if (v is Map && v['cohort'] is num) {
        final date = _d(DateTime.fromMillisecondsSinceEpoch((v['cohort']! as num).toInt() * 1000, isUtc: true));
        byCohort
            .putIfAbsent(date, () => [])
            .add('m${v['measure']}=${v['value']}${v['incomplete'] == true ? ' (incomplete)' : ''}');
      } else {
        byCohort.putIfAbsent('?', () => []).add('$v');
      }
    }
    final keys = json.keys.toList()..sort();
    return 'resolution=${json['resolution']} filtering_allowed=${json['filtering_allowed']} '
        'unsupported_params=${jsonEncode(json['unsupported_params'])} keys=$keys\n'
        '${byCohort.entries.map((e) => '    ${e.key}: ${e.value.join(', ')}').join('\n')}';
  }

  setUpAll(() async {
    if (skip != null) return;
    out.createSync(recursive: true);
    final probeClient = RevenueCatClient(apiKey: key);
    final projects = await probeClient.listProjects();
    final wanted = cfg['RC_PROJECT_ID'] ?? '';
    client = RevenueCatClient(apiKey: key, projectId: wanted.isNotEmpty ? wanted : projects.first.id);
  });

  tearDownAll(() {
    if (skip != null) return;
    File('${out.path}/report.txt').writeAsStringSync(report.toString());
  });

  final now = DateTime.now().toUtc();
  final today = DateTime.utc(now.year, now.month, now.day);

  test('1.1 Echtzeit-Tag: revenue heute und gestern', () async {
    note('Zeitpunkt: ${now.toIso8601String()}');
    for (final realtime in [null, true, false]) {
      final json = await probe('revenue_today_rt_$realtime', '/charts/revenue', {
        'start_date': _d(today.subtract(const Duration(days: 3))),
        'end_date': _d(today),
        'resolution': 0,
        'currency': 'EUR',
        'expand_periods': 'false',
        'realtime': ?realtime?.toString(),
      });
      note('revenue realtime=$realtime: ${summarize(json)}');
    }
    // Nur heute als Zeitraum.
    final only = await probe('revenue_only_today', '/charts/revenue', {
      'start_date': _d(today),
      'end_date': _d(today),
      'resolution': 0,
      'currency': 'EUR',
      'realtime': 'true',
    });
    note('revenue nur heute: ${summarize(only)}');
  }, skip: skip);

  test(
    '1.2 Options und Filter',
    () async {
      const charts = ['revenue', 'mrr', 'customers_new', 'actives', 'customers_active', 'churn', 'ltv_per_customer'];
      final optionsByChart = <String, Map<String, Object?>>{};
      for (final chart in charts) {
        final json = await probe('options_$chart', '/charts/$chart/options', {});
        if (json is Map<String, Object?>) {
          optionsByChart[chart] = json;
          final filters = (json['filters'] as List? ?? const []).whereType<Map<Object?, Object?>>();
          note(
            'options $chart: keys=${json.keys.toList()} filters=${filters.map((f) => '${f['id']}(${(f['options'] as List?)?.length ?? 0})').join(', ')}',
          );
        }
      }

      final revenueFilters = ((optionsByChart['revenue']?['filters'] as List?) ?? const [])
          .whereType<Map<Object?, Object?>>()
          .toList();
      note('Filter am Umsatz: ${revenueFilters.map((f) => '${f['id']} "${f['display_name']}"').join('; ')}');

      final start = _d(today.subtract(const Duration(days: 7)));
      final end = _d(today.subtract(const Duration(days: 1)));
      final ungefiltert = await probe('revenue_unfiltered', '/charts/revenue', {
        'start_date': start,
        'end_date': end,
        'resolution': 0,
        'currency': 'EUR',
      });
      note('revenue ungefiltert: ${summarize(ungefiltert)}');

      // Dimension → mögliche Filter-IDs je Chart (aus den Options aufgelöst).
      const dims = {
        'store': ['store'],
        'country': ['country', 'first_country'],
        'product': ['product_id'],
      };
      for (final chart in ['revenue', 'customers_new', 'mrr', 'actives', 'churn', 'ltv_per_customer']) {
        final filters = ((optionsByChart[chart]?['filters'] as List?) ?? const []).whereType<Map<Object?, Object?>>();
        for (final dim in dims.entries) {
          final f = filters.where((f) => dim.value.contains(f['id'])).firstOrNull;
          if (f == null) {
            note('$chart/${dim.key}: nicht in Options');
            continue;
          }
          final opts = (f['options'] as List? ?? const []).whereType<Map<Object?, Object?>>().toList();
          final value = '${opts.firstWhere((o) => o['id'] != 'unknown', orElse: () => opts.first)['id']}';
          final json = await probe('${chart}_filter_${f['id']}', '/charts/$chart', {
            'start_date': start,
            'end_date': end,
            'resolution': chart == 'churn' || chart == 'ltv_per_customer' ? 2 : 0,
            'currency': 'EUR',
            if (chart == 'ltv_per_customer') 'selectors': jsonEncode({'customer_lifetime': '30_days'}),
            'filters': jsonEncode([
              {
                'name': f['id'],
                'values': [value],
              },
            ]),
          });
          note(
            '$chart/${dim.key} via ${f['id']}: ${json == null ? 'FEHLER' : 'ok, ${(json as Map)['values'] is List ? (json['values'] as List).length : 0} Werte'}',
          );
        }
      }
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
