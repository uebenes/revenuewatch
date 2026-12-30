# Proposal

## Why

Am 2026-12-29 ließ sich AdMob unter iOS nicht mehr aktualisieren, ohne dass die App „Erneut verbinden“ verlangte. Die Spec fordert das bei `invalid_grant` bereits; die App erkannte den Fehler des iOS-Plugins nicht. Zwei beim Beheben geklärte Fälle sind in den Specs aber nicht ausdrücklich geregelt.

## What Changes

- Scheitert die stille Token-Erneuerung nur vorübergehend (z. B. ohne Netz), bleibt AdMob verbunden, und die App verlangt kein „Erneut verbinden“.
- Eine abgelaufene AdMob-Autorisierung verhindert im Hintergrundlauf nicht die Aktualisierung von RevenueCat.

Der Code ist bereits angepasst; dieser Change hält das Verhalten in den Specs fest.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `admob-connection`: „Automatische Token-Erneuerung“ regelt zusätzlich vorübergehende Fehler.
- `data-sync`: „Hintergrund-Aktualisierung“ erhält ein Szenario für die abgelaufene Autorisierung einer Quelle.

## Impact

- Code: `app/lib/sources/admob/admob_auth.dart` (Fehler des iOS-Plugins werden zugeordnet).
- Tests: `app/test/sources/admob_auth_test.dart`, `app/test/features/admob_screen_test.dart`, `app/test/background/background_sync_test.dart`; dazu die Test-Abhängigkeit `google_sign_in_platform_interface`.
- Doku: `app/docs/SETUP.md`, `app/docs/VERIFICATION.md`. Die offene Prüfung auf dem iPhone steht in `VERIFICATION.md`.
