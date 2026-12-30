// Stille Token-Erneuerung mit den Fehlern, die das Plugin wirklich liefert
// (admob-connection, „Automatische Token-Erneuerung“).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/sources/admob/admob_auth.dart';

import '../helpers/fake_google_sign_in.dart';

void main() {
  late FakeGoogleSignInPlatform platform;
  setUp(() => GoogleSignInPlatform.instance = platform = FakeGoogleSignInPlatform());

  Future<String> token() => adMobTokenProvider(GoogleAdMobAuth(clientId: 'ios-client'))();
  Matcher throwsKind(ErrorKind kind) => throwsA(isA<SourceException>().having((e) => e.kind, 'kind', kind));

  test('gültige Autorisierung liefert das Token', () async {
    expect(await token(), 'ya29.fixture-token');
  });

  test('keine stille Autorisierung: erneut verbinden', () async {
    platform.accessToken = null;
    await expectLater(token(), throwsKind(ErrorKind.auth));
  });

  test(
    'iOS: Refresh-Token abgelaufen oder widerrufen (invalid_grant): erneut verbinden, kein weiterer Versuch',
    () async {
      platform.error = iosInvalidGrant();
      await expectLater(token(), throwsKind(ErrorKind.auth));
      expect(platform.silentRequests, 1);
    },
  );

  for (final (name, error) in [
    ('Netzwerk', iosNetworkError()),
    // Gleiche Nummer in einer anderen Domäne ist kein invalid_grant.
    ('Serverfehler', PlatformException(code: 'org.openid.appauth.general: -10')),
    ('unbekannter Plattformfehler', PlatformException(code: 'channel-error')),
    ('GoogleSignInException', const GoogleSignInException(code: GoogleSignInExceptionCode.unknownError)),
  ]) {
    test('vorübergehend, kein erneutes Verbinden: $name', () async {
      platform.error = error;
      await expectLater(token(), throwsKind(ErrorKind.network));
    });
  }

  test('nach einem vorübergehenden Fehler gelingt der nächste Abruf', () async {
    platform.error = iosNetworkError();
    final auth = adMobTokenProvider(GoogleAdMobAuth(clientId: 'ios-client'));
    await expectLater(auth(), throwsKind(ErrorKind.network));
    platform.error = null;
    expect(await auth(), 'ya29.fixture-token');
  });
}
