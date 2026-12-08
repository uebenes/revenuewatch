import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/domain/rating.dart';

void main() {
  final now = DateTime.utc(2026, 8, 15, 12);
  RatingState ready({List<DateTime> requests = const []}) => RatingState(
    firstSeen: now.subtract(const Duration(days: 10)),
    sessionDays: {for (var i = 1; i <= 5; i++) '2026-08-0$i'},
    realFetchOk: true,
    requests: requests,
  );
  bool ok(RatingState s, {bool demo = false, bool error = false}) =>
      canRequestReview(s, now: now, demoMode: demo, sessionHadError: error);

  test('alle Bedingungen erfüllt', () => expect(ok(ready()), isTrue));

  test('zu früh: erst 3 Tage installiert', () {
    expect(ok(ready().copyWith(firstSeen: now.subtract(const Duration(days: 3)))), isFalse);
    expect(ok(ready().copyWith(firstSeen: now.subtract(const Duration(days: 7)))), isTrue);
  });

  test('weniger als 5 Sitzungstage', () {
    expect(ok(ready().copyWith(sessionDays: {'2026-08-01', '2026-08-02', '2026-08-03', '2026-08-04'})), isFalse);
  });

  test('kein echter Abruf, Demo oder Fehler in der Sitzung', () {
    expect(ok(ready().copyWith(realFetchOk: false)), isFalse);
    expect(ok(ready(), demo: true), isFalse);
    expect(ok(ready(), error: true), isFalse);
  });

  test('120 Tage Abstand', () {
    expect(ok(ready(requests: [now.subtract(const Duration(days: 30))])), isFalse);
    expect(ok(ready(requests: [now.subtract(const Duration(days: 119))])), isFalse);
    expect(ok(ready(requests: [now.subtract(const Duration(days: 121))])), isTrue);
  });

  test('höchstens 3 Anfragen in 365 Tagen', () {
    final three = [
      for (final d in [130, 250, 364]) now.subtract(Duration(days: d)),
    ];
    expect(ok(ready(requests: three)), isFalse);
    final old = [
      for (final d in [130, 250, 366]) now.subtract(Duration(days: d)),
    ];
    expect(ok(ready(requests: old)), isTrue);
  });

  test('Sitzungen an verschiedenen Tagen; Zähler überlebt Speichern', () {
    var s = const RatingState();
    for (var h = 0; h < 5; h++) {
      s = s.withSession(now.add(Duration(hours: h)));
    }
    expect(s.sessionDays, hasLength(1));
    expect(s.firstSeen, now);
    s = s.withSession(now.add(const Duration(days: 1))).withRequest(now).copyWith(realFetchOk: true);
    final back = RatingState.fromJson(s.toJson());
    expect(back.sessionDays, {'2026-08-15', '2026-08-16'});
    expect(back.requests, [now]);
    expect(back.realFetchOk, isTrue);
    expect(RatingState.fromJson('kaputt').sessionDays, isEmpty);
  });
}
