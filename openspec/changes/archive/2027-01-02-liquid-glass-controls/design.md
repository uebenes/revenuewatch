# Design

## Context

Motivation und Umfang stehen in proposal.md, das geforderte Verhalten in specs/app-shell/spec.md. Für den Ansatz ist wichtig:

- `FloatingNav` (`app/lib/app/shell.dart`) legt eine `NavigationBar` auf einen `BackdropFilter` (Sigma 30). Acht Testdateien suchen nach `NavigationBar`. `_SizeReporter` misst das Dock.
- `RoundGlassButton` (`glass.dart`) ist die gemeinsame Basis von `TuneButton`, `ShareButton`, Zurück und Info.
- Der Kopf von RevenueCat und AdMob liegt fest über der Liste, dahinter ist nur der Farbverlauf von `GlassBackground`. Auf der RevenueCat-Detailseite und in der AdMob-Analyse scrollen die Schaltflächen in der Liste mit.
- Schalter: dreimal `SwitchListTile`, zweimal `Switch`.
- `glassOpaque(context)` liefert den deckenden Rückfall bei „Bewegung reduzieren“.
- Flutter 3.47.8, Android ab API 24 (ältere Geräte laufen mit Impeller über OpenGL ES), iOS ab 15.

Die Angaben zu den Paketen stammen aus Quelltext, Changelog und Issues (Stand 2027-01-02), nicht aus Gerätetests.

## Goals / Non-Goals

**Goals:**
- Paketaufrufe an wenigen Stellen bündeln, damit ein Austausch oder Rückbau klein bleibt.
- Bestehende Bedienlogik und Semantik behalten; das Paket liefert nur das Material.

**Non-Goals:**
- Eigene Shader.
- Automatische Erkennung schwacher Geräte zur Laufzeit.

## Decisions

### 1. `liquid_glass_easy`, fest auf 5.2.0
Das Paket hat stabile Releases, nutzt normale Fragment-Shader, braucht nur `meta` und bringt eine Linse samt Rückfall ohne Shader mit. Die Version wird exakt festgelegt, weil in kurzer Folge neue Versionen mit geänderten Standardwerten erscheinen.

