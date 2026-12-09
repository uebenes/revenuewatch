# Tasks

## 1. Projekt-Setup und externe Konfiguration

- [ ] 1.1 Flutter-Projekt unter `app/` anlegen (iOS und Android, Org-/Bundle-ID-Platzhalter, min. iOS 15 / Android API 24); prüfen, dass `flutter run` auf Emulator und Simulator ein leeres Gerüst startet
- [x] 1.2 Abhängigkeiten aufnehmen (riverpod, drift/sqlite3_flutter_libs, flutter_secure_storage, dio, google_sign_in ≥ 7, google_mobile_ads, purchases_flutter, in_app_review, workmanager, local_auth, intl, share_plus) und Lints (`flutter_lints`, strikte Analyse) konfigurieren; `flutter analyze` läuft ohne Befunde
- [ ] 1.3 CI-Pipeline (z. B. GitHub Actions) für `flutter analyze`, `flutter test` und Debug-Builds beider Plattformen einrichten; ein Testlauf auf einem Branch ist grün
- [ ] 1.4 Google-Cloud-Projekt mit aktivierter AdMob API, OAuth-Consent-Screen (Scope `admob.readonly`), nativen OAuth-Clients für iOS und Android (SHA-1 von Debug- und Release-Signatur) und Web-Client (`serverClientId`) anlegen; Konfiguration ohne Secrets unter `app/docs/SETUP.md` dokumentieren
- [ ] 1.5 Datenschutzerklärung und Nutzungsbedingungen (mindestens DE/EN) als statische Seite veröffentlichen und die Google-Verifizierung des Consent-Screens beantragen; URLs in `app/docs/SETUP.md` festhalten
- [ ] 1.6 Spike Google-Autorisierung: mit google_sign_in v7 `admob.readonly` autorisieren, `accounts.list` abrufen und stille Erneuerung nach Token-Ablauf auf iOS und Android über mindestens drei Tage nachweisen; Ergebnis und ggf. Wechsel auf den AppAuth-Fallback unter iOS in `design.md` (D5) festhalten
- [ ] 1.7 RevenueWatch-eigenes RevenueCat-Projekt (Produkt `revenuewatch_premium`, Entitlement `premium`) sowie AdMob-App mit Banner-Ad-Units für iOS und Android anlegen; IDs als `--dart-define`-Konfiguration dokumentieren, Test-Ad-Units für Debug

## 2. App-Shell und Gestaltung

- [x] 2.1 Midnight-Glass-Theme (Farben aus `poc/static/dark-glass.css`, Typografie, Glass-Flächen, Statusfarben mit Text/Icon) als `ThemeData` umsetzen; Golden-Test eines Beispielscreens
- [x] 2.2 Fünf-Tab-Navigation (Gesamt, RevenueCat, AdMob, Transaktionen, Einstellungen) mit Bannerslot zwischen Inhalt und Navigation sowie Wiederherstellung von Bereich, Kennzahl und Zeitraum umsetzen; Widget-Test für Start in Gesamt und Wiederherstellung
- [x] 2.3 Zustand „Quelle nicht verbunden“ mit Verbinden-Aktion als wiederverwendbares Widget; Widget-Test, dass keine Nullkurve gerendert wird
- [ ] 2.4 App-Icons aus `logo.svg` (04A) erzeugen: iOS opak ohne Rundung, Android Adaptive Icon mit Vorder-/Hintergrund; Logo im App-Kopf als dekoratives Bild; visuelle Prüfung auf beiden Launchern
- [x] 2.5 Barrierefreiheit: 44-dp-Mindestziele, Textskalierung bis 200 %, „Bewegung reduzieren“, Semantik der Wortmarke; Widget-Tests mit `meetsGuideline` (Tap-Target, Kontrast) und Test bei 360 dp ohne Overflow

## 3. Lokalisierung

- [x] 3.1 `flutter gen-l10n` mit `app_en.arb` als Referenz und ARB-Dateien für de, fr, es, pt_BR, it, nl, pl, tr, ja, ko, zh_Hans einrichten; Build erzeugt alle Locales
- [x] 3.2 Locale-Auflösung (Systemsprache, pt_* → pt_BR, zh_* → zh_Hans bzw. Englisch für zh_Hant, Fallback Englisch) und manuelle Sprachwahl in den Einstellungen; Unit-Tests für die Auflösungsregeln
- [x] 3.3 CI-Skript, das fehlende Schlüssel und abweichende Platzhalter zwischen ARB-Dateien erkennt und den Build fehlschlagen lässt; Test mit absichtlich fehlendem Schlüssel
- [x] 3.4 Formatierer für Währung (expliziter Code), Zahlen, Prozent und Datum je Locale; Unit-Tests für de/en/ja inklusive „1.234,50 €“ und „€1,234.50“
- [x] 3.5 Fachbegriff-Glossar (MRR, eCPM, Match Rate …) und Übersetzungsprozess in `app/docs/LOCALIZATION.md` dokumentieren

