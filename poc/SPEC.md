# RevenueWatch · Produkt- und technische Spezifikation

## 1. Ziel und Geltung

**Produktname:** RevenueWatch – sowohl für den Web-PoC als auch die geplante mobile Ziel-App. Native App-Quellen sind in diesem Projekt nicht enthalten; eine native App ist noch nicht implementiert. Der interne Python-Namespace `moneta`, `MONETA_*` und bestehende Speicherpfade bleiben kompatibel.

Diese Spec unterscheidet den implementierten privaten Web-PoC von verbindlichen Anforderungen an die Ziel-App. Ziel: RevenueCat-Abos und AdMob-Werbeeinnahmen prüfbar darstellen, ohne Finanzbegriffe, Datenabdeckung oder Zeiträume zu vermischen. Der Refactoring-Stand muss das bereits abgenommene Verhalten erhalten. **Direkter AdMob-Abruf über Google-OAuth ist ein MUSS-Feature der Ziel-App (F-09), im aktuellen PoC aber noch nicht implementiert.**

**Zielnutzer:** Betreiber einer App. **Betriebsmodell:** eigener Rechner oder vertrauenswürdiges LAN/VPN. **Oberfläche:** deutsch, festes Dark-Midnight-Glass-Design. **Währung:** EUR für Reports; originale Kaufwährung bei Einzeltransaktionen.

Normative Wörter: **MUSS** = Abnahmekriterium, **SOLL** = begründeter Qualitätsstandard, **NICHT ENTHALTEN** = bewusst außerhalb des PoC.

### 1.1 Verbindliches Logo und App-Icon

**Freigegebene Gestaltung: 04A · Observer Pure.** Mintfarbenes Auge mit drei von links nach rechts ansteigenden Balken; feine, geschlossene Kontur auf dunklem Hintergrund. Die Auswahl gilt für den Web-PoC und die geplante mobile Ziel-App.

- Kanonisches Logo: `static/branding/revenuewatch/logo.svg`; transparente Bildmarke: `logo-mark.svg`; PNG-Vorschau: `app-icon.png`. Unveränderte Quelle: `observer-variations/04a-pure.svg`. Auswahlmanifest: `selected-logo.json` im selben Branding-Verzeichnis.
- Primärfarbe **#84e7cf**, dunkler Grund **#080d16**; Icon-Kachel wie im freigegebenen SVG (#1c2a3e bis #0a111d). Proportionen und drei Balken erhalten; keine Austauschvarianten, Verzerrung oder zusätzlichen Symbole.
- PoC MUSS das Logo im Kopfbereich auf Mobilgeräten, in der Desktop-Markenleiste und als Favicon verwenden. Touch-Icon verwendet denselben Entwurf. Bilder neben lesbarer Wortmarke sind dekorativ, damit Screenreader den Namen nicht doppelt vorlesen.
- Ziel-App MUSS 04A als Grundlage für iOS-/Android-Launcher- und Store-Icons verwenden. Plattformgerechte Exporte separat aus dem Vektor erstellen: iOS opak und ohne vorgerundete Ecken; Android mit separatem Adaptive-Icon-Vorder-/Hintergrund und sicheren Inhaltsabständen. Das gerundete PNG ist eine PoC-Vorschau, kein final abgenommener Store-Export.
- Abnahme: 04A auf Desktop und bei 390 CSS-Pixeln sichtbar, kein horizontaler Überlauf, SVG/PNG abrufbar, keine Änderung an Daten oder Navigation. Andere Entwürfe bleiben als Archiv erhalten und sind nicht der Standard.

## 2. Funktionale Anforderungen

### F-01 Navigation und Laden

- Genau vier Haupttabs: Admob Overview, RevenueCat Overview, RevenueCat Transaktionen, Settings.
- Standard ohne gespeicherte Präferenz: AdMob. Frühere gültige Auswahl darf migriert werden.
- Nur der aktive Tab MUSS seine Daten laden. Kennzahlwechsel MUSS auf dem Backend ebenfalls auf die gewünschte Quelle begrenzt sein.
- Pro Overview genau eine dargestellte Kurve. Keine versteckten 16 Diagramme und keine Hintergrundabfragen inaktiver Tabs.
- Präferenzen: Tab, Kennzahl, je Quelle eigener Zeitraum, RevenueCat-Auflösung. Keine Credentials im Browser.
- JSON-Antworten im Browser für fünf Minuten zwischenspeichern; Tab-Rückkehr darf gültige Daten wiederverwenden. Abgebrochene/ältere Antworten dürfen neue Auswahl nicht überschreiben.

### F-02 RevenueCat Overview

