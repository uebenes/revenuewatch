# Design

## Context

Motivation und Umfang: siehe `proposal.md`; Verhalten: siehe die Deltas unter `specs/`. Visuelle Referenz ist `openspec/design/app-mockup-v2.html` (gerendert mit dem Demo-Generator, Hell/Dunkel umschaltbar).

Ausgangslage im Code (`app/lib`):

- `app/settings.dart` speichert `AppArea { combined, revenueCat, adMob, transactions, settings }` und je Bereich eine `AreaSelection` (Kennzahl, Zeitraum, Auflösung). `domain/periods.dart` kennt `PeriodId` mit `months3`/`months6`, aber kein `days7`.
- `core/theme.dart` enthält die Midnight-Glass-Palette als Konstanten; `app/app.dart` setzt fest `ThemeMode.dark`.
- `features/charts/revenue_chart.dart` ist ein eigener `CustomPainter` mit Long-Press-Ablesen, Haptik und Semantik. Diese Basis bleibt.
- RevenueCat-Reihen werden in `RcChartPoints`/`RcChartFetches` (drift) nach Projekt, Kennzahl, Auflösung, Währung und Datum gecacht, ohne Filterdimension. Der Client (`sources/revenuecat/rc_client.dart`) setzt `realtime` nicht und kennt weder `filters` noch den Options-Endpunkt.
- Transaktionen liegen im Index `RcTransactions` mit `purchasedAt` (UTC), `amountReport` und `status`. Das reicht für das Heute-Delta „bis zur gleichen Uhrzeit“.

## Goals / Non-Goals

**Goals:**
- Das Mockup v2 in Hell und Dunkel umsetzen, mit vier Tabs und Unteransichten.
- Zeitraumkarten und Heute aus vorhandenen Caches rechnen, mit möglichst wenigen zusätzlichen Anbieterabrufen.
- Bestehende Fachregeln (Bestände nicht summieren, gewichtete Quoten, Lücken statt 0, keine Währungsumrechnung) unverändert durchziehen.

**Non-Goals:**
- Kein neues Diagramm-Paket; der eigene Painter wird erweitert.
- Keine neuen AdMob-Abrufe (Stundenwerte o. Ä.); AdMob-Heute bleibt der vorläufige Tageswert.
- Keine Änderung an Verbindung, Premium, Werbung, App-Sperre, Lokalisierungssprachen.
- Gestaltung der Einstellungen ändert nur Layout und Gruppierung, keine Funktionen.

## Decisions

### 1. Navigation: vier Tabs, Unteransichten als Zustand des Bereichs
`AppArea` wird zu `{ overview, revenueCat, adMob, settings }`; Unteransichten sind eigene Enums (`RcView { overview, transactions }`, `AdView { overview, analysis }`) und werden mit gespeichert. Detailseiten werden per `Navigator` innerhalb des Tab-Bereichs gepusht (verschachtelter Navigator je Tab), damit Tab-Leiste und Banner sichtbar bleiben und „Zurück“ die Scrollposition erhält.
*Alternative:* Detailseite als Vollbild-Route über der Shell. Verworfen, weil die Navigation dann verschwindet und der Banner gemäß in-app-advertising neu positioniert werden müsste.

Banner und Navigation bilden ein Dock, das per `Stack` über dem Inhalt liegt. Der Inhalt reicht bis zum unteren Rand und scrollt unter der halbtransparenten, weichgezeichneten Navigationspille weiter. Die Shell misst die Höhe des Docks und gibt sie als unteres `MediaQuery.padding` an die Tabs weiter; scrollende Seiten setzen ihren unteren Abstand über `dockListPadding` daraus, statt eines festen Werts. Die Pille ist nur so breit wie die vier Ziele (breiteste Beschriftung plus Luft, mindestens 72 dp je Ziel) und steht mittig; neben ihr gehen Taps an den Inhalt durch. Der Banner (320×50, deckend) hat keine eigenen Bedienelemente. Die Premium-Kaufseite öffnet über den Root-Navigator, damit sie Dock und Banner verdeckt.
*Alternative:* Navigation randvoll und Inhalt oberhalb davon abschneiden (bisher). Verworfen, weil die Glasfläche dann nichts zeigt und die Leiste unnötig breit wirkt.

### 2. Persistenz und Migration der Auswahl
Neue Struktur in `SettingsStore`: `area`, `rcView`, `adView`, `rcDetail { period, resolution, basis, compare }` (gemeinsam für alle RC-Detailseiten), `adAnalysis { metric, period, resolution, appId?, platform?, compare }`, `themeMode`. Beim Laden werden alte Werte abgebildet: `combined → overview`, `transactions → revenueCat + RcView.transactions`, `months3/months6 → days30` (Standard). Nicht abbildbare Werte fallen still auf den Standard (Spec „Alte Auswahl nach dem Update“). RC-Filter werden bewusst nicht gespeichert.