## 4. Persistenz, Secrets und Domain-Logik

- [x] 4.1 drift-Datenbank mit den Tabellen aus design.md D3, Schemaversion 1 und Schema-Export für Migrationstests; DAO-Tests mit In-Memory-SQLite
- [x] 4.2 Secret-Store-Wrapper auf flutter_secure_storage (iOS ThisDeviceOnly, Android Backup-Ausschluss) mit `install_marker`-Prüfung zum Löschen verwaister Einträge; Unit-Test mit Fake-Storage für Neuinstallations-Szenario
- [x] 4.3 Domain: Periodenberechnung (UTC, abgeschlossene Monate, laufender Monat bis gestern, 30/90 Tage) aus `poc/moneta/periods.py` portieren; PoC-Testfälle als Dart-Unit-Tests übernehmen
- [x] 4.4 Domain: gewichtete AdMob-Quoten und Aggregation Tag/Woche/Monat (unbekannt bei Division durch 0) aus `poc/moneta/admob.py` portieren; Unit-Tests für eCPM, Match/Show Rate, CTR über Wochen
- [x] 4.5 Domain: Netto-Modell (Validierung 0–100, Formel) aus `poc/moneta/net_model.py` portieren; Unit-Test 119 € → 85 € bei 19 %/15 % und Grenzwerte
- [x] 4.6 Fehlerklassen und sanitisiertes Logging (keine Keys, Header, Bodies); Unit-Test, dass Log-Ausgaben eines 401-Fehlers keinen Key enthalten
- [x] 4.7 „Alle lokalen Daten löschen“ (DB leeren, Secrets löschen, Onboarding zurücksetzen) als Service; Integrationstest gegen In-Memory-DB und Fake-Secret-Store

## 5. Chart-Komponente

- [x] 5.1 CustomPainter-Linienchart mit Lücken-Segmenten, Achsen und Einheiten sowie gestrichelten vorläufigen/unvollständigen Punkten; Golden-Tests mit Lücke und vorläufigem Punkt
- [x] 5.2 Gestapelte Flächenvariante für die Gesamtsicht (zwei Anteile, unvollständige Punkte markiert); Golden-Test
- [x] 5.3 Long-Press (450 ms) mit Markierungslinie, Datum/Wert oberhalb, Drag zum nächsten echten Punkt, Haptik, Aufräumen bei Loslassen/Abbruch/Tabwechsel; Widget-Tests für Long-Press, Drag über Lücke, kurzes Tippen und vertikales Scrollen in `ListView`
- [x] 5.4 Semantics: Zusammenfassung (Kennzahl, Zeitraum, Min, Max, letzter Wert) und Punktnavigation; Widget-Test mit `SemanticsTester`
- [x] 5.5 CSV-Export der angezeigten Kurve (Datum, Kennzahl, Wert, Einheit, Auflösung, Basis; leer bei unbekannt; DEMO-Kennzeichnung) über den System-Teilen-Dialog; Unit-Test des CSV-Inhalts

## 6. Demo-Modus

- [x] 6.1 Repository-Schnittstellen für RevenueCat-Übersicht/Kennzahlen, Transaktionen und AdMob definieren und Riverpod-Override für Demo vs. Echt einrichten; Test, dass im Demo-Modus kein Netzwerk-Client instanziiert wird
- [x] 6.2 Deterministischer Demodaten-Generator (24 Monate, Lücken, vorläufige Tage, Erstattungen, EUR/USD/JPY, alle Ereignistypen) im Speicher; Unit-Test identischer Ausgaben bei gleichem Datum
- [x] 6.3 Dauerhafte DEMO-Kennzeichnung in allen Bereichen und Demo starten/beenden ohne Berührung echter Daten; Widget-Test, dass echte Cache-Daten nach Demo-Ende unverändert sind

## 7. RevenueCat-Verbindung und -Übersicht

