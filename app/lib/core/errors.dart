/// Fehlerklassen für Anbieterzugriffe. Fehler tragen nie Keys, Header oder
/// Antworttexte, sondern nur Klasse, HTTP-Status und Quelle.
library;

enum ErrorKind { auth, forbidden, rateLimit, network, server, invalidResponse, unsafeRequest, cancelled, unknown }

enum DataSource { revenueCat, adMob, premium, local }

class SourceException implements Exception {
  const SourceException(this.kind, {required this.source, this.status, this.retryAfter});

  final ErrorKind kind;
  final DataSource source;
  final int? status;
  final Duration? retryAfter;

  /// Autorisierungsfehler stoppen automatische Wiederholungen.
  bool get isAuthorization => kind == ErrorKind.auth || kind == ErrorKind.forbidden;

  bool get isRetryable => kind == ErrorKind.rateLimit || kind == ErrorKind.server || kind == ErrorKind.network;

  @override
  String toString() => 'SourceException(${source.name}, ${kind.name}${status == null ? '' : ', HTTP $status'})';
}

ErrorKind errorKindForStatus(int status) {
  if (status == 401) return ErrorKind.auth;
  if (status == 403) return ErrorKind.forbidden;
  if (status == 429) return ErrorKind.rateLimit;
  if (status >= 500) return ErrorKind.server;
  return ErrorKind.invalidResponse;
}
