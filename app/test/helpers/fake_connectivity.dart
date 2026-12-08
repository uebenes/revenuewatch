import 'dart:async';

import 'package:revenuewatch/app/connectivity.dart';

/// Schaltbare Netzwerkverbindung (Flugmodus an/aus).
class FakeConnectivity implements ConnectivitySource {
  FakeConnectivity({this.online = true});
  bool online;
  final _ctrl = StreamController<bool>.broadcast();

  void set(bool value) {
    online = value;
    _ctrl.add(value);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> watch() => _ctrl.stream;
}
