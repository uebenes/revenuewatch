# Lokalisierung

RevenueWatch unterstützt zwölf Sprachen: de, en, fr, es, pt_BR, it, nl, pl, tr, ja, ko und zh_Hans.
Die Referenz ist `lib/l10n/app_en.arb`. Nur dort stehen die Beschreibungen (`@schlüssel`) und die Platzhalter-Metadaten.

## Dateien

| Datei | Zweck |
|---|---|
| `lib/l10n/app_en.arb` | Referenz: alle Schlüssel, Beschreibungen, Platzhalter |
| `lib/l10n/app_<sprache>.arb` | Übersetzungen, gleiche Schlüssel und Platzhalter wie en |
| `lib/l10n/app_pt.arb`, `app_zh.arb` | **Generierte Kopien** von `pt_BR` bzw. `zh_Hans`. gen-l10n verlangt zu jeder Regionalsprache eine Basissprache. Nicht von Hand bearbeiten. |
| `lib/l10n/generated/` | Ausgabe von `flutter gen-l10n` |
| `tool/check_arb.dart` | Prüft fehlende oder überzählige Schlüssel, abweichende Platzhalter, leere Texte und ob die Kopien aktuell sind. Läuft in der CI und lässt den Build fehlschlagen. |
| `tool/sync_arb_copies.dart` | Schreibt `app_pt.arb` und `app_zh.arb` neu |

## Ablauf für einen neuen Text

1. Schlüssel mit englischem Text und `@schlüssel.description` in `app_en.arb` eintragen. Platzhalter mit Typ beschreiben, wenn es keine Strings sind.
2. Den Text in **allen** anderen ARB-Dateien ergänzen (zuerst `app_de.arb`).
3. `dart run tool/sync_arb_copies.dart`, danach `flutter gen-l10n`.
4. `dart run tool/check_arb.dart` muss „12 Sprachen vollständig“ melden.
5. `flutter test test/l10n` startet die App in allen Sprachen und findet zu lange Texte (Überläufe).

## Regeln

- **Platzhalter** (`{count}`, `{time}` …) und ICU-Schlüsselwörter (`plural`, `=1`, `few`, `many`, `other`) bleiben unverändert. Nur der Text darum herum wird übersetzt.
- **Plural:** Polnisch nutzt `=1`/`few`/`many`/`other`. Japanisch, Koreanisch und Chinesisch brauchen nur `other`.
- **Prozentzeichen:** Die Stellung folgt der Sprache, z. B. tr `%{percent}`, ko/zh `{percent}%`, sonst `{percent} %`.
- **Ton:** Persönlich und knapp. de, nl, pl, es und pt_BR duzen („du“, „je“, „tú“, „você“). fr nutzt „vous“, it den neutralen Imperativ (tu-Form). ja, ko und zh_Hans verwenden die übliche höfliche Form.
- Zahlen, Datum und Währung **nie** im Text formatieren. Das erledigen die Formatierer (`lib/core/format.dart`) mit dem App-Locale.
- Kurze Labels (Tabs, Chips, Kacheln) möglichst knapp halten. Bei 360 dp Breite und 200 % Schrift darf nichts überlaufen.

## Glossar

Produkt- und Markennamen werden nie übersetzt: RevenueWatch, RevenueCat, AdMob, App Store, Google Play, Face ID, Premium.

| Begriff (en) | Bedeutung | Übersetzungshinweis |
|---|---|---|
| MRR | Monthly recurring revenue, Bestandswert am Periodenende | Label ausgeschrieben mit Abkürzung in Klammern („Monatlich wiederkehrender Umsatz (MRR)“); die Abkürzung bleibt |
| ARR | Annual recurring revenue, MRR × 12 | wie MRR; als Hochrechnung beschreiben, nicht als Prognose |
| ARPU | Revenue per user (30 Tage, Kohorte) | Abkürzung nur in Beschreibungen; Label übersetzen („Umsatz pro Nutzer“) |
| eCPM | Einnahmen je 1.000 Impressionen | Abkürzung beibehalten |
| CTR | Click-through rate | beibehalten (tr: „TO“, zh: „点击率“ üblich) |
| Match rate | erfüllte Anfragen ÷ Anfragen | fachüblich übersetzen (de „Abgleichsrate“, fr „taux de correspondance“) |
| Show rate | Impressionen ÷ erfüllte Anfragen | fachüblich übersetzen |
| Churn rate | Netto-Verlust bezahlter Abos ÷ Abos am Periodenanfang | fr „taux d'attrition“, es „tasa de cancelación“, pt „taxa de churn“ |
| Gross revenue | Umsatz nach Erstattungen laut RevenueCat | „Brutto“ |
| Net (model) | Schätzung mit MwSt. und Store-Gebühr | Immer als **Modell** kennzeichnen, nie als Auszahlung |
| VAT | Umsatzsteuer | landesüblicher Begriff (MwSt., TVA, IVA, btw, KDV, 付加価値税, 부가세, 增值税) |
| Store fee | Provision des Stores | „Store-Gebühr“, „commission du store“ … |
| Report currency | Währung der RevenueCat-Abfragen | „Berichtswährung“ |
| Paying customers / completing history | Aktualisierung der Zahler bzw. Vervollständigung der Transaktionshistorie | einheitlich übersetzen; kein „Sync“-Fachjargon in der Oberfläche |
| Secret API key (v2) | geheimer RevenueCat-Schlüssel | „secret“ nie mit „private“ verwechseln |
| Public SDK key | öffentlicher SDK-Schlüssel (nicht nutzbar) | Gegensatz zu „secret“ erhalten |
| Publisher ID | AdMob-Publisher-Kennung | fr „éditeur“, es „editor“, ja „パブリッシャー“ |
| Provisional | AdMob-Tage, die sich noch ändern können | „vorläufig“ |
| Cohort | Gruppe nach Erstkontakt-Datum | fachüblich (Kohorte, cohorte, 同期群, 코호트) |
| DEMO | Kennzeichnung synthetischer Daten | Großschreibung beibehalten (ja „デモ“, ko „데모“, zh „演示“) |

## Prüfung durch Muttersprachler

Die Übersetzungen außer de/en wurden maschinell vorbereitet. Vor dem Release müssen Muttersprachler sie prüfen (`app-store-release` 6.1). Dabei gilt:

- Bildschirmfotos im Demo-Modus je Sprache durchgehen (Fokus auf gekürzte Texte).
- Korrekturen in der jeweiligen ARB-Datei vornehmen, danach die Schritte 3–5 oben wiederholen.
