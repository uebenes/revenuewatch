## ADDED Requirements

### Requirement: Projekt in der Kundenliste
Sind mehrere Projekte einbezogen, MUST jede Zeile der Kundenliste das Icon des Projekts zeigen (siehe revenuecat-connection), und die Liste MUST nach Projekt filterbar sein. Kacheln und Auswertungen MUST denselben Projektfilter berücksichtigen wie die Liste. Screenreader MUST den Projektnamen erhalten.

#### Scenario: Filter Projekt
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt = B wählt
- **THEN** zeigt die Liste nur Kunden von Projekt B, und Kacheln und Auswertungen beziehen sich nur auf Projekt B

#### Scenario: Projekt-Icon in der Kundenliste
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer die Kundenliste ansieht
- **THEN** zeigt jede Zeile das Icon ihres Projekts

## MODIFIED Requirements

### Requirement: Lokaler Kundenbestand
Die App MUST für jeden zahlenden Kunden der einbezogenen Projekte lokal einen Kundeneintrag mit seinen Production-Abos und den Lebenszyklus-Ereignissen (Kündigung, Aufhebung der Kündigung, Ablauf, Zahlungsproblem, Produktwechsel, Pause) führen. Ein Kunde MUST durch Projekt und Kennung bestimmt sein; dieselbe Kennung in zwei Projekten MUST als zwei Kunden gelten. Bei jeder Detailprüfung eines Kunden MUST sein Eintrag vollständig ersetzt werden. Kunden ohne Kauf MUST NOT erscheinen.

#### Scenario: Abo nach Prüfung entfernt
- **GIVEN** ein Kunde hatte bei der letzten Prüfung zwei Abos, RevenueCat liefert jetzt nur noch eines
- **WHEN** der Kunde erneut geprüft wird
- **THEN** führt der Kundenbestand für ihn nur noch dieses eine Abo

#### Scenario: Sandbox-Abo
- **WHEN** ein Kunde nur ein Abo aus der Sandbox-Umgebung hat
- **THEN** erscheint er nicht in der Kundensicht

#### Scenario: Gleiche Kennung in zwei Projekten
- **GIVEN** in Projekt A und Projekt B gibt es je einen zahlenden Kunden mit derselben Kennung
- **WHEN** der Nutzer die Kunden-Seite öffnet
- **THEN** zeigt die Liste zwei Kunden, jeweils mit eigenem Projekt, eigenen Abos und eigenem Umsatz

### Requirement: Kacheln je Zustand
Die Kunden-Seite MUST oben Kacheln mit der Zahl der Kunden je Zustand (aktiv, gekündigt – läuft noch, Zahlungsproblem, pausiert, abgelaufen, nur Einmalkauf) und eine Kachel für Abos zeigen, die in den nächsten 7 Tagen enden. Die Zahlen MUST aus demselben Bestand stammen wie die Liste und den gewählten Projektfilter berücksichtigen. Ein Tipp auf eine Kachel MUST die Liste nach diesem Zustand filtern.

#### Scenario: Kachel antippen
- **WHEN** der Nutzer die Kachel „Gekündigt – läuft noch: 41“ antippt
- **THEN** zeigt die Liste genau diese 41 Kunden

#### Scenario: Kacheln mit Projektfilter
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt = A wählt
- **THEN** zählen die Kacheln nur Kunden von Projekt A

### Requirement: Auswertungen der Kundensicht
Die Kunden-Seite MUST unter der Liste zwei Auswertungen zeigen: abgelaufene Kunden nach Grund (freiwillig, Zahlungsfehler, unbekannt) für 30 Tage, 90 Tage und 12 Monate nach Ablaufzeitpunkt sowie die Verteilung der aktiven Zeit (unter 1 Monat, 1–3, 3–12, über 12 Monate). Beide Auswertungen MUST den gewählten Projektfilter berücksichtigen. Ein Tipp auf einen Wert MUST die Liste entsprechend filtern.

#### Scenario: Kündigungsgründe
- **WHEN** im Zeitraum 90 Tage 20 Kunden freiwillig und 5 wegen Zahlungsfehlern abgelaufen sind
- **THEN** zeigt die Auswertung 20 freiwillig und 5 Zahlungsfehler, und ein Tipp auf „Zahlungsfehler“ zeigt genau diese 5 Kunden

### Requirement: Kundendetail
Ein Tipp auf einen Kunden MUST eine Unterseite mit seiner kompletten Historie öffnen: Kennung (kopierbar), Projekt mit Name und Icon, Zustand, aktive Zeit, Umsatz, Anzahl Verlängerungen, eine Zeitleiste aller Abos mit Produktwechseln, Kündigungen, Aufhebungen, Zahlungsproblemen und Pausen sowie alle Transaktionen des Kunden in diesem Projekt. Ein Tipp auf eine Transaktion MUST deren Transaktionsdetails öffnen.

#### Scenario: Kunde mit Produktwechsel
- **WHEN** der Nutzer einen Kunden öffnet, der von einem Monats- zu einem Jahresabo gewechselt hat
- **THEN** zeigt die Zeitleiste beide Abos und den Produktwechsel mit Datum

#### Scenario: Projekt im Kundendetail
- **WHEN** der Nutzer einen Kunden von Projekt B öffnet
- **THEN** nennt das Detail Projekt B und zeigt nur Abos und Transaktionen aus Projekt B

### Requirement: Kunde in RevenueCat öffnen
Das Kundendetail MUST eine Aktion „In RevenueCat öffnen“ anbieten, die den Kunden im RevenueCat-Dashboard des Projekts, zu dem er gehört, im externen Browser öffnet. Im Demo-Modus MUST die Aktion deaktiviert sein.

#### Scenario: Dashboard öffnen
- **WHEN** der Nutzer im Kundendetail „In RevenueCat öffnen“ wählt
- **THEN** öffnet sich der Browser mit der Kundenseite dieses Kunden im RevenueCat-Dashboard

#### Scenario: Kunde aus dem zweiten Projekt
- **WHEN** der Nutzer bei einem Kunden von Projekt B „In RevenueCat öffnen“ wählt
- **THEN** führt der Link zur Kundenseite in Projekt B

### Requirement: Kundenbestand beim Trennen und Projektwechsel
Der Kundenbestand MUST denselben Regeln folgen wie der Transaktionsindex: Trennen mit „Daten löschen“ und „Alle lokalen Daten löschen“ entfernen ihn vollständig; das Entfernen eines Projekts entfernt nur dessen Kunden, das Hinzufügen eines Projekts lässt die übrigen unverändert; Trennen mit „Daten behalten“ behält ihn als historischen Stand.

#### Scenario: Projektwechsel
- **GIVEN** Projekt A ist verbunden
- **WHEN** der Nutzer Projekt B hinzufügt und danach Projekt A entfernt
- **THEN** zeigt die Kunden-Seite nur noch Kunden von Projekt B

#### Scenario: Projekt entfernen
- **GIVEN** zwei Projekte sind einbezogen
- **WHEN** der Nutzer Projekt B entfernt
- **THEN** zeigt die Kunden-Seite nur noch Kunden von Projekt A
