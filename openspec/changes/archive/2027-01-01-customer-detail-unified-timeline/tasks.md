# Tasks

Vor dem Start design.md lesen: Entscheidungen des Nutzers, Live-Ergebnisse und Zielbild stehen dort.

- Flutter- und Dart-Befehle laufen in `app/`. Nie mehrere `flutter test`-Prozesse gleichzeitig starten, stattdessen `-j 16`. `./do test` liegt im Hauptverzeichnis.
- Nach Änderungen an Tabellen: `dart run build_runner build --delete-conflicting-outputs`.
- Nach Änderungen an Texten: `dart run tool/sync_arb_copies.dart`, danach `flutter gen-l10n` (siehe `docs/LOCALIZATION.md`). `app_pt.arb` und `app_zh.arb` sind generierte Kopien und werden nicht von Hand bearbeitet.
- `flutter test integration_test` deinstalliert die App samt Verbindungen im Emulator; nicht ohne Rücksprache ausführen.
- Nicht committen und nicht pushen; das macht der Nutzer selbst.

## 1. Nutzungsdaten laden und speichern

- [x] 1.1 Bedeutung von `last_seen_platform_version` unter Android (API-Level) in der RevenueCat-Dokumentation bzw. im SDK prüfen und mit dem Ergebnis der Live-Prüfung aus design.md in `docs/VERIFICATION.md` festhalten; weicht es ab, design.md D6 und das Szenario „Android-Kunde“ anpassen. Nachweis: Abschnitt mit Quelle in `docs/VERIFICATION.md`.
- [x] 1.2 Modell `CustomerUsage` mit Parser für das Kundenobjekt in `lib/domain/customers.dart` (nur die fünf Felder, leere Werte als null). Nachweis: Tests in `test/domain/customers_test.dart` mit vollständigem, leerem und mit Attributen angereichertem Objekt; die Fixture liegt in `test/fixtures/rc_customer.dart`.
- [x] 1.3 Anzeigetext für Plattform und Systemversion nach design.md D6. Nachweis: Test je Zeile der Tabelle.
- [x] 1.4 Tabelle `RcCustomerUsage`, Schema-Version 7, Migration, Schema-Export `drift_schemas/app/drift_schema_v7.json`, Aufnahme in `clearRevenueCat`. Nachweis: `test/data/migration_test.dart` migriert von Version 6 und älter ohne Datenverlust.
- [x] 1.5 `CustomersDao`: Nutzungsdaten schreiben, in `detail` mitlesen, beim Entfall des Kunden löschen; Land der neuesten Transaktion mit bekanntem Land ableiten. Nachweis: Tests in `test/data/customers_dao_test.dart` für erneute Detailprüfung (Werte bleiben), Projekt entfernen, alle Daten löschen, gleiche Kennung in zwei Projekten und neueste Transaktion ohne Land.
- [x] 1.6 `CustomersRepository` und Provider: Abruf von `GET /customers/{id}` mit dem Key des Projekts; kein Abruf ohne Key und im Demo-Modus. Nachweis: Repository-Tests für Erfolg, Netzwerkfehler (alter Stand bleibt), 404, fehlenden Key und Demo (kein Client erzeugt); Test, dass der Sync den Endpunkt nicht aufruft.
- [x] 1.7 `docs/PRIVACY.md` (Tabelle und Bewertung Kundensicht) um die fünf Felder ergänzen. Nachweis: Felder, Zweck, Speicherort und Löschung sind genannt.

## 2. Gemeinsame Zeitleiste

- [x] 2.1 `customerTimeline` auf die drei Eintragsarten umstellen, Sortierung mit fester Reihenfolge bei gleichem Zeitpunkt. Nachweis: Tests für die Szenarien „Gemischter Verlauf“, „Nur Einmalkauf“, „Verlängerung nach dem letzten Öffnen“ und „Zeitpunkt unbekannt“.
- [x] 2.2 Zusammenfassen nach design.md D4. Nachweis: Tests für die vier Szenarien der Requirement „Doppelte Einträge zusammenfassen“, zusätzlich zwei Abos nacheinander und zwei Zahlungen nahe an einem Wechsel; keine Transaktion fehlt oder erscheint doppelt.

## 3. Kundendetail

- [x] 3.1 Neue Texte in `lib/l10n/app_de.arb` und allen übrigen gepflegten ARB-Dateien (Blöcke, Zeilen, „Zuletzt geöffnet“, Hinweis bei Fehler, Semantik); nicht mehr genutzte Texte entfernen. Nachweis: Tests unter `test/l10n` laufen, keine fehlenden Schlüssel.
- [x] 3.2 Blöcke „Abo“ und „Nutzung“ mit Platzhalter, Stand und Hinweis bei Fehler nach design.md D5, Datumswerte in Ortszeit (D7). Nachweis: Widget-Tests in `test/features/customer_detail_test.dart` für erstes Öffnen, offline mit und ohne Stand, einzelne fehlende Werte und abweichende Länder; Seite vor der Antwort verlassen löst keinen Fehler aus.
- [x] 3.3 Zeitleiste mit durchgehender Linie zeichnen; Zahlungen mit Ereignistyp, Produkt, Betrag und Sprung zu den Transaktionsdetails, erstattete durchgestrichen; Abschnitt „Transaktionen“ entfernen. Nachweis: Widget-Tests für Antippen, Erstattung, Screenreader-Text und große Schrift ohne Überlauf; Trefferfläche mindestens 44×44.

## 4. Demo-Modus

- [x] 4.1 Nutzungsdaten im Demo-Generator nach design.md D8 und Übernahme in den Demo-Bestand. Nachweis: Tests für Wiederholbarkeit, passende Plattform, Zeitpunkt zwischen erstem Kauf und jetzt, abweichende Länder und Kunden ohne Nutzungsdaten.
- [x] 4.2 Goldens `customer_detail_light.png` und `customer_detail_dark.png` neu erzeugen und visuell prüfen. Nachweis: Golden-Test läuft, beide Bilder zeigen Blöcke und Zeitleiste ohne Überlauf.

## 5. Datenschutzerklärung der Website

- [x] 5.1 Abschnitte 3.1 und 3.3 in allen zwölf Dateien unter `website/src/content/legal/privacy/` um Zeitpunkt, Land, App-Version und Plattform des letzten Öffnens ergänzen. Nachweis: alle zwölf Sprachen geändert, Website-Build läuft.

## 6. Gesamtprüfung

- [x] 6.1 `flutter analyze` ohne Befund und vollständiger Testlauf mit `flutter test -j 16` erfolgreich.
- [x] 6.2 Mit echtem Konto je einen iOS- und einen Android-Kunden öffnen und Nutzungsdaten, beide Länder und Zeitleiste mit der RevenueCat-App vergleichen. Nachweis: Ergebnis ohne Kundendaten in `docs/VERIFICATION.md`. Der Vergleich in der RevenueCat-App braucht den Nutzer.
