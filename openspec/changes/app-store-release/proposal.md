# Proposal

## Why

Die App ist funktional fertig (Change `revenuewatch-flutter-app`, archiviert am 2026-12-09). Für eine Veröffentlichung fehlen Punkte außerhalb des Codes: Konten und Konfiguration bei Google, RevenueCat und AdMob, veröffentlichte Rechtstexte, wahrheitsgemäße Datenschutzangaben in beiden Stores, manuelle Prüfungen auf echten Geräten bzw. iOS sowie die Live-Abnahme. Diese Punkte bündelt diese Change, damit der Weg in App Store und Google Play nachvollziehbar abgeschlossen wird.

## What Changes

- Externe Konfiguration: Google-Cloud-Projekt mit OAuth-Clients, RevenueWatch-eigenes RevenueCat-Projekt (`revenuewatch_premium`, Entitlement `premium`) und AdMob-App mit Banner-Units; Dokumentation in `app/docs/SETUP.md`.
- Rechtstexte: Datenschutzerklärung und Nutzungsbedingungen (mindestens DE/EN) öffentlich erreichbar und in der App verlinkt; Google-Verifizierung des Consent-Screens.
- Datenschutzangaben: App Privacy (App Store), Datensicherheit (Google Play) und `PrivacyInfo.xcprivacy` stimmen mit den tatsächlichen Datenflüssen überein (`app/docs/PRIVACY.md`).
- Manuelle Prüfungen: iOS-Simulator-Start, CI-Lauf, stille Google-Erneuerung über Tage, App-Icons auf beiden Launchern, Sandbox-Kauf/Wiederherstellung, ATT-Ablauf, Integrationstests auf beiden Plattformen.
- Abnahme und Release: Live-Abnahme RevenueCat und AdMob, Sicherheitsprüfung, muttersprachliche Prüfung, Store-Einträge in 12 Sprachen, Review-Notiz, Upload in TestFlight und Play Internal Testing; Ergebnisse in `app/docs/VERIFICATION.md`.

## Capabilities

### New Capabilities
- `store-release`: Voraussetzungen für die Veröffentlichung in App Store und Google Play – Rechtstexte, Datenschutzangaben der Stores, Store-Einträge, Review-Zugang und dokumentierte Release-Abnahme.

### Modified Capabilities
<!-- keine: Verhalten der App ist in den bestehenden Specs festgelegt (u. a. admob-connection „Öffentlicher Betrieb der OAuth-App“, in-app-advertising „App Tracking Transparency auf iOS“, premium-purchase, app-shell „Logo und App-Icon 04A“, onboarding) -->

## Impact

- Code nur punktuell (z. B. Icon-Erzeugung, ggf. ATT-Anbindung, Konfigurationswerte); keine neuen Funktionen.
- Dokumentation: `app/docs/SETUP.md`, `app/docs/PRIVACY.md`, neu `app/docs/VERIFICATION.md`.
- Externe Systeme: Google Cloud Console, App Store Connect, Google Play Console, RevenueCat, AdMob, Webhosting der Rechtstexte.
- Benötigt Zugänge des Inhabers (Store-Konten, Google-Konto, Mac/Xcode für iOS); diese Schritte führt der Nutzer selbst aus.