*Alternative:* `liquid_glass_renderer` 1.0.0-dev.3. Verworfen: nur Vorabversionen, benötigt das experimentelle `flutter_gpu` und hat ein offenes Issue (#265) zu Hängern beim App-Start auf Android mit OpenGL ES.
*Alternative:* eigener Shader. Verworfen wegen des Pflegeaufwands über Metal, Vulkan und OpenGL ES.

### 2. Eine gemeinsame Glasfläche `GlassLens` in `glass.dart`
`GlassLens` kapselt `LiquidGlassLens` samt Farben aus `RwColors` und entscheidet über die Stufe:

| Bedingung | Darstellung |
|---|---|
| `glassOpaque(context)` | deckende Fläche wie heute, kein Paket-Widget |
| innerhalb eines `Scrollable` (`Scrollable.maybeOf`) | `liteGlass: true`: Tönung, Weichzeichnung, Lichtkante, kein Shader |
| sonst | Linse mit Shader; ohne Shader-Unterstützung fällt das Paket selbst auf Lite Glass zurück |

Lite Glass in Listen ist nötig, weil Androids Overscroll die Liste in eine eigene Textur zeichnet. Eine Shader-Linse läse dort laut Paketdoku Schwarz. Die Erkennung über `Scrollable` erspart einen Parameter, den man an neuen Stellen vergessen könnte. `LiquidGlassEngine.liteGlassOnSkia` wird beim Start gesetzt; das betrifft vor allem die Testumgebung und verhindert dort Bildschirmaufnahmen.

### 3. Navigation behält `NavigationBar`
In `FloatingNav` ersetzt `GlassLens` nur `BackdropFilter`, Rahmen und Füllung. Breitenberechnung, Schlüssel (`nav-wrap`, `nav-pill`), Schatten und Textskalierung bleiben.

*Alternative:* `LiquidGlassTabBar` mit gleitender Pille. Vom Nutzer wegen des Aufwands abgelehnt: keine Semantik, feste Breite, Umbau von Dock und Tests.

Die Weichzeichnung sinkt auf Sigma 4, sonst ist die Brechung nicht zu sehen. Den Kontrast trägt dann die Tönung. Maßgeblich ist der ungünstigste Inhalt, eine voll gefüllte Fläche (aktiver Chip, Balken): Dafür braucht es 84 % Deckkraft (dunkel `#121215`, hell Weiß). Auf der ganzen Fläche würde das die Brechung verdecken. Die Tönung liegt deshalb in zwei Lagen: `navEdge` (28 %) überall und `navCore` nur im Inneren, unter Symbolen und Beschriftungen. Der klarere Randstreifen ist oben und unten 3 px und seitlich bis 9 px breit; er schrumpft, wenn die Beschriftungen bei schmalem Gerät oder großer Schrift näher an den Rand rücken. Im Zweifel geht Kontrast vor Durchsicht.

### 4. Eigener Schalter `GlassSwitch` aus Bausteinen des Pakets
`GlassSwitch` besitzt Gesten, Zustand und Semantik selbst. Aus dem Paket kommt nur die Linse (`LiquidGlassLens`) für den Griff. Die Spur ist selbst gezeichnet, weil das Paket `LiquidGlassSwitchTrack` nicht exportiert.

- **Gesten:** Tipp- und waagerechte Zieherkennung wie beim Material-Schalter. Senkrechtes Wischen gewinnt dadurch die umgebende Liste.
- **Zustand:** Der übergebene `value` bestimmt die Ruheposition. `onChanged` wird beim Loslassen höchstens einmal aufgerufen, und nur bei abweichendem Wert. Ändert der Aufrufer `value` nicht, gleitet der Griff zurück. Während die Authentifizierung der App-Sperre läuft, steht der Schalter also auf Aus.
- **Griff:** in Ruhe deckend weiß, beim Berühren wächst er zu einer klaren Linse und folgt dem Finger. In Ruhe ist keine Linse aktiv und es entstehen keine Kosten. Die Shader-Linse ist auch in Listen zulässig, weil sie nur während der Berührung sichtbar ist und die Spur direkt hinter ihr liegt. Beginnt die Liste zu scrollen, entfällt die Linse sofort, damit sie im Overscroll unter Android nicht Schwarz liest. `honorBackdropAlpha` wirkt nur ohne Impeller.
- **Bedienung:** 44 px hohe Trefferfläche, Semantik als Schalter mit Zustand und Tipp-Aktion, `HapticFeedback.lightImpact` bei einer ausgelösten Änderung.
- **Farben:** An = `RwColors.up`, Aus = `RwColors.chip`, wie im heutigen `switchTheme`.
- **Bewegung reduzieren:** der bisherige Material-`Switch`. `switchTheme` bleibt dafür bestehen.

Für die Einstellungen ersetzt `GlassSwitchTile` (`ListTile` mit `GlassSwitch`, `MergeSemantics`, Tipp auf die ganze Zeile) das `SwitchListTile`. Die vorhandenen Schlüssel bleiben.

*Alternative:* den fertigen `LiquidGlassSwitch` verwenden. Verworfen: Er gewinnt jede Berührung sofort gegen die umgebende Liste (`LiquidGlassEagerPanGestureRecognizer`) und schaltet nach längerem Halten beim Loslassen immer um. Ein senkrechtes Wischen, das auf dem Schalter beginnt, würde also nicht scrollen, sondern die Einstellung ändern. Alle fünf Schalter liegen in Listen. Außerdem führt er seinen Zustand selbst, meldet Änderungen schon beim Ziehen, hat keine Semantik und ist 28 px hoch. Von außen ließe sich davon nur ein Teil korrigieren.

### 5. Gerätetest vor dem restlichen Umbau
Zuerst wird nur die Navigation umgebaut und auf Geräten geprüft, denn dort liegen die größten Unbekannten: Bildrate und die Darstellung neben dem AdMob-Banner (Platform View) auf iOS. Die Stufe der Navigation ist eine einzelne Konstante. Fällt die Prüfung durch, bekommt die Navigation Lite Glass auf beiden Plattformen; der Rest bleibt wie geplant. Weil nur die Konstante betroffen ist, hängen Kopf-Schaltflächen und Schalter nicht vom Ergebnis ab. Die Abweichung wird hier und in der Spec festgehalten.

**Ergebnisse (2027-01-02):**

- *Android-Emulator* (Pixel 9 Pro Fold, API 37, Impeller über OpenGL ES), Telefonformat 1080 × 2424, Hell und Dunkel, mit Werbebanner: bestanden. Die Brechung ist weder gespiegelt noch versetzt, am Banner gibt es keine falschen Flächen. Gemessener Kontrast nicht gewählter Beschriftungen gegen den ungünstigsten Glaspixel daneben, über Kennzahlkarten mit Kurven, Beträgen und Schaltern: mindestens 5,98 : 1 (hell) und 6,19 : 1 (dunkel). Rechnerisch über voll gefüllten Flächen mindestens 4,5 : 1 (`theme_test.dart`).
- *Prüfliste im Emulator* (Release-Build, außer TalkBack mit Sprachausgabe): bestanden. Kaltstart ohne Umspringen des Glases, Seitenwechsel und gezogene Zurück-Geste ohne Flackern oder Versatz, Überziehen ohne schwarze Kopf-Schaltflächen, alle fünf Schalter, Scrollen ab einem Schalter, abgelehnte App-Sperre (Gerät ohne Bildschirmsperre), „Animationen entfernen“. Android meldet jeden Schalter als einen Knoten mit Beschriftung und Zustand.
- *Xiaomi 12* (echtes Gerät, Sichtprüfung durch den Nutzer): sieht gut aus, keine Auffälligkeiten gemeldet. Das Gerät zählt nicht zu den schwachen.
- *iOS* (Sichtprüfung durch den Nutzer, Werbebanner sichtbar): sieht gut aus, keine Auffälligkeiten gemeldet.
- *Bewusst verzichtet* (Entscheidung des Nutzers): Messung der Rasterzeiten und Test auf einem schwachen Android-Gerät, Screenshots vom iPhone, Durchgang mit Sprachausgabe (TalkBack, VoiceOver). Ruckelt die Navigation später auf einem schwachen Gerät, ist Lite Glass über `navLiteGlass` der Ausweg.
- Die Navigation behält damit die Shader-Linse (`navLiteGlass = false`).

## Risks / Trade-offs

- [Ruckeln auf schwachen Android-Geräten; Issue #35 meldet unter 90 fps auf einem Galaxy A17] → Prüfung nach Entscheidung 5, Ausweg Lite Glass.
- [Falsche oder doppelte Tönung neben dem Werbebanner auf iOS, bisher ungeklärt] → Prüfung mit sichtbarem Banner, gleicher Ausweg.
- [Gespiegelte Brechung auf OpenGL ES, laut Changelog behoben] → Prüfung im Android-Emulator, der OpenGL ES nutzt.
- [Geringere Weichzeichnung verschlechtert die Lesbarkeit] → kräftigere Tönung, Prüfung in Hell und Dunkel über Diagramm und Liste.
- [Glas der Konfigurations-Schaltfläche fällt kaum auf, weil nur der Farbverlauf dahinter liegt] → bewusst akzeptiert; ein schwebender Kopf wäre ein eigener Change.
- [Goldens zeigen nur Lite Glass, weil die Testumgebung keinen Shader nutzt] → Shader-Glas wird über die Geräteliste in `TESTING.md` geprüft.
- [Glas der Kopf-Schaltflächen flackert oder versetzt sich beim Seitenwechsel, besonders bei der Zurück-Geste mit Vorschau auf Android] → eigener Punkt der Geräteprüfliste, Ausweg Lite Glass für Kopf-Schaltflächen.
- [Beim ersten Glas nach dem Start ist der Shader noch nicht geladen; das Paket zeigt kurz Lite Glass] → beim Gerätetest auf sichtbares Umspringen achten.
- [Paket wird im Kern von einer Person gepflegt] → Kapselung in `GlassLens` und `GlassSwitch`, feste Version.

## Migration Plan

Keine Datenmigration. Rückbau: `GlassLens` auf `BackdropFilter` und `GlassSwitch` auf `Switch` umstellen und die Abhängigkeit entfernen; die Aufrufstellen bleiben dabei unverändert.
