# Proposal: RevenueWatch als Flutter-App (iOS & Android)

## Why

Der Python/Flask-PoC (`poc/`) hat gezeigt, dass sich RevenueCat-Abo-Umsätze und AdMob-Werbeeinnahmen gemeinsam und fachlich korrekt darstellen lassen. Er läuft aber nur als privater LAN-Server, nutzt für AdMob noch einen manuellen Monats-CSV-Import und ist nicht für andere nutzbar. App-Entwickler, die RevenueCat und AdMob kombinieren, haben heute keine einfache mobile Gesamtsicht. RevenueWatch soll diese Lücke als öffentliche App in App Store und Google Play schließen, ohne eigenes Backend und ohne dass Finanzdaten das Gerät des Nutzers verlassen.

## What Changes

- Neue native Flutter-App für **iOS und Android** (kein Desktop, kein Web), öffentlich vertrieben über App Store und Google Play.
- **Kein eigenes Backend:** Die App spricht die RevenueCat REST API v2 und die AdMob Reporting API direkt vom Gerät an. Alle Daten liegen lokal in einer SQLite-Datenbank; die App ist mit gecachten Daten offline nutzbar.
- **Sensible Schlüssel** (RevenueCat-Secret-Key, Google-OAuth-Tokens) werden ausschließlich im plattformsicheren Speicher (Keychain/Keystore) abgelegt. Die übrige Datenbank bleibt aus Performancegründen unverschlüsselt.
- **AdMob direkt per Google OAuth** (nativer Flow mit PKCE, lesender Reporting-Scope) mit echten Tagesdaten, inkrementellem Sync und Korrektur nachträglich geänderter Werte. Der CSV-Import des PoC entfällt.
- Genau **ein RevenueCat-Projekt und ein AdMob-Konto** pro Installation.
- Übernahme der fachlichen PoC-Regeln: RevenueCat-Kennzahlen, Einzeltransaktionen mit lokalem Index, einstellbares Netto-Modell, gewichtete AdMob-Quoten, Chart-Interaktion per Long-Press, keine Nullen für fehlende Daten.
- **Neu gegenüber dem PoC:** eine **Gesamt-Ansicht**, die Abo- und Werbeumsätze gemeinsam zeigt und die gemischte Basis offenlegt.
- **Demo-Modus** mit klar gekennzeichneten synthetischen Daten für Store-Reviewer, Interessenten ohne Zugänge und die Entwicklung. Die PoC-Regel „keine synthetischen Daten“ gilt nur noch für echte Datenquellen.
- **Mehrsprachigkeit** mit 12 Sprachen: DE, EN, FR, ES, PT-BR, IT, NL, PL, TR, JA, KO, ZH-Hans.
- **Eigene Monetarisierung:** Die Free-Version bietet alle Funktionen und zeigt sparsam feste Banner (AdMob). Ein einmaliger **Premium-Kauf** (ca. 5 €, über RevenueCat) entfernt die Werbung dauerhaft. Für Werbung gilt Consent nach DSGVO (UMP) bzw. ATT unter iOS.
- **Bewertungs-Prompt** über die nativen In-App-Review-Schnittstellen, ohne Review-Gating.
- Geführtes **Onboarding** (Demo oder echte Verbindung).
- Logo 04A „Observer Pure“ und das Midnight-Glass-Design des PoC werden als native App-Gestaltung übernommen.
- Entfallen gegenüber dem PoC: LAN-/Passwort-/Session-Schutz, CSRF/Origin-Prüfungen, ZIP-Release-Builder und AdMob-CSV-Import.

## Capabilities

### New Capabilities

- `app-shell`: Navigation (Tabs), Midnight-Glass-Design, App-Icon/Logo 04A, Barrierefreiheit und Layoutregeln der App.
- `localization`: 12 unterstützte Sprachen, Sprachauswahl, lokalisierte Zahlen-, Währungs- und Datumsformate.
- `secure-credentials`: Ablage, Verwendung und Löschung sensibler Schlüssel und Tokens im plattformsicheren Speicher.
- `local-cache`: Lokale SQLite-Persistenz, Offline-Betrieb, Datenstand-Anzeige und Löschen lokaler Daten.
- `data-sync`: Aktualisierungsstrategie (Vordergrund/Hintergrund), Rate-Limits, Fehler- und Veraltet-Zustände über alle Quellen.
- `revenuecat-connection`: Verbinden, Prüfen und Trennen des RevenueCat-Projekts per Secret-Key.
- `revenuecat-overview`: RevenueCat-Kennzahlen, Zeiträume, Auflösungen und Zusammenfassung.
- `revenuecat-transactions`: Lokaler Transaktionsindex, schnelle Aktualisierung der Zahler, Vervollständigung im Hintergrund, Liste, Filter und Details.
- `admob-connection`: Google-OAuth-Verbindung, Publisher-/App-Zuordnung, Token-Erneuerung, Trennen und Widerruf.
- `admob-reporting`: AdMob-Tagesdaten, Kennzahlen, Backfill, Korrekturen und Zeitzonen-/Währungsbehandlung.
- `combined-overview`: Gemeinsame Umsatzsicht aus RevenueCat und AdMob mit offengelegter gemischter Basis.
- `revenue-charts`: Einzelkurven-Darstellung, Lücken, Long-Press-/Drag-Interaktion und CSV-Export.
- `net-revenue-model`: Einstellbares Netto-Modell (USt., Store-Gebühr) und seine Anwendung.
- `demo-mode`: Synthetische, gekennzeichnete Demodaten und strikte Trennung von echten Daten.
- `in-app-advertising`: Werbebanner der Free-Version, Platzierungsregeln und Einwilligung (UMP/ATT).
- `premium-purchase`: Einmaliger Premium-Kauf, Wiederherstellung und dauerhafte Werbefreiheit.
- `store-rating`: Zeitgesteuerter In-App-Bewertungsdialog und manueller Bewertungslink.
- `onboarding`: Erststart-Ablauf mit Demo, Quellenverbindung und Einwilligung.

### Modified Capabilities

Keine. Im Projekt existieren noch keine Specs. Der PoC unter `poc/` ist Referenz, keine Spec-Grundlage.

## Impact

- **Neuer Code:** Flutter-Projekt (Dart) im Repository, z. B. unter `app/`, inklusive iOS- und Android-Projekten, Tests und Lokalisierungsdateien. Der PoC bleibt unverändert als Referenz.
- **Externe Abhängigkeiten:** RevenueCat REST API v2, Google AdMob API v1, Google OAuth 2.0, Google Mobile Ads SDK inkl. UMP, RevenueCat Purchases SDK, StoreKit/Play Billing und In-App-Review-APIs.
- **Externe Konfiguration:** Google-Cloud-Projekt mit AdMob API, OAuth-Consent-Screen und Verifizierung für die Veröffentlichung, native OAuth-Clients für iOS und Android; AdMob-App und Ad-Units für RevenueWatch selbst; RevenueCat-Projekt mit Non-Consumable-Produkt und Entitlement für RevenueWatch selbst; Store-Einträge, Datenschutzerklärung, Privacy Labels bzw. Data Safety.
- **Datenschutz:** Keine Finanzdaten verlassen das Gerät außer zu den jeweiligen Anbietern. Das Ads-SDK der Free-Version erhebt Geräte- und Nutzungsdaten. Das muss in der Datenschutzerklärung und den Store-Angaben stehen.
- **Dogfooding:** RevenueWatch soll die eigenen Umsätze (eigenes RevenueCat-Projekt und AdMob-Konto) selbst überwachen können.
