import 'package:flutter/services.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';

/// Plattformseite von google_sign_in mit skriptbarer stiller Autorisierung.
///
/// Im Unterschied zu `FakeAuth` läuft damit der echte `GoogleAdMobAuth`: Fehler
/// kommen so an, wie das Plugin sie liefert.
class FakeGoogleSignInPlatform extends GoogleSignInPlatform {
  /// Antwort der stillen Autorisierung; null = Interaktion nötig.
  String? accessToken = 'ya29.fixture-token';

  /// Wird statt einer Antwort geworfen.
  Object? error;
  int silentRequests = 0;

  @override
  Future<void> init(InitParameters params) async {}

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async {
    if (params.request.promptIfUnauthorized) throw StateError('stille Abfrage erwartet');
    silentRequests++;
    if (error case final e?) throw e;
    final t = accessToken;
    return t == null ? null : ClientAuthorizationTokenData(accessToken: t);
  }

  @override
  Future<void> clearAuthorizationToken(ClearAuthorizationTokenParams params) async {}

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('${i.memberName}');
}

/// Fehler, die google_sign_in_ios bei der stillen Erneuerung unverändert aus
/// AppAuth durchreicht (Code „Domäne: Nummer“), nicht als GoogleSignInException.
PlatformException iosInvalidGrant() => PlatformException(
  code: 'org.openid.appauth.oauth_token: -10',
  message: 'invalid_grant: Token has been expired or revoked.',
);
PlatformException iosNetworkError() =>
    PlatformException(code: 'org.openid.appauth.general: -5', message: 'Connection error making token request.');
