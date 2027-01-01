---
title: "Datenschutzerklärung"
description: "Wie RevenueWatch und diese Website mit Daten umgehen – kein eigenes Backend, Umsatzdaten bleiben auf Ihrem Gerät, Werbung nur in der kostenlosen Version."
---

## 1. Verantwortlicher

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Deutschland\
E-Mail: [info@smartdeer.org](mailto:info@smartdeer.org)

Diese Datenschutzerklärung gilt für die App RevenueWatch für iOS und Android („App“) und für die Websites revenuewatch.smartdeer.de und revenuewatch.smartdeer.org („Website“).

## 2. Das Wichtigste in Kürze

- RevenueWatch betreibt **kein eigenes Backend**. Ihre Umsatzdaten aus RevenueCat und AdMob werden direkt zwischen Ihrem Gerät und dem jeweiligen Anbieter übertragen und nur auf Ihrem Gerät gespeichert. Wir erhalten sie nicht.
- Ihre Zugangsdaten (RevenueCat-Secret-Key, Google-Anmeldung) liegen nur im sicheren Speicher Ihres Geräts.
- In der **kostenlosen Version** zeigt die App Werbung über Google AdMob. Personalisierte Werbung und Tracking gibt es nur mit Ihrer Einwilligung. Mit **Premium** lädt die App kein Werbe-SDK.
- Den Premium-Kauf verwalten wir über RevenueCat mit einer anonymen Kennung.
- Die Website setzt keine Cookies und verwendet kein Tracking.

## 3. Datenverarbeitung in der App

### 3.1 Verbindung zu RevenueCat

Wenn Sie ein RevenueCat-Projekt verbinden, geben Sie einen Secret Key (nur lesend) und die Projekt-ID ein. Die App ruft damit Kennzahlen und Transaktionen Ihres Projekts direkt über die API von RevenueCat ab. Die Daten werden ausschließlich an RevenueCat, Inc. übertragen. Für diese Verarbeitung ist RevenueCat Ihr Vertragspartner; es gelten die Bedingungen Ihres RevenueCat-Kontos. Für die Kundensicht ruft die App außerdem die Abos und Abo-Ereignisse (z. B. Kündigung, Ablauf, Zahlungsproblem) Ihrer zahlenden Kunden ab. Dabei verarbeitet sie die Kunden-ID (`app_user_id`), die Ihre App bei RevenueCat vergibt; E-Mail-Adressen und Subscriber-Attribute werden nicht gespeichert. Öffnen Sie einen Kunden in der App, ruft sie zusätzlich ab, wann dieser Kunde Ihre App zuletzt geöffnet hat, in welchem Land, mit welcher App-Version und auf welcher Plattform (mit Systemversion). Ein genauerer Standort als das Land wird nicht abgerufen.

Sie können mehrere RevenueCat-Projekte verbinden, jedes mit einem eigenen Secret Key. Jeder Key wird nur für Abrufe seines Projekts verwendet. Entfernen Sie ein Projekt, löscht die App dessen Key, Icon und Daten von Ihrem Gerät.

Das Icon eines Projekts lädt die App von der Internetadresse, die RevenueCat dafür angibt, einschließlich möglicher Weiterleitungen (z. B. auf einen Server von Apple), und speichert es auf Ihrem Gerät. Die Betreiber dieser Server erhalten dabei technisch bedingt Ihre IP-Adresse. Secret Keys, Umsatz- oder Kundendaten werden dabei nicht übertragen.

### 3.2 Verbindung zu AdMob

Wenn Sie ein AdMob-Konto verbinden, melden Sie sich bei Google an und erteilen der App eine Nur-Lese-Berechtigung (`admob.readonly`). Die App ruft damit die Berichte Ihres AdMob-Kontos direkt über die AdMob API ab. Die Anmeldung und alle Abrufe laufen ausschließlich zwischen Ihrem Gerät und Google. Sie können die Berechtigung jederzeit in der App trennen oder in Ihrem Google-Konto widerrufen.

### 3.3 Lokale Speicherung

