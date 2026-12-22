# Spec Delta

## MODIFIED Requirements

### Requirement: Rate-Limits und Wiederholungen
Die App MUST die Rate-Limits der Anbieter einhalten (RevenueCat-Charts/Metrics höchstens 25 Anfragen pro Minute über alle Aufrufer, RevenueCat-Audiences höchstens 60 Anfragen pro Minute über alle Aufrufer). Bei HTTP 429 und 5xx MUST sie Retry-After beachten und mit begrenztem exponentiellem Backoff höchstens dreimal wiederholen.

#### Scenario: HTTP 429
- **WHEN** RevenueCat mit 429 und Retry-After: 10 antwortet
- **THEN** wartet die App mindestens 10 Sekunden vor der nächsten Anfrage an diesen Endpunkt

#### Scenario: Viele Fenster in der Vervollständigung
- **WHEN** die Vervollständigung in einer Minute mehr als 60 Fenster abfragen müsste
- **THEN** sendet die App höchstens 60 Audience-Anfragen in dieser Minute und setzt danach fort

### Requirement: Keine endlosen Wiederholungen bei Autorisierungsfehlern
Bei Autorisierungsfehlern (HTTP 401/403, Google invalid_grant) MUST die App automatische Wiederholungen für diese Quelle einstellen und den Zustand „Erneut verbinden erforderlich“ anzeigen. Ausgenommen ist HTTP 403 auf die RevenueCat-Audience-Abfrage: Er bedeutet nur eine fehlende Teilberechtigung und führt zum Rückfall (siehe revenuecat-transactions).

#### Scenario: Widerrufener Key
- **WHEN** RevenueCat mit HTTP 401 antwortet
- **THEN** stoppt die App weitere automatische RevenueCat-Abrufe und zeigt in Bereich und Einstellungen „Key ungültig – erneut verbinden“

#### Scenario: Fehlende Audiences-Berechtigung
- **WHEN** RevenueCat die Audience-Abfrage mit HTTP 403 beantwortet
- **THEN** laufen die übrigen RevenueCat-Abrufe weiter, und die App zeigt keinen Zustand „Erneut verbinden erforderlich“

### Requirement: Vervollständigung nur in Etappen
Die Vervollständigung der Transaktionshistorie MUST in Etappen laufen: im Hintergrund-Task nur innerhalb des Zeitbudgets (iOS etwa 25 Sekunden, Android höchstens 4 Minuten) und höchstens die Hälfte davon für die Aktualisierung der Zahler, im Vordergrund nur, solange die App sichtbar ist. Jede Etappe MUST an einem Checkpoint enden (nach einem abgefragten Fenster oder einem geprüften Block von Kunden); die App MUST NOT die Bedienung blockieren, bis die Historie vollständig ist.

#### Scenario: App-Start auf großem Projekt
- **GIVEN** ein Projekt mit 20.000 Kunden und unvollständiger Historie
- **WHEN** die App startet
- **THEN** sind alle Bereiche sofort bedienbar, und die Vervollständigung läuft ohne Blockade im Hintergrund weiter

#### Scenario: Kurzer Hintergrundlauf unter iOS
- **GIVEN** die Vervollständigung über die Audience-Abfrage ist begonnen
- **WHEN** ein Hintergrundlauf mit etwa 25 Sekunden Budget endet
- **THEN** sind die in diesem Lauf abgefragten Fenster als erledigt gespeichert, und der nächste Lauf setzt beim nächsten offenen Fenster fort
