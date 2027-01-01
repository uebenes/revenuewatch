# Spec Delta

## ADDED Requirements

### Requirement: Nutzungsdaten der Demo-Kunden
Im Demo-Modus MUST das Kundendetail plausible Nutzungsdaten und den Eintrag „Zuletzt geöffnet“ in der Zeitleiste zeigen, ohne Netzwerkzugriff. Die Plattform MUST zum Store des Kunden passen. Die Demodaten MUST auch Kunden enthalten, deren Land der letzten Nutzung vom Land der letzten Transaktion abweicht, und Kunden ohne Nutzungsdaten.

#### Scenario: Demo-Kunde öffnen
- **WHEN** der Nutzer im Demo-Modus einen Kunden mit Käufen im App Store öffnet
- **THEN** zeigt das Detail eine iOS-Version, eine App-Version, ein Land und den Zeitpunkt des letzten Öffnens, ohne Anfrage an RevenueCat

#### Scenario: Wiederholtes Öffnen
- **WHEN** der Nutzer denselben Demo-Kunden am selben Tag erneut öffnet
- **THEN** sind die Nutzungsdaten identisch
