# store-release Specification

## Purpose

Legt fest, was vor einer Veröffentlichung von RevenueWatch im App Store und in Google Play erfüllt sein muss: Rechtstexte, wahrheitsgemäße Datenschutzangaben, prüfbarer Review-Zugang und eine dokumentierte Abnahme.

## Requirements

### Requirement: Rechtstexte veröffentlicht
Vor einer Veröffentlichung MUST eine Datenschutzerklärung und Nutzungsbedingungen mindestens auf Deutsch und Englisch unter einer öffentlichen HTTPS-Adresse erreichbar sein. Dieselben Adressen MUST in der App, in beiden Store-Einträgen und im Google-OAuth-Consent-Screen hinterlegt sein.

#### Scenario: Inhalt der Datenschutzerklärung
- **WHEN** die Datenschutzerklärung veröffentlicht wird
- **THEN** beschreibt sie den Direktzugriff auf RevenueCat und AdMob vom Gerät, den lokalen Cache, Werbung und Einwilligung nur für Free-Nutzer, den Premium-Kauf über RevenueCat und das Fehlen eines eigenen Backends

#### Scenario: Links in der App
- **WHEN** ein Release-Build die Einstellungen anzeigt
- **THEN** öffnen „Datenschutzerklärung“ und „Nutzungsbedingungen“ die veröffentlichten Seiten

#### Scenario: Fehlende Rechtstexte
- **WHEN** eine der Adressen nicht erreichbar ist oder in einem Store-Eintrag fehlt
- **THEN** wird kein Build zur Prüfung eingereicht

### Requirement: Datenschutzangaben der Stores
Die Angaben in App Store Connect (App Privacy), in der Google Play Console (Datensicherheit) und im Privacy Manifest der iOS-App MUST den tatsächlichen Datenflüssen der eingereichten Version entsprechen, einschließlich der eingebundenen SDKs (Google Mobile Ads, UMP, RevenueCat).

Finanzdaten der Nutzer MUST NOT als erhoben angegeben werden, solange sie das Gerät nur in Richtung der jeweiligen Quelle verlassen.

#### Scenario: Tracking-Angabe unter iOS
- **WHEN** die App Privacy-Angaben „Tracking“ mit der Geräte-ID ausweisen
- **THEN** fragt die eingereichte Version die ATT-Einwilligung ab, bevor die Werbe-ID genutzt wird

#### Scenario: SDK-Aktualisierung
- **WHEN** ein Release eine neue Version des Ads- oder RevenueCat-SDK oder einen geänderten Datenfluss enthält
- **THEN** sind die Angaben gegen die Datenoffenlegung des Herstellers abgeglichen und das Ergebnis ist dokumentiert

### Requirement: Review-Zugang ohne Zugangsdaten
Store-Reviewer MUST die App ohne eigene RevenueCat- oder AdMob-Zugänge vollständig prüfen können. Die Review-Notiz beider Stores MUST auf „Demo ansehen“ hinweisen und den Premium-Kauf als Einmalkauf benennen.

#### Scenario: Prüfung im Store-Review
- **WHEN** ein Reviewer die App ohne Zugangsdaten startet
- **THEN** erreicht er über „Demo ansehen“ alle Bereiche mit gekennzeichneten Demodaten

### Requirement: Store-Einträge in allen App-Sprachen
Die Store-Einträge MUST in allen 12 App-Sprachen vorliegen; Screenshots MUST aus dem Demo-Modus stammen und dürfen keine echten Finanzdaten zeigen.

#### Scenario: Screenshots
- **WHEN** Screenshots für einen Store-Eintrag erstellt werden
- **THEN** zeigen sie ausschließlich Demodaten mit DEMO-Kennzeichnung bzw. ohne echte Konto- und Projektnamen

### Requirement: Dokumentierte Release-Abnahme
Vor der ersten Veröffentlichung MUST eine Abnahme dokumentiert sein (`app/docs/VERIFICATION.md`): Abgleich der RevenueCat-Kennzahlen und der AdMob-Werte mit den jeweiligen Oberflächen, Sicherheitsprüfung auf Keys und Tokens in Logs, Exporten, Crash-Ausgaben, Feedback-Mail und Backups, Sandbox-Kauf und Wiederherstellung auf beiden Plattformen sowie grüne Integrationstests auf Android und iOS.

#### Scenario: Abweichung bei der Abnahme
- **WHEN** ein Wert der App von der Oberfläche der Quelle abweicht und die Abweichung nicht durch Zeitzone, Währung oder vorläufige Daten erklärt ist
- **THEN** gilt die Abnahme als nicht bestanden und der Release wird nicht eingereicht
