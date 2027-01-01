# Design

## Context

Motivation: siehe proposal.md – Why. Ausgangslage im Code:

- `CustomerDetailPage` liest nur lokal (`CustomersRepository.detail`). Abo-Ereignisse baut `customerTimeline(...)`, Zahlungen stehen danach als eigene Liste (`_TxRowTile`).
- `TxSync._customer` lädt Abos, Käufe und bei Änderungen Events, aber nie das Kundenobjekt selbst.
- `CustomersDao.replaceCustomer` ersetzt den Eintrag in `RcCustomers` bei jeder Detailprüfung vollständig.
- `TxRow.subscriptionId` ist bei Abo-Zahlungen die RevenueCat-Abo-ID und damit gleich `CustomerSubscription.id`.

### Entscheidungen des Nutzers (01.01.2027)

- Alle fünf Angaben der RevenueCat-App werden übernommen. „Location“ ist dort das Land; genauer soll es wegen des Datenschutzes nicht sein.
- `last_seen_at` ist „Last Opened“.
- Eine gemeinsame Zeitleiste nach dem Vorbild der RevenueCat-App, mit „Zuletzt geöffnet“ als Eintrag.
- Zugestimmt zu: Abruf beim Öffnen mit lokaler Speicherung, Zusammenfassen doppelter Einträge, Datum mit Uhrzeit, Blöcke „Abo“ und „Nutzung“.

### Quellen

- Kundenobjekt und Limit: https://www.revenuecat.com/docs/api-v2/customer (Berechtigung `customer_information:customers:read`, 480 Anfragen pro Minute)
- Bedeutung der Angaben im Dashboard: https://www.revenuecat.com/docs/dashboard-and-metrics/customer-profile („Last Opened“ gilt für den Nutzer samt Aliassen; die Länderangabe ist das Transaktionsland, ersatzweise das Land der letzten IP)

### Live-Prüfung vom 01.01.2027

39 Zahler eines Projekts, Erstkäufe von diesem Monat bis vor mehr als 540 Tagen, rein lesend mit dem vorhandenen Key:

- `GET /customers/{id}` antwortete bei allen 39 mit 200. `last_seen_at`, `last_seen_country`, `last_seen_app_version`, `last_seen_platform` und `last_seen_platform_version` waren immer gefüllt. Laut Dokumentation dürfen sie null sein.
- `last_seen_at` ist ein Zeitpunkt in Millisekunden. Bei 3 von 13 Kunden mit Verlängerung lag die letzte Verlängerung danach; automatische Verlängerungen setzen den Wert also nicht zwingend neu. Der Nutzer hat bestätigt, dass der Wert „Last Opened“ der RevenueCat-App entspricht.
- `last_seen_country` ist ein zweistelliger Code.
- `last_seen_platform`: `iOS` (26) und `android` (13). `last_seen_platform_version`: iOS `Version 27.2.1 (Build 24B156)`, Android eine Zahl wie `37`.
- Das Land der letzten Transaktion lag bei allen 39 vor, bei einem wich es von `last_seen_country` ab.
- Es gibt kein Feld für Stadt, Region oder IP.
- `last_seen_at` stimmte bei allen 39 mit dem Wert der Audience-Abfrage überein.
- Wiederholen: Stichprobe über `audiencePreview` wie in `test/live/customer_lifecycle_probe_test.dart`, Key und Projekt aus `app/.secrets/live_test.json`, danach je Kunde `GET /customers/{id}`. Nur Häufigkeiten ausgeben, nie Kunden-IDs, Attribute oder Keys. Das damalige Skript war ein Wegwerfskript und liegt nicht im Repository.
- Ein zweites Projekt hat noch keine Zahler und war nicht prüfbar. Annahme (vom Nutzer bestätigt): Es verhält sich gleich.

## Goals / Non-Goals

**Goals:**
- Das Kundendetail erscheint ohne Warten aus dem lokalen Bestand; das Netz ergänzt nur.
- Keine zusätzlichen Anfragen im Sync.
- Die Zeitleiste entsteht in einer reinen, testbaren Funktion.

**Non-Goals:**
- Keine Änderung an der Ableitung des Kundenzustands, am Index oder an der Kundenliste.
- Keine eigene Aktualisierungslogik (Intervalle, Hintergrund) für Nutzungsdaten.

## Decisions

Zielbild der Seite (Werte beispielhaft):

