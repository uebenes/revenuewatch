# Tasks

## 1. Fehler der Token-Erneuerung zuordnen

- [x] 1.1 Stille Erneuerung: `invalid_grant` des iOS-Plugins verlangt erneutes Verbinden, andere Plattformfehler gelten als vorübergehend; geprüft mit `./do test test/sources/admob_auth_test.dart`
- [x] 1.2 AdMob-Bereich: „Erneut verbinden“ bei `invalid_grant`, bei einem Netzwerkfehler bleibt AdMob verbunden und der Hinweis auf die fehlgeschlagene Aktualisierung erscheint; geprüft mit `./do test test/features/admob_screen_test.dart`
- [x] 1.3 Vorfall, Ursache und offene Geräteprüfungen in `app/docs/VERIFICATION.md`, Veröffentlichungsstatus in `app/docs/SETUP.md` festgehalten; geprüft durch Durchsicht beider Abschnitte

## 2. Hintergrundlauf

- [x] 2.1 Abgelaufene AdMob-Autorisierung lässt nur AdMob aus, RevenueCat-Übersicht und Transaktionen laufen weiter; geprüft mit `./do test test/background/background_sync_test.dart`