### 3. Zeiträume
`PeriodId` erhält `days7`; `months3`/`months6` entfallen. Für das Lesen gespeicherter Werte bleibt eine tolerante Abbildung. Die Zeitraumkarten (Gestern, 7 Tage, Monat, Letzter Monat, Jahr) bekommen eine eigene reine Funktion `comparisonCards(today, tz)`. Sie liefert je Karte `range` und `compareRange` und ist ohne UI testbar, inklusive Monatsende und 29. Februar.

### 4. Datenbasis der Zeitraumkarten
- **RevenueCat:** eine Tagesreihe `gross` in Tagesauflösung vom 1. Januar des Vorjahres bis gestern (max. ca. 24 Monate). Sie ist ein einziger Charts-Abruf und deckt alle Karten samt Vergleich und den 30-Tage-Verlauf ab. Summen werden lokal gebildet. Sie nutzt den bestehenden Cache `RcChartPoints`.
- **AdMob:** vorhandene lokale Tageswerte (`admob_sync`), gefiltert auf ausgewählte Apps, Tage in Reporting-Zeitzone.
- **Vollständigkeit:** Eine Karte prüft je Quelle, ob jeder Tag in `range` und `compareRange` einen Wert hat (RC: Punkt vorhanden und nicht unvollständig; AdMob: Tag abgedeckt). Fehlt etwas, gibt es kein Delta (period-comparison).

### 5. Heute
- **RC-Wert:** Abruf `charts/revenue` mit `realtime=true`, Zeitraum = heute (`start_date = end_date = heute`), Tagesauflösung. Laut Live-Prüfung (`app/docs/VERIFICATION.md`, 1.1) liefert die API genau einen Punkt mit `incomplete: true`; gestern ist nicht als unvollständig markiert. `realtime=true` ist zwar Standard der API, der Client setzt es aber für alle Charts ausdrücklich, weil `realtime=false` ein anderes Antwortformat (Arrays ohne `incomplete`) liefert. Der zurückgegebene, als unvollständig markierte Punkt landet **nicht** in `RcChartPoints`, sondern in einem kleinen Eintrag `rc_today(project, currency, date, value, fetchedAt)`. So bleibt die Regel „unvollständige Punkte ausschließen“ für alle Kurven automatisch erfüllt.
- **Rückfall:** Liefert die API keinen Punkt für heute, summiert die App die bezahlten Transaktionen des UTC-Tages mit `amountReport` und zählt die übrigen als „+ n Käufe in anderer Währung“.
- **Delta:** `sum(amountReport | status=paid, purchasedAt ∈ [heute 00:00, jetzt])` gegen dieselbe Abfrage für `heute−7`, beide in UTC. Es wird nur angezeigt, wenn der Index vollständig geprüft und höchstens 15 Minuten alt ist. Der Nenner 0 ergibt „–“.
- **Frische:** Die Heute-Werte folgen der 15-Minuten-Grenze für RevenueCat bzw. 60 Minuten für AdMob (data-sync). Beim Öffnen von Übersicht oder RC-Übersicht stößt die App zusätzlich die Zahler-Aktualisierung an, die über den bestehenden Mutex des Transaktions-Syncs läuft.
*Alternative:* Heute nur aus dem Index. Verworfen, weil die Basis vom Rest abweichen würde und Fremdwährungen fehlten (Entscheidung im Explore-Gespräch).

### 6. RevenueCat-Filter
- Der Client erhält `options(chart)` (`GET /charts/{name}/options`) und einen Parameter `filters` (JSON-Array `[{name, values}]`). Die angebotenen Filter je Kennzahl und deren Werte kommen aus `options` und werden je Projekt und Kennzahl 24 Stunden gecacht.
- Die Filter-ID derselben Dimension hängt von der Chart ab (Live-Prüfung 1.2): Land ist bei `revenue`, `customers_new` und `customers_active` `country`, bei `mrr`, `actives`, `churn` und `ltv_per_customer` `first_country`; Store (`store`) und Produkt (`product_id`) fehlen bei `customers_new` und `customers_active`. Die App bildet deshalb jede Dimension auf die erste in den Options der Chart vorhandene ID ab (Store: `store`; Land: `country`, sonst `first_country`; Produkt: `product_id`). Fehlt sie, ist der Filter für diese Kennzahl nicht unterstützt und wird ausgeblendet. Angezeigt wird `display_name`, gesendet die `id`. Nicht unterstützte Filter beantwortet die API mit HTTP 400, deshalb sendet die App nur IDs aus den Options.
- Cache-Schlüssel: `RcChartPoints`/`RcChartFetches` bekommen eine Spalte `filterKey` (kanonisch sortiertes JSON, `''` = ungefiltert). Das ist eine drift-Schema-Migration mit Default `''`, ohne Datenverlust (local-cache).
- Die Vorperiode ist ein zweiter Abruf mit demselben Filter. Die Charts-Anfragen laufen über den bestehenden 25/min-Limiter.

