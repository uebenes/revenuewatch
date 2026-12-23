# Design

## Context

Siehe proposal.md für die Motivation. Ausgangslage im Code:

- `RcConnection` (`app/lib/app/settings.dart`) speichert genau ein Projekt (`projectId`, `projectName`, `maskedKey`) als JSON in den Einstellungen. `SecretStore` kennt genau einen Eintrag, `SecretKey.revenueCatKey`. `AppSettings.rcStatus` ist ein Status für die ganze Quelle.
- Ein `sk_`-Key gehört zu einem Projekt. Die RevenueCat-Doku nennt Secret-Keys „project-wide“, und die Live-Probe vom 22.12.2026 lieferte mit dem Test-Key genau ein Projekt.
- `RevenueCatClient` hat ein optionales `projectId` und erzwingt über `safeRevenueCatPath` Pfade unter `/projects/{projectId}/`. `listProjects()` liest nur `id` und `name`.
- Alle RevenueCat-Tabellen der Drift-Datenbank (Schema-Version 4) haben bereits `project` im Primärschlüssel bzw. Index: Chart-Punkte, Fetches, Heute, Options, Übersicht, Transaktionen, Details, Sync-State, Zahler, Audience-State, Kunden, Abos, Lebenszyklus-Ereignisse.
- Die Chart- und Audience-Limiter sind statische Instanzen (`sharedChartLimiter`, `sharedAudienceLimiter`) und gelten für den ganzen Prozess.
- Der Dashboard-Link für Kunden (`app/lib/domain/customers.dart`) nimmt die Projekt-ID schon als Parameter.

## Goals / Non-Goals

**Goals:**
- Mehrere Projekte, jedes mit eigenem `sk_`-Key und eigenem Status. Alle bestehenden Datenpfade bleiben je Projekt getrennt, Summen entstehen erst beim Lesen.
- Bestehende Installationen werden ohne Datenverlust und ohne neue Verbindung migriert.
- Rate-Limits je Key einhalten. Ein Projekt mit Fehlern bremst oder stoppt die anderen nicht.

**Non-Goals:**
- Developer-Keys (`dk_`). Sie haben zu weit reichende Rechte und sind schwer zu finden (Entscheidung des Nutzers).
- Projekte verbunden lassen, aber aus den Summen ausblenden. Wer ein Projekt nicht sehen will, entfernt es.
- Weitere Projekte des Kontos automatisch erkennen. Mit `sk_`-Keys ist das nicht möglich.
- Abgleich von Store, Land oder Produkt über Projekte hinweg (Filter bei „Alle Projekte“).
- Projektübergreifende Raten (Churn, ARPU) oder eine eigene Neuberechnung dieser Raten.
- Ein Projektfilter in der gemeinsamen Übersicht. Sie zeigt immer die Summe.

## Decisions

### 1. Projektliste in der Datenbank, ein Key je Projekt im sicheren Speicher

Neue Tabelle `RcProjects` (`id`, `name`, `iconUrl`, `iconUrlLarge`, `maskedKey`, `status`, `lastListedAt`). Jeder Eintrag ist ein verbundenes Projekt und gilt als „einbezogen“. `RcConnection` entfällt. `status` nutzt die Werte von `SourceStatus` ohne `none`: `connected`, `reauthRequired`, `historical`.

Der Key liegt je Projekt in einem eigenen Eintrag des sicheren Speichers, Name `revenueCatKey.<Projekt-ID>`. Dafür bekommt `SecretStore` Methoden mit Projekt-ID. `deleteAll` deckt Zurücksetzen und Neuinstallation weiter ab.

`AppSettings.rcStatus` wird nicht mehr gespeichert, sondern aus den Projekten abgeleitet: `none` ohne Projekt, `connected` bei mindestens einem verbundenen Projekt, sonst `reauthRequired`, wenn mindestens ein Key ungültig ist, sonst `historical`. Damit die bisherigen synchronen Aufrufer unverändert bleiben, wird die Projektliste beim Start zusammen mit den Einstellungen geladen, im Vordergrund und im Hintergrund-Task.

