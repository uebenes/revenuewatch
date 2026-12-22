# Proposal

## Why

RevenueWatch zeigt bisher Kennzahlen und einzelne Transaktionen, aber keine Kunden. Wer gerade ein aktives Abo hat, wer gekündigt hat (und noch bis zum Periodenende Zugang hat) und wie lange Kunden aktiv waren, lässt sich in der App nicht beantworten. Seit `audience-based-payer-sync` kennt die App alle zahlenden Kunden und lädt deren Abos und Events ohnehin. Diese Daten lassen sich deshalb ohne nennenswerte zusätzliche API-Last als Kundensicht nutzen. Das gibt der App eine neue Qualität: Sie zeigt nicht nur, wie viel Umsatz da ist, sondern auch, von wem er kommt und wer verloren zu gehen droht.

## What Changes

- **Einstieg:** ein kleiner Button „Kunden“ ganz oben in der RevenueCat-Übersicht (über den Kennzahl-Karten). Er öffnet die Unterseite Kunden innerhalb des Bereichs RevenueCat, wie die Detailseiten der Kennzahlen; die Tab-Navigation bleibt sichtbar. Es gibt **keine** neue Unteransicht, der Umschalter bleibt Übersicht | Transaktionen.
- **Unterseite Kunden:**
  - Kacheln mit der Zahl der Kunden je Zustand; ein Tipp auf eine Kachel filtert die Liste.
  - Kundenliste mit Filtern (Zustand, Produkt, Store, Suche über die `app_user_id`) und Sortierung (Umsatz, aktive Zeit, letzter Kauf).
  - Zustände: **aktiv**, **gekündigt, läuft noch** (bis Periodenende), **Zahlungsproblem** (Grace Period mit Zugang bzw. Billing Retry ohne Zugang), **pausiert**, **abgelaufen** (Grund freiwillig, Zahlungsfehler oder unbekannt), **nur Einmalkauf**. Testphase ist ein Zusatzmerkmal, kein eigener Zustand.
- **Kundendetail** (Unterseite, Tipp auf einen Kunden): komplette Kundenhistorie mit Zustand, aktiver Zeit, Umsatz, Anzahl Verlängerungen, Zeitleiste aller Abos mit Produktwechseln, Kündigungen, Wiederaufnahmen und Zahlungsproblemen sowie allen Transaktionen des Kunden aus dem Index. Dazu ein Button „In RevenueCat öffnen“, der den Kunden im RevenueCat-Dashboard öffnet.
- **Mögliche Auswertungen** im selben Rahmen (beim Schreiben der Specs entscheiden, ob in diesem Change oder später):
  - bald endende Abos (gekündigt, noch aktiv, nach Ablaufdatum sortiert),
  - Kündigungsgründe je Zeitraum (freiwillig, Zahlungsfehler, unbekannt),
  - Verteilung der aktiven Zeit (unter 1 Monat, 1–3, 3–12, über 12 Monate).
- Die ganze Kundensicht ist **kostenlos** (kein Premium).
- Die `app_user_id` wird lokal gespeichert und angezeigt, damit der Nutzer einen Kunden in RevenueCat wiederfindet. Sie verlässt das Gerät nur als Teil des Dashboard-Links, den der Nutzer selbst öffnet.
- E-Mail-Adressen und Subscriber-Attribute werden weiterhin weder gespeichert noch angezeigt.
- Abos der Zahler und die für den Lebenszyklus nötigen Events werden als eigener lokaler Bestand gespeichert statt nur als JSON an den Transaktionszeilen.

## Ableitung der Zustände (Ergebnis der Doku-Prüfung, Dezember 2026)

