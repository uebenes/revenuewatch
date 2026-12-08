/// Bewertungslogik (store-rating): reine Entscheidungsfunktion plus Zähler.
library;

import 'dart:convert';

/// Mindestabstände und Grenzen laut Spec.
const ratingMinInstallAge = Duration(days: 7);
const ratingMinSessionDays = 5;
const ratingMinGap = Duration(days: 120);
const ratingWindow = Duration(days: 365);
const ratingMaxPerWindow = 3;

/// Persistierter Zählerstand.
class RatingState {
  const RatingState({this.firstSeen, this.sessionDays = const {}, this.realFetchOk = false, this.requests = const []});

  /// Erster Start (Näherung für die Erstinstallation).
  final DateTime? firstSeen;

  /// Tage (UTC, yyyy-mm-dd) mit mindestens einer Sitzung.
  final Set<String> sessionDays;

  /// Mindestens ein erfolgreicher Abruf echter Daten (kein Demo).
  final bool realFetchOk;

  /// Zeitpunkte bisheriger Anfragen (das System kann sie still unterdrücken;
  /// gezählt wird die Anfrage, nicht die Anzeige).
  final List<DateTime> requests;

  RatingState copyWith({DateTime? firstSeen, Set<String>? sessionDays, bool? realFetchOk, List<DateTime>? requests}) =>
      RatingState(
        firstSeen: firstSeen ?? this.firstSeen,
        sessionDays: sessionDays ?? this.sessionDays,
        realFetchOk: realFetchOk ?? this.realFetchOk,
        requests: requests ?? this.requests,
      );

  /// Sitzung an [now] zählen; der erste Aufruf setzt [firstSeen].
  RatingState withSession(DateTime now) {
    final day = now.toUtc().toIso8601String().substring(0, 10);
    // Nur die letzten Tage aufheben; für die Regel genügen wenige.
    final days = {...sessionDays, day}.toList()..sort();
    return copyWith(
      firstSeen: firstSeen ?? now,
      sessionDays: days.skip(days.length > 30 ? days.length - 30 : 0).toSet(),
    );
  }

  RatingState withRequest(DateTime now) =>
      copyWith(requests: [...requests.where((r) => now.difference(r) < ratingWindow), now]);

  String toJson() => jsonEncode({
    'first': firstSeen?.toIso8601String(),
    'days': sessionDays.toList(),
    'ok': realFetchOk,
    'req': [for (final r in requests) r.toIso8601String()],
  });

  static RatingState fromJson(String? s) {
    if (s == null) return const RatingState();
    try {
      final m = jsonDecode(s) as Map;
      return RatingState(
        firstSeen: m['first'] == null ? null : DateTime.parse(m['first'] as String),
        sessionDays: {for (final d in (m['days'] as List? ?? const [])) d as String},
        realFetchOk: m['ok'] == true,
        requests: [for (final r in (m['req'] as List? ?? const [])) DateTime.parse(r as String)],
      );
    } catch (_) {
      return const RatingState();
    }
  }
}

/// Darf jetzt (nach einem positiven Moment) eine Bewertung angefragt werden?
bool canRequestReview(RatingState s, {required DateTime now, required bool demoMode, required bool sessionHadError}) {
  if (demoMode || sessionHadError || !s.realFetchOk) return false;
  final first = s.firstSeen;
  if (first == null || now.difference(first) < ratingMinInstallAge) return false;
  if (s.sessionDays.length < ratingMinSessionDays) return false;
  final recent = s.requests.where((r) => now.difference(r) < ratingWindow).toList();
  if (recent.length >= ratingMaxPerWindow) return false;
  if (recent.any((r) => now.difference(r) < ratingMinGap)) return false;
  return true;
}
