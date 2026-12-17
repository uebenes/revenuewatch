# Tasks

## 1. Live-Prüfung RevenueCat Charts API

- [x] 1.1 Live-Test gegen ein echtes Projekt: `charts/revenue` mit `realtime=true` für heute und gestern abrufen und dokumentieren, ob heute einen (unvollständigen) Punkt liefert und ob gestern als unvollständig markiert ist; Ergebnis in `app/docs/VERIFICATION.md` (Abschnitt redesign-v2) festhalten
- [x] 1.2 Live-Test `GET /charts/{revenue,mrr,customers_new}/options` und `filters` für Store, Land und Produkt am Umsatz; IDs, Format und nicht unterstützte Kombinationen in `VERIFICATION.md` dokumentieren und als Fixture unter `app/test/fixtures/` ablegen
- [x] 1.3 Falls 1.1/1.2 von design.md (Entscheidungen 5 und 6) abweichen: design.md anpassen, bevor Gruppe 4 beginnt

## 2. Theme und Bausteine

- [x] 2.1 `core/theme.dart` auf helles und dunkles `ThemeData` mit `RwColors`-Extension umstellen (Werte aus den CSS-Variablen von `app-mockup-v2.html`), Chart-Painter lesen Farben aus dem Theme statt aus `Palette`; Unit-Test prüft WCAG-AA-Kontrast der Textfarben auf Fläche und Glas in beiden Modi
- [x] 2.2 Einstellung Erscheinungsbild (System/Hell/Dunkel, Standard System) in `SettingsStore` und `MaterialApp.themeMode`; Widget-Test: Systemwechsel und feste Wahl nach Neustart
- [x] 2.3 Bausteine in `features/common/`: `LargeTitleHeader`, `SegmentTabs`, `GlassCard` (mit opakem Rückfall bei reduzierter Bewegung), `DeltaText`, `SplitBar`, `PeriodCard`, `KpiCard`, `FilterChipRow`, `InfoSheet`; Widget-Tests für Delta-Regeln (Pfeil + Text, < 0,5 % unverändert, Nenner 0 → „–“) und Goldens hell/dunkel
- [x] 2.4 Material-Symbols-Icons einbinden und Ereignisfarben (grün, blau, türkis, pink, rot, grau) samt Symbolen festlegen; Golden der Ereignis-Pills
- [x] 2.5 Screens außerhalb des Mockups (Onboarding, Verbindungsseiten, Premium, App-Sperre, Dialoge, Werbebanner, `data_stand`, `logo`) auf Theme-Farben und Bausteine umstellen, Abläufe unverändert (design.md Entscheidung 13); Prüfung: `grep` findet außerhalb von `core/theme.dart` keine `Palette.`/`Color(0x`-Verwendung, bestehende Tests dieser Screens grün, Goldens hell/dunkel für Onboarding und Premium

## 3. Navigation, Zeiträume und gespeicherte Auswahl

- [x] 3.1 `PeriodId` um `days7` erweitern, `months3`/`months6` entfernen; `periods.dart`-Tests für alle Zeiträume inkl. Monatserster
- [x] 3.2 Reine Funktion für Zeitraumkarten (Heute, Gestern, 7 Tage, Dieser Monat, Letzter Monat, Dieses Jahr) mit Vergleichszeiträumen; Unit-Tests für Monatsende, 29. Februar, 1. Januar, Monatserster
- [x] 3.3 `AppArea` auf vier Bereiche, `RcView`/`AdView`, neue Auswahlstrukturen (`rcDetail`, `adAnalysis`) und Migration alter Werte; Unit-Tests für `combined`, `transactions`, `months3`, `months6` und unbekannte Werte
- [x] 3.4 Shell mit vier Tabs, schwebender Navigation, Banner darüber und verschachteltem Navigator je Tab; Widget-Tests: Tabwechsel, Unteransicht wiederhergestellt, Zurück aus Detailseite erhält Scrollposition, Banner bleibt sichtbar
- [x] 3.5 Onboarding-Abschluss öffnet Übersicht; bestehenden Onboarding-Test anpassen
- [x] 3.6 Zustände im neuen Layout gemäß design.md Entscheidung 11: Meta-Zeile als Statusträger (frisch/veraltet/Fehler mit Wiederholen/offline, je Quelle in der Übersicht), Backfill-Fortschrittskarte, „nicht verbunden“-Karte; Widget-Tests für jeden Zustand
- [x] 3.7 Kopf-Aktionen gemäß design.md Entscheidung 12 („tune“ öffnet Verbindungsseite der Quelle, Teilen-Button, DEMO-Badge); Widget-Test der Navigation zur AdMob-App-Auswahl
- [x] 3.8 Navigation als kompakte, halbtransparente Pille mit Dock über dem Inhalt (design.md Entscheidung 1): Inhalt scrollt unter der Navigation, unterer Listenabstand aus der Dock-Höhe; Widget-Tests: Dock-Höhe als Abstand, Pille mittig und schmal, letzter Eintrag oberhalb des Docks

