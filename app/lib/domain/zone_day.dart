/// Kalendertage in der Reporting-Zeitzone einer Quelle (AdMob). Reine
/// Funktionen; unbekannte Zeitzonen gelten als UTC.
library;

import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

bool _tzReady = false;

tz.Location _location(String? zone) {
  if (!_tzReady) {
    tzdata.initializeTimeZones();
    _tzReady = true;
  }
  try {
    return tz.getLocation(zone ?? 'UTC');
  } catch (_) {
    return tz.UTC;
  }
}

/// Heutiges Datum in der Zeitzone [zone].
DateTime todayInZone(String? zone, DateTime nowUtc) {
  final local = tz.TZDateTime.from(nowUtc.toUtc(), _location(zone));
  return DateTime.utc(local.year, local.month, local.day);
}

/// Bei [at] vergangener Anteil (0–1) des Kalendertags [day] in [zone], mit
/// dessen tatsächlicher Länge (23 bis 25 Stunden).
double elapsedDayShare(String? zone, DateTime day, DateTime at) {
  final loc = _location(zone);
  final start = tz.TZDateTime(loc, day.year, day.month, day.day);
  final end = tz.TZDateTime(loc, day.year, day.month, day.day + 1);
  final share = at.difference(start).inMilliseconds / end.difference(start).inMilliseconds;
  return share.clamp(0.0, 1.0);
}
