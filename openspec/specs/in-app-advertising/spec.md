# in-app-advertising Specification

## Purpose

Regelt die Werbung in der kostenlosen Version von RevenueWatch: sparsame, feste Banner über das eigene AdMob-Konto, rechtskonforme Einwilligung (DSGVO/UMP, ATT) und die strikte Trennung von den Daten des Nutzers.

## Requirements

### Requirement: Werbung nur in der Free-Version
Die App MUST Werbung ausschließlich Nutzern ohne Premium zeigen. Für Premium-Nutzer MUST das Werbe-SDK weder initialisiert noch Werbung angefragt werden.

#### Scenario: Premium-Nutzer
- **GIVEN** der Nutzer besitzt Premium
- **WHEN** die App startet
- **THEN** wird das Werbe-SDK nicht initialisiert, und es erscheint keine Werbung und kein Werbe-Einwilligungsdialog

### Requirement: Ein fester Banner
Die App MUST in der Free-Version höchstens einen verankerten Banner im festen Standardformat (320×50) gleichzeitig zeigen, deckend und fest direkt über der schwebenden Tab-Navigation. Der Banner MUST NOT mit dem Inhalt scrollen; Inhalt, der unter Banner und Navigation weiterläuft, MUST NOT den Banner überdecken. Interstitials, App-Open-Ads, Rewarded Ads und Native Ads im Inhalt MUST NOT verwendet werden.

#### Scenario: Scrollen in der Übersicht
- **WHEN** ein Free-Nutzer in einem Bereich scrollt
- **THEN** bleibt der Banner an seiner Position über der Navigation

### Requirement: Keine Werbung an sensiblen Stellen
Werbung MUST NOT im Onboarding, auf der Premium-Kaufseite, in Verbindungs- und Anmeldedialogen, in Einwilligungsdialogen oder bei aktiver App-Sperre angezeigt werden. Werbung MUST NOT Kurven, Gesten oder Bedienelemente überdecken.

#### Scenario: Premium-Kaufseite
- **WHEN** der Nutzer die Premium-Kaufseite öffnet
- **THEN** ist kein Banner sichtbar

### Requirement: Kein leerer Werbeplatz
Kann kein Banner geladen werden (offline, keine Füllung, keine Einwilligung zur Anfrage), MUST der Platz entfallen statt als leere Fläche zu bleiben.

#### Scenario: Offline
- **WHEN** ein Free-Nutzer die App offline nutzt
- **THEN** wird kein Werbeplatz reserviert, und der Inhalt nutzt die volle Höhe

### Requirement: Einwilligung vor Werbung (UMP)
Vor der ersten Werbeanfrage MUST die App den Einwilligungsstatus über Googles User Messaging Platform einholen bzw. aktualisieren und nur gemäß diesem Status Werbung anfragen. Die Einstellungen MUST einen Eintrag zum erneuten Öffnen der Datenschutzoptionen anbieten, wenn UMP dies verlangt.

#### Scenario: Nutzer im EWR
- **WHEN** ein Free-Nutzer im EWR die App zum ersten Mal nach dem Onboarding nutzt
- **THEN** erscheint der UMP-Einwilligungsdialog vor der ersten Werbeanfrage

#### Scenario: Einwilligung ändern
- **WHEN** der Nutzer in den Einstellungen „Datenschutzoptionen für Werbung“ öffnet
- **THEN** zeigt die App das UMP-Formular erneut

### Requirement: App Tracking Transparency auf iOS
Auf iOS MUST die App den ATT-Dialog nur für Free-Nutzer und erst nach dem UMP-Ablauf anzeigen. Ohne ATT-Zustimmung MUST Werbung ohne Zugriff auf die Werbe-ID angefragt werden.

#### Scenario: ATT abgelehnt
- **WHEN** der Nutzer ATT ablehnt
- **THEN** zeigt die App weiterhin Banner ohne Nutzung der Werbe-ID

### Requirement: Keine Nutzerdaten an das Werbesystem
Die App MUST NOT Finanzdaten, Kennungen oder Inhalte aus den verbundenen Quellen des Nutzers an das Werbe-SDK übergeben, etwa als Targeting-Schlüssel oder Inhalts-URLs.

#### Scenario: Werbeanfrage
- **WHEN** die App einen Banner anfragt
- **THEN** enthält die Anfrage keine Daten aus RevenueCat oder AdMob des Nutzers

### Requirement: Eigene Werbe-IDs getrennt vom Nutzerkonto
Die Werbung MUST über die AdMob-App- und Ad-Unit-IDs von RevenueWatch selbst laufen, unabhängig vom AdMob-Konto, das der Nutzer zur Auswertung verbindet. In Entwicklungs- und Test-Builds MUST die App Test-Anzeigen verwenden.

#### Scenario: Debug-Build
- **WHEN** die App als Debug-Build läuft
- **THEN** werden ausschließlich Google-Test-Anzeigen angefragt

### Requirement: Hinweis auf Premium
Der Weg zu „Werbung entfernen“ MUST in den Einstellungen liegen. Die App MUST NOT am oder direkt neben dem Banner einen Kauf-Hinweis oder andere tippbare Elemente zeigen, damit Nutzer nicht versehentlich die Anzeige antippen. Sie MUST NOT den Nutzer mit wiederkehrenden Kauf-Popups unterbrechen.

#### Scenario: Werbung entfernen
- **WHEN** ein Free-Nutzer in den Einstellungen „Werbung entfernen“ antippt
- **THEN** öffnet sich die Premium-Kaufseite

#### Scenario: Banner ohne Bedienelemente
- **WHEN** ein Banner angezeigt wird
- **THEN** enthält der Werbeplatz nur die Anzeige, ohne Schaltfläche „Werbung entfernen“
