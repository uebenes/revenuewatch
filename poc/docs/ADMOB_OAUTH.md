# Pflichtfeature der Ziel-App: AdMob direkt verbinden

## Status und Abgrenzung

**Verbindliche Zielanforderung, noch nicht implementiert.** Der ausgelieferte PoC verwendet weiterhin den historischen Monats-CSV-Import. Ein Verbindungsbadge, eine leere OAuth-Konfiguration oder diese Dokumentation sind kein Nachweis funktionierender API-Anbindung.

Die Ziel-App MUSS AdMob-Berichte ohne manuelle Exporte laden können. CSV bleibt optionaler Import/Fallback, darf aber nicht Voraussetzung für den normalen Betrieb sein. Siehe SPEC.md, F-09 und A-08.

## Nutzerablauf

1. Settings → „AdMob verbinden“.
2. Google-OAuth mit dem Konto autorisieren, das Zugriff auf das gewünschte AdMob-Konto hat. Kein Google-Passwort in der App erfassen oder speichern.
3. Publisher-Konto auswählen bzw. bestätigen und die gewünschten Android-/iOS-Apps eindeutig zuordnen.
4. Kontowährung, Reporting-Zeitzone, Berechtigungen und erste echte Datenantwort prüfen.
5. Verfügbare Historie nachladen und danach inkrementell synchronisieren. Fortschritt und Fehler sichtbar machen.
6. In Settings Verbindung, Konto, letzten erfolgreichen Abruf, Datenstand und eine Trennen-/Neuverbinden-Aktion anbieten.

## Google-Konfiguration und OAuth

- Google-Cloud-Projekt mit aktivierter AdMob API und konfiguriertem Consent Screen.
- OAuth-Client-ID und passende Redirect-Konfiguration.
- Minimaler Reporting-Scope: `https://www.googleapis.com/auth/admob.report`. Breiteres `admob.readonly` nur dann zusätzlich anfordern, wenn eine konkret benötigte API-Funktion dies erfordert; begründen und erneut zustimmen lassen.
- Offline-Zugriff/Refresh-Token für automatische spätere Abrufe. Kurzlebige Access-Tokens automatisch erneuern; Widerruf/`invalid_grant` nicht endlos wiederholen, sondern erneute Autorisierung verlangen.
- OAuth-`state`, sichere Rücksprungziele, angemessener PKCE-Einsatz, Schutz vor Konto-/Session-Verwechslung und keine Tokens in Logs, URLs nach Abschluss oder Frontend-Speicher.
- Privater Pi-Betrieb: einmaliger lokaler Desktop-/Loopback-Flow ist möglich. Der Browser muss den autorisierenden lokalen Callback erreichen können; die private LAN-IP ist kein beliebig verwendbarer Google-Web-Redirect.
- Ziel-App mit mehreren fremden Konten: regulärer Web-OAuth-Flow mit HTTPS-Callback und kontobezogener Credential-Zuordnung. Consent-/Brand-/Scope-Verifizierung gemäß tatsächlich gewähltem Google-Veröffentlichungsmodell einplanen.
- Testing-Status kann Refresh-Tokens nach sieben Tagen ablaufen lassen. Dauerbetrieb darf nicht auf diesem kurzlebigen Test-Setup beruhen. Veröffentlichungsstatus und notwendige Google-Prüfungen explizit dokumentieren.

## Berichte und Datenmodell

- Lesender Abruf über die offizielle AdMob API, insbesondere `accounts.networkReport.generate`; ergänzende Reporttypen nur bei Bedarf und mit klarer Einnahmenabgrenzung. Keine Doppelzählung von Network- und Mediation-Berichten.
- Publisher-ID und App-IDs eindeutig speichern; keine Zuordnung allein anhand ähnlicher App-Namen.
- Tagesdaten mit Datum, App/Plattform und verfügbaren Zählwerten für geschätzte Einnahmen, Impressionen, Anfragen, passende Anfragen und Klicks normalisieren.
- EUR im Report explizit anfordern, soweit unterstützt; tatsächliche Antwortwährung prüfen. Keine Beträge einer anderen Währung lediglich als EUR beschriften.
- Reporting-Zeitzone des Kontos mitführen. Tagesgrenzen nicht ungeprüft mit RevenueCat-UTC-Tagen gleichsetzen.
- Aus echten Tageswerten Tag/Woche/Monat für die bisherigen AdMob-Kennzahlen bereitstellen. Quoten und eCPM aus Zählwerten/Umsätzen gewichten, nicht Monats-/Tagesprozentsätze mitteln.
- Historie bis zum gewünschten 24-Monats-Fenster nachladen, soweit die API-Abdeckung dies zulässt. API-Grenzen, fehlende Zeiträume und Teilberichte kenntlich machen; keine Verfügbarkeit erfinden.
- Eindeutiger Schlüssel je Konto, App, Berichtstag und gewähltem Report-/Dimensionsumfang. Wiederholte Abrufe idempotent aktualisieren, nicht zusätzlich addieren.
- Import und API nicht unkontrolliert überlappend summieren. Herkunft/Abdeckung pro Datensatz erhalten und eine eindeutige Vorrang-/Ersetzungsregel definieren; API-Daten ersetzen bestätigte überlappende CSV-Werte im gewählten Umfang.

