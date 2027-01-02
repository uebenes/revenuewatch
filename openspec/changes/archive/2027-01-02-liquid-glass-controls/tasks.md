# Tasks

## 1. Grundlage und Navigation

- [x] 1.1 `liquid_glass_easy: 5.2.0` (exakte Version) in `app/pubspec.yaml` aufnehmen; geprüft durch erfolgreiches `flutter pub get` und `pubspec.lock` ohne Versionsänderung anderer Pakete
- [x] 1.2 `GlassLens` in `app/lib/features/common/glass.dart` mit den drei Stufen aus design.md Entscheidung 2 anlegen und `LiquidGlassEngine.liteGlassOnSkia` beim Start setzen; geprüft mit neuen Tests in `blocks_test.dart`: deckend und ohne `BackdropFilter` bei „Bewegung reduzieren“, Lite Glass innerhalb einer `ListView`, Shader-Stufe außerhalb angefordert
- [x] 1.3 `FloatingNav` in `app/lib/app/shell.dart` auf `GlassLens` umstellen (design.md Entscheidung 3), Stufe als einzelne Konstante; `NavigationBar`, Schlüssel und Breite bleiben; geprüft mit `./do test test/app`
- [x] 1.4 Abschnitt „Liquid Glass auf echten Geräten“ in `app/docs/TESTING.md` ergänzen: schwaches Android-Gerät, Android-Emulator (OpenGL ES), iPhone; jeweils Hell und Dunkel, mit und ohne Werbebanner, Scrollen, Tab- und Seitenwechsel einschließlich Zurück-Geste, Überziehen von Listen, erster Start; geprüft durch Abgleich mit den Szenarien der Spec

## 2. Gerätetest der Navigation

2.2 und 2.3 brauchen echte Geräte und damit den Nutzer. Fehlt ein Gerät, bleiben sie offen; die Gruppen 3 und 4 können trotzdem weitergehen (design.md Entscheidung 5).

- [x] 2.1 Im Android-Emulator prüfen: App startet, Brechung ist weder gespiegelt noch versetzt, Beschriftungen sind über Diagramm und Liste in Hell und Dunkel lesbar; Tönung und Weichzeichnung dabei festlegen; geprüft mit Screenshots und gemessenem Kontrast von mindestens 4,5:1 für die Beschriftungen
- [x] 2.2 Auf einem echten Android-Gerät die Navigation über Listen prüfen; geprüft durch Sichtprüfung des Nutzers auf einem Xiaomi 12 (Rasterzeiten und schwaches Gerät: bewusst verzichtet, siehe design.md Entscheidung 5)
- [x] 2.3 Auf einem iPhone mit sichtbarem Werbebanner prüfen: Glas ohne doppelte Tönung, schwarze oder fehlende Flächen; geprüft durch Sichtprüfung des Nutzers mit sichtbarem Banner (ohne Screenshots)
- [x] 2.4 Ergebnis in design.md Entscheidung 5 festhalten; fällt 2.1, 2.2 oder 2.3 durch, die Konstante auf Lite Glass stellen und die Spec anpassen; geprüft mit `openspec validate liquid-glass-controls --strict`

## 3. Kopf-Schaltflächen

- [x] 3.1 `RoundGlassButton` auf `GlassLens` umstellen; 40 px sichtbar, 44 px Trefferfläche, Tooltip, Semantik und deaktivierter Zustand bleiben; geprüft mit `./do test test/features/blocks_test.dart test/app/header_actions_test.dart` (Golden-Abweichungen folgen in 3.3)
- [x] 3.2 Test ergänzen, dass Zurück, Info und Teilen auf der RevenueCat-Detailseite sowie Teilen in der AdMob-Analyse Lite Glass nutzen und die Konfigurations-Schaltfläche die Shader-Stufe anfordert; geprüft mit `./do test test/features/revenuecat_screen_test.dart test/features/admob_screen_test.dart test/app/header_actions_test.dart`
- [x] 3.3 Betroffene Goldens mit `./do test --update-goldens <Datei>` neu erzeugen; geprüft durch Ansehen der Bilder: nur Kopf-Schaltflächen und Navigation weichen ab

## 4. Schalter

- [x] 4.1 `GlassSwitch` unter `app/lib/features/common/glass_switch.dart` nach design.md Entscheidung 4 anlegen; geprüft mit neuer `test/features/glass_switch_test.dart`: Tipp löst genau eine Änderung aus, abgelehnte Änderung stellt den Griff zurück, Hin- und Zurückziehen löst nichts aus, senkrechtes Wischen ab dem Schalter scrollt eine `ListView` ohne Umschalten, Material-`Switch` bei „Bewegung reduzieren“
- [x] 4.2 Trefferfläche und Semantik von `GlassSwitch` testen: Tipp am Rand der 44 px hohen Fläche schaltet um, Semantik meldet Schalter und Zustand und lässt sich per Semantik-Aktion umschalten; geprüft mit `./do test test/features/glass_switch_test.dart`
- [x] 4.3 `GlassSwitchTile` anlegen und die drei `SwitchListTile` in `settings_screen.dart` ersetzen, Schlüssel bleiben; App-Sperre-Test in `settings_screen_test.dart` um den sichtbaren Schalterzustand nach abgelehnter Authentifizierung und um die einmalige Ansage der Beschriftung erweitern; geprüft mit `./do test test/features/settings_screen_test.dart`
- [x] 4.4 Beide Vergleichsschalter in `rc_detail_page.dart` und `admob_analysis.dart` auf `GlassSwitch` mit Beschriftung für Screenreader umstellen, Schlüssel bleiben; geprüft mit `./do test test/features/revenuecat_screen_test.dart test/features/admob_screen_test.dart test/features/layout_360_test.dart`
- [x] 4.5 Goldens mit sichtbaren Schaltern neu erzeugen; geprüft durch Ansehen der Bilder und eine Suche nach `SwitchListTile` ohne Treffer in `app/lib`

## 5. Gesamtprüfung

- [x] 5.1 `flutter analyze` in `app/` ohne Befunde und `./do test` vollständig grün (nur ein Testlauf gleichzeitig)
- [x] 5.2 Prüfliste aus `app/docs/TESTING.md` im Emulator durchgehen, dazu alle fünf Schalter, Scrollen ab einem Schalter, abgelehnte App-Sperre, gemeldete Semantik der Schalter und „Bewegung reduzieren“; auf den Geräten aus Gruppe 2 Sichtprüfung durch den Nutzer (Sprachausgabe mit TalkBack und VoiceOver: bewusst verzichtet); geprüft, wenn die Ergebnisse in design.md stehen
