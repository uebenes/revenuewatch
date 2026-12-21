# Design

## Context

Die Funktionen der App sind umgesetzt und in den Specs unter `openspec/specs/` beschrieben. Die verbleibenden Punkte aus `revenuewatch-flutter-app` (dort ursprünglich 1.1, 1.3–1.7, 2.4, 14.2, 15.2, 15.4, 17.1–17.6) hängen an Konten, Hardware oder Rechtstexten. Stand der Vorarbeiten:

- CI-Workflow `.github/workflows/app-ci.yml` (Analyse, Tests ohne `live`, Debug-Builds Android/iOS) existiert; ein grüner Lauf ist noch nicht nachgewiesen.
- `app/docs/SETUP.md` beschreibt Google-Cloud-Einrichtung und Konfigurationsschlüssel (`PRIVACY_URL`, `TERMS_URL`, `RC_SDK_KEY_*`, `ADMOB_BANNER_*`, `APP_STORE_ID`).
- `app/docs/PRIVACY.md` enthält einen Entwurf der Store-Angaben inklusive offener Punkte.
- Kaufseite und Premium-Logik sind umgesetzt und getestet; Sandbox-Kauf fehlt mangels eigenem RevenueCat-Projekt.
- iOS: `NSUserTrackingUsageDescription` ist gesetzt; der ATT-Dialog soll über das IDFA-Explainer-Formular von UMP erscheinen (Design der archivierten Change `revenuewatch-flutter-app`, Abschnitt Einwilligung). Ein Mac für Simulator und TestFlight-Upload fehlt bisher.
- Launcher-Icons existieren als Flutter-Standard; das 04A-Logo ist noch nicht übernommen.

## Goals / Non-Goals

**Goals:**
- Alle Voraussetzungen für Einreichung in TestFlight und Play Internal Testing erfüllen und belegen.
- Datenschutzangaben, Datenschutzerklärung und App-Verhalten widerspruchsfrei halten.

**Non-Goals:**
- Neue App-Funktionen oder Änderungen am Sync.
- Ein eigenes Backend oder eigenes Tracking.

## Decisions

- **Reihenfolge nach Abhängigkeit:** Erst Konten und Konfiguration (Google, RevenueCat, AdMob), dann Rechtstexte (werden für den Consent-Screen und die Stores gebraucht), dann Datenschutzangaben, dann Geräteprüfungen und Abnahme, zuletzt Store-Einträge und Upload. Die Google-Verifizierung dauert erfahrungsgemäß Tage bis Wochen und wird deshalb früh beantragt.
- **ATT über UMP statt eigenem Plugin:** Das IDFA-Explainer-Formular in AdMob „Datenschutz & Mitteilungen“ zeigt den ATT-Dialog nach der UMP-Einwilligung an. Das hält die Reihenfolge UMP → ATT ohne zusätzlichen Code. Alternative `app_tracking_transparency` nur, falls die manuelle Prüfung zeigt, dass der Dialog nicht oder in falscher Reihenfolge erscheint.
- **Rechtstexte als statische Seiten:** Hosting ohne Backend auf der Projekt-Website (Change `project-website`, `website/`, statisch auf IONOS); die URLs gehen per `--dart-define` (`PRIVACY_URL=https://revenuewatch.smartdeer.org/privacy/`, `TERMS_URL=https://revenuewatch.smartdeer.org/terms/`) in den Build.
- **Nachweise in `app/docs/VERIFICATION.md`:** Ein Abschnitt je Abnahme mit Datum, Version, Gerät, Ergebnis und Abweichungen; keine Keys, Kontonamen oder echten Beträge über das zum Abgleich Nötige hinaus.

## Risks / Trade-offs

- [Google-Verifizierung verzögert sich oder verlangt Änderungen] → früh beantragen; bis dahin nur Testnutzer im Testing-Status, kein öffentlicher Release (Spec admob-connection).
- [Kein Mac verfügbar] → kein iOS-Simulator. iOS-Builds und der TestFlight-Upload laufen über Codemagic, gestartet mit `./do release ios` (Change `codemagic-release-pipeline`, Task 1.1); geprüft wird iOS auf einem echten iPhone per TestFlight (1.1, 3.2, 3.3, 5.1 iOS). Fehler sind dort schwerer zu diagnostizieren; Android im Emulator dient als Referenz, iOS-spezifisches Verhalten (ATT, Google-Anmeldung, StoreKit) wird ausdrücklich auf dem Gerät geprüft. Der Privacy Report aus Xcode (4.1) wird aus einem Codemagic-Build erzeugt (dafür das `.xcarchive` in die Artefakte aufnehmen) oder entfällt zugunsten des Abgleichs mit den SDK-Privacy-Manifests.
- [SDK-Datenoffenlegung ändert sich] → Abgleich bei jedem SDK-Update (Spec store-release).
- [UMP-IDFA-Formular nicht konfiguriert] → kein ATT-Dialog, Tracking-Angabe wäre falsch; Prüfung in 3.2 vor 3.3.