```
  Abo
    Aktive Zeit, Umsatz, Verlaengerungen, Produkt, Store,
    Kunde seit, Gekuendigt am, Ende            (wie bisher)
  Nutzung
    Zuletzt geoeffnet      30.12.2026, 18:42
    Zuletzt gesehen in     ES
    Land (Store)           DE
    App-Version            2.2.8
    Plattform              iOS 27.2.1
    Stand                  01.01.2027, 10:15
  [ In RevenueCat oeffnen ]
  Zeitleiste
  o  Zuletzt geoeffnet                 30.12.2026, 18:42
  |  iOS 27.2.1 - App 2.2.8 - ES
  x  Abgelaufen (freiwillig)           12.12.2026, 09:10
  |
  $  Verlaengerung          9,99 EUR   12.11.2026, 09:10  >
  |  premium_monthly
  $  Erstkauf               9,99 EUR   12.10.2026, 09:10  >
     premium_monthly
```

### D1: Abruf beim Öffnen des Kundendetails

Jedes Öffnen löst genau einen Abruf von `GET /customers/{id}` aus. Er läuft über `RevenueCatClient.get`, also mit Pfadprüfung, Wiederholungen und Zählung im Kontingent. Bei Erfolg wird gespeichert, und die Seite liest neu aus der Datenbank. Das Repository nimmt dafür einen optionalen Abruf entgegen, den der vorhandene `rcClientProvider(projectId)` in `lib/app/providers.dart` liefert. Er wirft, wenn kein Key gespeichert ist; das zählt wie ein fehlgeschlagener Abruf. Ohne Key (getrennt mit „Daten behalten“) und im Demo-Modus gibt es keinen Abruf.

*Alternative: im Sync laden.* Verworfen: Ein unveränderter Kunde kostet heute zwei Anfragen, es wären drei. Weil nur geänderte Zahler geprüft werden, wäre „Zuletzt geöffnet“ trotzdem oft veraltet.

*Alternative: `last_seen_at` aus der Audience-Abfrage übernehmen.* Der Wert war in der Live-Prüfung gleich, die Abfrage liefert aber weder Plattform noch App-Version.

### D2: Eigene Tabelle `RcCustomerUsage`

Spalten: `project`, `app_user_id` (Primärschlüssel zusammen), `last_seen_at`, `country`, `app_version`, `platform`, `platform_version` (alle nullable) und `fetched_at`. Eine eigene Tabelle, weil `replaceCustomer` den Kundeneintrag ersetzt und die Nutzungsdaten sonst bei jeder Detailprüfung verloren gingen. Außerdem ist nur das Anlegen einer Tabelle wiederholbar, wenn Vordergrund und Hintergrundlauf gleichzeitig migrieren (siehe `RcPayerDetails`).

Die Tabelle kommt in `clearRevenueCat`, damit Trennen und das Entfernen eines Projekts sie leeren; `wipeAll` erfasst sie automatisch. Entfällt ein Kunde aus dem Bestand (kein berücksichtigter Kauf mehr), löscht `replaceCustomer` auch seine Nutzungsdaten. `changes()` beobachtet die Tabelle nicht, damit ein Abruf im Detail nicht Liste und Kacheln neu lädt.

Der Parser übernimmt nur diese fünf Felder. Alle anderen Felder des Kundenobjekts werden verworfen, `expand=attributes` wird nie angefragt.

### D3: Land der letzten Transaktion aus dem Index

„Location“ ist das Land der neuesten Transaktion des Kunden mit bekanntem Land (`RcTransactions.country`). Kein Abruf und keine neue Spalte. Ist keines bekannt, entfällt die Zeile; `last_seen_country` ersetzt es nicht, weil beide Werte Verschiedenes bedeuten. Darstellung wie in den Transaktionen: Flagge und Code.

### D4: Zeitleiste als reine Funktion mit drei Eintragsarten

`customerTimeline(...)` liefert Einträge der Arten **Ereignis**, **Zahlung** (mit `TxRow`) und **zuletzt geöffnet**, absteigend nach Zeitpunkt. Bei gleichem Zeitpunkt gilt die feste Reihenfolge: zuletzt geöffnet, Ereignis, Zahlung. Die Oberfläche zeichnet je Art eine Zeile an einer durchgehenden Linie.

Zusammenfassen:

1. **Abo-Beginn:** Gibt es mindestens eine Transaktion mit der ID des Abos, entfällt „begonnen“, wenn die früheste davon höchstens eine Stunde nach oder vor `starts_at` liegt. Sonst bleibt der Eintrag, z. B. bei einer Testphase, deren erste Zahlung Tage später folgt.
2. **Produktwechsel:** Liegt eine Zahlung für das neue Produkt höchstens eine Stunde vom Ereignis entfernt, entsteht ein Zahlungseintrag mit dem Text „Gewechselt von … zu …“. Bei mehreren gewinnt die zeitlich nächste, und jede Zahlung wird höchstens einmal verwendet. Liegt der Wechsel weiter weg (ein Wechsel kann erst zur nächsten Verlängerung wirksam werden), bleiben beide Einträge.