Auswählbar:
1. Bruttoumsatz nach Refunds.
2. Netto-Modell nach F-05.
3. Neue Kunden nach RevenueCat-Kohortendatum; keine Installationen.
4. Aktive Kunden mit den Einschränkungen F-04.
5. MRR als Monats-normalisierter Periodenendbestand.
6. Aktive zahlende Abos als Periodenendbestand.
7. Native Churn-Rate je Periode, keine Mittelung täglicher Prozentsätze.
8. Revenue per User als RevenueCats **30-Tage-ARPU nach Neukundenkohorten**.

Zeitwahl: 1–24 abgeschlossene Kalendermonate; zusätzlich letzter Monat, laufender Monat bis gestern, letzte 30/90 abgeschlossene Tage und der historische gemeinsame Importmonat. Auflösung `d`, `w`, `m`; Ausnahmen siehe F-04.

- Bestandswerte NICHT summieren.
- Native Prozentwerte NICHT erneut mit 100 multiplizieren.
- Unvollständige API-Punkte und unreife Kohorten ausschließen; Lücken nicht als Null auffüllen oder interpolieren.
- Übersicht/Kennzahl separat laden und cachen; Ausfall einer Kurve darf verfügbare Übersicht nicht löschen.
- Export der ausgewählten Kurve mit tatsächlichem Zeitraum, Einheit, Auflösung und Berechnungsbasis.

### F-03 AdMob Overview · aktueller PoC

Neun Monatskennzahlen: Werbeeinnahmen, eCPM, Impressionen, Anfragen, Match Rate, Show Rate, CTR, Android-Umsatz, iOS-Umsatz. 1–24 Importmonate rückwärts vom letzten vollständigen Importmonat, unabhängig vom RevenueCat-Zeitraum.

- Datenquelle MUSS als historischer Monatsimport erkennbar sein.
- Keine synthetischen Tages-/Wochenwerte und kein simuliertes OAuth/Live-Signal.
- Zeitraum-Summen und Quotienten aus zugrunde liegenden Zählwerten, nicht aus gemittelten Monatsraten.
- CSV-Export enthält reale Monatszeilen.

### F-04 Aktive Kunden

- Kachel: offizielle RevenueCat-Übersicht `active_users`, `P28D`, eindeutige Kunden mit SDK-Aktivität, auch ohne Kauf.
- Kurve: `customers_active`, Measure `Active Customers`, letzte 28 abgeschlossene Tage mit nativer Tagesauflösung.
- Die Kurve MUSS trotz historischer Hauptauswahl auf dieses verlässliche Fenster begrenzt bleiben. Wochen/Monate dort deaktivieren, bisherige Auflösung für andere Kennzahlen erhalten.
- Aktuelle eindeutige 28-Tage-Kunden NICHT durch Addition täglicher Kunden ersetzen.
- 28-Tage-Scope sichtbar; historische Abo-/Umsatz-KPIs dürfen nicht als aktueller Gesamtbestand ausgegeben werden.

### F-05 Einstellbares Netto-Modell

Eingaben: `vat_percent`, `store_fee_percent`, numerisch, endlich, jeweils 0–100; Dezimalwerte erlaubt; Standard 19 und 15.

```text
ex_vat = gross / (1 + vat_percent / 100)
modeled_net = ex_vat * (1 - store_fee_percent / 100)
```

- Settings serverseitig privat speichern. Ein Modell für die gesamte private RevenueWatch-Instanz, kein Steuerprofil pro Nutzer.
- Anwendung auf RC-Übersicht, Netto-Zeitreihe, CSV und bereits indexierte Zahlungsdetails.
- Netto-Caches nach Änderung invalidieren; Details beim Lesen neu berechnen.
- Brutto, Original-Steuer, Original-Provision, Provider-Proceeds und AdMob-Werbeumsatz NICHT verändern.
- Kennzeichnung als Modell, keine Auszahlung/Steuerberatung. Separate Reporting-Skripte außerhalb RevenueWatch bleiben unverändert.

### F-06 Einzeltransaktionen

- Nach UTC-Kauftag gruppieren, neueste zuerst. Heute bei Ereignissen einschließen, im Gegensatz zu abgeschlossenen Analyseperioden.
- Filter: Zeitraum, Kunden-/Produkt-/Kennungssuche, Store, Ereignistyp, Land.
- Serverseitige Pagination: 25 standardmäßig, höchstens 100 pro Seite. Tages-/Filter-Summen beziehen sich auf alle gefilterten Indexzeilen, nicht nur die angezeigte Seite.
- Zeile: Produkt, Betrag/Originalwährung, Store samt lokalem Plattform-Icon, Land, Ereignis, Zahlungsstatus. Bekannte Plattformen Apple/iOS und Android; keine Vermutung bei unbekanntem Store.
- Ereignis-Badges: Verlängerung grün, Erstkauf blau, Einmalkauf orange, Produktwechsel violett, explizite Erstattung rot, unbekannt grau. Textlabels bleiben erhalten.
- Details: technische Kennungen, Kauf/Ablauf, Ereignis, gelieferte originale Finanzkomponenten, separates Netto-Modell, aktueller Abo-Zustand und Indexstand.
- Keine Erstattungs-, Kündigungs- oder anderen Provider-Schreibaktionen.