- [x] 7.1 RevenueCat-API-Client (dio, Host-/Pfad-/Projekt-Allowlist, keine Redirects, Rate-Limiter 25/min, Retry mit Retry-After, Fehlerklassen); Unit-Tests mit Mock-Adapter für fremden next_page-Host, 429 und 401
- [x] 7.2 Verbinden-Dialog mit Anleitung zum Read-only-Key, Formatprüfung (SDK-Key abweisen), Projektabruf, Projektauswahl, maskierter Anzeige, Berichtswährung, Trennen (Daten behalten/löschen) und Projektwechsel mit Datenverwurf; Widget- und Repository-Tests
- [x] 7.3 Chart-Abruf und Persistenz der acht Kennzahlen (Measure-Zuordnung wie PoC, native Auflösung, unvollständige Punkte/unreife Kohorten ausschließen, Prozent nicht ×100); Unit-Tests mit Fixture-JSON je Kennzahl
- [x] 7.4 Übersichtskacheln (Brutto, Netto, MRR, Abos, aktive Kunden 28 Tage aus `/metrics/overview`) getrennt von der Kurve gecacht; Test, dass ein Kurvenfehler die Kacheln nicht entfernt
- [x] 7.5 Bereich RevenueCat: Kennzahl-, Zeitraum- und Auflösungswahl, Sonderfall Aktive Kunden (28 Tage, nur Tag, vorherige Auflösung wiederherstellen), Kennzahlbeschreibungen, Datenstand; Widget-Tests für die Aktive-Kunden-Regel und den Monatsersten
- [x] 7.6 Optionale Live-Tests (`--dart-define=LIVE_TESTS=true`) für alle Kennzahl-/Auflösungskombinationen bis 24 Monate gegen ein echtes Projekt; Ausführung in `app/docs/TESTING.md` dokumentiert

## 8. RevenueCat-Transaktionen

- [x] 8.1 Normalisierung, Production-Filter, Event-Match nur explizit und Dedupe nach (Store, Transaktions-ID) aus `poc/moneta/transactions.py` portieren; PoC-Testfälle als Dart-Unit-Tests
- [x] 8.2 Aktualisierung der Zahler (bekannte zahlende Kunden, neueste zuerst, ohne Kundenliste) mit DB-Lock inkl. Lease; Unit-Test, dass ein zweiter Sync bei aktivem Lock nicht startet
- [x] 8.3 Vervollständigung (Kundenliste seitenweise, Kandidaten sofort prüfen, inkrementell nach erstem Durchlauf) mit Fortschritt, Checkpoint pro Block, Pause bei Hintergrund und Fortsetzen; Test, der nach simuliertem Abbruch ab Checkpoint fortsetzt und erst bei Abschluss „vollständig geprüft“ setzt
- [x] 8.4 Liste nach UTC-Kauftag mit Tagessummen, Zeilen (Produkt, Originalbetrag, Store-Icon, Land, Ereignis-Badge mit Text, Status), Filtern, Suche und Pagination aus der DB; Summen über alle gefilterten Zeilen, Fremdwährungen separat; DAO- und Widget-Tests
- [x] 8.5 Detailansicht (Kennungen, Zeiten, Originalkomponenten, Netto-Modell separat, Abo-Zustand, Indexstand; keine E-Mail/Attribute, keine Provider-Aktionen) und Abdeckungsanzeige; Widget-Test
- [x] 8.6 Einmalkäufe je Kunde über `/customers/{id}/purchases` (parallel zu den Abos) erfassen, Typ „Einmalkauf“, Betrag aus Event in Kaufwährung oder `revenue_in_usd`, Detailansicht ohne Abo-Felder; Unit-, Sync- und Widget-Tests, Live-Messung des Durchsatzes

## 9. AdMob-Verbindung

- [x] 9.1 Google-Autorisierung gemäß Spike-Ergebnis (1.6): interaktiv beim Verbinden, still danach, Scope-Prüfung, Abbruch ohne Fehlerzustand; Tests mit Fake-Auth-Client für Erfolg, Abbruch und abgewählten Scope
- [x] 9.2 Publisher-Konto abrufen, bestätigen/auswählen, Währung und Zeitzone speichern, „verbunden“ erst nach erstem erfolgreichem Bericht; Tests für kein Konto und 403 beim ersten Bericht
- [x] 9.3 App-Auswahl: AdMob-Apps des Kontos abrufen (Name, Plattform, App-ID), Auswahl beim Verbinden (Standard alle, mindestens eine) und in den Einstellungen änderbar, Hinweis auf neue nicht ausgewählte Apps; Widget- und Repository-Tests
- [x] 9.4 Token-Erneuerung, Widerrufserkennung (`invalid_grant`) mit Stopp der Abrufe, Kontowechsel-Warnung mit Datenverwurf, Trennen mit `disconnect()` inklusive ehrlicher Meldung bei Offline-Widerruf; Unit-Tests der Zustandsmaschine
- [x] 9.5 AdMob-Einstellungsseite (Status, Publisher-ID, ausgewählte Apps, Währung, Zeitzone, letzter Abruf, letzter vollständiger Tag, Neuverbinden, Trennen); Widget-Test

