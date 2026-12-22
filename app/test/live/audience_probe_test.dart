// Live-Prüfung der Audience-Preview (audience-based-payer-sync, Spike 1.1–1.3).
//
// Zählt die Zahler über `firstPurchaseAt`-Fenster, die so lange halbiert
// werden, bis jedes Fenster vollständig geliefert wird, und gibt je Fenster
// total_customers, is_approximate und die Zahl im customer_sample aus.
// Vergleicht die Summe der Blätter mit `firstPurchaseAt isNotEmpty` und legt
// `total_spent`/`status` je gekürzter Kunden-ID unter
// `.secrets/audience_snapshot.json` ab; ein späterer Lauf vergleicht damit.
//
// Nur lesend. Kunden-IDs gekürzt, `email` wird nie ausgegeben, keine Keys.
//
//   ./do test --live test/live/audience_probe_test.dart
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

String _short(String id) => id.length <= 6 ? '…' : '${id.substring(0, 3)}…${id.substring(id.length - 3)}';

String _day(DateTime d) => d.toIso8601String().substring(0, 10);

void main() {
  final cfg = _config();
  final key = cfg['RC_API_KEY'] ?? '';
  final project = cfg['RC_PROJECT_ID'] ?? '';
  final skip = !_live ? 'nur mit LIVE_TESTS=true' : (key.isEmpty ? 'RC_API_KEY fehlt' : null);

  setUpAll(() => HttpOverrides.global = null);

  test(
    'Audience-Preview: Zahler über firstPurchaseAt-Fenster aufzählen',
    () async {
      final dio = Dio(BaseOptions(validateStatus: (_) => true, responseType: ResponseType.json));
      var calls = 0;
      Future<Map<String, Object?>> preview(List<Map<String, String>> conditions) async {
        for (;;) {
          calls++;
          final r = await dio.post<Object?>(
            'https://api.revenuecat.com/v2/projects/$project/audiences/actions/preview',
            data: {
              'rules': {
                'groups': [
                  {'conditions': conditions},
                ],
              },
            },
            options: Options(headers: {'Authorization': 'Bearer $key', 'Accept': 'application/json'}),
          );
          if (r.statusCode == 429) {
            await Future<void>.delayed(Duration(seconds: int.tryParse(r.headers.value('retry-after') ?? '') ?? 2));
            continue;
          }
          expect(r.statusCode, 200, reason: 'Preview-Status');
          return (r.data! as Map).cast<String, Object?>();
        }
      }

      Map<String, String> between(DateTime from, DateTime to) => {
        'field': 'firstPurchaseAt',
        'operator': 'between',
        'value': jsonEncode({'from': _day(from), 'to': _day(to)}),
      };

      final now = DateTime.now().toUtc();
      final today = DateTime.utc(now.year, now.month, now.day);
      final open = [(DateTime.utc(2010), today.add(const Duration(days: 1)))];
      final members = <String, Map<Object?, Object?>>{};
      var leaves = 0;
      var leafSum = 0;
      var duplicates = 0;
      while (open.isNotEmpty) {
        final (from, to) = open.removeLast(); // neueste zuerst
        final res = await preview([between(from, to)]);
        final stats = (res['stats']! as Map).cast<String, Object?>();
        final sample = (res['customer_sample']! as List).whereType<Map<Object?, Object?>>().toList();
        final total = stats['total_customers']! as int;
        final approx = stats['is_approximate'] == true;
        // ignore: avoid_print
        print('${_day(from)}..${_day(to)} total=$total approx=$approx sample=${sample.length}');
        if ((total > sample.length || approx) && from.isBefore(to)) {
          final mid = from.add(Duration(days: to.difference(from).inDays ~/ 2));
          open
            ..add((from, mid))
            ..add((mid.add(const Duration(days: 1)), to));
          continue;
        }
        leaves++;
        leafSum += total;
        for (final m in sample) {
          if (members.containsKey(m['app_user_id'])) duplicates++;
          members[m['app_user_id']! as String] = m;
        }
      }

      final all = await preview([
        {'field': 'firstPurchaseAt', 'operator': 'isNotEmpty', 'value': ''},
      ]);
      final allPayers = ((all['stats']! as Map)['total_customers'])! as int;
      // ignore: avoid_print
      print(
        'Anfragen: $calls, Blätter: $leaves, Summe der Blätter: $leafSum, '
        'eindeutige Zahler: ${members.length}, doppelt: $duplicates, '
        'firstPurchaseAt isNotEmpty: $allPayers',
      );
      expect(duplicates, 0);
      expect(members.length, leafSum);
      expect(leafSum, allPayers);

      // Spike 1.3: total_spent/status je gekürzter ID mit dem letzten Lauf vergleichen.
      final file = File('.secrets/audience_snapshot.json');
      final snapshot = {
        for (final e in members.entries) _short(e.key): [e.value['total_spent'], e.value['status']],
      };
      if (file.existsSync()) {
        final old = (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
        final before = (old['payers']! as Map).cast<String, Object?>();
        var same = 0;
        var spentChanged = 0;
        var statusChanged = 0;
        final ratios = <double>[];
        for (final e in snapshot.entries) {
          final o = before[e.key] as List?;
          if (o == null) continue;
          final oldSpent = (o[0] as num?)?.toDouble();
          final newSpent = (e.value[0] as num?)?.toDouble();
          if (o[1] != e.value[1]) statusChanged++;
          if (oldSpent == newSpent) {
            same++;
          } else {
            spentChanged++;
            if (oldSpent != null && newSpent != null && oldSpent > 0) ratios.add(newSpent / oldSpent);
          }
        }
        ratios.sort();
        // ignore: avoid_print
        print(
          'Vergleich mit ${old['at']}: total_spent gleich $same, geändert $spentChanged, '
          'Status geändert $statusChanged, Median-Verhältnis '
          '${ratios.isEmpty ? '-' : ratios[ratios.length ~/ 2].toStringAsFixed(5)}',
        );
      }
      file.writeAsStringSync(jsonEncode({'at': now.toIso8601String(), 'payers': snapshot}));
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
