# Sicherheit und Datenschutz

## Sicherheitsgrenze

RevenueWatch ist eine private, lesende Finanzansicht. Der Passwort-freie LAN-Modus ist eine ausdrücklich gewählte Vertrauensentscheidung: Geräte im freigegebenen Netz können Umsätze und technische Kunden-/Transaktionskennungen sehen. Er ist keine Internet-Authentifizierung und keine Mandantentrennung.

## Schutzmaßnahmen

- RevenueCat-Key nur serverseitig, keine Rückgabe über Settings oder Frontend-Bundles.
- Standard Loopback-Bindung; freigegebene Hostnamen und Quellnetze statt Trust-All.
- Ohne expliziten passwortfreien Modus Session-Anmeldung mit gehashtem Passwort, HttpOnly-/SameSite-Cookie und Login-Ratenlimit.
- Kein pauschales Vertrauen in Proxy-/Forwarded-Header.
- CSP, No-store, Schutz gegen Frame-Einbettung, Content-Type-Sniffing und Referrer-Leaks.
- Settings-POST benötigt validiertes JSON und prüft Origin/Fetch-Site zusätzlich zum Zugriffsschutz. Nur lokale Modellkonfiguration, kein Provider-Schreiben.
- Keine Kündigungs-, Refund- oder Kaufaktionen in der Weboberfläche.
- Pagination-URLs nur HTTPS/RevenueCat/dasselbe Projekt; kein Weiterreichen von Bearer-Credentials an fremde Redirects.
- Parametervalidierung, feste Asset-Wurzel und Dateiendungen; keine allgemeinen Dateisystem-Endpunkte.
- Provider-Ausnahmen nicht inklusive sensitiver Response-Bodies an Nutzer/Logs weitergeben.
- Private Laufzeitdateien außerhalb Repository, Rechte 0700/0600, atomare Konfigurations-/Index-Schreibvorgänge.
- Keine E-Mail-/Subscriber-Attribut-Ausgabe. Technische Kennungen soweit möglich sanitisiert; Zahlungsdetails bleiben trotzdem vertraulich.

## Ziel-App: AdMob-OAuth-Sicherheit

F-09 ist Pflichtumfang, im aktuellen Code noch nicht implementiert. Client-Secret/Refresh-Tokens dürfen nur serverseitig und nie im ZIP, Browser, Supporttext oder Log liegen. Für mehrere fremde Konten verschlüsselten Secret Store und kontobezogene Autorisierung vorsehen. OAuth-State/PKCE entsprechend dem Flow, geschützte Konto-/Trennen-Aktionen, HTTPS-Web-Callbacks und sichere Widerrufs-/Löschpfade prüfen. Kein Google-Passwort speichern; minimale Reporting-Scopes anfordern.

Tokens können widerrufen/ungültig werden. Erneute Autorisierung muss sichtbar und kontrolliert möglich sein, nicht durch unsichere Dauer-Workarounds ersetzt werden. Einzelheiten und Abnahmetests: [ADMOB_OAUTH.md](ADMOB_OAUTH.md).

## Was das Release nicht enthält

- Reale `.env` oder API-Schlüssel.
- Passwort, Passwortdatei oder Session-Schlüssel.
- Transaktionsindex, Kunden-Discovery, Events, Aliases, Sync-Checkpoint.
- Provider-Cache oder Logs.
- Screenshots von Zahlungsdetails/Kundenkennungen.
- Frühere Designarchive und lokale virtuelle Umgebungen.

Der aggregierte AdMob-Monatsimport ist bewusst enthalten. Er enthält echte Geschäftszahlen, aber keine Kundenzeilen. Wer den Quellcode öffentlich veröffentlichen will, sollte auch diesen Dataset vorab entfernen/ersetzen und das Produkt-/Markenrecht separat prüfen.

## Restrisiken und Grenzen

- HTTP ist im privaten Netz unverschlüsselt; TLS/VPN für untrusted Transport erforderlich.
- Passwortfreier Zugriff bedeutet Zugriff für alle freigegebenen Netzgeräte, auch potentiell kompromittierte.
- Keine Mehrbenutzerrollen, Audit-Trail-Pflicht oder produktive SaaS-Isolation.
- Ein transaktionsbasierter Index ist nicht vollständig beweisbar, insbesondere bei gelöschten Profilen, Transfers, zeitlichen Rennen und fehlenden Events.
- Native Finanzdaten und Gebühren können je Store/Land variieren. Das einstellbare Netto-Modell ist keine Auszahlung/Steuerabrechnung.
- Browser-Arbeitsspeicher enthält geladene Finanzantworten; auf gemeinsam genutzten Geräten Browser schließen/Website-Daten löschen.
- Kein externer Sicherheitstest und keine Zertifizierung. Regressionstests ersetzen keinen öffentlichen Deployment-Review.

## Weitergabe und Incident-Reaktion

Vor jeder Weitergabe Paketbuilder und Manifestprüfung ausführen. Bei möglicher Key-Offenlegung Key bei RevenueCat widerrufen/rotieren, Logs/Artefakte prüfen und neues Paket ohne Credential erzeugen. Einen möglicherweise geleakten Key niemals lediglich aus einer Datei löschen und als unverändert sicher einstufen.

Für Support reichen Fehlerklasse, HTTP-Status, Endpoint und Zeitfenster. Keine Secrets oder ungefilterten Provider-Response-Bodies senden.
