# Datenschutzangaben (App Store / Google Play)

Grundlage für die „App Privacy“-Angaben im App Store Connect und das Formular „Datensicherheit“ in der Google Play Console. Stand: Version 1.0. Die Angaben müssen bei jeder Änderung an SDKs oder Datenflüssen geprüft werden.

> **Website-Rechtstexte mitziehen:** Die veröffentlichte Datenschutzerklärung und die Nutzungsbedingungen
> liegen unter `website/src/content/legal/` (verbindlich: `de.md`, dazu elf Übersetzungen). Jede Änderung an
> den Datenflüssen unten gehört dort in alle Sprachen, mit neuem Stand-Datum (`legalUpdated` in
> `website/src/site.config.ts`). Ablauf: `website/README.md`.

## Datenflüsse der App

| Bereich | Was | Wohin | Zweck |
|---|---|---|---|
| RevenueCat-Verbindung des Nutzers | Secret Key (nur lesend), Projekt-ID | RevenueCat-API direkt vom Gerät | Kennzahlen und Transaktionen des **eigenen** Projekts anzeigen |
| AdMob-Verbindung des Nutzers | Google-Autorisierung `admob.readonly` | Google AdMob API direkt vom Gerät | Werbeeinnahmen des **eigenen** Kontos anzeigen |
| Lokaler Cache | Kennzahlen, Berichte, Transaktionsindex, Einstellungen | nur SQLite auf dem Gerät | Offline-Anzeige |
| Zugangsdaten | Secret Key, Anmeldezustände | Keychain / Android Keystore, nicht im Backup | Verbindung halten |
| Premium-Kauf | anonyme App-User-ID, Kaufbelege | RevenueCat (eigenes Projekt von RevenueWatch), App Store / Google Play | Einmalkauf „Werbung entfernen“ verwalten |
| Werbung (nur Free) | Werbe-ID (IDFA/GAID, nur mit Einwilligung), IP-Adresse, Geräte- und Interaktionsdaten | Google Mobile Ads SDK | Banner ausliefern, Betrug verhindern, Messung |
| Einwilligung (nur Free) | Einwilligungsstatus | Google UMP | DSGVO-/TCF-Einwilligung |
| Feedback (freiwillig) | App-Version, Plattform, Sprache, Nachricht | E-Mail-App des Nutzers | Support |

RevenueWatch betreibt **kein eigenes Backend**. Finanzdaten der Nutzer (RevenueCat- und AdMob-Werte) verlassen das Gerät nur in Richtung der jeweiligen Quelle und werden weder an RevenueWatch noch an Dritte übertragen. Premium-Nutzer laden das Ads-SDK nicht.

## App Store – App Privacy

**Daten, die zum Tracking verwendet werden** (nur Free, nur nach ATT-Zustimmung):
- Identifikatoren → Geräte-ID (IDFA) – Drittanbieter-Werbung

**Daten, die mit dem Nutzer verknüpft sind:** keine.

**Daten, die nicht mit dem Nutzer verknüpft sind:**
- Kaufhistorie → Käufe (RevenueCat, App-Funktionalität)
- Identifikatoren → Geräte-ID (Google Mobile Ads, Drittanbieter-Werbung, Analytics)
- Nutzungsdaten → Produktinteraktion, Werbedaten (Google Mobile Ads, Drittanbieter-Werbung)
- Diagnose → Absturzdaten, Leistungsdaten (Google Mobile Ads, sofern vom SDK erhoben)
- Standort → grober Standort (aus der IP, Google Mobile Ads, Drittanbieter-Werbung)

Nicht erhoben: Kontaktdaten, Finanzinformationen des Nutzers (die angezeigten Umsätze bleiben auf dem Gerät), Gesundheit, Kontakte, Nutzerinhalte, Suchverlauf, sensible Daten.

`PrivacyInfo.xcprivacy`: Die Manifeste von Google Mobile Ads und RevenueCat werden über die Pods eingebunden. Eigene Required-Reason-APIs der App: `UserDefaults` (CA92.1, über Plugins) – vor dem Release mit dem Privacy Report in Xcode prüfen.

## Google Play – Datensicherheit

- **Daten werden erhoben:** ja (durch SDKs).
- **Daten werden weitergegeben:** ja – Geräte- oder andere IDs an Google (Werbung), Kaufverlauf an RevenueCat (App-Funktionalität).
- **Verschlüsselung bei Übertragung:** ja (ausschließlich HTTPS).
- **Löschung:** Nutzer können alle lokalen Daten in den Einstellungen löschen („Alle lokalen Daten löschen“); RevenueWatch speichert serverseitig keine Nutzerdaten.

| Datentyp | Erhoben | Weitergegeben | Optional | Zweck |
|---|---|---|---|---|
| Geräte- oder andere IDs (Werbe-ID) | ja | ja (Google) | nein für Free-Nutzer; entfällt mit Premium | Werbung, Analysen, Betrugsprävention |
| App-Interaktionen | ja | ja (Google) | wie oben | Werbung, Analysen |
| Absturzprotokolle / Diagnose | ja | ja (Google) | wie oben | Analysen |
| Ungefährer Standort (IP) | ja | ja (Google) | wie oben | Werbung, Betrugsprävention |
| Kaufverlauf | ja | ja (RevenueCat) | ja (nur bei Kauf) | App-Funktionalität |

Nicht erhoben: Name, E-Mail, Finanzdaten, Kontakte, Fotos, genauer Standort.

## Offene Punkte vor dem Release

- Datenschutzerklärung (`app-store-release` 2.1) muss diese Datenflüsse in gleicher Form beschreiben.
- Angaben gegen die aktuellen SDK-Dokumentationen abgleichen: Google Mobile Ads (Data disclosure für Play und App Store) und RevenueCat (App Privacy).
- ATT-Abfrage unter iOS (`app-store-release` 3.2) muss vor der Angabe „Tracking“ umgesetzt und geprüft sein.