## 10. AdMob-Berichte

- [x] 10.1 AdMob-API-Client für `networkReport:generate` (DATE/APP/PLATFORM, fünf Metriken, currencyCode) mit Streaming-Parser für Header/Row/Footer und Prüfung von Währung und Zeitzone; Unit-Tests mit Fixture-Antworten inklusive abweichender Währung
- [x] 10.2 Upsert in `admob_daily`, erneuter Abruf der letzten 7 Tage, vorläufige Kennzeichnung; Test, dass Wiederholung keine Dubletten erzeugt und Korrekturen übernommen werden
- [x] 10.3 Backfill bis 24 Monate rückwärts in Monatsblöcken mit Cursor, Fortschritt und Fortsetzen; Kennzeichnung nicht verfügbarer Zeiträume; Test für Unterbrechung und junges Konto
- [x] 10.4 Bereich AdMob: neun Kennzahlen, Zeiträume und Auflösungen lokal aus Tageswerten, Kacheln inklusive Plattformaufteilung, Zeitzone und Verzögerungshinweis, Filter auf ausgewählte Apps mit Anzeige „x von y Apps“; Tests, dass Auflösungs- und App-Auswahlwechsel keinen API-Aufruf auslösen
- [x] 10.5 Fehlerbehandlung (429, Netzwerk, leerer Bericht löscht nichts, veraltet-Kennzeichnung); Unit-Tests

## 11. Gesamtsicht

- [x] 11.1 Zusammenführung RevenueCat-Umsatz und AdMob-Einnahmen (nur ausgewählte Apps) nach Kalenderdatum je Auflösung, Summe nur bei beiden Anteilen und gleicher Währung, sonst „unvollständig“; Unit-Tests für fehlenden AdMob-Tag und Währungsabweichung
- [x] 11.2 Bereich Gesamt: gestapelte Kurve, Brutto-/Netto-Umschalter für den Abo-Anteil, Kacheln (Gesamt, Anteile, Werbeanteil %, Vorperiodenveränderung nur bei vollständiger Vorperiode), Hinweise zu gemischter Basis und Zeitzone, Zustand „nur eine Quelle“; Widget-Tests

## 12. Synchronisierung und Hintergrund

- [x] 12.1 Sync-Koordinator mit Stale-while-revalidate (15 min RevenueCat, 60 min AdMob), Laden nur der aktiven Auswahl, Pull-to-Refresh und Stopp bei Autorisierungsfehlern; Unit-Tests für Frische-Grenzen und das Verwerfen veralteter Antworten
- [x] 12.2 Offline-Erkennung und Hinweis „Offline – Stand“, Datenstand-Anzeige je Bereich, Sync-Status je Quelle in den Einstellungen; Widget-Tests im Flugmodus-Szenario (Fake-Connectivity)
- [x] 12.3 Hintergrund-Task mit workmanager (60 min, Netzwerk, Budget iOS ~25 s / Android 4 min, Zahler und Vervollständigung in Etappen, Ein/Aus-Schalter); manueller Testlauf per Debug-Trigger auf iOS und Android, dokumentiert in `app/docs/TESTING.md`

## 13. Onboarding und Einstellungen

- [x] 13.1 Onboarding: Willkommen mit Datenschutzhinweis, Demo oder Verbinden, überspringbare Schritte (mindestens eine Quelle oder Demo), Abschluss in Gesamt mit sichtbarem Ladefortschritt, nur einmalig; Integrationstest beider Pfade
- [x] 13.2 Einstellungsseite: Verbindungen, Berichtswährung, Netto-Modell mit Validierung und sofortiger Wirkung, Sprache, Hintergrund-Sync, App-Sperre (local_auth, Sperre nach > 5 min, verdeckte App-Umschalter-Vorschau), Datenschutz-/Nutzungsbedingungen-Links, Alle Daten löschen; Widget-Tests
- [x] 13.3 Netto-Modell-Kennzeichnung („Modell“, Prozentsätze, kein Steuerrat) in Kachel, Kurve, Gesamtsicht und Details; Test, dass eine Änderung alle Ansichten ohne API-Aufruf aktualisiert

