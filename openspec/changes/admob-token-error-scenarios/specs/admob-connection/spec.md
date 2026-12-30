# Spec Delta

## MODIFIED Requirements

### Requirement: Automatische Token-Erneuerung
Die App MUST abgelaufene Access-Tokens automatisch und ohne erneute Nutzerinteraktion erneuern, solange die Autorisierung gültig ist. Bei `invalid_grant`, Widerruf oder fehlender stiller Autorisierung MUST sie keine weiteren Versuche unternehmen und „Erneut verbinden“ verlangen. Scheitert die Erneuerung nur vorübergehend, MUST die Verbindung bestehen bleiben.

#### Scenario: Access-Token abgelaufen
- **WHEN** das Access-Token abgelaufen ist und ein Bericht benötigt wird
- **THEN** erneuert die App das Token still und ruft den Bericht ab

#### Scenario: Zugriff widerrufen
- **WHEN** der Nutzer den Zugriff in seinem Google-Konto widerrufen hat
- **THEN** zeigt die App „AdMob-Zugriff abgelaufen – erneut verbinden“, behält die gecachten Daten als veraltet und stoppt automatische Abrufe

#### Scenario: Erneuerung vorübergehend gescheitert
- **GIVEN** AdMob ist verbunden, und das Access-Token ist abgelaufen
- **WHEN** die stille Erneuerung an einem vorübergehenden Fehler scheitert, z. B. einem Netzwerkfehler
- **THEN** bleibt AdMob verbunden, die App zeigt die gecachten Daten mit dem Hinweis auf die fehlgeschlagene Aktualisierung, verlangt kein „Erneut verbinden“ und versucht es beim nächsten Abruf erneut