### F-07 Index und Synchronisierung

- Öffentliche RevenueCat-v2-API hat keinen globalen Transaktionsfeed wie die mobile RevenueCat-App. Deshalb lokaler deduplizierter Index.
- Sync folgt allen sicheren Pagination-Links innerhalb desselben Projekts und Hosts. Nur Production, kein Familien-/Promotional-Zugang als unabhängige Zahlung.
- Deduplizierung nach Store und Transaktions-ID; Events nur bei explizitem Match zuordnen. Kein erfundener Verlängerungs-/Refund-Status.
- Quick-Sync ist begrenzt und potenziell unvollständig; Full-Sync prüft alle enumerierten Kunden, ist aber keine atomare Echtzeitaufnahme. Stand und Grenzen MUSS die Oberfläche offenlegen.
- Checkpoints, Wiederaufnahme und gegenseitige Sync-Sperre. Bisheriger veröffentlichter Index bleibt während eines neuen Laufs lesbar.
- Keine automatischen Vollaufnahmen beim App-Start.

### F-08 Chart-Interaktion

- Lange drücken (~450 ms) aktiviert vertikale Linie und schlichtes Datum/Wert oberhalb der Kurve.
- Horizontal ziehen folgt dem nächsten echten Datenpunkt. Loslassen, Cancel, Escape oder Tabwechsel räumt auf.
- Kein Tooltip-Kasten und keine nativen SVG-Title-Blasen.
- Kurzes Tippen und normales vertikales Scrollen aktivieren keine Anzeige.
- Tastatur: Pfeile, Home/End, Enter/Leertaste, Escape. Fehlende Daten werden nicht ergänzt.

### F-09 Direkte AdMob-Anbindung · Pflichtfeature der Ziel-App

**Status: verbindlich geplant, noch nicht implementiert.** Die Ziel-App MUSS AdMob über die offizielle API und Google-OAuth ohne manuelle CSV-Exporte verbinden können. CSV bleibt optionaler Import/Fallback.

- In Settings verbinden, Publisher-/App-Zuordnung bestätigen, Status/Datenstand sehen und die Verbindung trennen oder erneut autorisieren.
- Minimal nötige lesende Scopes; serverseitiger Offline-Zugriff mit Refresh-Token, automatische Erneuerung und kontrollierte Neuautorisierung nach Widerruf. Keine Google-Passwörter oder Tokens im Browser/Release.
- Regelmäßige inkrementelle Synchronisierung mit lokalem Cache, idempotenten Tageswerten, nachträglichen Korrekturen und Backfill bis zum gewünschten 24-Monats-Fenster innerhalb der tatsächlichen API-Abdeckung.
- Echte Tagesdaten für Tag-/Wochen-/Monatsgrafiken; gewichtete Quoten, geprüfte EUR-Antworten, Reporting-Zeitzone, vorläufige Tage und Verzögerung ausdrücklich berücksichtigen. Keine Doppelzählung von CSV/API oder Network-/Mediation-Berichten.
- Bei Fehlern letzten gültigen Stand als veraltet erhalten; keine fehlenden Werte als Null ausgeben. Bestehende Lazy-Loading-/Einzelchart-Regeln bleiben bestehen; serverseitiger Hintergrund-Sync ist davon getrennt.
- Privater PoC kann lokale Loopback-Autorisierung verwenden; Zielbetrieb mit fremden Nutzern braucht passenden HTTPS-Web-OAuth-Flow und die erforderlichen Google-Consent-/Verifizierungsprozesse. Testing-Token-Ablauf berücksichtigen.
- Token-Schutz, Kontozuordnung, Trennen/Widerruf und Aufbewahrung explizit umsetzen und testen. Providerzugriff bleibt lesend.

Ausführliche Umsetzungsvorgaben und Referenzen: [AdMob-OAuth-Zielfeature](docs/ADMOB_OAUTH.md).

## 3. Datenregeln