Andere Ereignisse werden nie zusammengefasst. Im Zweifel stehen zwei Einträge da, statt dass eine Information fehlt.

Die Zahlung zeigt Ereignistyp, Produkt, Zeitpunkt und Betrag; erstattete bleiben durchgestrichen. Erstattungen stehen am Kaufzeitpunkt, weil der Index keinen Erstattungszeitpunkt führt.

*Alternative: nach Monaten gruppieren.* Verworfen: Bei Monatsabos hätte fast jede Gruppe nur einen Eintrag.

### D5: Aufbau der Seite

Reihenfolge: Kopf, Block „Abo“ (bisherige Zeilen), Block „Nutzung“ (zuletzt geöffnet, zuletzt gesehen in, Land (Store), App-Version, Plattform, Stand), „In RevenueCat öffnen“, Zeitleiste.

Läuft der erste Abruf und liegt noch nichts vor, zeigen die vier Zeilen aus dem Kundenobjekt einen Platzhalter, damit die Seite nicht springt. Schlägt er fehl, steht dort statt der Zeilen ein Hinweis, dass die Nutzungsdaten nicht geladen werden konnten. Liegt ein älterer Stand vor, bleibt er mit seinem Zeitpunkt stehen; einen Fehlerdialog gibt es nicht.

### D6: Plattform und Systemversion aufbereiten

| Rohwerte | Anzeige |
|---|---|
| `iOS`, `Version 27.2.1 (Build 24B156)` | iOS 27.2.1 |
| `android`, `37` | Android (API 37) |
| `android`, `7.1` (keine ganze Zahl) | Android 7.1 |
| unbekannte Plattform | Rohwert, Version dahinter |
| Version fehlt | nur Plattform |

Gespeichert werden die Rohwerte, damit sich die Anzeige ohne neuen Abruf ändern lässt. Dass die Android-Zahl das API-Level ist, ist aus den gesehenen Werten (36, 37) geschlossen und wird in Task 1.1 gegen die Dokumentation geprüft.

### D7: Uhrzeit in Ortszeit

Die Zeitleiste nutzt `Formatters.dateTime`, das in die Ortszeit umrechnet. `Formatters.date` rechnet nicht um, sodass der Block „Abo“ nahe Mitternacht einen anderen Tag zeigen könnte als die Zeitleiste. Das Kundendetail übergibt deshalb auch die Datumswerte des Blocks „Abo“ in Ortszeit (`toLocal()`); `Formatters.date` selbst bleibt unverändert, weil andere Ansichten es für UTC-Tage nutzen.

### D8: Demo-Modus

Der Demo-Generator erzeugt Nutzungsdaten deterministisch aus der Kundennummer und schreibt sie in die In-Memory-Datenbank. Plattform und Store passen zusammen, `last_seen_at` liegt nie vor dem ersten Kauf und nie in der Zukunft. Einige Kunden haben ein abweichendes Land, einige keine Nutzungsdaten.

## Risks / Trade-offs

- [Felder sind laut Dokumentation nullable] → Jede Zeile entfällt einzeln, wenn ihr Wert fehlt; ohne `last_seen_at` gibt es keinen Eintrag in der Zeitleiste.
- [Der Nutzer erwartet einen Verlauf der App-Öffnungen] → Genau ein Eintrag mit eindeutigem Text „Zuletzt geöffnet“.
- [Falsch zusammengefasste Einträge] → Enge Grenze von einer Stunde und gleiches Abo bzw. Produkt; Tests für Testphase, verzögerten Wechsel und mehrere Abos.
- [Schnelles Blättern durch viele Kunden während eines Syncs] → Eine Anfrage je Öffnen; 429 behandelt der Client wie bisher, die Seite bleibt benutzbar.
- [Kunde verlässt die Seite vor der Antwort] → Die Antwort darf gespeichert werden, aber keine geschlossene Seite ansprechen.
- [Neue personenbezogene Daten der Kunden des Nutzers] → Nur fünf Felder, nur das Land, gleiche Löschregeln wie der Kundenbestand, Datenschutztexte im selben Change.

## Migration Plan

- Schema-Version 7 legt nur `RcCustomerUsage` an. Bestehende Daten bleiben, es gibt kein Nachladen; die Werte entstehen beim ersten Öffnen eines Kunden.
- Rollback: Die Tabelle bleibt ungenutzt.
- Die Datenschutzerklärung der Website geht spätestens mit dem App-Update online.
