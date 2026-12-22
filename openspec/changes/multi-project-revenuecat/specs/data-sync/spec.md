## ADDED Requirements

### Requirement: Zeitbudget über mehrere Projekte
Sind mehrere Projekte einbezogen, MUST die Obergrenze von höchstens der Hälfte des Zeitbudgets für die Aktualisierung der Zahler im Hintergrund-Task für alle einbezogenen Projekte zusammen gelten. Jeder Checkpoint MUST einem Projekt zugeordnet sein.

#### Scenario: Zahler mehrerer Projekte im Hintergrund
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** ein Hintergrundlauf mit etwa 25 Sekunden Budget startet
- **THEN** verwendet die Aktualisierung der Zahler aller drei Projekte zusammen höchstens etwa 12 Sekunden, und die restliche Zeit steht der Vervollständigung zur Verfügung

## MODIFIED Requirements

### Requirement: Rate-Limits und Wiederholungen
Die App MUST die Rate-Limits der Anbieter einhalten (RevenueCat-Charts/Metrics höchstens 25 Anfragen pro Minute je Projekt über alle Aufrufer, RevenueCat-Audiences höchstens 60 Anfragen pro Minute je Projekt über alle Aufrufer). Ein Projekt, das auf sein Limit wartet, MUST NOT die Kennzahl-Abrufe anderer Projekte verzögern. Bei HTTP 429 und 5xx MUST sie Retry-After beachten und mit begrenztem exponentiellem Backoff höchstens dreimal wiederholen.

#### Scenario: HTTP 429
- **WHEN** RevenueCat mit 429 und Retry-After: 10 antwortet
- **THEN** wartet die App mindestens 10 Sekunden vor der nächsten Anfrage an diesen Endpunkt

#### Scenario: Viele Fenster in der Vervollständigung
- **WHEN** die Vervollständigung in einer Minute für ein Projekt mehr als 60 Fenster abfragen müsste
- **THEN** sendet die App für dieses Projekt höchstens 60 Audience-Anfragen in dieser Minute und setzt danach fort

#### Scenario: Detailseite über drei Projekte
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Nutzer eine Detailseite mit „Alle Projekte“ und Vorperiode öffnet
- **THEN** ruft die App je Projekt zwei Charts ab, zuerst den Zeitraum und dann die Vorperiode, und sendet je Projekt zusammen mit allen anderen Aufrufern höchstens 25 Chart-Anfragen pro Minute

### Requirement: Keine endlosen Wiederholungen bei Autorisierungsfehlern
Bei Autorisierungsfehlern (HTTP 401/403, Google invalid_grant) MUST die App automatische Wiederholungen für diese Quelle einstellen und den Zustand „Erneut verbinden erforderlich“ anzeigen. Bei RevenueCat gilt das nur für das betroffene Projekt; Abrufe der übrigen Projekte MUST weiterlaufen. Ausgenommen ist HTTP 403 auf die RevenueCat-Audience-Abfrage: Er bedeutet nur eine fehlende Teilberechtigung und führt zum Rückfall (siehe revenuecat-transactions).

#### Scenario: Widerrufener Key
- **WHEN** RevenueCat für ein Projekt mit HTTP 401 antwortet
- **THEN** stoppt die App weitere automatische Abrufe dieses Projekts und zeigt in Bereich und Einstellungen „Key ungültig – erneut verbinden“, bei mehreren Projekten mit dem Projektnamen

#### Scenario: Übrige Projekte laufen weiter
- **GIVEN** drei Projekte sind einbezogen
- **WHEN** der Transaktions-Sync für Projekt A mit HTTP 401 abbricht
- **THEN** synchronisiert die App danach Projekt B und C im selben Lauf

#### Scenario: Fehlende Audiences-Berechtigung
- **WHEN** RevenueCat die Audience-Abfrage mit HTTP 403 beantwortet
- **THEN** laufen die übrigen RevenueCat-Abrufe weiter, und die App zeigt keinen Zustand „Erneut verbinden erforderlich“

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

