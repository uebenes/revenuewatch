import 'package:revenuewatch/core/rate_limiter.dart';
import 'package:revenuewatch/app/providers.dart';
import 'package:revenuewatch/sources/admob/admob_auth.dart';
import 'package:revenuewatch/sources/admob/admob_client.dart';
import 'package:revenuewatch/sources/revenuecat/rc_client.dart';

import 'fake_http.dart';

/// Netzwerk-Clients mit skriptbarem HTTP-Adapter.
class FakeFactory extends NetworkClientFactory {
  FakeFactory(this.http);
  final FakeAdapter http;
  final List<String> rcKeys = [];

  /// Eigener Limiter mit Fake-Uhr: keine echten Wartezeiten/Timer in Tests.
  final chartLimiter = RateLimiter(clock: FakeClock());
  final audienceLimiter = RateLimiter(maxPerWindow: 60, minGap: const Duration(seconds: 1), clock: FakeClock());

  @override
  RevenueCatClient revenueCat({required String apiKey, String? projectId}) {
    rcKeys.add(apiKey);
    return RevenueCatClient(
      apiKey: apiKey,
      projectId: projectId,
      dio: fakeDio(http),
      clock: FakeClock(),
      chartLimiter: chartLimiter,
      audienceLimiter: audienceLimiter,
    );
  }

  @override
  AdMobClient adMob(TokenProvider token, {TokenRejected? onTokenRejected}) =>
      AdMobClient(token: token, onTokenRejected: onTokenRejected, dio: fakeDio(http), clock: FakeClock());
}

class FakeAuth implements AdMobAuth {
  AuthOutcome outcome = AuthOutcome.authorized;
  bool revokeOk = true;
  int disconnects = 0;
  @override
  bool get configured => true;
  @override
  Future<AuthOutcome> connect() async => outcome;
  @override
  Future<String?> silentToken() async => outcome == AuthOutcome.authorized ? 'token' : null;
  @override
  Future<void> invalidate(String token) async {}
  @override
  Future<bool> disconnect() async {
    disconnects++;
    return revokeOk;
  }
}
