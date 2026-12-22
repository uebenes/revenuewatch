// Live-Prüfung der Lebenszyklus-Daten (customer-lifecycle-view, Spike 1.1).
//
// Holt über die Audience-Preview eine Stichprobe von Zahlern (neueste und
// ältere Erstkäufe) und lädt je Zahler Abo-Objekte und Events. Ausgegeben
// werden nur Feldnamen, Typnamen, Zeitfelder, `cancel_reason`/
// `expiration_reason`, das älteste Event je Kunde und die Abfolge von Abos und
// Lebenszyklus-Events bei Kunden mit mehreren Abos.
//
// Nur lesend. Kunden-IDs gekürzt; E-Mails, Subscriber-Attribute und sonstige
// Werte des Event-Bodys werden nie ausgegeben, keine Keys.
//
//   ./do test --live test/live/customer_lifecycle_probe_test.dart
@Tags(['live'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/transactions.dart';
import 'package:revenuewatch/sources/revenuecat/audience.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart' hide Json;

const _live = bool.fromEnvironment('LIVE_TESTS');

Map<String, String> _config() {
  final f = File('.secrets/live_test.json');
  if (!f.existsSync()) return const {};
  return (jsonDecode(f.readAsStringSync()) as Map).map((k, v) => MapEntry('$k', '${v ?? ''}'.trim()));
}

String _short(String id) => id.length <= 6 ? '…' : '${id.substring(0, 3)}…${id.substring(id.length - 3)}';

// ignore: avoid_print
void _p(Object o) => print(o);

void main() {
  final cfg = _config();
  final key = cfg['RC_API_KEY'] ?? '';
  final project = cfg['RC_PROJECT_ID'] ?? '';
  final skip = !_live ? 'nur mit LIVE_TESTS=true' : (key.isEmpty ? 'RC_API_KEY fehlt' : null);

  setUpAll(() => HttpOverrides.global = null);

  test(
    'Lebenszyklus: Abo-Objekte und Events einer Zahler-Stichprobe',
    () async {
      final client = RevenueCatClient(apiKey: key, projectId: project);
      final now = DateTime.now().toUtc();

      // Stichprobe: je Fenster höchstens 50 Zahler (customer_sample).
      final ids = <String>{};
      final windows = [
        (now.subtract(const Duration(days: 30)), now),
        (now.subtract(const Duration(days: 180)), now.subtract(const Duration(days: 31))),
        (now.subtract(const Duration(days: 540)), now.subtract(const Duration(days: 181))),
        (DateTime.utc(2010), now.subtract(const Duration(days: 541))),
      ];
      for (final (from, to) in windows) {
        final res = await client.audiencePreview([AudienceCondition.firstPurchaseBetween(from, to)]);
        _p(
          'Fenster ${from.toIso8601String().substring(0, 10)}..${to.toIso8601String().substring(0, 10)}: ${res.totalCustomers} Zahler, Stichprobe ${res.members.length}',
        );
        ids.addAll(res.members.take(40).map((m) => m.appUserId));
      }
      _p('Stichprobe: ${ids.length} Zahler');

      final subStatus = <String, int>{};
      final autoRenewal = <String, int>{};
      final subKeys = <String>{};
      final eventKeys = <String>{};
      final bodyKeys = <String>{};
      final eventTypes = <String, int>{};
      final cancelReasons = <String, int>{};
      final expirationReasons = <String, int>{};
      final timeFields = <String, String>{};
      DateTime? oldestEvent;
      DateTime? oldestSubStart;
      var expiredWithoutCancel = 0;
      var expiredWithoutExpiration = 0;
      var maxExpirationLagMin = 0;
      final idMatch = <String, int>{};
      final sharedIds = <String, int>{};
      var expiredTotal = 0;
      var printedSequences = 0;
      final subsPerCustomer = <int, int>{};

      for (final id in ids) {
        final prefix = client.projectPath('/customers/${Uri.encodeComponent(id)}');
        final subs = await client.pages('$prefix/subscriptions?environment=production&limit=100');
        final events = await client.pages('$prefix/events?environment=production&limit=100');
        subsPerCustomer[subs.length] = (subsPerCustomer[subs.length] ?? 0) + 1;
        for (final s in subs) {
          subKeys.addAll(s.keys);
          subStatus['${s['status']}'] = (subStatus['${s['status']}'] ?? 0) + 1;
          autoRenewal['${s['auto_renewal_status']}'] = (autoRenewal['${s['auto_renewal_status']}'] ?? 0) + 1;
          final start = parseRcTime(s['starts_at']);
          if (start != null && (oldestSubStart == null || start.isBefore(oldestSubStart))) oldestSubStart = start;
          for (final f in ['starts_at', 'current_period_starts_at', 'current_period_ends_at', 'ends_at']) {
            timeFields['sub.$f'] ??= s[f]?.runtimeType.toString() ?? 'null';
          }
        }
        for (final e in events) {
          eventKeys.addAll(e.keys);
          final body = (e['body'] as Map?)?.cast<String, Object?>() ?? const {};
          bodyKeys.addAll(body.keys);
          final type = '${e['type']}';
          eventTypes[type] = (eventTypes[type] ?? 0) + 1;
          for (final f in ['occurred_at', 'created_at', 'event_timestamp_ms', 'purchased_at_ms', 'expiration_at_ms']) {
            final v = e[f] ?? body[f];
            if (v != null) timeFields['event.$f'] ??= v.runtimeType.toString();
          }
          if (body.containsKey('cancel_reason')) {
            cancelReasons['$type:${body['cancel_reason']}'] =
                (cancelReasons['$type:${body['cancel_reason']}'] ?? 0) + 1;
          }
          if (body.containsKey('expiration_reason')) {
            final k = '$type:${body['expiration_reason']}';
            expirationReasons[k] = (expirationReasons[k] ?? 0) + 1;
          }
          final at = parseRcTime(e['occurred_at'] ?? body['event_timestamp_ms']);
          if (at != null && (oldestEvent == null || at.isBefore(oldestEvent))) oldestEvent = at;
        }
        bool isType(Json e, String t) => '${e['type']}'.replaceFirst('PURCHASES_', '') == t;
        for (final s in subs) {
          // Zuordnung Event → Abo: Store-Kennung bzw. Zeitfenster des Abos.
          final sid = '${s['store_subscription_identifier']}';
          final byId = events.where((e) => '${((e['body'] as Map?) ?? const {})['original_transaction_id']}' == sid);
          idMatch['${s['store']}:${byId.isNotEmpty}'] = (idMatch['${s['store']}:${byId.isNotEmpty}'] ?? 0) + 1;
          final idShared = subs.where((o) => '${o['store_subscription_identifier']}' == sid).length > 1;
          if (idShared) sharedIds['${s['store']}'] = (sharedIds['${s['store']}'] ?? 0) + 1;
          final start = parseRcTime(s['starts_at']) ?? now;
          final end = parseRcTime(s['ends_at']) ?? now;
          final inWindow = events.where((e) {
            final at = parseRcTime(e['occurred_at']) ?? now;
            return !at.isBefore(start.subtract(const Duration(minutes: 5))) &&
                !at.isAfter(end.add(const Duration(days: 2)));
          }).toList();
          if (s['status'] != 'expired') continue;
          expiredTotal++;
          if (!inWindow.any((e) => isType(e, 'CANCELLATION'))) expiredWithoutCancel++;
          final exp = inWindow.where((e) => isType(e, 'EXPIRATION')).toList();
          if (exp.isEmpty) {
            expiredWithoutExpiration++;
          } else {
            final at = parseRcTime(exp.last['occurred_at'])!;
            final lag = at.difference(end).inMinutes;
            maxExpirationLagMin = lag > maxExpirationLagMin ? lag : maxExpirationLagMin;
          }
        }
        if (subs.length > 1 && printedSequences < 8) {
          printedSequences++;
          _p('--- Kunde ${_short(id)}: ${subs.length} Abos, ${events.length} Events');
          final sorted = [...subs]
            ..sort((a, b) => (parseRcTime(a['starts_at']) ?? now).compareTo(parseRcTime(b['starts_at']) ?? now));
          for (final s in sorted) {
            _p(
              '  Abo ${s['store']} ${s['product_id']} status=${s['status']} '
              'renew=${s['auto_renewal_status']} access=${s['gives_access']} '
              'start=${parseRcTime(s['starts_at'])} periodEnd=${parseRcTime(s['current_period_ends_at'])} '
              'ends=${parseRcTime(s['ends_at'])}',
            );
          }
          const lifecycle = {
            'CANCELLATION',
            'UNCANCELLATION',
            'EXPIRATION',
            'BILLING_ISSUE',
            'PRODUCT_CHANGE',
            'SUBSCRIPTION_PAUSED',
            'INITIAL_PURCHASE',
            'RENEWAL',
          };
          final evs = events.where((e) => lifecycle.contains('${e['type']}'.replaceFirst('PURCHASES_', ''))).toList()
            ..sort((a, b) => (parseRcTime(a['occurred_at']) ?? now).compareTo(parseRcTime(b['occurred_at']) ?? now));
          for (final e in evs) {
            final b = (e['body'] as Map?) ?? const {};
            _p(
              '  Event ${e['type']} at=${parseRcTime(e['occurred_at'])} product=${b['product_id']} '
              'new_product=${b['new_product_id']} cancel=${b['cancel_reason']} exp=${b['expiration_reason']} '
              'period=${b['period_type']}',
            );
          }
        }
      }

      _p('Abos je Kunde: $subsPerCustomer');
      _p('Felder Abo-Objekt: ${subKeys.toList()..sort()}');
      _p('status: $subStatus');
      _p('auto_renewal_status: $autoRenewal');
      _p('Felder Event: ${eventKeys.toList()..sort()}');
      _p('Felder Event-Body: ${bodyKeys.toList()..sort()}');
      _p('Event-Typen: $eventTypes');
      _p('cancel_reason (Typ:Wert): $cancelReasons');
      _p('expiration_reason (Typ:Wert): $expirationReasons');
      _p('Zeitfelder (Typ): $timeFields');
      _p('Ältestes Event: $oldestEvent, ältester Abo-Beginn: $oldestSubStart');
      _p(
        'Abgelaufene Abos: $expiredTotal, im Zeitfenster ohne CANCELLATION: $expiredWithoutCancel, '
        'ohne EXPIRATION: $expiredWithoutExpiration, größter Abstand EXPIRATION–ends_at: $maxExpirationLagMin min',
      );
      _p('original_transaction_id = store_subscription_identifier (Store:Treffer): $idMatch');
      _p('Abos mit Store-Kennung, die ein anderes Abo desselben Kunden teilt: $sharedIds');
    },
    skip: skip,
    timeout: const Timeout(Duration(minutes: 15)),
  );
}