- *Warum:* Die Projektliste hat Zustand je Eintrag, und einzelne Projekte müssen sauber löschbar sein. Der Key selbst darf nicht in die Datenbank (secure-credentials).
- *Alternative:* Alle Keys als JSON in einem Eintrag des sicheren Speichers. Ein fehlgeschlagener Schreibvorgang könnte dann alle Verbindungen verlieren.
- *Alternative:* Verbundene Projekte zusätzlich an- und abwählbar machen. Das wäre ein weiterer Zustand ohne klaren Nutzen, weil jedes Projekt bewusst mit einem eigenen Key hinzugefügt wird.

### 2. Ein Client je Projekt mit eigenem Key und eigenen Limitern

Der Client bleibt projektgebunden (`projectId`). Ein Provider liefert je Projekt eine Instanz mit dem Key dieses Projekts. `safeRevenueCatPath` prüft weiter gegen genau ein Projekt. Die Limiter für Charts (25/min) und Audiences (60/min) sind nicht mehr einmalig statisch, sondern werden prozessweit je Projekt-ID geführt. Alle Clients desselben Projekts teilen sie.

- *Warum:* Laut Doku gilt das Limit pro API-Key, laut 429-Text pro Projekt. Mit einem Key je Projekt führt beides zum selben Ergebnis: ein Budget je Projekt. Ein gemeinsames Limit würde die Ladezeit unnötig mit der Zahl der Projekte vervielfachen.
- *Alternative:* Ein Client mit mehreren Projekten und Keys. Das würde alle Signaturen ändern und könnte einen Key versehentlich an ein fremdes Projekt senden.

### 3. Summen beim Lesen, Cache je Projekt

Repositories lesen Chart-Punkte, Übersicht und Heute-Wert je Projekt aus dem bestehenden Cache und summieren im Domain-Layer nach Datum. Fehlen einzelne Projektwerte, entsteht eine Teilsumme, die die fehlenden Projekte mitführt (für Kennzeichnung und Ablesen); das Delta zur Vorperiode wird normal berechnet. Erst wenn alle Projektwerte fehlen, ist der Punkt eine Lücke. Dafür gibt es eine reine Funktion, die sich ohne Netz testen lässt. Ob eine Kennzahl summierbar ist, steht als Eigenschaft in `RcMetricDef` (`summable`).

- *Warum:* Kein neues Cache-Schema, keine doppelten Daten. Entfernen eines Projekts wirkt sofort, ohne Neuberechnung gespeicherter Summen.
- *Alternative:* Summen als eigener Pseudo-Projekt-Eintrag (`project = '*'`) cachen. Spart Rechenzeit, erzeugt aber Inkonsistenzen beim Hinzufügen und Entfernen von Projekten und verletzt „Daten nie vermischen“.

### 4. Fetch-Planung über Projekte

Ein `RcFetch` bekommt ein Projektfeld. „Alle Projekte“ wird beim Laden in N Fetches aufgelöst. Die Projekte laden parallel, jedes über seinen eigenen Limiter. Innerhalb eines Projekts kommt zuerst der Zeitraum, dann die Vorperiode, damit die Hauptkurve zuerst vollständig ist. Bestehende Regeln zum Verwerfen veralteter Antworten greifen unverändert, weil sie über die Fetch-Identität arbeiten. Für Projekte ohne gültigen Key entsteht kein Fetch, ihr gespeicherter Stand wird weiter gelesen.

### 5. Sync über Projekte

`TxSyncController` behält eine einzige Sperre. Ein Lauf durchläuft zuerst die Zahler-Aktualisierung aller einbezogenen Projekte (neueste Käufe zuerst innerhalb jedes Projekts) und danach die Vervollständigung je Projekt in der Reihenfolge „ältester fehlerfreier Durchlauf zuerst“. Checkpoints, Audience-State und Abgleich mit der Echtzeit-Chart bleiben je Projekt in den vorhandenen Tabellen. Der Hintergrund-Task teilt sein Budget nicht fest auf, sondern arbeitet in dieser Reihenfolge, bis das Budget erschöpft ist. Die Regel „höchstens die Hälfte für Zahler“ gilt für alle Projekte zusammen. Projekte ohne gültigen Key werden übersprungen. Ein Autorisierungsfehler beendet nur den Teil des betroffenen Projekts, der Lauf geht mit dem nächsten Projekt weiter.

- *Alternative:* Feste Budgetanteile je Projekt. Verschwendet Zeit bei kleinen Projekten und verhungert bei vielen Projekten trotzdem.

