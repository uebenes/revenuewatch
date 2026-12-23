/// Gemeinsame Abrufregeln (data-sync): Stale-while-revalidate mit festen
/// Frischegrenzen je Quelle und Verwerfen veralteter Antworten.
///
/// Ablauf je Bereich: zuerst den Cache anzeigen, dann nur die **aktive
/// Auswahl** neu laden, wenn sie älter als die Frischegrenze ist (oder bei
/// Pull-to-Refresh). Bei Autorisierungsfehlern wird die Quelle als
/// „neu verbinden“ markiert; `rcUsable`/`adMobUsable` sind dann falsch und es
/// werden keine weiteren Abrufe gestartet.
library;

/// RevenueCat-Kennzahlen und Aktualisierung der zahlenden Kunden (Transaktionen).
const rcFreshness = Duration(minutes: 15);

/// AdMob-Berichte (Daten kommen ohnehin mit Stunden Verzögerung).
const adMobFreshness = Duration(minutes: 60);

/// Heute-Werte in der Übersicht: kürzere Grenzen, weil sie sich laufend ändern.
const rcTodayFreshness = Duration(minutes: 2);
const adMobTodayFreshness = Duration(minutes: 15);

/// Toleranz für Uhren, die zurückgestellt wurden.
const _clockSkew = Duration(minutes: 5);

/// Muss neu geladen werden? Fehlender Stand, Ablauf der Frischegrenze,
/// erzwungene Aktualisierung oder ein Zeitstempel in der Zukunft (Uhr verstellt).
bool isStale(DateTime? fetchedAt, DateTime now, Duration freshness, {bool force = false}) {
  if (force || fetchedAt == null) return true;
  if (fetchedAt.isAfter(now.add(_clockSkew))) return true;
  return now.difference(fetchedAt) > freshness;
}

/// Nur die zuletzt gestartete Ladeoperation darf ihr Ergebnis anzeigen.
/// Antworten zu einer älteren Auswahl (z. B. nach schnellem Kennzahlwechsel)
/// werden verworfen.
class LatestOnly {
  int _current = 0;

  /// Neue Operation beginnen; liefert ihr Ticket.
  int begin() => ++_current;

  /// Ticket der laufenden Operation, ohne eine neue zu beginnen (für
  /// Folgeaufrufe wie „Mehr laden“, die zur aktuellen Auswahl gehören).
  int get current => _current;

  /// Ist [ticket] noch die neueste Operation?
  bool isCurrent(int ticket) => ticket == _current;

  /// Alle laufenden Operationen ungültig machen (z. B. beim Verlassen).
  void invalidate() => _current++;
}
