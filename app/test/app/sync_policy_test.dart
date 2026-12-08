import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/sync_policy.dart';

void main() {
  final now = DateTime.utc(2026, 8, 15, 12);

  group('Frischegrenzen', () {
    test('RevenueCat: 15 Minuten', () {
      expect(isStale(now.subtract(const Duration(minutes: 15)), now, rcFreshness), isFalse);
      expect(isStale(now.subtract(const Duration(minutes: 15, seconds: 1)), now, rcFreshness), isTrue);
    });

    test('AdMob: 60 Minuten', () {
      expect(isStale(now.subtract(const Duration(minutes: 59)), now, adMobFreshness), isFalse);
      expect(isStale(now.subtract(const Duration(minutes: 61)), now, adMobFreshness), isTrue);
    });

    test('ohne Stand oder erzwungen immer laden', () {
      expect(isStale(null, now, rcFreshness), isTrue);
      expect(isStale(now, now, rcFreshness, force: true), isTrue);
    });

    test('Zeitstempel in der Zukunft (Uhr zurückgestellt) gilt als veraltet', () {
      expect(isStale(now.add(const Duration(minutes: 2)), now, rcFreshness), isFalse);
      expect(isStale(now.add(const Duration(hours: 3)), now, rcFreshness), isTrue);
    });
  });

  group('Veraltete Antworten verwerfen', () {
    test('nur die zuletzt gestartete Operation gilt', () async {
      final latest = LatestOnly();
      final shown = <String>[];
      Future<void> load(String metric, Duration delay) async {
        final ticket = latest.begin();
        await Future<void>.delayed(delay);
        if (latest.isCurrent(ticket)) shown.add(metric);
      }

      // Schneller Wechsel: die langsame erste Antwort kommt nach der zweiten an.
      await Future.wait([
        load('gross', const Duration(milliseconds: 40)),
        load('mrr', const Duration(milliseconds: 5)),
      ]);
      expect(shown, ['mrr']);
    });

    test('Folgeaufruf zur aktuellen Auswahl bleibt gültig, invalidate verwirft alles', () {
      final latest = LatestOnly();
      final t = latest.begin();
      expect(latest.isCurrent(latest.current), isTrue);
      expect(latest.current, t);
      latest.invalidate();
      expect(latest.isCurrent(t), isFalse);
    });
  });
}