Grundlage ist das v2-Abo-Objekt ([Subscription Data Model](https://www.revenuecat.com/docs/api-v2/subscription-data-model)):

- `status`: `trialing`, `active`, `in_grace_period`, `in_billing_retry`, `paused`, `expired`, `unknown`, `incomplete`. Laut Doku entscheidet `gives_access` über den Zugang, und weitere Werte können hinzukommen.
- `auto_renewal_status`: `will_renew`, `will_not_renew`, `will_change_product`, `will_pause`, `requires_price_increase_consent`, `has_already_renewed`.
- Zeitpunkte: `starts_at`, `current_period_ends_at`, `ends_at`.
- Ein erneutes Abo nach dem Ablauf und ein Produktwechsel (außerhalb der Testphase) erzeugen jeweils ein **neues** Abo-Objekt.
- Das Abo-Objekt hat keinen Zeitpunkt der Kündigung, keinen Kündigungsgrund und keine Zahl der Verlängerungen. Diese kommen aus den Events des Kunden (`CANCELLATION` mit `cancel_reason`, `UNCANCELLATION`) und aus den `RENEWAL`-Zeilen des Index.

Zuordnung je Abo (die erste passende Regel gilt):

| `status` | `auto_renewal_status` | Zustand |
|---|---|---|
| `in_grace_period` | beliebig | Zahlungsproblem (mit Zugang) |
| `in_billing_retry` | beliebig | Zahlungsproblem (ohne Zugang) |
| `paused` | beliebig | pausiert |
| `active`, `trialing` | `will_not_renew`, `requires_price_increase_consent` | gekündigt, läuft bis `current_period_ends_at` |
| `active`, `trialing` | `will_renew`, `has_already_renewed`, `will_change_product`, `will_pause` | aktiv |
| `expired` | beliebig | abgelaufen, mit Grund (s. u.) |
| `unknown`, `incomplete`, unbekannter Wert | – | nach `gives_access`: aktiv bzw. abgelaufen |

- `trialing` setzt zusätzlich das Merkmal Testphase.
- Grund des Ablaufs aus dem letzten Kündigungs-Event vor dem Ablauf: `BILLING_ERROR` → Zahlungsfehler; `UNSUBSCRIBE`, `PRICE_INCREASE` → freiwillig; sonst oder ohne Event → unbekannt. Ein späteres `UNCANCELLATION` hebt eine Kündigung auf. Dasselbe Event liefert den Zeitpunkt der Kündigung.
- Je Kunde: Hat er ein Abo mit Zugang, bestimmt dieses den Zustand, sonst das zuletzt beendete. Ohne Abos, aber mit Käufen gilt „nur Einmalkauf“.
- Aktive Zeit: Die Zeiträume aller Abos (`starts_at` bis Ende bzw. heute) werden zusammengelegt, wo sie sich überschneiden oder direkt aneinander anschließen. So unterbricht ein Produktwechsel die Laufzeit nicht.
- Vorgeschlagen: Kacheln und Listen stammen beide aus dem lokalen Bestand, damit die Zahlen der Kacheln mit den Listen übereinstimmen und offline verfügbar sind. Die `stats` der Audience-Abfrage werden höchstens zum Abgleich genutzt. Beim Design bestätigen.

## Vor dem Festschreiben live zu prüfen

1. Liefert `/customers/{id}/events` auch ältere Kündigungs- und Ablauf-Events, oder gibt es eine Aufbewahrungsgrenze?
2. Ist `cancel_reason` bei Kündigungen immer gesetzt? Welche Werte kommen tatsächlich vor (App Store und Play Store)?
3. Form des Dashboard-Links für einen Kunden, vermutlich `https://app.revenuecat.com/customers/{project_id}/{app_user_id}`.
4. Wie sehen Produktwechsel und Wiederaufnahmen in echten Daten aus (Abfolge der Abo-Objekte und Events)?

## Capabilities

### New Capabilities

- `revenuecat-customers`: Kundensicht des verbundenen Projekts: Unterseite Kunden mit Kacheln, Liste, Filtern und Sortierung, Ableitung der Zustände, aktive Zeit, Kundendetail mit kompletter Historie, Link ins RevenueCat-Dashboard und die Regeln zur Kundenkennung (`app_user_id` lokal, keine E-Mail-Adressen und Attribute).

### Modified Capabilities

- `revenuecat-overview`: Button „Kunden“ ganz oben in der RevenueCat-Übersicht.
- `revenuecat-transactions`: Abos und Lebenszyklus-Events der Zahler werden als eigener Bestand gespeichert; die Transaktionsdetails verlinken auf den Kunden. Die Regel zur Datenminimierung aus `audience-based-payer-sync` wird um die erlaubte Speicherung der `app_user_id` ergänzt.
- `app-shell`: Die Unterseiten Kunden und Kundendetail öffnen sich innerhalb des Bereichs RevenueCat ohne die Tab-Navigation zu verdecken und werden bei der Wiederherstellung des zuletzt gewählten Bereichs berücksichtigt (beim Schreiben der Specs prüfen, ob die bestehenden Anforderungen das schon abdecken).
- `demo-mode`: Demo-Daten für die Kundensicht, falls die Demo-Spec dafür Anforderungen braucht (beim Schreiben der Specs prüfen).

## Impact

- Abhängigkeit: setzt `audience-based-payer-sync` voraus (vollständige und aktuelle Zahlerliste).
- Code: neue Tabelle(n) für Abos, Lebenszyklus-Events bzw. Kunden und Schema-Migration in `app/lib/data/database.dart`, Speicherung in `app/lib/sources/revenuecat/tx_sync.dart`, Ableitung der Zustände in `app/lib/domain/`, neues Feature-Modul unter `app/lib/features/`, Button in `app/lib/features/revenuecat/revenuecat_screen.dart`, Demo-Daten in `app/lib/repositories/demo_repositories.dart`.
- API: keine neuen Endpunkte; Abos und Events werden bereits abgerufen.
- Datenschutz: Die `app_user_id` wird bisher nur intern im Sync-Zustand gehalten und künftig auch in einem eigenen Bestand gespeichert und angezeigt; sie bleibt auf dem Gerät. Anzupassen bzw. zu prüfen: `app/docs/PRIVACY.md` (Tabelle der Daten, Zeile „Lokaler Cache“), die Datenschutzerklärung der Website `website/src/content/legal/privacy/{de,en,nl}.md` (Abschnitte RevenueCat-Verbindung und lokale Speicherung nennen bisher nur Kennzahlen und Transaktionen) sowie die Store-Angaben (App Privacy, Data Safety).
- Texte: neue Bildschirme in allen 14 Sprachdateien `app/lib/l10n/app_*.arb`.