Kennzahlen, Berichte, Transaktionen und Einstellungen speichert die App in einer Datenbank auf Ihrem Gerät, damit sie auch offline verfügbar sind. Dazu gehört ein Kundenbestand mit der Kunden-ID (`app_user_id`), den Abos und Abo-Ereignissen Ihrer zahlenden Kunden. Für Kunden, deren Detailansicht Sie geöffnet haben, enthält er auch Zeitpunkt, Land, App-Version und Plattform (mit Systemversion) des letzten Öffnens Ihrer App. Er verlässt das Gerät nicht; nur wenn Sie im Kundendetail „In RevenueCat öffnen“ wählen, öffnet Ihr Browser das RevenueCat-Dashboard mit der Kunden-ID in der Adresse. Der Kundenbestand wird beim Trennen der RevenueCat-Verbindung, mit „Alle lokalen Daten löschen“ oder durch Deinstallation gelöscht. Zugangsdaten liegen im iOS-Schlüsselbund bzw. im Android Keystore und sind von Geräte-Backups ausgenommen. Mit „Alle lokalen Daten löschen“ in den Einstellungen oder durch Deinstallation der App entfernen Sie alle diese Daten. Die optionale App-Sperre nutzt die Biometrie bzw. den Code Ihres Geräts; wir erhalten dabei keine Daten.

Rechtsgrundlage für die Bereitstellung dieser Funktionen ist die Erfüllung des Nutzungsvertrags (Art. 6 Abs. 1 lit. b DSGVO). Da die Daten Ihr Gerät nur in Richtung des jeweiligen Anbieters verlassen, verarbeiten wir als SmartDeer GmbH dabei keine Ihrer Umsatz- oder Zugangsdaten.

### 3.4 Werbung in der kostenlosen Version (Google AdMob)

Die kostenlose Version zeigt einen Werbebanner. Dafür nutzen wir das Google Mobile Ads SDK von Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Irland („Google“).

- **Einwilligung:** Vor der ersten Werbung fragt die App über die User Messaging Platform (UMP) von Google nach Ihrer Einwilligung (im EWR, im Vereinigten Königreich und in der Schweiz). Auf iOS fragt die App zusätzlich über App Tracking Transparency (ATT), ob die Werbe-ID (IDFA) genutzt werden darf. Ihre Auswahl können Sie jederzeit in den Einstellungen unter „Datenschutzoptionen für Werbung“ bzw. in den iOS-Einstellungen ändern.
- **Verarbeitete Daten:** IP-Adresse (daraus ein ungefährer Standort), Geräte- und App-Informationen, Interaktionen mit der Werbung, Diagnosedaten des SDK und – nur mit Ihrer Einwilligung – die Werbe-ID Ihres Geräts (IDFA bzw. Google-Werbe-ID).
- **Zwecke:** Auslieferung und Messung von Werbung, mit Einwilligung personalisierte Werbung, Verhinderung von Betrug und Missbrauch.
- **Rechtsgrundlagen:** Für den Zugriff auf Informationen in Ihrem Gerät und personalisierte Werbung Ihre Einwilligung (§ 25 Abs. 1 TDDDG, Art. 6 Abs. 1 lit. a DSGVO). Ohne Einwilligung kann Google nicht personalisierte bzw. eingeschränkte Werbung ausliefern; die dafür technisch erforderliche Verarbeitung erfolgt auf Grundlage unseres berechtigten Interesses, die kostenlose Version über Werbung zu finanzieren (Art. 6 Abs. 1 lit. f DSGVO).
- Ihre Umsatzdaten, Zugangsdaten oder Kennungen Ihrer eigenen RevenueCat- und AdMob-Konten werden **nicht** an das Werbesystem übergeben.

