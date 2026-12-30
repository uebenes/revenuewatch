# Spec Delta

## MODIFIED Requirements

### Requirement: Hintergrund-Aktualisierung
Die App MUST eine optionale, standardmäßig aktivierte Hintergrund-Aktualisierung anbieten, die über die Plattformmechanismen höchstens etwa stündlich RevenueCat-Zusammenfassungen und neue AdMob-Tage abruft. Bei mehreren einbezogenen Projekten MUST sie die Projekte mit gültigem Key in der Reihenfolge ihrer ältesten Aktualisierung abrufen, damit bei knappem Zeitbudget kein Projekt dauerhaft übergangen wird. Die App MUST korrekt funktionieren, auch wenn das Betriebssystem Hintergrundläufe verzögert oder auslässt.

#### Scenario: Hintergrundlauf ausgelassen
- **GIVEN** das Betriebssystem hat seit zwei Tagen keinen Hintergrundlauf ausgeführt
- **WHEN** der Nutzer die App öffnet
- **THEN** aktualisiert die App nach der Stale-while-revalidate-Regel im Vordergrund

#### Scenario: Hintergrund-Aktualisierung abgeschaltet
- **WHEN** der Nutzer die Hintergrund-Aktualisierung in den Einstellungen deaktiviert
- **THEN** führt die App keine Abrufe mehr durch, während sie nicht im Vordergrund ist

#### Scenario: Budget reicht nicht für alle Projekte
- **GIVEN** drei Projekte sind einbezogen, und der letzte Hintergrundlauf hat nur Projekt A und B aktualisiert
- **WHEN** der nächste Hintergrundlauf startet
- **THEN** aktualisiert er zuerst Projekt C

#### Scenario: Autorisierung einer Quelle abgelaufen
- **GIVEN** RevenueCat und AdMob sind verbunden, und die AdMob-Autorisierung ist abgelaufen (`invalid_grant`)
- **WHEN** ein Hintergrundlauf startet
- **THEN** lässt er nur AdMob aus und aktualisiert RevenueCat-Zusammenfassungen und Transaktionen im selben Lauf; „Erneut verbinden“ verlangt die App beim nächsten AdMob-Abruf im Vordergrund
