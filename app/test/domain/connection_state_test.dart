import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/app/settings.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/domain/connection_state.dart';

void main() {
  const c = SourceStatus.connected;
  const r = SourceStatus.reauthRequired;
  const h = SourceStatus.historical;
  const n = SourceStatus.none;

  test('Widerruf/403 im Vordergrund → Erneut verbinden, Abrufe gestoppt', () {
    expect(nextStatus(c, ConnectionEvent.authRevoked), r);
    expect(nextStatus(c, ConnectionEvent.forbidden), r);
    expect(fetchesAllowed(r), isFalse);
    expect(fetchesAllowed(c), isTrue);
  });

  test('Hintergrund: Autorisierungsfehler ändert nichts (Vordergrund entscheidet)', () {
    expect(nextStatus(c, ConnectionEvent.authRevoked, background: true), c);
    expect(nextStatus(c, ConnectionEvent.forbidden, background: true), c);
  });

  test('vorübergehende Fehler und Erfolge ändern den Status nicht', () {
    for (final s in SourceStatus.values) {
      expect(nextStatus(s, ConnectionEvent.transient), s);
      expect(nextStatus(s, ConnectionEvent.fetchOk), s);
    }
  });

  test('getrennt bleibt getrennt; späte Fehler machen daraus kein „Erneut verbinden“', () {
    expect(nextStatus(h, ConnectionEvent.authRevoked), h);
    expect(nextStatus(n, ConnectionEvent.authRevoked), n);
    expect(nextStatus(r, ConnectionEvent.authRevoked), r);
  });

  test('Trennen und Neuverbinden', () {
    expect(nextStatus(c, ConnectionEvent.disconnectedKeep), h);
    expect(nextStatus(r, ConnectionEvent.disconnectedKeep), h);
    expect(nextStatus(n, ConnectionEvent.disconnectedKeep), n);
    expect(nextStatus(c, ConnectionEvent.disconnectedDelete), n);
    for (final s in SourceStatus.values) {
      expect(nextStatus(s, ConnectionEvent.reconnected), c);
    }
  });

  test('Fehlerklassen werden Ereignissen zugeordnet', () {
    SourceException e(ErrorKind k) => SourceException(k, source: DataSource.adMob);
    expect(eventForError(e(ErrorKind.auth)), ConnectionEvent.authRevoked);
    expect(eventForError(e(ErrorKind.forbidden)), ConnectionEvent.forbidden);
    expect(eventForError(e(ErrorKind.network)), ConnectionEvent.transient);
    expect(eventForError(e(ErrorKind.server)), ConnectionEvent.transient);
    expect(eventForError(e(ErrorKind.rateLimit)), ConnectionEvent.transient);
  });
}