## 14. Premium-Kauf

- [x] 14.1 purchases_flutter mit eigenem öffentlichen SDK-Key, anonymer App-User-ID und Entitlement `premium` einrichten, lokal zuletzt bekannten Status cachen; Unit-Test der Premium-Ermittlung offline
- [ ] 14.2 Kaufseite (lokalisierter Store-Preis, Einmalkauf-Erklärung, Kaufen, Wiederherstellen) mit Behandlung von Abbruch, Ausstehend und Fehlern; Sandbox-Kauf und Wiederherstellung auf iOS und Android manuell geprüft
- [x] 14.3 Sofortiges Entfernen des Banners nach Kauf über CustomerInfo-Listener; Widget-Test mit Fake-Purchases

## 15. Werbung und Einwilligung

- [x] 15.1 UMP-Einwilligung nach dem Onboarding und vor der ersten Werbeanfrage, Datenschutzoptionen-Eintrag in den Einstellungen; Test mit UMP-Debug-Geografie EWR
- [ ] 15.2 ATT unter iOS nach UMP nur für Free-Nutzer, Usage-Description lokalisiert; manuelle Prüfung von Zustimmung und Ablehnung
- [x] 15.3 Lazy-Initialisierung des Ads-SDK nur für Free-Nutzer, adaptiver verankerter Banner im Slot, Höhe 0 ohne geladenes Ad, keine Werbung auf Kaufseite/Onboarding/Dialogen, Test-Ads in Debug, Hinweis „Werbung entfernen“; Widget-Tests für Premium (kein SDK-Init) und Offline (kein Platz)
- [ ] 15.4 Privacy Labels (App Store) und Data Safety (Google Play) entsprechend Ads-SDK, RevenueCat-SDK und lokaler Datenhaltung ausfüllen; Angaben in `app/docs/PRIVACY.md` festhalten

## 16. Bewertungen und Feedback

- [x] 16.1 Bewertungslogik als reine Funktion (7 Tage, 5 Sitzungstage, echter Abruf, kein Demo, kein Sitzungsfehler, 120 Tage Abstand, max. 3 in 365 Tagen) mit Zählerpersistenz; Unit-Tests aller Bedingungen
- [x] 16.2 Auslösung nach positiven Momenten (erfolgreiche Aktualisierung mit neuen Daten, erste vollständig geprüfte Transaktionshistorie, Premium gekauft) über `in_app_review`; „App bewerten“ und „Feedback senden“ (vorbereitete E-Mail ohne Finanzdaten) in den Einstellungen; Widget-Test mit Fake-Review-Client

## 17. Integration und Release-Abnahme

- [ ] 17.1 Integrationstests im Demo-Modus (alle Bereiche, Kennzahlwechsel, Long-Press, Export, Sprache wechseln) auf Android-Emulator und iOS-Simulator grün
- [ ] 17.2 Live-Abnahme RevenueCat: eigenes Projekt verbinden, Kennzahlen gegen das RevenueCat-Dashboard für gleiche Zeiträume abgleichen, Aktualisierung der Zahler und Vervollständigung der Transaktionshistorie prüfen; Ergebnis in `app/docs/VERIFICATION.md`
- [ ] 17.3 Live-Abnahme AdMob: eigenes Konto per OAuth verbinden, einen bekannten Zeitraum/App gegen die AdMob-Oberfläche bei gleicher Währung und Zeitzone abgleichen, stille Erneuerung nach Tagen, Widerruf und Neuverbinden, keine Dubletten nach wiederholtem Sync; Ergebnis in `app/docs/VERIFICATION.md`
- [ ] 17.4 Sicherheitsprüfung: Logs, Exporte, Crash-Ausgaben und Feedback-Mail enthalten keine Keys/Tokens; Backup-Wiederherstellung enthält keine Secrets; Ergebnis in `app/docs/VERIFICATION.md`
- [ ] 17.5 Muttersprachliche Prüfung aller 12 Sprachen und Screenshot-Durchlauf (Demo-Modus) für die Store-Einträge; Abweichungen behoben
- [ ] 17.6 Release-Vorbereitung: Google-OAuth-Verifizierung abgeschlossen und Consent-Screen im Produktionsstatus, Review-Notiz mit Hinweis auf „Demo ansehen“, Store-Einträge in 12 Sprachen, Upload in TestFlight und Play Internal Testing erfolgreich
