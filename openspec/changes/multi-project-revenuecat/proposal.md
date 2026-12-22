# Proposal

## Why

Viele Entwickler betreiben mehrere Apps als getrennte RevenueCat-Projekte. RevenueWatch nutzt aber genau eines pro Installation. Wer mehrere Apps hat, sieht deshalb nur einen Teil seines Abo-Umsatzes und kann ihn nicht gemeinsam mit den AdMob-Einnahmen aller Apps betrachten. Ein RevenueCat-Secret-Key (`sk_`, API v2) gehört zu einem Projekt. Mehrere Projekte brauchen deshalb mehrere Keys, je Projekt einen. Die API liefert zu jedem Projekt zusätzlich ein Icon (`icon_url`, `icon_url_large`), mit dem sich Projekte in Listen auf einen Blick unterscheiden lassen.

## What Changes

- **BREAKING (Spec):** „Genau ein Projekt“ entfällt. Der Nutzer verbindet beliebig viele Projekte, jedes mit einem eigenen Secret-Key. Weitere Projekte fügt er direkt nach dem Verbinden oder später in den Einstellungen hinzu.
- **BREAKING (Spec):** „Projektwechsel“ entfällt. Ein Key für ein weiteres Projekt fügt dieses hinzu, statt das bisherige zu ersetzen. Ein neuer Key für ein bereits verbundenes Projekt ersetzt nur dessen Key, die Daten bleiben. Das Entfernen eines Projekts löscht nur dessen Key und Daten.
- Jedes Projekt hat einen eigenen Verbindungsstatus. Wird ein Key ungültig, stoppen nur die Abrufe dieses Projekts, die anderen laufen weiter.
- Developer-Keys (`dk_`) werden nicht unterstützt: Sie haben zu weit reichende Rechte und sind für Nutzer schwer zu finden.
- Übersicht, Heute-Karte, Zeitraumkarten und die Kennzahlkarten der RevenueCat-Übersicht zeigen die **Summe über alle einbezogenen Projekte**.
- Analyse- und Detailseiten bekommen einen Projektfilter, Standard „Alle Projekte“. „Alle“ gibt es nur für summierbare Kennzahlen (Umsatz, Netto, Neue Kunden, Aktive Kunden, MRR, Aktive Abos). Churn-Rate und Umsatz pro Nutzer erfordern ein einzelnes Projekt. Die Filter Store, Land und Produkt stehen nur bei einem einzelnen Projekt zur Verfügung.
- Transaktionen und Kunden zeigen die Daten aller einbezogenen Projekte gemeinsam, mit Projekt-Icon je Zeile (sobald mehr als ein Projekt einbezogen ist) und einem neuen Projektfilter.
- Transaktions-Sync, Vervollständigung, Abgleich mit der Echtzeit-Chart und Hintergrund-Sync arbeiten die Projekte nacheinander ab. Die Rate-Limits gelten je Projekt, weil jedes Projekt seinen eigenen Key hat.
- Projekt-Icons werden lokal gecacht und offline angezeigt. Ohne Icon zeigt die App einen Platzhalter mit Initialen.
- Der Demo-Modus enthält mehrere Projekte mit Icons.
- Alles bleibt kostenlos. Mehrere Projekte sind keine Premium-Funktion.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `revenuecat-connection`: Mehrere Projekte mit je einem eigenen Key statt genau eines: Projekt hinzufügen, Key ersetzen, Projekt entfernen statt Projektwechsel, Status je Projekt, Icons mit Platzhalter.
- `secure-credentials`: Ein Eintrag im sicheren Speicher je Projekt, Verwendung nur für das eigene Projekt, Löschen mit dem Projekt.
- `revenuecat-overview`: Kennzahlkarten summieren über die Projekte. Detailseiten erhalten den Projektfilter mit Regeln für summierbare Kennzahlen und für die Filter Store, Land und Produkt.
- `revenuecat-transactions`: Index, Sync und Abgleich je Projekt, Projekt-Icon in der Listenzeile, Projektfilter, gegenseitiger Ausschluss über alle Projekte.
- `revenuecat-customers`: Kundenbestand je Projekt, Projekt-Icon und -Filter, Dashboard-Link zum Projekt des Kunden, Entfernen eines Projekts statt Projektwechsel.
- `period-comparison`: Heute-Wert und Heute-Delta über alle einbezogenen Projekte.
- `data-sync`: Hintergrund-Aktualisierung und Vervollständigung verteilen ihr Zeitbudget auf mehrere Projekte. Rate-Limits und Autorisierungsfehler gelten je Projekt.
- `demo-mode`: Mehrere Demo-Projekte mit Icons.

## Impact

- **Code:** `RcConnection` und Einstellungen (`app/lib/app/settings.dart`), sicherer Speicher (`app/lib/core/secret_store.dart`), Verbindungsseite und Einstellungen (`features/connections`, `features/settings`), `RevenueCatClient` (`listProjects` liest Icons, Limiter je Projekt), Repositories und Provider (`app/lib/repositories`, `app/lib/app/providers.dart`), `TxSync` und `tx_sync_controller`, Hintergrund-Sync, Transaktions-, Kunden- und Detailseiten, Demodaten, Lokalisierung.
- **Datenbank und sicherer Speicher:** Alle RevenueCat-Tabellen sind bereits nach `project` geschlüsselt. Hinzu kommen die Projektliste mit Status und Icon-Metadaten und ein Cache für die Icon-Bilder. Bestehende Installationen werden migriert: Das bisherige Projekt und sein Key werden zum ersten verbundenen Projekt, ohne Datenverlust und ohne neue Eingabe.
- **API:** Keine neuen Berechtigungen. `GET /projects` (Projektkonfiguration, 60/min) liefert Name und Icon. Charts und Metrics (25/min) werden je Projekt mit dessen Key abgerufen.
- **Externe Hosts:** Icon-Bilder werden von der Icon-URL geladen, die RevenueCat liefert (derzeit `www.appatar.io`, von dort Weiterleitung zu einem CDN, z. B. `*.mzstatic.com`). Dabei werden weder der Key noch Finanz- oder Kundendaten übertragen. Die Hosts sehen wie bei jedem Abruf die IP-Adresse. Datenschutz-Doku und die Datenschutzerklärung der Website (12 Sprachen) nennen das.
