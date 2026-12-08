/// Globaler Rate-Limiter (Token-Bucket) für RevenueCat-Charts/Metrics:
/// höchstens [maxPerWindow] Anfragen je [window] über alle Aufrufer und ein
/// Mindestabstand [minGap]. Nach HTTP 429 mit Retry-After wird der Limiter
/// insgesamt angehalten ([blockFor]).
library;

import 'dart:async';
import 'dart:collection';

abstract class Clock {
  DateTime now();
  Future<void> sleep(Duration d);
}

class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime now() => DateTime.now();
  @override
  Future<void> sleep(Duration d) => d <= Duration.zero ? Future.value() : Future<void>.delayed(d);
}

class RateLimiter {
  RateLimiter({
    this.maxPerWindow = 25,
    this.window = const Duration(minutes: 1),
    this.minGap = const Duration(milliseconds: 2400),
    Clock? clock,
  }) : clock = clock ?? const SystemClock();

  final int maxPerWindow;
  final Duration window;
  final Duration minGap;
  final Clock clock;

  final Queue<DateTime> _sent = Queue();
  DateTime? _blockedUntil;
  Future<void> _tail = Future.value();

  /// Wartet, bis eine Anfrage erlaubt ist, und bucht sie.
  Future<void> acquire() {
    final completer = Completer<void>();
    _tail = _tail.then((_) async {
      while (true) {
        final now = clock.now();
        while (_sent.isNotEmpty && now.difference(_sent.first) >= window) {
          _sent.removeFirst();
        }
        var wait = Duration.zero;
        if (_blockedUntil != null && _blockedUntil!.isAfter(now)) {
          wait = _blockedUntil!.difference(now);
        }
        if (_sent.isNotEmpty) {
          final gap = minGap - now.difference(_sent.last);
          if (gap > wait) wait = gap;
        }
        if (_sent.length >= maxPerWindow) {
          final full = window - now.difference(_sent.first);
          if (full > wait) wait = full;
        }
        if (wait <= Duration.zero) break;
        await clock.sleep(wait);
      }
      _sent.addLast(clock.now());
      completer.complete();
    });
    return completer.future;
  }

  /// Hält alle weiteren Anfragen mindestens [d] an (Retry-After).
  void blockFor(Duration d) {
    final until = clock.now().add(d);
    if (_blockedUntil == null || until.isAfter(_blockedUntil!)) _blockedUntil = until;
  }
}
