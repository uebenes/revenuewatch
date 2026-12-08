/// Google-Autorisierung für AdMob ohne Backend (design.md D5).
///
/// google_sign_in ≥ 7: interaktiv beim Verbinden, danach still über
/// `authorizationForScopes`. Refresh-Tokens verwaltet das System-SDK; die App
/// hält Access-Tokens nur im Speicher.
library;

import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errors.dart';
import '../../core/log.dart';
import 'admob_client.dart';

enum AuthOutcome { authorized, cancelled, scopeDenied, failed }

abstract class AdMobAuth {
  /// Interaktive Anmeldung und Autorisierung des Reporting-Scopes.
  Future<AuthOutcome> connect();

  /// Access-Token ohne Nutzerinteraktion oder null, wenn Interaktion nötig ist.
  Future<String?> silentToken();

  /// Verwirft ein vom Server abgelehntes Token.
  Future<void> invalidate(String token);

  /// Widerruft bei Google und meldet ab. false, wenn der Widerruf nicht
  /// bestätigt wurde (z. B. offline); lokal ist dann trotzdem abgemeldet.
  Future<bool> disconnect();
}

class GoogleAdMobAuth implements AdMobAuth {
  GoogleAdMobAuth({this.clientId, this.serverClientId});

  /// iOS-Client-ID (`GOOGLE_IOS_CLIENT_ID`, nur iOS).
  final String? clientId;

  /// Web-Client-ID (`GOOGLE_SERVER_CLIENT_ID`); auf Android von
  /// google_sign_in 7 verlangt. Der Android-Client selbst wird über
  /// Paketname + SHA-1 in der Google Cloud registriert.
  final String? serverClientId;
  static const _scopes = [adMobScope];
  Future<void>? _init;

  Future<void> _ready() =>
      _init ??= GoogleSignIn.instance.initialize(clientId: clientId, serverClientId: serverClientId);

  @override
  Future<AuthOutcome> connect() async {
    try {
      await _ready();
      final account = await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
      await account.authorizationClient.authorizeScopes(_scopes);
      // Abgewählter Scope: still nicht autorisierbar.
      final check = await account.authorizationClient.authorizationForScopes(_scopes);
      return check == null ? AuthOutcome.scopeDenied : AuthOutcome.authorized;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled || e.code == GoogleSignInExceptionCode.interrupted) {
        return AuthOutcome.cancelled;
      }
      AppLog.error('Google-Autorisierung', e.code);
      return AuthOutcome.failed;
    }
  }

  @override
  Future<String?> silentToken() async {
    await _ready();
    try {
      final authz = await GoogleSignIn.instance.authorizationClient.authorizationForScopes(_scopes);
      return authz?.accessToken;
    } on GoogleSignInException catch (e) {
      AppLog.error('Stille Google-Autorisierung', e.code);
      return null;
    }
  }

  @override
  Future<void> invalidate(String token) async {
    await _ready();
    await GoogleSignIn.instance.authorizationClient.clearAuthorizationToken(accessToken: token);
  }

  @override
  Future<bool> disconnect() async {
    await _ready();
    var revoked = true;
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (e) {
      AppLog.error('Google-Widerruf', e);
      revoked = false;
    }
    try {
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      AppLog.error('Google-Abmeldung', e);
    }
    return revoked;
  }
}

/// Token-Quelle für den AdMob-Client: ohne stilles Token ist ein erneutes
/// Verbinden nötig ([ErrorKind.auth]).
TokenProvider adMobTokenProvider(AdMobAuth auth) => () async {
  final t = await auth.silentToken();
  if (t == null) throw const SourceException(ErrorKind.auth, source: DataSource.adMob);
  return t;
};
