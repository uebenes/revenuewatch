/// Netzwerkstatus (local-cache „Offline-Betrieb“): offline werden keine
/// Abrufe gestartet, die Bereiche zeigen „Offline – Stand: …“.
library;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class ConnectivitySource {
  Future<bool> isOnline();
  Stream<bool> watch();
}

class PlusConnectivity implements ConnectivitySource {
  final _c = Connectivity();

  static bool _online(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async {
    try {
      return _online(await _c.checkConnectivity());
    } catch (_) {
      return true; // Im Zweifel versuchen; Fehler zeigen den Datenstand.
    }
  }

  @override
  Stream<bool> watch() => _c.onConnectivityChanged.map(_online);
}

final connectivitySourceProvider = Provider<ConnectivitySource>((ref) => PlusConnectivity());

/// true = online. Solange unbekannt, gilt online (kein falscher Hinweis beim Start).
final onlineProvider = StreamProvider<bool>((ref) async* {
  final source = ref.watch(connectivitySourceProvider);
  yield await source.isOnline();
  yield* source.watch().distinct();
});

extension OnlineRef on Ref {
  bool get isOnline => read(onlineProvider).value ?? true;
}

extension OnlineWidgetRef on WidgetRef {
  bool get isOnline => read(onlineProvider).value ?? true;
}