- Missing/Unavailable ist `null` bzw. leere Zeitreihe, nicht 0 und keine Demo-Zahl.
- EUR für RevenueCat-Charts explizit anfordern. Bei Einzelkäufen Originalwährung erhalten; nur explizite EUR-Werte in EUR-Teilsummen.
- Keine Umrechnung historischer USD-Käufe mit einem aktuellen Wechselkurs.
- eCPM = `revenue / impressions * 1000`.
- Match Rate = `matched_requests / requests * 100`.
- Show Rate = `impressions / matched_requests * 100`.
- CTR = `clicks / impressions * 100`.
- Division durch 0 ergibt unbekannt, nicht einen erfundenen Quotienten.
- Die optionale Legacy-Gesamtsumme darf nur gleiche vollständige Zeiträume addieren. Gemischte Basis: Abo-Brutto nach Refunds plus geschätzte Werbung, keine buchhalterisch gleichartige Auszahlung. Aktuelle Tabs bleiben getrennt.

## 4. Architektur- und Qualitätsanforderungen

- Eigenständig ausführbarer Python-Quellbaum ohne externe Skripte oder festes Benutzer-Home.
- Getrennte HTTP-, Provider-, Konfigurations-, Finanz-, Zeitraum- und Indexmodule; Frontend native ES-Module ohne Laufzeit-CDN.
- Secrets nur serverseitig. Providerzugriff bleibt lesend; Report-Erzeugung und OAuth dürfen technisch POST verwenden, ohne Werbe-/Kontoeinstellungen zu ändern. Im PoC ist die reguläre lokale Web-Schreibaktion das Netto-Modell; die Ziel-App ergänzt geschützte Verbindungs-/Tokenverwaltung nach F-09.
- Validierte Parameter; begrenzte Payloads, Same-Origin-Schutz bei Settings-POST, Host-/Peer-Prüfung, sichere Pagination.
- LAN ohne Passwort nur ausdrücklich und nur für konfigurierte Quellnetze. Forwarded-Header nicht als vertraute Identität verwenden.
- Mindestens 44px mobile Ziele, kein horizontaler Überlauf bei 390 CSS-px, letzter Inhalt oberhalb schwebender Navigation erreichbar.
- Reduzierte Bewegung/Transparenz beachten; semantische Farben zusätzlich mit Text.
- Offline-Tests ohne Key und separat aktivierbare Live-Integration. Kein synthetischer Testdatensatz als reales Ergebnis deklarieren.

## 5. Abnahme und Lieferumfang

A-01: vier Tabs, Start nur aktive Quelle, genau eine SVG-Kurve; Netzwerkmitschnitt belegt keine versteckten Provider-Abfragen.

A-02: alle Kennzahlen selektierbar, tatsächlicher Zeitraum/Einheit korrekt; aktive Kunden verlässlich auf 28 Tage begrenzt.

A-03: neue Prozentsätze speichern/erneut lesen, netto über Übersicht/Kurve/CSV/Details abgleichen, Original-Proceeds unverändert lassen.

A-04: echte Transaktionszeilen, Filter/Pagination/Details und geladene Plattform-Icons mobil prüfen; unbekannte Daten nicht ergänzen.

A-05: Long-Press/Drag/Release/Scroll-Cancel sowie Keyboard getestet; keine Tooltip-Blasen.

A-06: ZIP enthält Code, Abhängigkeiten, Tests, Konfigurationsvorlage, diese Spec und Betriebsdokumentation. Keine API-Keys, Passwörter, Kundendaten, Session-Dateien, Indexe oder Caches.

A-07: Paket in neuem Verzeichnis entpacken; Tests ohne private Home-Abhängigkeiten; lokaler HTTP-Smoke-Test ohne RevenueCat-Key; Paketmanifest und SHA-256 verifizieren.

A-08 (Ziel-App): echtes AdMob-Konto per OAuth verbinden, Berichtswerte für gleichen Zeitraum/Währung/Zeitzone abgleichen, automatischen Token-Refresh, inkrementelle Korrektur ohne Dubletten, CSV/API-Überlappung, Fehlerzustände und Trennen/Widerruf prüfen. Kein Key/Token in UI, Logs oder Release. Ziel-App erst mit bestandener API-Abnahme als direkt verbunden kennzeichnen.

Ausgeführte Ergebnisse stehen ausschließlich in `docs/VERIFICATION.md` – nicht aus dieser Soll-Spezifikation ableiten.

## 6. Nicht im aktuellen PoC implementiert

AdMob-OAuth, automatische AdMob-Tagesdaten und geplanter AdMob-Sync fehlen im aktuellen Code, sind aber **verbindliche Zielanforderungen nach F-09** und nicht aus dem Zielumfang ausgeschlossen.

Weiterhin außerhalb des beschriebenen PoC: allgemeine SaaS/Multi-Tenant-Verwaltung, Store-Auszahlungen und Steuerabrechnung, Push/Widgets, native App, automatische RevenueCat-Vollaufnahmen, produktives öffentliches Hosting, vollständige Rekonstruktion gelöschter/aliasbedingter Provider-Historie.
