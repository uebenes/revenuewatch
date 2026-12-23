## ADDED Requirements

### Requirement: Kennzahlkarten über mehrere Projekte
Sind mehrere Projekte einbezogen, MUST jede summierbare Kennzahlkarte der RevenueCat-Übersicht die Summe über alle einbezogenen Projekte zeigen. Die Karten Churn-Rate und Umsatz pro Nutzer MUST statt eines Werts den Hinweis „je Projekt“ zeigen und beim Antippen die Detailseite mit dem ersten einbezogenen Projekt öffnen. Fehlt der Wert eines Projekts, gilt „Teilsummen bei fehlenden Projektwerten“.

#### Scenario: Umsatz-Karte mit zwei Projekten
- **WHEN** zwei Projekte einbezogen sind und in den letzten 28 Tagen 700 € bzw. 500 € Umsatz hatten
- **THEN** zeigt die Umsatz-Karte 1.200 €

#### Scenario: Churn-Karte mit mehreren Projekten
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer die RevenueCat-Übersicht öffnet
- **THEN** zeigt die Karte Churn-Rate „je Projekt“ ohne Wert und ohne Sparkline

#### Scenario: Ein Projekt fällt aus
- **GIVEN** zwei Projekte sind einbezogen, und für die Umsatz-Karte liegt ein gültiger Stand von gestern vor
- **WHEN** der Abruf für eines der Projekte fehlschlägt
- **THEN** verwendet die Umsatz-Karte für dieses Projekt den Stand von gestern, kennzeichnet die Karte als veraltet und nennt das betroffene Projekt

#### Scenario: Projekt ohne gespeicherten Stand fällt aus
- **GIVEN** zwei Projekte sind einbezogen, und für Projekt B liegt noch kein Stand vor
- **WHEN** der Abruf für Projekt B fehlschlägt
- **THEN** zeigt die Umsatz-Karte den Umsatz von Projekt A als Teilsumme mit dem Hinweis „ohne Projekt B“

### Requirement: Summe über Projekte nur für summierbare Kennzahlen
Über mehrere Projekte MUST die App nur Bruttoumsatz, Netto-Modell, Neue Kunden, Aktive Kunden, MRR und Aktive zahlende Abos zusammenfassen, und zwar Punkt für Punkt als Summe der Projektwerte. Churn-Rate und Umsatz pro Nutzer MUST NOT über Projekte summiert, gemittelt oder neu berechnet werden.

#### Scenario: MRR zweier Projekte
- **WHEN** Projekt A am Periodenende einen MRR von 300 € und Projekt B einen von 200 € hat
- **THEN** zeigt „Alle Projekte“ für diesen Punkt einen MRR von 500 €

### Requirement: Teilsummen bei fehlenden Projektwerten
Fehlt für einen Punkt oder eine Karte der Wert einzelner einbezogener Projekte, MUST die App die Summe der vorhandenen Projektwerte als Teilsumme zeigen. Eine Teilsumme MUST als unvollständig gekennzeichnet sein und beim Ablesen die fehlenden Projekte nennen; fehlende Werte zählen nicht als 0. Ein Delta zur Vorperiode MUST auch für eine Teilsumme erscheinen, ohne zusätzlichen Hinweis am Delta. Fehlen alle Projektwerte, ist der Punkt eine Lücke.

#### Scenario: Unvollständiger Punkt eines Projekts
- **GIVEN** Projekt A hat für einen Tag 40 € Umsatz
- **WHEN** RevenueCat diesen Tag für Projekt B als unvollständig markiert
- **THEN** zeigt „Alle Projekte“ für diesen Tag 40 € als unvollständig, und beim Ablesen steht „ohne Projekt B“

#### Scenario: Kein Projekt liefert einen Wert
- **WHEN** für einen Tag keines der einbezogenen Projekte einen vollständigen Wert hat
- **THEN** ist dieser Tag in „Alle Projekte“ eine Lücke

#### Scenario: Kopfwert aus Teilsumme
- **GIVEN** auf der Detailseite Umsatz ist „Alle Projekte“ gewählt, und für Projekt B fehlen im Zeitraum Tage
- **WHEN** die Seite den Kopfwert zeigt
- **THEN** ist der Kopfwert als unvollständig gekennzeichnet und zeigt das Delta zur Vorperiode ohne zusätzlichen Hinweis

### Requirement: Projektfilter auf Detailseiten
Sind mehrere Projekte einbezogen, MUST jede Detailseite als ersten Filter das Projekt anbieten. Für summierbare Kennzahlen MUST „Alle Projekte“ der Standard sein. Für Churn-Rate und Umsatz pro Nutzer MUST „Alle Projekte“ nicht wählbar sein, und die Seite MUST mit dem ersten einbezogenen Projekt öffnen. Die Projektwahl gilt nur auf dieser Seite und wird beim Verlassen zurückgesetzt.

#### Scenario: Umsatz eines Projekts
- **WHEN** der Nutzer auf der Detailseite Umsatz das Projekt B wählt
- **THEN** zeigen Kopfwert, Kurve, Statistik und Vorperiode nur den Umsatz von Projekt B

#### Scenario: Churn-Rate bei mehreren Projekten
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** ist ein einzelnes Projekt gewählt, und „Alle Projekte“ wird nicht angeboten

#### Scenario: Wechsel von Umsatz auf Churn
- **GIVEN** auf der Detailseite Umsatz ist „Alle Projekte“ gewählt
- **WHEN** der Nutzer die Detailseite Churn-Rate öffnet
- **THEN** zeigt sie die Rate des ersten einbezogenen Projekts und nennt dessen Namen

## MODIFIED Requirements

### Requirement: Filter Store, Land und Produkt
Die Detailseite MUST Filter nach Store, Land und Produkt anbieten, deren Werte die App von RevenueCat bezieht und serverseitig anwenden lässt. Filter, die RevenueCat für eine Kennzahl nicht unterstützt, MUST ausgeblendet sein. Ist „Alle Projekte“ gewählt, MUST die Filter Store, Land und Produkt deaktiviert sein, weil ihre Werte je Projekt verschieden sind. Aktive Filter MUST sichtbar sein und gelten für Kopfwert, Kurve, Statistik und Vorperiode, nicht für die Übersicht.

#### Scenario: Filter Land
- **WHEN** der Nutzer auf der Detailseite Umsatz Land = DE wählt
- **THEN** zeigen Kopfwert, Kurve, Statistik und Vorperiode nur den deutschen Umsatz, und die Umsatz-Karte der Übersicht bleibt ungefiltert

#### Scenario: Nicht unterstützter Filter
- **WHEN** der Nutzer die Detailseite Neue Kunden öffnet
- **THEN** werden Store- und Produktfilter nicht angeboten

#### Scenario: Filter beim Verlassen
- **WHEN** der Nutzer die Detailseite mit aktivem Filter verlässt und später erneut öffnet
- **THEN** ist kein Filter mehr aktiv

#### Scenario: Filter bei allen Projekten
- **GIVEN** auf der Detailseite Umsatz ist Projekt A mit Land = DE gewählt
- **WHEN** der Nutzer auf „Alle Projekte“ wechselt
- **THEN** entfällt der Landfilter, und Store, Land und Produkt sind deaktiviert, bis ein einzelnes Projekt gewählt ist
