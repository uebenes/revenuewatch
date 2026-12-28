// Live-Prüfung für den Schritt „Heute“ (revenuecat-fast-load-net-arr, 3.1).
//
// Welche Kunden liefern `mostRecentPurchaseAt` und `mostRecentRenewalAt` für
// heute und gestern, enthält eine Bedingung die andere, und wie weit hinken
// die Audience-Daten nach? Vergleichswert sind die Abos und Einmalkäufe aller
// Zahler (Customer-Information-Endpunkte), die gleichzeitig mit der
// Aufzählung abgefragt werden. Weil an einem Tag nur wenige Kunden kaufen,
// vergleicht ein zweiter Teil die letzten 30 Tage.
//
// Nur lesend. Kunden-IDs gekürzt, keine Keys, keine Beträge.
//
//   ./do test --live test/live/audience_today_probe_test.dart
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/audience.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

String _short(String id) => id.length <= 6 ? '…' : '${id.substring(0, 3)}…${id.substring(id.length - 3)}';

// ignore: avoid_print
void _log(String s) => print(s);

void main() {
  final cfg = _config();
  final key = cfg['RC_API_KEY'] ?? '';
  final project = cfg['RC_PROJECT_ID'] ?? '';
  final skip = !_live ? 'nur mit LIVE_TESTS=true' : (key.isEmpty || project.isEmpty ? 'Zugangsdaten fehlen' : null);

  setUpAll(() => HttpOverrides.global = null);

  test(
    'Käufe und Verlängerungen von heute und gestern in der Audience-Abfrage',
    () async {
      final client = RevenueCatClient(apiKey: key, projectId: project);
      final now = DateTime.now().toUtc();
      final today = DateTime.utc(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      AudienceCondition on(String field, DateTime day) =>
          AudienceCondition(field, 'between', jsonEncode({'from': audienceDay(day), 'to': audienceDay(day)}));

      const fields = ['mostRecentPurchaseAt', 'mostRecentRenewalAt'];
      final found = <(String, DateTime), Set<String>>{};
      for (final day in [today, yesterday]) {
        for (final field in fields) {
          final p = await client.audiencePreview([on(field, day)]);
          found[(field, day)] = {for (final m in p.members) m.appUserId};
          _log('$field ${audienceDay(day)}: total=${p.totalCustomers} approx=${p.isApproximate} sample=${p.members.length}');
        }
        final (a, b) = (found[(fields[0], day)]!, found[(fields[1], day)]!);
        _log(
          '${audienceDay(day)}: beide=${a.intersection(b).length} nur Kauf=${a.difference(b).length} '
          'nur Verlängerung=${b.difference(a).length}',
        );
      }

      // Alle Treffer der letzten 30 Tage, Fenster bei Bedarf geteilt.
      final since = today.subtract(const Duration(days: 30));
      Future<Set<String>> month(String field) async {
        final ids = <String>{};
        final open = [(since, today)];
        while (open.isNotEmpty) {
          final (from, to) = open.removeLast();
          final range = jsonEncode({'from': audienceDay(from), 'to': audienceDay(to)});
          final p = await client.audiencePreview([AudienceCondition(field, 'between', range)]);
          if (!p.complete && from.isBefore(to)) {
            final mid = from.add(Duration(days: to.difference(from).inDays ~/ 2));
            open
              ..add((from, mid))
              ..add((mid.add(const Duration(days: 1)), to));
            continue;
          }
          ids.addAll(p.members.map((m) => m.appUserId));
        }
        return ids;
      }

      final monthly = {for (final f in fields) f: await month(f)};

      // Vergleichswert: jede Periode bzw. jeder Einmalkauf im Zeitraum.
      final all = <(String id, DateTime at, String kind)>[];
      final checks = <Future<void>>[];
      Future<void> check(String id) async {
        final prefix = client.projectPath('/customers/${Uri.encodeComponent(id)}');
        final (subs, buys) = await (
          client.pages('$prefix/subscriptions?limit=100'),
          client.pages('$prefix/purchases?limit=100'),
        ).wait;
        for (final s in subs) {
          final start = parseRcTime(s['starts_at']);
          final period = parseRcTime(s['current_period_starts_at']) ?? start;
          if (period == null || period.isBefore(since)) continue;
          all.add((id, period, period == start ? 'Abo neu' : 'Verlängerung'));
        }
        for (final b in buys) {
          final at = parseRcTime(b['purchased_at']);
          if (at != null && !at.isBefore(since)) all.add((id, at, 'Einmalkauf'));
        }
      }

      final open = [AudienceWindow('2010-01-01', audienceDay(today))];
      final payers = <String>{};
      while (open.isNotEmpty) {
        final w = open.removeLast();
        final p = await client.audiencePreview(w.conditions);
        final parts = p.complete ? null : w.split();
        if (parts != null) {
          open.addAll(parts);
          continue;
        }
        for (final m in p.members) {
          if (payers.add(m.appUserId)) checks.add(check(m.appUserId));
        }
      }
      // Treffer der Tagesabfragen, die der Aufzählung noch fehlen.
      for (final id in {for (final s in [...found.values, ...monthly.values]) ...s}.difference(payers)) {
        _log('nicht unter firstPurchaseAt: ${_short(id)}');
        checks.add(check(id));
      }
      await Future.wait(checks);
      all.sort((a, b) => b.$2.compareTo(a.$2));

      // 30 Tage: Art des letzten Ereignisses je Kunde gegen die Treffer.
      final latest = <String, (DateTime, String)>{};
      for (final (id, at, kind) in all) {
        latest.putIfAbsent(id, () => (at, kind));
      }
      final counts = <String, int>{};
      for (final e in latest.entries) {
        final hits = [for (final f in fields) if (monthly[f]!.contains(e.key)) f];
        final k = '${e.value.$2} → ${hits.isEmpty ? 'kein Treffer' : hits.join(' + ')}';
        counts[k] = (counts[k] ?? 0) + 1;
      }
      _log('30 Tage: ${latest.length} Kunden mit Ereignis, ${[for (final f in fields) '$f ${monthly[f]!.length}'].join(', ')}');
      counts.forEach((k, n) => _log('  $k: $n'));
      for (final f in fields) {
        _log('  $f ohne Ereignis: ${monthly[f]!.difference(latest.keys.toSet()).length}');
      }

      final events = [for (final e in all) if (!e.$2.isBefore(yesterday)) e];
      _log('Zahler: ${payers.length}, Ereignisse seit gestern: ${events.length}, Stand $now');
      for (final (id, at, kind) in events) {
        final day = at.isBefore(today) ? yesterday : today;
        String hit(String field) => found[(field, day)]!.contains(id) ? 'ja' : 'nein';
        _log(
          '${_short(id)} $kind $at (vor ${now.difference(at).inMinutes} min): '
          'Kauf=${hit(fields[0])} Verlängerung=${hit(fields[1])}',
        );
      }
      final known = {for (final e in events) e.$1};
      for (final e in found.entries) {
        final extra = e.value.difference(known);
        if (extra.isNotEmpty) _log('${e.key.$1} ${audienceDay(e.key.$2)} ohne Ereignis: ${extra.map(_short).join(', ')}');
      }
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
