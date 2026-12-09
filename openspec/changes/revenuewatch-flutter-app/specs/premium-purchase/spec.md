# Spec Delta: premium-purchase

## Purpose

Beschreibt den einmaligen Premium-Kauf über RevenueCat, der die Werbung dauerhaft entfernt, sowie Wiederherstellung und Offline-Verhalten des Premium-Status.

## ADDED Requirements

### Requirement: Alle Funktionen kostenlos
Alle Funktionen von RevenueWatch MUST ohne Kauf nutzbar sein. Premium MUST ausschließlich die Werbung entfernen.

#### Scenario: Free-Nutzer nutzt die vollständige Historie
- **WHEN** ein Free-Nutzer die vollständige Transaktionshistorie, einen Export oder 24 Monate Historie verwendet
- **THEN** ist die Funktion ohne Kaufaufforderung verfügbar

### Requirement: Einmaliger Kauf ohne Abo
Premium MUST als einmaliger, nicht verbrauchbarer In-App-Kauf über App Store bzw. Google Play angeboten werden, abgewickelt über das RevenueCat-SDK mit einem Entitlement „premium“. Ein Abonnement MUST NOT angeboten werden. Der Zielpreis ist 4,99 € bzw. die entsprechende Preisstufe; angezeigt wird immer der lokalisierte Preis aus dem Store.

#### Scenario: Preis anzeigen
- **WHEN** ein Nutzer in Japan die Kaufseite öffnet
- **THEN** zeigt die App den vom Store gelieferten Preis in Yen

#### Scenario: Kauf abschließen
- **WHEN** der Nutzer den Kauf im Store-Dialog bestätigt
- **THEN** ist Premium sofort aktiv, der Banner verschwindet ohne Neustart, und die App bedankt sich

### Requirement: Kaufseite
Die App MUST eine Kaufseite haben, erreichbar aus den Einstellungen und über den Hinweis „Werbung entfernen“. Sie erklärt, dass der Kauf einmalig ist, dauerhaft gilt und die Entwicklung unterstützt, und bietet „Kaufen“ und „Käufe wiederherstellen“ an.

#### Scenario: Kaufseite öffnen
- **WHEN** der Nutzer in den Einstellungen „Premium“ antippt
- **THEN** zeigt die App die Kaufseite mit Preis, Nutzen und den beiden Aktionen

### Requirement: Käufe wiederherstellen
Die App MUST „Käufe wiederherstellen“ anbieten. Ein auf demselben Store-Konto erworbener Premium-Kauf MUST nach Neuinstallation oder auf einem weiteren Gerät derselben Plattform wiederhergestellt werden.

#### Scenario: Neues Gerät
- **WHEN** ein Nutzer mit früherem Kauf auf einem neuen iPhone „Käufe wiederherstellen“ wählt
- **THEN** wird Premium aktiv

#### Scenario: Nichts wiederherzustellen
- **WHEN** kein Kauf gefunden wird
- **THEN** zeigt die App „Kein Kauf gefunden“ und bleibt Free

### Requirement: Premium offline
Der zuletzt bekannte Premium-Status MUST offline gelten. Ein Premium-Nutzer MUST ohne Netzwerk keine Werbung und keinen Werbe-Einwilligungsdialog sehen.

#### Scenario: Premium im Flugmodus
- **GIVEN** Premium wurde zuvor bestätigt
- **WHEN** die App im Flugmodus startet
- **THEN** ist die App werbefrei

### Requirement: Fehler und Abbruch
Abbruch, ausstehende Zahlungen (z. B. elterliche Freigabe) und Store-Fehler MUST verständlich angezeigt werden. Premium MUST erst nach bestätigtem Entitlement aktiviert werden.

#### Scenario: Ausstehende Zahlung
- **WHEN** der Kauf auf Freigabe wartet
- **THEN** zeigt die App „Kauf ausstehend“ und bleibt bis zur Bestätigung Free

#### Scenario: Abbruch
- **WHEN** der Nutzer den Store-Dialog abbricht
- **THEN** bleibt die App Free und zeigt keine Fehlermeldung

### Requirement: Trennung vom RevenueCat-Projekt des Nutzers
Der Premium-Kauf MUST über das RevenueCat-Projekt von RevenueWatch mit dessen öffentlichem SDK-Key laufen und MUST vollständig getrennt vom RevenueCat-Projekt und Secret-Key sein, die der Nutzer zur Auswertung verbindet.

#### Scenario: Nutzer trennt seine RevenueCat-Verbindung
- **WHEN** der Nutzer seine RevenueCat-Auswertungsverbindung trennt
- **THEN** bleibt sein Premium-Status unverändert

### Requirement: Anonyme Käuferidentität
Die App MUST beim RevenueCat-SDK eine anonyme App-Nutzer-ID verwenden und MUST NOT personenbezogene Daten oder Daten aus den verbundenen Quellen als Attribute übermitteln.

#### Scenario: Kauf
- **WHEN** ein Kauf übermittelt wird
- **THEN** enthält er keine E-Mail, keinen Namen und keine Daten der verbundenen Quellen
