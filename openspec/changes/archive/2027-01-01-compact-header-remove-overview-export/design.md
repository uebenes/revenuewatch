# Design

## Context

Alle vier Hauptbereiche verwenden `LargeTitleHeader` (`app/lib/features/common/header.dart`): eine 52 px hohe Aktionszeile, darunter Titel (32 px Schrift) und Meta-Zeile. Die Aktionszeile ist auch ohne Aktionen vorhanden. In RevenueCat, AdMob und Einstellungen steht der Kopf fest über dem Inhalt (`AreaTab` in `app/lib/app/tabs.dart`), in der Übersicht scrollt er mit. Motivation: siehe proposal.md.

## Goals / Non-Goals

**Goals:**

- Eine Änderung am gemeinsamen Kopf statt Sonderfällen je Bereich.
- Titel aller Bereiche auf gleicher Höhe, mit und ohne Aktionen.

**Non-Goals:**

- Mitscrollender oder einklappender Kopf in RevenueCat und AdMob.
- Änderungen an Umschalter, Meta-Zeile, Detail-Kopf (`DetailHeader`) oder Verbindungsseiten.

## Decisions

**1. Titel und Aktionen in einer Zeile.** Der Titel füllt links den freien Platz, rechts folgen Aktionen und ganz rechts das DEMO-Kennzeichen, vertikal mittig. Die Zeile ist mindestens 44 px hoch, auch ohne Aktionen: Das hält die Trefferfläche ein und die Titel beim Tab-Wechsel auf gleicher Höhe. Aus bisher rund 96 px für Aktionszeile und Titel werden rund 46 px.
Alternative: Symbol in die Meta-Zeile oder neben den Umschalter. Verworfen, weil die Meta-Zeile bei Fehlern umbricht und der Umschalter den Platz für lange Beschriftungen braucht.

**2. Titel verkleinern statt umbrechen.** Der Titel wird einzeilig gesetzt und nur bei Platzmangel herunterskaliert (`FittedBox` mit `BoxFit.scaleDown`). „RevenueCat“ und „Einstellungen“ sind einzelne Wörter und brächen sonst mitten im Wort um.
Alternativen: Abschneiden mit Auslassungspunkten (Titel unvollständig) oder Aktionen bei Platzmangel in eine eigene Zeile (mehr Höhe, mehr Logik).

**3. Übersichts-Export vollständig entfernen.** Button, `_exportCsv`, `buildOverviewCsv` und `OverviewCsvRow` entfallen, ebenso die nur dafür nötigen Importe und Tests. `ShareButton`, `buildCsv`, `csvFileName`, `shareCsv` und `rcCsvBasis` bleiben für Detailseiten und AdMob-Analyse.

## Risks / Trade-offs

- [Bei sehr großer Systemschrift wächst der Titel nicht voll mit] → Er bleibt vollständig lesbar und ist für Screenreader unverändert eine Überschrift.
- [Der Titel sitzt dicht unter der Statusleiste] → Sichtprüfung im Emulator; `SafeArea` bleibt unverändert.
- [Screenshots und Website-Text zeigen den alten Stand] → Bewusst ausgeklammert, siehe proposal.md.