## 4. Daten: RevenueCat-Erweiterungen

- [x] 4.1 drift-Migration: Spalte `filterKey` in `RcChartPoints`/`RcChartFetches` (Default `''`) und Tabelle `rc_today`; Migrationstest gegen eine Datenbank des bisherigen Schemas ohne Datenverlust
- [x] 4.2 `rc_client.dart`: Parameter `realtime` und `filters`, Methode `options(chart)`; Client-Tests mit den Fixtures aus 1.2
- [x] 4.3 Repository: Heute-Wert (`rc_today`) laden, unvollständigen heutigen Punkt nie in `RcChartPoints` schreiben; Rückfall aus Transaktions-Index mit Zählung fremder Währungen; Repository-Tests für beide Wege
- [x] 4.4 Heute-Delta aus dem Transaktions-Index (bis gleiche UTC-Uhrzeit, nur `paid` mit `amountReport`, nur bei vollständig geprüftem Index ≤ 15 Min); Unit-Tests inkl. Index unvollständig und Nenner 0
- [x] 4.5 Gefilterte Reihen mit `filterKey` cachen, Options je Projekt/Kennzahl 24 h cachen, nicht unterstützte Filter je Kennzahl ausblenden; Tests für Cache-Trennung gefiltert/ungefiltert
- [x] 4.6 Zahler-Aktualisierung beim Öffnen von Übersicht und RC-Übersicht (> 15 Min, über bestehenden Mutex); Test, dass kein zweiter Sync parallel startet
- [x] 4.7 Ladeumfang je Ansicht gemäß data-sync (Übersicht, Kennzahlkarten, Detailseite); Test, dass die Übersicht keine Churn-/ARPU-Reihen abruft und die Kennzahlkarten mit leerem Cache unter 25 Anfragen/Minute bleiben

## 5. Demo-Modus

- [x] 5.1 `demo_generator.dart`: mit der Uhrzeit wachsender Heute-Wert, passende Transaktionszeitpunkte für das Delta, deterministische gefilterte RC-Reihen je Store/Land/Produkt und Options-Liste; Tests für Determinismus und Summe der Filteranteile = ungefiltert
- [x] 5.2 Demo-Repositories liefern Heute, Filter und Options; Abgleich einzelner Werte gegen `app-mockup-v2.html` für einen festen Stichtag als Test

## 6. Übersicht

- [x] 6.1 Screen Übersicht: Heute-Karte mit Split, Stand-Uhrzeit, „vorläufig“, RC-Delta in %, Info-Symbol mit Sheet (gemischte Basis, Zeitzonen); Widget-Tests für beide Quellen, nur eine Quelle, AdMob-Zeitzone ≠ UTC
- [x] 6.2 Zeitraumkarten mit Split-Balken, Delta bzw. „Vergleich nicht verfügbar“/„unvollständig“; Widget-Tests für zu kurze AdMob-Historie und Lücke in 7 Tagen
- [x] 6.3 30-Tage-Verlauf als gestapelte Balken mit Long-Press-Ablesen (Gesamt + beide Anteile, „unvollständig“ bei fehlender Quelle), Haptik und Semantik; Gesten-Logik aus `revenue_chart.dart` gemeinsam nutzen; Widget-Tests für Ablesen und Scrollen
- [x] 6.4 CSV-Export der Übersicht über Teilen-Button (Zeilen RevenueCat/AdMob/Gesamt, DEMO-Kennzeichnung); Test der CSV-Inhalte
- [x] 6.5 Alten `combined_screen.dart` und nicht mehr genutzte Logik in `domain/combined.dart` entfernen (Regeln „nur vergleichbare Perioden summieren“ und Währungsprüfung bleiben für Karten und Balken erhalten, samt Tests); `flutter analyze` ohne Befunde

## 7. RevenueCat

