# Proposal

## Why

Dem Kundendetail fehlen gegenüber der RevenueCat-App Angaben zur Nutzung (wann, wo, womit war der Kunde zuletzt aktiv). Außerdem stehen Abo-Ereignisse und Zahlungen in zwei getrennten Listen, sodass der Nutzer den Verlauf eines Kunden selbst zusammensetzen muss.

## What Changes

- Das Kundendetail zeigt zusätzlich: zuletzt geöffnet, zuletzt gesehen in (Land), letzte App-Version, letzte Plattform mit Systemversion und das Land der letzten Transaktion („Location“ in der RevenueCat-App).
- Die Nutzungsdaten werden beim Öffnen des Kundendetails mit einer Anfrage geladen und lokal gespeichert. Offline oder bei einem Fehler bleibt der letzte Stand sichtbar.
- Zeitleiste und Transaktionen werden zu **einer** Zeitleiste zusammengeführt. Zahlungen zeigen darin Betrag und Ereignistyp und öffnen weiterhin die Transaktionsdetails. Der getrennte Abschnitt „Transaktionen“ entfällt.
- „Zuletzt geöffnet“ erscheint als Eintrag der Zeitleiste. RevenueCat liefert nur den letzten Zeitpunkt, deshalb gibt es höchstens einen solchen Eintrag.
- Einträge, die denselben Vorgang beschreiben (Abo-Beginn und erste Zahlung, Produktwechsel und zugehörige Zahlung), werden zusammengefasst.
- Jeder Eintrag zeigt Datum und Uhrzeit statt nur das Datum.
- Die Eigenschaften werden in die Blöcke „Abo“ und „Nutzung“ gegliedert.
- Der Demo-Modus liefert passende Nutzungsdaten ohne Netzwerkzugriff.

Nicht Teil dieses Changes:

- Standort genauer als das Land (Datenschutz; die API liefert ihn auch nicht).
- Verlauf aller App-Öffnungen.
- Nutzungsdaten in der Kundenliste, als Filter oder in Auswertungen.
- Abruf der Nutzungsdaten im Sync oder im Hintergrund.

## Capabilities

### New Capabilities

Keine.

### Modified Capabilities

- `revenuecat-customers`: Kundendetail mit Nutzungsdaten, Land der letzten Transaktion und einer gemeinsamen Zeitleiste; Datenminimierung um die Nutzungsdaten ergänzt.
- `demo-mode`: Nutzungsdaten für Demo-Kunden.

## Impact

- **API:** zusätzlich `GET /projects/{id}/customers/{customer_id}`, eine Anfrage je Öffnen des Kundendetails, im vorhandenen Kontingent der Kunden-Endpunkte (480 pro Minute). Der bestehende Read-only-Key reichte in der Live-Prüfung aus (siehe design.md).
- **Datenbank:** neue Tabelle, Schema-Version 7.
- **Code (`app/`):** `lib/domain/customers.dart`, `lib/data/database.dart`, `lib/data/customers_dao.dart`, `lib/repositories/customers_repository.dart`, `lib/app/providers.dart`, `lib/features/customers/`, `lib/sources/demo/demo_generator.dart`, Texte in allen ARB-Dateien.
- **Datenschutz:** `app/docs/PRIVACY.md` und die Datenschutzerklärung der Website in allen Sprachen nennen die neuen Felder.
- **Abhängigkeiten:** keine neuen.