### 6. Icons

Icons werden mit dem vorhandenen `dio` geladen (ohne Auth-Header, nur `https`) und als Datei unter dem App-Support-Verzeichnis (`path_provider`) gespeichert, Dateiname aus der Projekt-ID. Neu geladen wird nur, wenn sich `icon_url` ändert. Weiterleitungen folgt die App selbst, höchstens fünf, und nur auf `https`: Laut Live-Probe antwortet `www.appatar.io` mit HTTP 303 auf ein CDN (`is1-ssl.mzstatic.com`, `image/jpeg`, klein rund 3 KB, groß rund 34 KB), ohne Anmeldung. In den Zeilen von Transaktionen und Kunden steht das Projekt-Icon groß, der Store als kleine Plakette oben links (bei nur einem Projekt weiterhin der Store groß). Dort, beim Verbinden und in Details wird die große Icon-Variante verwendet, in Filterchips die kleine. Der Platzhalter mit Initialen nutzt eine Farbe aus einer festen Palette, die per Hash aus der Projekt-ID gewählt wird, verschieden von den Quell- und Ereignisfarben.

- *Warum:* Keine neue Abhängigkeit wie `cached_network_image`. Die Icons sind wenige kleine Dateien, die offline verfügbar sein müssen.
- *Datenschutz:* Beim Laden werden nur die von RevenueCat gelieferte URL und ihre Weiterleitungsziele abgerufen, ohne Key und ohne Finanz- oder Kundendaten. Die Hosts sehen die IP-Adresse des Geräts, das gehört in die Datenschutzerklärung (vgl. local-cache „Daten bleiben auf dem Gerät“).

### 7. Abfragen über Projekte in Transaktionen und Kunden

Index- und Kundenabfragen filtern auf `project IN (einbezogene Projekte)` statt auf ein einzelnes Projekt. Der Projektfilter schränkt diese Menge weiter ein. Kunden werden in der UI über `(project, appUserId)` identifiziert, auch in der Navigation zum Kundendetail und beim Wiederherstellen des Navigationszustands.

### 8. Projektfilter-UI

Der Projektfilter ist ein Chip am Anfang der vorhandenen `FilterChipRow`. Er erscheint nur, wenn mehr als ein Projekt einbezogen ist. Auf Detailseiten nicht summierbarer Kennzahlen fehlt die Option „Alle Projekte“. Bei „Alle Projekte“ sind die Chips Store, Land und Produkt deaktiviert, mit Begründung in der Semantik und als Tooltip-Text der Auswahl.

### 9. Hinzufügen, Key ersetzen, Entfernen

Es gibt einen Verbindungsdialog für zwei Fälle:

- *Projekt hinzufügen:* Der Key wird geprüft, `GET /projects` liefert das Projekt. Ist es neu, wird es hinzugefügt. Ist es schon verbunden, ersetzt der Key den bisherigen, und die Daten bleiben. Danach bietet der Dialog „Weiteres Projekt hinzufügen“ an.
- *Key ersetzen* (aus dem Projekteintrag, auch bei „Key ungültig“): Gehört der Key zu einem anderen Projekt, wird nichts gespeichert, und die App erklärt, warum. So landet nie ein Key beim falschen Projekt.

Sieht ein Zugang ausnahmsweise mehrere Projekte (z. B. ein `atk_`-Token, das die Formatprüfung heute schon akzeptiert), bleibt die bisherige Einzelauswahl: Der Nutzer wählt das eine Projekt, für das dieser Key gilt.

*Entfernen* eines einzelnen Projekts löscht immer Key, Icon und Daten, nach Bestätigung. „RevenueCat trennen“ betrifft alle Projekte und fragt wie bisher, ob die Daten bleiben sollen. Beim letzten verbleibenden Projekt führt „Entfernen“ in denselben Dialog.

- *Warum:* Ein einzeln getrenntes Projekt mit behaltenen Daten würde jede künftige Summe dauerhaft unvollständig machen.

## Risks / Trade-offs