- [x] 7.1 RC-Übersicht mit sieben Kennzahlkarten (Wert, Bezugsfenster, Sparkline, Delta gemäß Spec) mit unabhängigem Lade-/Fehlerzustand; Widget-Tests für Bezugsfenster, Deltas und Ausfall einer Karte
- [x] 7.2 Sparkline-Painter ohne Gesten mit Lücken; Golden hell/dunkel
- [x] 7.3 Detailseite: Kopfwert und Statistik nach Kennzahlart, Kurve mit Vorperiode (Painter-Erweiterung, Ablesen nennt Vorperiode), Zeitraum-Chips, Auflösung (Monat bei 7/30 Tagen gesperrt), Vorperioden-Schalter, Info-Symbol mit Kennzahlbeschreibung; Widget-Tests für MRR, Churn, Umsatz, Aktive Kunden (28-Tage-Fenster)
- [x] 7.4 Basis Brutto/Netto auf der Seite Umsatz, Netto-Kennzeichnung mit Prozentsätzen; Test, dass eine Änderung des Netto-Modells sofort wirkt und Übersicht/Karten brutto bleiben
- [x] 7.5 Filter Store/Land/Produkt als Chips mit Werten aus Options, ausgeblendet bei nicht unterstützter Kennzahl, zurückgesetzt beim Verlassen; Widget-Tests
- [x] 7.6 CSV-Export der Detailseite mit Filtern und Netto-Basis in der Berechnungsbasis; Test der CSV-Inhalte
- [x] 7.7 Unteransicht Transaktionen: Abdeckungskarte (design.md Entscheidung 11), Filterzeile (Suche, Zeitraum, Status, Typ, Store, Land, Produkt), Tagesköpfe mit Anzahl und Summe, Zeile mit relativer Zeit, Flagge, Store-Symbol, Ereignis-Pill, durchgestrichener Erstattung und Screenreader-Texten; bestehende Transaktionstests anpassen und für Status/Produkt/relative Zeit ergänzen
- [x] 7.8 Transaktionsdetail im neuen Stil (Inhalt unverändert, exakter Zeitpunkt); bestehenden Detailtest grün halten
- [x] 7.9 Alten `revenuecat_screen.dart`-Aufbau (Kennzahl-Chips + Kacheln) entfernen; `flutter analyze` ohne Befunde

## 8. AdMob

- [x] 8.1 AdMob-Übersicht: Heute (vorläufig, Kontozeit) und Zeitraumkarten, Anzahl einbezogener Apps; Widget-Tests
- [x] 8.2 Detail-Sheet je Karte mit allen Kennzahlen inkl. CPC (0 Klicks → unbekannt) und App-Aufteilung; Unit-Test CPC, Widget-Test Sheet
- [x] 8.3 Analyse: Kennzahl-Chips (ohne Android/iOS-Einnahmen), Kopfwert mit Delta (nicht bei Quoten), Kurve mit Vorperiode und vorläufigen Punkten, Zeitraum, Auflösung, Filter App (nur ausgewählte Apps) und Plattform, Liste „Nach App“; Tests: gewichtete Quoten im Kopf, Filter ohne Abruf, Anteile = 100 %
- [x] 8.4 CSV-Export der Analyse mit Filterangabe; alten Aufbau von `admob_screen.dart` entfernen; `flutter analyze` ohne Befunde

## 9. Einstellungen und Texte

- [x] 9.1 Einstellungen gruppiert (Datenquellen inkl. Demo-Schalter, Darstellung mit Erscheinungsbild/Währung/Netto-Modell/Sprache, Sicherheit, Über inkl. Datenschutz und Nutzungsbedingungen, Daten löschen) ohne Erklärtexte in der Liste; von Specs verlangte Hinweise (Netto-Disclaimer, Lösch-Bestätigung, Hinweise der Verbindungsseiten) bleiben in den jeweiligen Dialogen bzw. Unterseiten; Funktionen unverändert; bestehende Settings-Tests grün
- [x] 9.2 Alle neuen Texte in `app_en.arb` und den übrigen elf Sprachen, veraltete Schlüssel entfernen; l10n-Vollständigkeitsprüfung grün
- [x] 9.3 Layoutprüfung bei 360 dp Breite und größter Systemschrift in Deutsch und Niederländisch (Tabs, Karten, Chips); Widget-Tests ohne Overflow

## 10. Integration und Abnahme

- [x] 10.1 Integrationstest `demo_flow_test.dart` auf die neue Navigation umstellen (Übersicht → RC-Karte → Detail mit Filter → Transaktionen → AdMob-Sheet → Analyse); Hinweis: der Lauf deinstalliert die App im Emulator
- [x] 10.2 Gesamtlauf `flutter analyze` und `flutter test` grün
- [ ] 10.3 Manueller Abgleich mit `app-mockup-v2.html` im Demo-Modus, hell und dunkel, auf Android und iOS; Abweichungen in `VERIFICATION.md` festhalten
- [ ] 10.4 Performance-Check der Glasflächen auf einem schwachen Android-Gerät (flüssiges Scrollen der Übersicht); Ergebnis in `VERIFICATION.md`
- [ ] 10.5 Live-Abnahme mit echten Quellen: Heute-Wert und -Delta, Zeitraumkarten gegen RevenueCat- und AdMob-Dashboard, ein RC-Filter; Ergebnis in `VERIFICATION.md`

## Workflow follow-up

- Danach `app-store-release` fortsetzen (Screenshots und Abnahme auf Basis des neuen UI).
- Change nach Review archivieren und die Specs synchronisieren.
