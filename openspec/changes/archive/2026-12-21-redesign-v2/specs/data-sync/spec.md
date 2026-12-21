# Spec Delta

## MODIFIED Requirements

### Requirement: Nur benötigte Daten laden
Die App MUST nur die Daten der aktiven Ansicht abrufen: für die Übersicht die Tagesreihe des Bruttoumsatzes über den Zeitraum der Zeitraumkarten, den laufenden Tag und die AdMob-Tageswerte; für die RevenueCat-Übersicht die Reihen der Kennzahlkarten; für eine Detailseite die gewählte Kennzahl mit Zeitraum, Auflösung und Filtern samt Vorperiode. Andere Ansichten MUST NOT vorsorglich geladen werden; ausgenommen ist der geplante Hintergrund-Sync.

#### Scenario: Kennzahl wechseln
- **WHEN** der Nutzer von der Detailseite Umsatz zur Detailseite MRR wechselt
- **THEN** werden nur die MRR-Reihe für Zeitraum und Vorperiode abgerufen, und die Kennzahlkarten werden nicht erneut geladen

#### Scenario: Übersicht öffnen
- **WHEN** der Nutzer die Übersicht öffnet
- **THEN** ruft die App keine Reihen für Churn-Rate, Umsatz pro Nutzer oder gefilterte Detailseiten ab
