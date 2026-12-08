/// Sanitisiertes Logging. Es werden nur Nachricht, Fehlerklasse und Status
/// protokolliert, nie Keys, Tokens, Header oder Antworttexte.
library;

import 'package:flutter/foundation.dart';

import 'errors.dart';

typedef LogSink = void Function(String line);

class AppLog {
  AppLog._();

  static LogSink sink = _defaultSink;

  static void _defaultSink(String line) {
    if (kDebugMode) debugPrint(line);
  }

  static final _patterns = <RegExp>[
    // RevenueCat-Secret-Keys (sk_…, atk_…) und öffentliche SDK-Keys.
    RegExp(r'\b(sk|atk|appl|goog|amzn|strp)_[A-Za-z0-9_\-]{6,}'),
    // Bearer-/OAuth-Tokens.
    RegExp(r'Bearer\s+[A-Za-z0-9._\-~+/=]+', caseSensitive: false),
    RegExp(r'\bya29\.[A-Za-z0-9._\-]+'),
    RegExp(r'\b1//[A-Za-z0-9._\-]+'),
    // Authorization-Header in beliebiger Form.
    RegExp(r'authorization\s*[:=]\s*\S+', caseSensitive: false),
    // Lange zufällige Zeichenketten (z. B. Tokens) ab 32 Zeichen.
    RegExp(r'[A-Za-z0-9_\-]{32,}'),
  ];

  /// Entfernt alles, was wie ein Secret aussieht.
  static String sanitize(String input) {
    var out = input;
    for (final p in _patterns) {
      out = out.replaceAll(p, '[redacted]');
    }
    return out;
  }

  static void info(String message) => sink(sanitize('[info] $message'));

  /// Loggt einen Fehler nur mit Typ bzw. Klasse und Status.
  static void error(String context, Object error) {
    final description = error is SourceException
        ? '${error.source.name}/${error.kind.name}${error.status == null ? '' : ' HTTP ${error.status}'}'
        : error.runtimeType.toString();
    sink(sanitize('[error] $context: $description'));
  }
}