- [Mehrere Keys anzulegen ist Aufwand für den Nutzer] → Die Anleitung sagt klar „ein Key je Projekt“, und der Dialog führt nach jedem Projekt direkt zum nächsten.
- [Ein Key wird ungültig, und das Projekt fehlt unbemerkt in den Summen] → Der gespeicherte Stand bleibt in den Summen und ist als veraltet mit Projektname gekennzeichnet. Bereich und Einstellungen nennen das Projekt und bieten „Key ersetzen“ an.
- [Ein `atk_`-Token für mehrere Projekte teilt sich laut Doku ein Limit pro Entwickler, die App rechnet je Projekt] → Seltener Sonderfall. HTTP 429 mit Retry-After wird wie bisher beachtet, es wird nur langsamer.
- [Migration des Keys schlägt fehl, z. B. weil der sichere Speicher im Hintergrund noch gesperrt ist] → Der alte Eintrag wird erst nach erfolgreichem Schreiben des neuen gelöscht. Ein Lesefehler ändert den Status nicht, der nächste Start versucht es erneut.
- [Teilsummen können niedriger wirken als der tatsächliche Gesamtwert, z. B. wenn ein großes Projekt fehlt] → Teilsummen sind als unvollständig gekennzeichnet und nennen die fehlenden Projekte. Das Delta erscheint bewusst ohne eigenen Hinweis (Entscheidung des Nutzers); die Kennzeichnung des Werts erklärt einen scheinbaren Rückgang.
- [Heute-Delta entfällt, solange ein neu hinzugefügtes Projekt noch nicht vollständig geprüft ist oder ein Key ungültig ist] → Die Vervollständigung beginnt mit diesem Projekt (Reihenfolge „ältester Durchlauf zuerst“).
- [Icon-URLs zeigen auf einen fremden Host, der langsam oder nicht erreichbar sein kann] → Laden im Hintergrund mit kurzem Timeout. Bis dahin und bei Fehlern erscheint der Platzhalter.
- [Viele Projekte, z. B. eine Agentur mit 20 Apps] → Keine harte Obergrenze. Charts laden je Projekt mit eigenem Limit, und die Sync-Reihenfolge verhindert das Verhungern einzelner Projekte.

## Migration Plan

1. Schema-Version 4 → 5: Tabelle `RcProjects` anlegen.
2. Beim ersten Start nach dem Update (Vordergrund oder Hintergrund-Task): Ist `RcConnection` vorhanden, wird ein Projekteintrag mit gespeichertem Namen, maskiertem Key und bisherigem `rcStatus` angelegt. Der Key wird aus `revenueCatKey` nach `revenueCatKey.<Projekt-ID>` geschrieben, danach werden der alte Eintrag und die alten Einstellungen gelöscht. Jeder Schritt ist wiederholbar.
3. Beim nächsten Abruf der Projektdaten wird das Icon ergänzt.
4. Alle vorhandenen Cache-, Index- und Kundendaten bleiben unverändert gültig, weil sie bereits nach Projekt geschlüsselt sind.
5. Rollback: Eine ältere App-Version kann Schema 5 nicht lesen. Wie bei früheren Schemawechseln gibt es keinen Downgrade-Pfad. Nötig ist auch keiner, weil die Stores kein Downgrade anbieten.

## Open Questions

Beantwortet (Live-Probe `app/test/live/rc_projects_probe_test.dart` und RevenueCat-Doku, 22.12.2026):

- *Liefert `GET /projects` mit einem `sk_`-Key alle Projekte des Kontos?* Nein. Der Test-Key sieht genau ein Projekt, und die Doku nennt Secret-Keys „project-wide“. Daher ein Key je Projekt.
- *Sind Icons vorhanden und ohne Anmeldung abrufbar?* Ja. `icon_url` und `icon_url_large` sind gesetzt und ohne Anmeldung abrufbar, über eine Weiterleitung (Entscheidung 6). Laut Doku können beide `null` sein.
- *Gilt das Charts-Limit pro Key oder pro Projekt?* Die Doku ist uneinheitlich. Mit einem Key je Projekt macht es keinen Unterschied.
- *Sehen zwei Keys nur ihr eigenes Projekt, und laden ihre Charts parallel?* Ja. Die Probe mit zwei Keys lieferte je Key genau ein Projekt mit verschiedenen IDs, beide mit Icon, und die Umsatz-Charts beider Projekte luden parallel. Ein Projekt ohne Käufe liefert Umsatzpunkte wie jedes andere, keinen Fehler.
