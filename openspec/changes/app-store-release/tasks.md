# Tasks

Übernommen aus `revenuewatch-flutter-app` (alte Nummer in Klammern). Die meisten Schritte erfordern Zugänge des Inhabers und werden vom Nutzer ausgeführt. Es gibt keinen Mac: Release-Builds für iOS und Android laufen über Codemagic (`./do release ios|android|all`, Change `codemagic-release-pipeline`), iOS wird auf einem echten iPhone per TestFlight geprüft statt im Simulator.

## 1. Konten, Konfiguration und Grundprüfungen

- [x] 1.1 (1.1) Signierter iOS-Release-Build per `./do release ios` (Codemagic; Zertifikat, Provisioning-Profil und App-Store-Connect-Schlüssel in Codemagic) nach TestFlight hochgeladen; App startet auf dem iPhone aus TestFlight; Ergebnis in `app/docs/VERIFICATION.md`
- [x] 1.2 (1.3) Grüner Lauf von `.github/workflows/app-ci.yml` (Analyse, Tests, Debug-Builds Android und iOS) auf einem Branch; Link zum Lauf in `app/docs/VERIFICATION.md`
- [x] 1.3 (1.4) Google-Cloud-Projekt mit AdMob API, Consent-Screen (Scope `admob.readonly`), nativen OAuth-Clients iOS/Android (SHA-1 Debug und Release) und Web-Client (`serverClientId`) anlegen; Konfiguration ohne Secrets in `app/docs/SETUP.md` abgeglichen
- [x] 1.4 (1.6) Stille Google-Erneuerung nach Token-Ablauf auf iOS und Android über mindestens drei Tage nachweisen (google_sign_in v7, `accounts.list`); bei Problemen unter iOS AppAuth-Fallback; Ergebnis in `app/docs/VERIFICATION.md`
- [x] 1.5 (1.7) RevenueWatch-eigenes RevenueCat-Projekt (Produkt `revenuewatch_premium` als Einmalkauf, Entitlement `premium`) und AdMob-App mit Banner-Units für iOS und Android anlegen; Werte als `RC_SDK_KEY_*`/`ADMOB_*` in `app/.secrets/app.json` bzw. `Local.xcconfig`, Release-Build zeigt Kaufseite und Banner

## 2. Rechtstexte

- [x] 2.1 (1.5) Datenschutzerklärung und Nutzungsbedingungen (mindestens DE/EN) gemäß `app/docs/PRIVACY.md` als statische HTTPS-Seiten veröffentlichen; `PRIVACY_URL`/`TERMS_URL` gesetzt, Links in Onboarding und Einstellungen öffnen die Seiten
- [x] 2.2 (1.5, 17.6) Google-Verifizierung des Consent-Screens mit diesen URLs beantragen und abschließen; Consent-Screen im Produktionsstatus (Screenshot/Bestätigung in `app/docs/VERIFICATION.md`)

## 3. App-Gestaltung, Kauf und Einwilligung auf Geräten

- [x] 3.1 (2.4) App-Icons aus `logo.svg` (04A) erzeugen: iOS opak ohne Rundung, Android Adaptive Icon mit Vorder-/Hintergrund; visuelle Prüfung auf beiden Launchern
- [ ] 3.2 (15.2) ATT unter iOS: IDFA-Explainer in AdMob „Datenschutz & Mitteilungen“ konfigurieren; Dialog erscheint nur für Free-Nutzer nach UMP; Zustimmung und Ablehnung manuell geprüft (ohne Zustimmung keine IDFA-Nutzung)
- [ ] 3.3 (14.2) Sandbox-Kauf und Wiederherstellung von „Werbung entfernen“ auf iOS und Android inklusive Abbruch, Ausstehend und Fehler; Banner verschwindet sofort; Ergebnis in `app/docs/VERIFICATION.md`

## 4. Datenschutzangaben

- [x] 4.1 (15.4) `app/docs/PRIVACY.md` gegen die aktuelle Datenoffenlegung von Google Mobile Ads/UMP und RevenueCat abgleichen und Privacy Report in Xcode prüfen; App Privacy (App Store Connect) und Datensicherheit (Play Console) danach ausfüllen

## 5. Abnahme

- [x] 5.1 (17.1) Integrationstests im Demo-Modus (alle Bereiche, Kennzahlwechsel, Long-Press, Export, Sprache wechseln) auf dem Android-Emulator grün (Hinweis: deinstalliert die App); unter iOS dieselben Abläufe manuell im TestFlight-Build auf dem iPhone
- [x] 5.2 (17.2) Live-Abnahme RevenueCat: Kennzahlen gegen das Dashboard für gleiche Zeiträume, Zahler-Aktualisierung, Vervollständigung der Historie und Einmalkäufe (eigenes Projekt aus 1.5) prüfen; Ergebnis in `app/docs/VERIFICATION.md`
- [x] 5.3 (17.3) Live-Abnahme AdMob: Zeitraum/App gegen die AdMob-Oberfläche bei gleicher Währung und Zeitzone, stille Erneuerung nach Tagen, Widerruf und Neuverbinden, keine Dubletten nach wiederholtem Sync; Ergebnis in `app/docs/VERIFICATION.md`
- [x] 5.4 (17.4) Sicherheitsprüfung: Logs, Exporte, Crash-Ausgaben und Feedback-Mail ohne Keys/Tokens; Backup-Wiederherstellung ohne Secrets; Ergebnis in `app/docs/VERIFICATION.md`

## 6. Store-Einträge und Upload

- [x] 6.1 (17.5) Muttersprachliche Prüfung aller 12 Sprachen (vorerst 2 Sprachen de, en) und Screenshot-Durchlauf im Demo-Modus; Abweichungen in den ARB-Dateien behoben, `check_arb` grün
- [x] 6.2 (17.6) Store-Einträge in 12 Sprachen (vorerst 2 Sprachen de, en) mit Rechtstext-URLs und Review-Notiz („Demo ansehen“, Einmalkauf) anlegen; Upload in TestFlight und Play Internal Testing per `./do release all` erfolgreich
