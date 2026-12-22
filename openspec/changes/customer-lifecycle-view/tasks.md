# Tasks

Voraussetzung: `audience-based-payer-sync` ist umgesetzt (vollständige Zahlerliste, Änderungserkennung, Schema-Version 3).

## 1. Spike: Lebenszyklus-Daten live prüfen

- [x] 1.1 Live-Probe `app/test/live/customer_lifecycle_probe_test.dart` anlegen (nur lesend, Kunden-IDs gekürzt, keine Attribute oder E-Mails ausgeben): für eine Stichprobe von Zahlern Abo-Objekte und Events abrufen und Typnamen, Zeitfelder, `cancel_reason`/`expiration_reason`, das älteste vorhandene Event und die Abfolge bei Produktwechsel und Wiederaufnahme ausgeben. Verifikation: `./do test --live test/live/customer_lifecycle_probe_test.dart` läuft durch, und die Ergebnisse stehen in design.md unter „Vorab zu prüfen“.
- [ ] 1.2 Dashboard-Link für einen Kunden ermitteln und in einem echten Browser prüfen (vermutet `https://app.revenuecat.com/customers/{project_id}/{app_user_id}`). Verifikation: Format steht in design.md (D5) und öffnet die richtige Kundenseite.
- [ ] 1.3 Ergebnisse einarbeiten: D1/D3 und die Delta-Spec `revenuecat-customers` anpassen, falls Event-Typen, Gründe oder Zeitfelder abweichen. Verifikation: `openspec validate customer-lifecycle-view --strict` ist erfolgreich, und design.md hat keine offenen Prüfpunkte mehr.

## 2. Ableitung der Zustände (Domäne)

- [x] 2.1 `lib/domain/customers.dart` mit den Datentypen (Abo, Lebenszyklus-Ereignis, abgeleiteter Kunde) und der reinen Funktion `deriveCustomer` anlegen: Zustand je Abo (erste passende Regel), Merkmal Testphase, Zustand je Kunde, Kündigung und Ablaufgrund, aktive Zeit mit Zusammenlegen von Zeiträumen. Verifikation: `test/domain/customers_test.dart` deckt jedes Szenario der Requirements „Zustand eines Abos“, „Zustand eines Kunden“, „Kündigung und Ablaufgrund“ und „Aktive Zeit“ ab und ist grün.
- [x] 2.2 Parser für Abo-Objekte und Lebenszyklus-Events schreiben, der nur die in D1 genannten Felder übernimmt und Sandbox- sowie Family-Sharing-Abos verwirft. Verifikation: Unit-Test mit Fixtures unter `test/fixtures/` (inklusive Subscriber-Attributen und unbekanntem Status) zeigt, dass keine weiteren Felder im Ergebnis stehen und unbekannte Werte nicht zu Fehlern führen.

## 3. Datenbank

- [x] 3.1 Tabellen `RcCustomers`, `RcSubscriptions` und `RcLifecycleEvents` mit Indizes (Zustand, Produkt, Store, Periodenende, `customer_ref`) anlegen, Schema-Version erhöhen und die Migration schreiben, die den Prüfzeitpunkt aller bekannten Zahler zurücksetzt (D2); `build_runner` ausführen. Verifikation: Migrationstest in `test/data/migration_test.dart` (alte Version → neue Version, Index bleibt erhalten, Zahler sind zur Prüfung fällig) ist grün.
- [x] 3.2 DAO für den Kundenbestand: Kunde vollständig ersetzen, Seite der Liste mit Filtern, Suche und Sortierung, Zählung je Zustand, Abos in den nächsten 7 Tagen endend, Auswertungen (Gründe je Zeitraum, Verteilung der aktiven Zeit), Kunde mit Abos, Events und Transaktionen über `customer_ref`, Umsatz nach der Regel „Währungen nicht umrechnen“. Verifikation: `test/data/customers_dao_test.dart` mit In-Memory-DB ist grün, inklusive des Szenarios „Kunde mit USD-Kauf ohne EUR-Betrag“ und dass erstattete Transaktionen nicht zählen.
- [x] 3.3 Kundenbestand in die bestehenden Löschpfade einbinden (Trennen mit „Daten löschen“, Projektwechsel, „Alle lokalen Daten löschen“; „Daten behalten“ behält ihn). Verifikation: Tests in `test/data/database_test.dart` bzw. `test/features/connectors_test.dart` für das Szenario „Projektwechsel“ und die beiden Trennen-Varianten sind grün.

## 4. Sync

- [x] 4.1 In `TxSync._customer`/`_checkBatch` Abos und Lebenszyklus-Events des Kunden parsen, `deriveCustomer` aufrufen und den Kundeneintrag in derselben Datenbanktransaktion wie die Indexzeilen vollständig ersetzen; Kunden ohne Production-Abos und ohne Käufe entfernen. Verifikation: Tests in `test/sources/tx_sync_test.dart` für „Abo nach Prüfung entfernt“ und „Sandbox-Abo“ sind grün, und Index und Kundenbestand haben nach einem abgebrochenen Batch denselben Stand.
- [x] 4.2 Fortschritt des Nachladens bereitstellen (geprüfte von bekannten Zahlern ohne Kundeneintrag). Verifikation: Test zeigt für 1.000 Zahler ohne Bestand den Fortschritt 0 von 1.000 und nach einem Teil-Lauf den passenden Zwischenstand.

