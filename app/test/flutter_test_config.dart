import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/features/common/glass.dart';

/// Gilt für alle Tests: Plattformkanäle, die es in der Testumgebung nicht
/// gibt, liefern neutrale Antworten (Netzwerk: online).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  configureGlass(); // wie in main()
  // In setUp, weil der Stream-Mock einen Teardown registriert.
  setUp(_mockPlatformChannels);
  await testMain();
}

void _mockPlatformChannels() {
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity'),
    (call) async => call.method == 'check' ? ['wifi'] : null,
  );
  messenger.setMockStreamHandler(
    const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
    MockStreamHandler.inline(onListen: (_, events) => events.success(['wifi'])),
  );
}