### 7. Kennzahlkarten und Rate-Limit
Die Karten brauchen bis zu sieben Reihen: gross 56 Tage (für das Delta), mrr und subscriptions 90 Tage, newCustomers 56 Tage, actives 28 Tage, churn und arpu 12 Monate. Die Reihen gross, mrr, subscriptions und newCustomers werden aus einem gemeinsamen Tagesfenster gelesen, das die Übersicht ohnehin lädt (Entscheidung 4) bzw. das 90 Tage abdeckt. Bei leerem Cache entstehen höchstens ca. 7 Anfragen, deutlich unter 25/min. Jede Karte hat einen eigenen Lade- und Fehlerzustand.

### 8. Diagramme
- **Linienkurve:** Der bestehende `ChartPainter` bekommt eine optionale zweite Reihe `previous` (gestrichelt, neutrale Farbe). Ablesen und Semantik nennen sie als „Vorperiode“. Die Ausrichtung erfolgt nach Index, und die Vorperiode wird auf die Länge des Zeitraums gekürzt.
- **Gestapelte Balken** (Übersicht) und **Sparkline** kommen als neue, kleine Painter dazu. Die Balken nutzen dieselbe Long-Press-Geste und Haptik-Logik, die dafür aus `revenue_chart.dart` in ein Mixin bzw. Hilfs-Widget ausgelagert wird. Die Sparkline hat keine Gesten.
- **CSV:** `csv_export.dart` bekommt die Zeilen der Übersicht (Kennzahl = RevenueCat | AdMob | Gesamt) und die Filterangabe in der Berechnungsbasis.

