import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/sync_policy.dart';
import 'package:revenuewatch/repositories/rc_loader.dart';

import '../helpers/fake_repos.dart';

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

    test('Heute-Werte: RevenueCat 2 Minuten, AdMob 15 Minuten', () {
      expect(isStale(now.subtract(const Duration(minutes: 2)), now, rcTodayFreshness), isFalse);
      expect(isStale(now.subtract(const Duration(minutes: 2, seconds: 1)), now, rcTodayFreshness), isTrue);
      expect(isStale(now.subtract(const Duration(minutes: 15)), now, adMobTodayFreshness), isFalse);
      expect(isStale(now.subtract(const Duration(minutes: 15, seconds: 1)), now, adMobTodayFreshness), isTrue);
    });

    test('refreshStaleProjects lädt nach der übergebenen Grenze', () async {
      final repo = FakeRcRepo(now);
      Future<Set<String>> run(Duration age, [Duration? freshness]) async {
        Future<DateTime?> at(String _) async => now.subtract(age);
        Future<void> fetch(String _) async {}
        final r = freshness == null
            ? await refreshStaleProjects(repo, now: now, fetchedAt: at, fetch: fetch)
            : await refreshStaleProjects(repo, now: now, fetchedAt: at, fetch: fetch, freshness: freshness);
        return r.fetched;
      }

      expect(await run(const Duration(minutes: 5), rcTodayFreshness), {'p'});
      expect(await run(const Duration(minutes: 5)), isEmpty);
      expect(await run(const Duration(minutes: 1), rcTodayFreshness), isEmpty);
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
