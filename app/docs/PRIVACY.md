# Datenschutzangaben (App Store / Google Play)

Grundlage für die „App Privacy“-Angaben im App Store Connect und das Formular „Datensicherheit“ in der Google Play Console. Stand: Version 1.0. Die Angaben müssen bei jeder Änderung an SDKs oder Datenflüssen geprüft werden.

> **Website-Rechtstexte mitziehen:** Die veröffentlichte Datenschutzerklärung und die Nutzungsbedingungen
> liegen unter `website/src/content/legal/` (verbindlich: `de.md`, dazu elf Übersetzungen). Jede Änderung an
> den Datenflüssen unten gehört dort in alle Sprachen, mit neuem Stand-Datum (`legalUpdated` in
> `website/src/site.config.ts`). Ablauf: `website/README.md`.

## Datenflüsse der App

| Bereich | Was | Wohin | Zweck |
|---|---|---|---|
| RevenueCat-Verbindung des Nutzers | je verbundenem Projekt ein Secret Key (nur lesend) und die Projekt-ID; jeder Key nur für Abrufe seines Projekts | RevenueCat-API direkt vom Gerät | Kennzahlen und Transaktionen der **eigenen** Projekte anzeigen |
| Projekt-Icons | Abruf der Icon-Adresse ohne Key, Finanz- oder Kundendaten; die Server sehen die IP-Adresse | Host, den RevenueCat in `icon_url` liefert, samt Weiterleitungen (nur HTTPS, z. B. `www.appatar.io` → `mzstatic.com`) | Projekte in Listen unterscheiden; Icon wird lokal gespeichert, gelöscht mit dem Projekt oder „Alle lokalen Daten löschen“ |
| AdMob-Verbindung des Nutzers | Google-Autorisierung `admob.readonly` | Google AdMob API direkt vom Gerät | Werbeeinnahmen des **eigenen** Kontos anzeigen |
| Lokaler Cache | Kennzahlen, Berichte, Transaktionsindex, Einstellungen | nur SQLite auf dem Gerät | Offline-Anzeige |
| Kundenbestand (Kundensicht) | `app_user_id` der zahlenden Kunden der **eigenen** Projekte, deren Production-Abos und Abo-Ereignisse (Typ, Zeitpunkt, Produkt, Kündigungs-/Ablaufgrund); keine E-Mail, keine Subscriber-Attribute | nur SQLite auf dem Gerät; abgerufen direkt von der RevenueCat-API. Verlässt das Gerät nur im Dashboard-Link, den der Nutzer selbst öffnet (`app.revenuecat.com/customers/<Projekt>/<app_user_id>` im externen Browser) | Kundenlebenszyklus anzeigen. Gelöscht beim Entfernen eines Projekts, beim Trennen (sofern der Nutzer die Daten nicht behält), mit „Alle lokalen Daten löschen“ oder durch Deinstallation |
| Zugangsdaten | Secret Keys (ein Eintrag je Projekt), Anmeldezustände | Keychain / Android Keystore, nicht im Backup | Verbindung halten |
| Premium-Kauf | anonyme App-User-ID, Kaufbelege | RevenueCat (eigenes Projekt von RevenueWatch), App Store / Google Play | Einmalkauf „Werbung entfernen“ verwalten |
| Werbung (nur Free) | Werbe-ID (IDFA/GAID, nur mit Einwilligung), IP-Adresse, Geräte- und Interaktionsdaten | Google Mobile Ads SDK | Banner ausliefern, Betrug verhindern, Messung |
| Einwilligung (nur Free) | Einwilligungsstatus | Google UMP | DSGVO-/TCF-Einwilligung |
| Feedback (freiwillig) | App-Version, Plattform, Sprache, Nachricht | E-Mail-App des Nutzers | Support |

RevenueWatch betreibt **kein eigenes Backend**. Finanzdaten der Nutzer (RevenueCat- und AdMob-Werte) verlassen das Gerät nur in Richtung der jeweiligen Quelle und werden weder an RevenueWatch noch an Dritte übertragen. Projekt-Icons lädt die App von dem Host, den RevenueCat dafür nennt (einschließlich Weiterleitungen); diese Hosts sehen die IP-Adresse des Geräts, erhalten aber weder Key noch Finanz- oder Kundendaten. Premium-Nutzer laden das Ads-SDK nicht.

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

## Bewertung Kundensicht (customer-lifecycle-view, 22.12.2026)

**Ergebnis: Die Store-Angaben ändern sich nicht.**

- **Apple App Privacy:** Als „erhoben“ gelten Daten, die das Gerät verlassen und für den Entwickler oder Dritte zugänglich sind. Der Kundenbestand wird ausschließlich vom Gerät des Nutzers bei *seinem* RevenueCat-Projekt abgerufen und nur lokal gespeichert; RevenueWatch und Dritte erhalten ihn nicht. Es entsteht keine neue Kategorie (insbesondere keine „Nutzer-ID“ oder „Kontaktdaten“ der Nutzer von RevenueWatch).
- **Google Play Datensicherheit:** Daten, die nur auf dem Gerät verarbeitet und nicht an den Entwickler oder Dritte übertragen werden, gelten nicht als erhoben. Der Abruf erfolgt mit dem Schlüssel des Nutzers bei dem Dienst, mit dem er selbst verbunden ist (wie bisher Kennzahlen und Transaktionen).
- **Dashboard-Link:** Öffnet der Nutzer „In RevenueCat öffnen“, ruft sein Browser die Seite bei RevenueCat auf. Das ist eine vom Nutzer ausgelöste Navigation zu seinem eigenen Konto, keine Übertragung durch die App an RevenueWatch oder Dritte.
- **Verantwortung:** Für die `app_user_id` seiner Kunden ist der Nutzer (App-Entwickler) Verantwortlicher; die Datenschutzerklärung (Abschnitte 3.1 und 3.3) beschreibt Speicherung und Löschung.

## Offene Punkte vor dem Release

- Datenschutzerklärung (`app-store-release` 2.1) muss diese Datenflüsse in gleicher Form beschreiben.
- Angaben gegen die aktuellen SDK-Dokumentationen abgleichen: Google Mobile Ads (Data disclosure für Play und App Store) und RevenueCat (App Privacy).
- ATT-Abfrage unter iOS (`app-store-release` 3.2) muss vor der Angabe „Tracking“ umgesetzt und geprüft sein.