## 5. Oberfläche

- [x] 5.1 Button „Kunden“ als erstes Element der RevenueCat-Übersicht (`revenuecat_screen.dart`), öffnet die Kunden-Seite per `Navigator.push` wie `RcDetailPage`; Trefferfläche mindestens 44×44, Quellfarbe Violett mit Text. Verifikation: Widget-Test in `test/features/revenuecat_screen_test.dart` für „Kunden öffnen“ und „Umschalter unverändert“ ist grün.
- [x] 5.2 Kunden-Seite unter `lib/features/customers/` (Kopf mit Stand bzw. Ladefortschritt, Kacheln, Filterzeile, paginierte Liste, Pull-to-Refresh über den bestehenden `tx_sync_controller`, lokale Neueinordnung abgelaufener Kunden beim Öffnen); Filter wie die übrigen Ansichtseinstellungen in den Einstellungen speichern. Verifikation: `test/features/customers_screen_test.dart` deckt „Kachel antippen“, „Bald endende Abos“, „Suche nach Kennung“, „Erster Start nach dem Update“, „Ablaufdatum überschritten“ und „Pull-to-Refresh“ ab und ist grün.
- [x] 5.3 Auswertungen auf der Kunden-Seite (Kündigungsgründe für 30 Tage, 90 Tage, 12 Monate; Verteilung der aktiven Zeit), Tipp filtert die Liste; Farben zusätzlich mit Text erkennbar. Verifikation: Widget-Test für das Szenario „Kündigungsgründe“ ist grün.
- [x] 5.4 Kundendetail (`CustomerDetailPage`): Kennung kopierbar, Zustand, aktive Zeit, Umsatz, Verlängerungen, Zeitleiste, Transaktionen mit Sprung zu den Transaktionsdetails, Aktion „In RevenueCat öffnen“ über `url_launcher` (im Demo-Modus deaktiviert). Verifikation: `test/features/customer_detail_test.dart` deckt „Kunde mit Produktwechsel“, „Dashboard öffnen“ (mit gemocktem Launcher) und „Zurück aus dem Kundendetail“ ab und ist grün.
- [x] 5.5 Eintrag „Kunde“ in `transaction_detail_page.dart`, nur wenn der Kunde im Bestand ist. Verifikation: Widget-Test für „Vom Kauf zum Kunden“ ist grün.
- [x] 5.6 Barrierefreiheit und Layout: Screenreader-Texte für Zustände, Kacheln und Zeitleiste; kein Überlauf bei 360 logischen Pixeln und größter Schrift. Verifikation: Fälle für Kunden-Seite und Kundendetail in `test/features/layout_360_test.dart` sind grün, und neue Goldens in `test/features/screens_golden_test.dart` sind erzeugt und geprüft.
- [x] 5.7 Texte der neuen Bildschirme in allen 14 Sprachdateien `app/lib/l10n/app_*.arb` anlegen und Lokalisierung neu generieren. Verifikation: `test/tool/check_arb_test.dart` und `test/l10n` sind grün.

## 6. Demo-Modus

- [x] 6.1 Demo-Generator (`lib/sources/demo/demo_generator.dart`) und `DemoTransactionsRepository` um etwa 300 deterministische Kunden mit allen Zuständen ergänzen, passend zu den Demo-Transaktionen (gleiche `customerRef`). Verifikation: `test/sources/demo_generator_test.dart` prüft, dass jeder Zustand vorkommt, die Daten am selben Tag identisch sind und jede Demo-Transaktion einem Demo-Kunden zugeordnet ist; Widget-Test für „Kundensicht im Demo-Modus“ ist grün.

## 7. Datenschutz und Dokumentation

- [x] 7.1 `app/docs/PRIVACY.md` (Zeile „Lokaler Cache“: Kundenbestand mit `app_user_id`) und die Datenschutzerklärung der Website `website/src/content/legal/privacy/{de,en,nl}.md` (Abschnitte RevenueCat-Verbindung und lokale Speicherung) ergänzen. Verifikation: Alle vier Dateien nennen den lokalen Kundenbestand mit Kunden-ID, dass er das Gerät nicht verlässt und wie er gelöscht wird; der Website-Build `./do web build` ist erfolgreich.
- [x] 7.2 Store-Angaben prüfen (App Privacy bei Apple, Data Safety bei Google) und das Ergebnis in `app/docs/PRIVACY.md` festhalten. Verifikation: PRIVACY.md enthält die Bewertung, ob sich die Angaben ändern, mit Begründung.

## 8. Integration

- [x] 8.1 Gesamtprüfung: `./do test` und `flutter analyze` ohne Fehler; manuell mit einem echten Projekt auf einem Gerät die Kunden-Seite öffnen, Nachladen nach dem Update abwarten, Kacheln, Liste, Auswertungen, Kundendetail und Dashboard-Link prüfen und einige Kunden mit dem RevenueCat-Dashboard abgleichen. Verifikation: Tests grün, Analyse sauber, Zustände der geprüften Kunden stimmen mit dem Dashboard überein.

## Workflow follow-up

- Nach der Umsetzung Delta-Specs synchronisieren und den Change archivieren (nach `audience-based-payer-sync`).
