# Spec Delta

## MODIFIED Requirements

### Requirement: Unteransichten
Der Bereich RevenueCat MUST die Unteransichten Übersicht und Transaktionen, der Bereich AdMob die Unteransichten Übersicht und Analyse über einen Umschalter unterhalb des Titels anbieten. Detailseiten einer Kennzahl sowie die Kunden-Seite und das Kundendetail MUST innerhalb ihres Bereichs geöffnet werden, ohne die Tab-Navigation zu verdecken.

#### Scenario: Transaktionen öffnen
- **WHEN** der Nutzer im Bereich RevenueCat auf „Transaktionen“ umschaltet
- **THEN** zeigt die App die Transaktionsliste, und der Tab RevenueCat bleibt markiert

#### Scenario: Zurück aus der Detailseite
- **WHEN** der Nutzer in einer RevenueCat-Detailseite „Zurück“ wählt
- **THEN** kehrt die App zur RevenueCat-Übersicht an die vorherige Scrollposition zurück

#### Scenario: Zurück aus dem Kundendetail
- **WHEN** der Nutzer im Kundendetail „Zurück“ wählt
- **THEN** kehrt die App zur Kunden-Seite mit unveränderten Filtern und Scrollposition zurück, und der Tab RevenueCat bleibt markiert