Google verarbeitet die Daten teilweise in eigener Verantwortung. Weitere Informationen: [policies.google.com/privacy](https://policies.google.com/privacy) und [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Premium-Kauf (RevenueCat)

Premium ist ein einmaliger Kauf über den App Store bzw. Google Play. Zur Verwaltung des Kaufs nutzen wir RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, USA, in einem eigenen Projekt, das von Ihrem RevenueCat-Projekt getrennt ist. Dabei werden eine zufällige, anonyme App-User-ID, die Kaufbelege des Stores sowie technische Angaben wie App-Version, Betriebssystem und Store-Land verarbeitet. Name oder E-Mail-Adresse erhalten wir nicht. Die Zahlung selbst wickeln Apple bzw. Google ab. Rechtsgrundlage ist die Vertragserfüllung (Art. 6 Abs. 1 lit. b DSGVO). RevenueCat ist für uns als Auftragsverarbeiter tätig.

### 3.6 Feedback

Wenn Sie in der App „Feedback senden“ wählen, öffnet sich Ihre E-Mail-App mit einer vorbereiteten Nachricht, die App-Version, Plattform und Sprache enthält. Wir erhalten nur, was Sie tatsächlich absenden, und nutzen es zur Bearbeitung Ihres Anliegens (Art. 6 Abs. 1 lit. f DSGVO). E-Mails löschen wir, sobald sie erledigt sind, soweit keine Aufbewahrungspflichten bestehen.

## 4. Website

Die Website wird bei IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Deutschland, gehostet. Beim Aufruf jeder Seite verarbeitet der Webserver automatisch Verbindungsdaten: IP-Adresse, Datum und Uhrzeit, aufgerufene Adresse, übertragene Datenmenge, Statuscode, Referrer und Browser-Kennung. Das ist erforderlich, um die Website auszuliefern und ihre Sicherheit zu gewährleisten (Art. 6 Abs. 1 lit. f DSGVO). IONOS löscht bzw. anonymisiert diese Protokolle nach kurzer Zeit automatisch. IONOS ist für uns als Auftragsverarbeiter tätig.

Die Website setzt keine Cookies, verwendet keine Analyse- oder Tracking-Dienste und lädt keine Inhalte von Drittanbietern. Schriftarten werden von unserem eigenen Server geladen.

## 5. Übermittlung in Drittländer

Google und RevenueCat können Daten in die USA übermitteln. Grundlage ist das EU-U.S. Data Privacy Framework, soweit der jeweilige Anbieter zertifiziert ist, im Übrigen Standardvertragsklauseln der EU-Kommission (Art. 46 Abs. 2 lit. c DSGVO).

## 6. Speicherdauer

- Daten in der App: bis Sie die Verbindung trennen, die Daten in den Einstellungen löschen oder die App deinstallieren.
- Premium-Kauf: solange der Kauf gültig ist und gesetzliche Aufbewahrungspflichten bestehen.
- Werbung: nach den Fristen von Google; die Einwilligung können Sie jederzeit widerrufen.
- Server-Protokolle der Website: wenige Tage bei IONOS.

## 7. Ihre Rechte

Sie haben das Recht auf Auskunft (Art. 15 DSGVO), Berichtigung (Art. 16 DSGVO), Löschung (Art. 17 DSGVO), Einschränkung der Verarbeitung (Art. 18 DSGVO) und Datenübertragbarkeit (Art. 20 DSGVO). Eine erteilte Einwilligung können Sie jederzeit mit Wirkung für die Zukunft widerrufen (Art. 7 Abs. 3 DSGVO), in der App über „Datenschutzoptionen für Werbung“.

Soweit wir Daten auf Grundlage berechtigter Interessen verarbeiten (Art. 6 Abs. 1 lit. f DSGVO), können Sie aus Gründen, die sich aus Ihrer besonderen Situation ergeben, jederzeit Widerspruch einlegen (Art. 21 DSGVO).

Zur Ausübung Ihrer Rechte genügt eine E-Mail an [info@smartdeer.org](mailto:info@smartdeer.org). Da wir Ihre App-Daten nicht erhalten, können wir zu ihnen keine Auskunft geben; Sie können sie jederzeit selbst in der App einsehen und löschen.

Sie haben außerdem das Recht, sich bei einer Datenschutzaufsichtsbehörde zu beschweren, etwa beim Landesbeauftragten für den Datenschutz und die Informationsfreiheit Baden-Württemberg.

Eine automatisierte Entscheidungsfindung im Sinne von Art. 22 DSGVO findet nicht statt. Die App richtet sich nicht an Kinder unter 16 Jahren.

## 8. Änderungen

Wir passen diese Datenschutzerklärung an, wenn sich die App, die Website oder die Rechtslage ändern. Es gilt die jeweils hier veröffentlichte Fassung.