### 9. Gestaltung und Theme
`core/theme.dart` wird zu zwei `ThemeData` (hell/dunkel) plus einer `ThemeExtension` `RwColors` mit Fläche, Glas, Text 1–3, Raster, `rc` (#A394FF), `ad` (#FBBF24), Auf/Ab sowie Ereignisfarben (grün, blau, türkis, pink, rot, grau). Die konkreten Werte übernimmt die Umsetzung aus den CSS-Variablen des Mockups (`--rc`, `--ad`, `--ev-*`, `--text-*`, `--grid`, Glas). Die Glasflächen sind halbtransparente Flächen mit `BackdropFilter`. Bei „Bewegung reduzieren“ oder schwacher Hardware wird auf eine opake Fläche zurückgefallen, weil Blur auf älteren Android-Geräten teuer ist. `MaterialApp.themeMode` kommt aus den Einstellungen. Icons sind Material Symbols (wie im Mockup), Apple- und Android-Symbole wie bisher.

### 10. Widgets-Bausteine
Die gemeinsamen Bausteine leiten sich aus dem Mockup ab: `LargeTitleHeader` (Titel, Aktionen, DEMO-Badge, „Aktualisiert HH:MM“), `SegmentTabs`, `GlassCard`, `PeriodCard` (Wert, Delta, Vergleichstext, optionaler Split), `DeltaText`, `SplitBar`, `KpiCard`, `FilterChipRow`, `InfoSheet`. Sie liegen in `features/common/`. Die Bereichs-Screens setzen sie nur noch zusammen.

### 11. Zustände und Status im neuen Layout
Das Mockup zeigt nur den Normalfall. Die von den Specs verlangten Zustände werden so platziert:
- **Datenstand / veraltet / Fehler** (local-cache, data-sync): Die Meta-Zeile unter dem großen Titel („● Aktualisiert 14:02“) wird zum Statusträger. Der Punkt ist grün bei frischen Daten, im Zustand veraltet erscheint „Veraltet · Stand 09:12“ mit Warnsymbol, bei einem Fehler die Fehlerklasse mit Wiederholen-Aktion. Gibt es mehrere Quellen (Übersicht), steht der Status je Quelle.
- **AdMob-Backfill / erster Abruf** (admob-reporting, onboarding): ein Fortschrittsbalken in einer Glaskarte direkt unter der Meta-Zeile, solange der Backfill läuft. Karten ohne Daten zeigen dann einen Ladezustand statt „Vergleich nicht verfügbar“.
- **Index-Abdeckung** (revenuecat-transactions): eine Glaskarte oberhalb der ersten Tagesgruppe in der Unteransicht Transaktionen, solange der Index nicht vollständig geprüft ist oder die Vervollständigung läuft.
- **Nicht verbunden** (app-shell): Der Bereich zeigt eine Glaskarte mit Quellfarbe, Symbol und der Aktion „Verbinden“. In der Übersicht hat die fehlende Quelle eine kompakte Zeile unter der Heute-Karte (combined-overview).
- **Offline:** Die Meta-Zeile zeigt „Offline · Stand …“, die Inhalte bleiben aus dem Cache.

### 12. Kopf-Aktionen
Das „tune“-Symbol im Kopf von RevenueCat bzw. AdMob öffnet die Verbindungsseite der Quelle aus den Einstellungen (RevenueCat: Projekt und Berichtswährung; AdMob: App-Auswahl, passend zur Angabe „2 von 4 Apps“). Der Teilen-Button (CSV) sitzt in der Übersicht oben rechts und auf Detail- und Analyseseiten rechts in der Navigationsleiste. Im Demo-Modus steht das DEMO-Badge immer ganz rechts.

### 13. Screens außerhalb des Mockups
Onboarding, Verbindungsseiten, Premium-Seite, App-Sperre, Transaktionsdetail, Dialoge (Netto-Modell, Löschen) und der Werbebanner verwenden heute feste `Palette`-Farben. Sie werden auf `RwColors`/`ThemeData` umgestellt und erhalten die Bausteine aus Entscheidung 10, ohne ihren Ablauf zu ändern. Ziel ist, dass nach dem Umbau außerhalb von `core/theme.dart` keine festen Farbwerte mehr vorkommen. So funktioniert der Hellmodus überall.

### 14. Demo-Modus
Der `demo_generator.dart` liefert zusätzlich:
- einen Heute-Wert, der mit der Uhrzeit wächst (deterministisch je Tag, skaliert mit dem Tagesanteil), und dazu passende Transaktionszeitpunkte für das Delta;
- gefilterte RC-Reihen als deterministische Anteile je Store, Land und Produkt (Gewichte je Dimension, Summe über alle Werte = ungefiltert);
- eine Options-Liste für die Filter.

Das Mockup ist bereits ein Port dieses Generators und dient als Abgleich.

## Risks / Trade-offs

- **[Echtzeit-Charts liefern heute nicht oder markieren auch gestern als unvollständig]** → Live geprüft (Task 1.1): Heute kommt als unvollständiger Punkt, gestern ist vollständig. Fehlt „heute“ dennoch, greift der Index-Rückfall. Ein Ausweichen auf `realtime=false` scheidet aus, weil es ein anderes Antwortformat ohne `incomplete` liefert. Offen bleibt, wie schnell der Echtzeit-Wert neue Käufe zeigt; das prüft die Live-Abnahme (Task 10.5) gegen den Transaktions-Index.
- **[Filter-IDs der Charts API sind nicht dokumentiert]** → Die Werte kommen ausschließlich aus dem Options-Endpunkt; hart codiert ist nur die Zuordnung Dimension → mögliche Filter-IDs (Entscheidung 6). Der Live-Test hat Store, Land und Produkt für alle Charts geprüft.
- **[Heute-Delta fehlt in großen Projekten lange, weil der Index nicht vollständig geprüft ist]** → Das wird bewusst in Kauf genommen (lieber kein Delta als ein verzerrtes). Die Abdeckung bleibt in Transaktionen sichtbar.
- **[Unterschiedliche Tagesgrenzen RC/AdMob in Heute und Gestern]** → Ein Hinweis an der Heute-Karte und im Info-Sheet. Die Summen bleiben fachlich „gemischte Basis“.
- **[BackdropFilter-Performance]** → Pro Bildschirm gibt es nur einen Blur-Layer hinter Karten-Gruppen statt einen je Karte, dazu den opaken Rückfall. Ein Performance-Check auf einem schwachen Android-Gerät ist ein eigener Task.
- **[Großer Umbau aller Screens]** → Die Reihenfolge der Tasks hält die App nach jeder Gruppe lauffähig: zuerst Theme und Bausteine, dann Navigation, dann Bereich für Bereich. Die alten Screens werden erst entfernt, wenn der Ersatz steht.
- **[Golden-Tests in zwei Themes verdoppeln die Pflege]** → Goldens gibt es nur für die Bausteine und je einen Screen pro Bereich, Verhalten wird über Widget-Tests geprüft.

## Migration Plan

1. drift-Migration (`filterKey`, `rc_today`) mit Migrationstest gegen eine Datenbank des aktuellen Schemas.
2. Settings-Migration beim ersten Laden (Entscheidung 2) mit Unit-Tests für alle alten Werte.
3. Rollback: Ein Downgrade ist in den Stores nicht vorgesehen; es gibt daher keine Rückmigration. Alle neuen Daten sind Cache und jederzeit verwerfbar („Alle lokalen Daten löschen“).

## Open Questions

- Gibt es eine sinnvolle Kennzeichnung, falls RevenueCat bei `realtime=true` Werte rückwirkend stärker korrigiert als bisher? Das entscheidet sich nach dem Live-Test und betrifft nur Texte, nicht den Ablauf.