## Synchronisierung und Performance

- Geplanter serverseitiger Sync, beispielsweise stündlich, konfigurierbar und mit Rate-Limit-/Retry-After-Beachtung, Backoff und begrenzten Wiederholungen.
- Nicht jedes Öffnen einer Kurve löst erneut einen vollständigen Google-Report aus. Die UI liest den lokalen Cache und behält Lazy Loading und Einzelauswahl.
- Erster Backfill in zulässige Zeitfenster teilen; Fortschritt/Checkpoint und Wiederaufnahme unterstützen.
- Neuere Tage bei Folgeabrufen erneut abgleichen, weil geschätzte Einnahmen nachträglich korrigiert werden können. Zeitraum hierfür dokumentieren und konfigurieren.
- Letzten erfolgreichen Datenstand bei Fehlern behalten und als veraltet markieren. Fehlende Daten nicht in Nullumsatz umwandeln.
- „Heute“ und andere noch offene Tage als vorläufig kennzeichnen; vollständige Vergleichsperioden weiter separat behandeln.
- Direktabruf ist nicht Echtzeit: Google nennt für viele AdMob-Kennzahlen ungefähr vier Stunden Verzögerung; Drittanbieter können später vorliegen. Abrufzeit und tatsächlicher Berichtsdatenstand sind getrennte Felder.

## Sicherheit und Trennen

- Client-Secret/Refresh-Token ausschließlich serverseitig, außerhalb Repository, Release und Browser. Für Mehrkontobetrieb verschlüsselter Secret Store mit getrennt verwaltetem Schlüssel und Zugriff pro Kontobesitzer.
- Auch im privaten Betrieb restriktive Dateirechte und keine Tokens in Backups ohne geeigneten Schutz.
- Verbinden, Kontoänderung und Trennen benötigen geschützte lokale/Benutzeraktionen mit Same-Origin-/CSRF-Schutz; kein frei erreichbarer OAuth-Callback als Kontoverwaltungsersatz.
- Trennen löscht lokale Zugangstokens und stoppt künftige Syncs; Widerruf bei Google anbieten/ausführen und dessen Ergebnis ehrlich anzeigen. Ein lokales Löschen allein nicht als bestätigten Google-Widerruf ausgeben.
- Historische Cache-Daten nach Trennen nur gemäß sichtbarer Aufbewahrungs-/Löschentscheidung behalten; keine heimliche weitere Datensynchronisierung.
- Providerzugriff bleibt lesend. Keine Anzeigen-, Mediation-, Zahlungs- oder Kontoeinstellungen ändern.

## Abnahme vor Freigabe

- Mit einem echten freigegebenen AdMob-Konto verbinden und tatsächliche Berichte laden; nicht nur OAuth-Rücksprung testen.
- Ein bekannter Zeitraum/App gegen die AdMob-Oberfläche bei gleicher Währung, Zeitzone, Reportbasis und möglichst gleichem Datenstand abgleichen.
- Automatischer Token-Refresh ohne erneuten Browser-Login nachgewiesen; Widerruf und nötiges Neuverbinden getestet.
- Wiederholte Synchronisierung erzeugt keine Dubletten; nachträgliche Korrektur aktualisiert bestehende Tage.
- Quoten über Wochen/Monate korrekt gewichtet; CSV/API-Überlappungen nicht doppelt gezählt.
- Konto-/App-Zuordnung, fehlende Rechte, Quote/429, Netzwerkfehler, leere Berichte, vorläufige Tage und veralteter Cache getestet.
- Trennen/Widerruf und das Unterbinden weiterer Abrufe getestet; kein Secret in UI, Logs, Testartefakten oder ZIP.
- Bestehende Performance-, Einheiten-, Datenschutz- und Chart-Interaktionsregeln bleiben erfüllt.

## Offizielle Referenzen

- Einrichtung/OAuth: https://developers.google.com/admob/api/v1/getting-started
- Reports und Scopes: https://developers.google.com/admob/api/v1/reporting
- OAuth Web-Flow: https://developers.google.com/identity/protocols/oauth2/web-server
- OAuth-Betriebsstatus: https://developers.google.com/identity/protocols/oauth2/production-readiness/overview
- Datenaktualität: https://support.google.com/admob/answer/13291097?hl=en
