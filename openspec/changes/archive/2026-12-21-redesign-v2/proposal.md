# Proposal

## Why

Die App folgt bisher dem Werkzeug-Prinzip „Zeitraum und Kennzahl wählen, eine Kurve sehen“. Im Alltag ist die häufigste Frage jedoch „Wie läuft es heute und im Vergleich zu vorher?“. Das neue Mockup `openspec/design/app-mockup-v2.html` beantwortet diese Frage auf den ersten Blick mit festen Zeiträumen und Vergleichen; die Analyse rückt eine Ebene tiefer. Gleichzeitig ersetzt es die Midnight-Glass-Optik durch eine neutrale Gestaltung mit Hell- und Dunkelmodus. Der Umbau kommt vor `app-store-release`, weil Store-Screenshots, Sprachprüfung und Abnahme vom UI abhängen.

## What Changes

- **BREAKING (Navigation)**: Statt fünf gibt es vier Hauptbereiche: Übersicht, RevenueCat, AdMob, Einstellungen. Transaktionen werden zur Unteransicht von RevenueCat (Übersicht | Transaktionen), AdMob erhält die Unteransichten Übersicht | Analyse.
- **Übersicht** (bisher Gesamt): Heute-Karte (Stand bis jetzt), Karten für Gestern, Letzte 7 Tage, Dieser Monat, Letzter Monat und Dieses Jahr mit Vorperiodenvergleich und RevenueCat/AdMob-Aufteilung, dazu ein fester 30-Tage-Verlauf als gestapelte Balken. Zeitraum- und Auflösungswahl sowie der Netto-Umschalter entfallen hier; die Hinweise auf gemischte Basis und Zeitzonen sitzen in einem Info-Sheet.
- **Heute**: Der RevenueCat-Wert kommt aus dem unvollständigen aktuellen Tag der Charts API (Echtzeit-Charts), mit dem Transaktions-Index als Rückfall. Das Delta „bis zur gleichen Uhrzeit wie vor einer Woche“ kommt aus dem Transaktions-Index und wird nur in Prozent angezeigt. Der AdMob-Wert ist vorläufig und hat kein Delta.
- **RevenueCat**: Die Übersicht zeigt Kennzahlkarten mit Sparkline und Delta. Tippen öffnet eine Detailseite je Kennzahl mit Vorperioden-Linie, Statistik, Zeitraum, Auflösung, Basis Brutto/Netto (nur Umsatz) und serverseitigen Filtern Store/Land/Produkt.
- **AdMob**: Die Übersicht zeigt Heute und Zeiträume, ein Tippen öffnet ein Detail-Sheet mit allen Tageskennzahlen (neu: CPC) und App-Aufteilung. In der Analyse ersetzen die Filter App und Plattform die Kennzahlen „Einnahmen Android/iOS“; dazu kommen eine Aufteilung nach App und die Vorperioden-Linie.
- **Zeiträume**: 7 Tage, 30 Tage, 90 Tage, laufender Monat, letzter Monat, 12 Monate, 24 Monate; **BREAKING**: 3 und 6 Monate entfallen.
- **Transaktionen**: Alle Filter stehen in einer Zeile, neu sind Status und Produkt. Die Zeile zeigt die relative Zeit, und die Ereignisfarben sind von den Quellfarben abgegrenzt.
- **Gestaltung**: Neutrale Anthrazit-/Grautöne mit Frosted Glass, Quellfarben RevenueCat Violett und AdMob Amber, Erscheinungsbild System/Hell/Dunkel. Das Logo erscheint nicht mehr im App-Kopf.
- **Einstellungen**: gruppiert, ohne Erklärtexte (Gestaltung, keine Verhaltensänderung).

## Capabilities

### New Capabilities
- `period-comparison`: Feste Zeitraumkarten (Heute, Gestern, Letzte 7 Tage, Dieser Monat, Letzter Monat, Dieses Jahr) mit Vergleichszeitraum, Delta-Darstellung und Vollständigkeitsregeln für Übersicht und AdMob.

### Modified Capabilities
- `app-shell`: vier Hauptbereiche mit Unteransichten, neue Gestaltung mit wählbarem Erscheinungsbild, Logo nicht mehr im Kopf, Wiederherstellung je Unteransicht.
- `combined-overview`: Dashboard mit Heute, Zeitraumkarten und 30-Tage-Balken statt wählbarer gestapelter Kurve; kein Netto-Umschalter; Hinweise im Info-Sheet.
- `revenuecat-overview`: Kennzahlkarten mit Detailseiten, neue Zeitraumliste, Filter, Statistik, Heute-Ausnahme bei unvollständigen Punkten.
- `admob-reporting`: Übersicht mit Zeitraumkarten und Detail-Sheet (CPC), Analyse mit App-/Plattformfilter und App-Aufteilung, Android/iOS-Kennzahlen entfallen.
- `revenue-charts`: Vorperioden-Linie, Kurven auf Detail- bzw. Analyseseiten, Export über den Teilen-Button inkl. 30-Tage-Verlauf.
- `revenuecat-transactions`: Unteransicht von RevenueCat, Filter Status und Produkt, neue Zeitraumliste, Zeilendarstellung, Ereignisfarben, Zahler-Aktualisierung auch für die Heute-Karte.
- `net-revenue-model`: Anwendung auf die Umsatz-Detailseite statt auf Kachel und Gesamtsicht.
- `data-sync`: geladener Umfang je Ansicht (Kennzahlkarten, Tagesbasis für Zeitraumkarten, Heute).
- `demo-mode`: Abdeckung von Heute, Zeitraumvergleichen, Filtern und den neuen Bereichen.
- `onboarding`: Nach Abschluss öffnet sich der Bereich Übersicht.

## Impact

- **Code (`app/lib`)**: Navigation (`app/shell.dart`, `app/tabs.dart`, `app/settings.dart`), Theme (`core/theme.dart`), alle Bereichs-Screens (`features/combined`, `revenuecat`, `admob`, `transactions`, `settings`), Diagramme (`features/charts`), Domäne (`domain/periods.dart`, `combined.dart`, `rc_metrics.dart`, `transactions.dart`), Repositories und RevenueCat-Client (Echtzeit-Tag, `filters`, Options-Endpunkt), Demo-Generator, Lokalisierung (neue Texte in 12 Sprachen).
- **Persistenz**: Gespeicherte Auswahl je Bereich ändert sich (Migration alter Werte wie „Gesamt“, „Transaktionen“, 3/6 Monate); neue Cache-Schlüssel für gefilterte RevenueCat-Reihen.
- **Externe API**: RevenueCat Charts API v2 (`realtime`, `filters`, `/charts/{name}/options`, Limit 25 Anfragen/Minute). Das Verhalten des aktuellen Tages muss vorab live geprüft werden.
- **Tests**: Widget- und Integrationstests der Bereiche, Golden-/Screenshot-Tests in Hell und Dunkel.
- **Andere Changes**: `app-store-release` wird bis nach diesem Change zurückgestellt (Screenshots, Abnahme).
