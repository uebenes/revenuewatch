# Proposal

## Why

Viele Entwickler betreiben mehrere Apps als getrennte RevenueCat-Projekte. Ein RevenueCat-Secret-Key (v2) kann mehrere Projekte abrufen, RevenueWatch nutzt aber genau eines pro Installation. Wer mehrere Apps hat, sieht deshalb nur einen Teil seines Abo-Umsatzes und kann ihn nicht gemeinsam mit den AdMob-Einnahmen aller Apps betrachten. Die API liefert zu jedem Projekt zusätzlich ein Icon (`icon_url`, `icon_url_large`), mit dem sich Projekte in Listen auf einen Blick unterscheiden lassen.

## What Changes

- **BREAKING (Spec):** „Genau ein Projekt“ entfällt. Nach dem Verbinden listet die App alle Projekte des Keys mit Name und Icon auf, und der Nutzer wählt die einzubeziehenden Projekte, standardmäßig alle (analog zur App-Auswahl bei AdMob). Die Auswahl ist in den Einstellungen änderbar. Neu im Konto auftauchende Projekte werden gemeldet, aber nicht automatisch einbezogen.
- **BREAKING (Spec):** „Projektwechsel“ wird ersetzt. Das Abwählen eines Projekts verwirft nur dessen Daten. Speichert der Nutzer einen neuen Key, werden Projekte, auf die er keinen Zugriff gibt, samt ihren Daten entfernt. Ein Key eines anderen Kontos verwirft damit wie bisher alles.
- Übersicht, Heute-Karte, Zeitraumkarten und die Kennzahlkarten der RevenueCat-Übersicht zeigen die **Summe über alle einbezogenen Projekte**.
- Analyse- und Detailseiten bekommen einen Projektfilter, Standard „Alle Projekte“. „Alle“ gibt es nur für summierbare Kennzahlen (Umsatz, Netto, Neue Kunden, Aktive Kunden, MRR, Aktive Abos). Churn-Rate und Umsatz pro Nutzer erfordern ein einzelnes Projekt. Die Filter Store, Land und Produkt stehen nur bei einem einzelnen Projekt zur Verfügung.
- Transaktionen und Kunden zeigen die Daten aller einbezogenen Projekte gemeinsam, mit Projekt-Icon je Zeile (sobald mehr als ein Projekt einbezogen ist) und einem neuen Projektfilter.
- Transaktions-Sync, Vervollständigung, Abgleich mit der Echtzeit-Chart und Hintergrund-Sync arbeiten die Projekte nacheinander ab. Die bestehenden, appweiten Rate-Limits gelten für alle Projekte gemeinsam.
- Projekt-Icons werden lokal gecacht und offline angezeigt. Ohne Icon zeigt die App einen Platzhalter mit Initialen.
- Der Demo-Modus enthält mehrere Projekte mit Icons.
- Alles bleibt kostenlos. Mehrere Projekte sind keine Premium-Funktion.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `revenuecat-connection`: Mehrere Projekte statt genau eines: Projektauswahl mit Icon, Änderung der Auswahl, Erkennen neuer Projekte, Entfernen eines Projekts statt Projektwechsel, Icons mit Platzhalter.
- `revenuecat-overview`: Kennzahlkarten summieren über die Projekte. Detailseiten erhalten den Projektfilter mit Regeln für summierbare Kennzahlen und für die Filter Store, Land und Produkt.
- `revenuecat-transactions`: Index, Sync und Abgleich je Projekt, Projekt-Icon in der Listenzeile, Projektfilter, gegenseitiger Ausschluss über alle Projekte.
- `revenuecat-customers`: Kundenbestand je Projekt, Projekt-Icon und -Filter, Dashboard-Link zum Projekt des Kunden, Entfernen eines Projekts statt Projektwechsel.
- `period-comparison`: Heute-Wert und Heute-Delta über alle einbezogenen Projekte.
- `data-sync`: Hintergrund-Aktualisierung und Vervollständigung verteilen ihr Zeitbudget auf mehrere Projekte. Rate-Limits gelten für alle Projekte gemeinsam.
- `demo-mode`: Mehrere Demo-Projekte mit Icons.

## Impact

- **Code:** `RcConnection` und Einstellungen (`app/lib/app/settings.dart`), Verbindungsseite und Einstellungen (`features/connections`, `features/settings`), `RevenueCatClient` (`safeRevenueCatPath` erlaubt die Menge der einbezogenen Projekte, `listProjects` liest Icons), Repositories und Provider (`app/lib/repositories`, `app/lib/app/providers.dart`), `TxSync` und `tx_sync_controller`, Hintergrund-Sync, Transaktions-, Kunden- und Detailseiten, Demodaten, Lokalisierung.
- **Datenbank:** Alle RevenueCat-Tabellen sind bereits nach `project` geschlüsselt. Hinzu kommen die Projektliste mit Icon-Metadaten und ein Cache für die Icon-Bilder. Bestehende Installationen werden migriert: Das bisherige Projekt wird zum einzigen einbezogenen Projekt, ohne Datenverlust.
- **API:** Keine neuen Berechtigungen. `GET /projects` (Projektkonfiguration, 60/min) liefert Name und Icon. Charts und Metrics (25/min) werden je Projekt abgerufen, daher steigt die Zahl der Abrufe mit der Zahl der Projekte.
- **Externe Hosts:** Icon-Bilder werden von der Icon-URL geladen, die RevenueCat liefert. Dabei werden keine Finanz- oder Nutzerdaten übertragen.
