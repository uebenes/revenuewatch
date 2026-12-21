// Live-Prüfung: Warum erscheint ein neuer Kauf in einer bestehenden
// Installation nicht unter „Transaktionen“? Listet die Kundenliste vollständig,
// prüft die in den letzten Tagen aktiven Kunden auf Käufe und gibt je Käufer
// Listenposition, first_seen_at, last_seen_at und Kaufzeit aus. Nur lesend,
// Kunden-IDs gekürzt, keine Keys.
//
//   ./do test --live test/live/tx_new_buyer_probe_test.dart
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

String _short(String id) => id.length <= 6 ? '…' : '${id.substring(0, 3)}…${id.substring(id.length - 3)}';

void main() {
  final cfg = _config();
  final key = cfg['RC_API_KEY'] ?? '';
  final skip = !_live ? 'nur mit LIVE_TESTS=true' : (key.isEmpty ? 'RC_API_KEY fehlt' : null);

  setUpAll(() => HttpOverrides.global = null);

  test(
    'Neue Käufer: Zeitstempel der Kundenliste gegen Kaufzeit',
    () async {
      final client = RevenueCatClient(apiKey: key, projectId: cfg['RC_PROJECT_ID']!);
      final now = DateTime.now().toUtc();
      final window = now.subtract(const Duration(days: 3));

      final customers = <Map<Object?, Object?>>[];
      String? next = client.projectPath('/customers?limit=100');
      var pages = 0;
      while (next != null) {
        final page = await client.get(safeRevenueCatPath(next, projectId: cfg['RC_PROJECT_ID']!));
        customers.addAll(((page['items'] as List?) ?? const []).whereType<Map<Object?, Object?>>());
        next = page['next_page'] as String?;
        pages++;
      }
      // ignore: avoid_print
      print('Kunden: ${customers.length} auf $pages Seiten, Stand $now');
      if (customers.isNotEmpty) {
        // ignore: avoid_print
        print('Felder eines Listeneintrags: ${customers.first.keys.toList()}');
      }

      // Sortierung der Liste: first_seen_at an Anfang, Mitte, Ende.
      for (final i in {0, customers.length ~/ 2, customers.length - 1}) {
        if (i < 0 || i >= customers.length) continue;
        final c = customers[i];
        // ignore: avoid_print
        print('Position $i: first_seen=${parseRcTime(c['first_seen_at'])} last_seen=${parseRcTime(c['last_seen_at'])}');
      }

      var checked = 0;
      for (var i = 0; i < customers.length; i++) {
        final c = customers[i];
        final id = c['id'];
        if (id is! String) continue;
        final first = parseRcTime(c['first_seen_at']);
        final last = parseRcTime(c['last_seen_at']);
        final recent = (first != null && first.isAfter(window)) || (last != null && last.isAfter(window));
        if (!recent) continue;
        checked++;
        final prefix = client.projectPath('/customers/${Uri.encodeComponent(id)}');
        final buys = [
          ...await client.pages('$prefix/purchases?limit=100'),
          ...await client.pages('$prefix/subscriptions?limit=100'),
        ];
        for (final b in buys) {
          final at = parseRcTime(b['purchased_at'] ?? b['starts_at']);
          if (at == null || at.isBefore(window)) continue;
          // ignore: avoid_print
          print(
            'Käufer ${_short(id)} Pos. $i/${customers.length}: '
            'first_seen=$first last_seen=$last kauf=$at '
            'store=${b['store']} env=${b['environment']} ownership=${b['ownership']} '
            'object=${b['object']}',
          );
        }
      }
      // ignore: avoid_print
      print('In den letzten 3 Tagen aktive Kunden geprüft: $checked');
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
