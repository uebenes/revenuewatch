/// Zustandsmaschine des Verbindungsstatus einer Quelle (admob-connection,
/// data-sync): welche Ereignisse den Status wie ändern.
library;

import '../app/settings.dart';
import '../core/errors.dart';

/// Ereignisse aus Abrufen und Nutzeraktionen.
enum ConnectionEvent {
  /// Abruf echter Daten erfolgreich.
  fetchOk,

  /// Zugang endgültig ungültig: 401 trotz erneuertem Token, `invalid_grant`,
  /// widerrufen oder keine stille Autorisierung mehr möglich.
  authRevoked,

  /// 403: Berechtigung fehlt (z. B. Scope abgewählt, Konto ohne Zugriff).
  forbidden,

  /// Netzwerk, Serverfehler, Rate-Limit: vorübergehend, Status bleibt.
  transient,

  /// Nutzer trennt und behält die Daten.
  disconnectedKeep,

  /// Nutzer trennt und löscht die Daten.
  disconnectedDelete,

  /// Erneut verbunden (erster echter Abruf erfolgreich).
  reconnected,
}

/// Ordnet einen Abruffehler einem Ereignis zu.
ConnectionEvent eventForError(SourceException e) => switch (e.kind) {
  ErrorKind.auth => ConnectionEvent.authRevoked,
  ErrorKind.forbidden => ConnectionEvent.forbidden,
  _ => ConnectionEvent.transient,
};

/// Nächster Status. Im [background] (ohne UI) ändern Autorisierungsfehler den
/// Status nicht: Der Lauf wird ausgelassen, der Vordergrund entscheidet.
SourceStatus nextStatus(SourceStatus current, ConnectionEvent event, {bool background = false}) {
  switch (event) {
    case ConnectionEvent.disconnectedKeep:
      return current == SourceStatus.none ? SourceStatus.none : SourceStatus.historical;
    case ConnectionEvent.disconnectedDelete:
      return SourceStatus.none;
    case ConnectionEvent.reconnected:
      return SourceStatus.connected;
    case ConnectionEvent.transient:
      return current;
    case ConnectionEvent.fetchOk:
      // Ein später eintreffender Erfolg hebt weder Trennen noch Widerruf auf.
      return current;
    case ConnectionEvent.authRevoked:
    case ConnectionEvent.forbidden:
      if (background) return current;
      return current == SourceStatus.connected ? SourceStatus.reauthRequired : current;
  }
}

/// Darf für diesen Status automatisch abgerufen werden?
bool fetchesAllowed(SourceStatus s) => s == SourceStatus.connected;
