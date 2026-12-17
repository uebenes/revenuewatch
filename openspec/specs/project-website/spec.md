# project-website Specification

## Purpose

Öffentliche, mehrsprachige Produkt-Website von RevenueWatch: stellt die App vor, veröffentlicht die für die Stores nötigen Rechtstexte und `app-ads.txt` und ist für Suchmaschinen in allen App-Sprachen optimiert.

## Requirements

### Requirement: Sprachen der Website
Die Website MUST jede Seite in allen zwölf Sprachen der App anbieten: de, en, fr, es, pt-BR, it, nl, pl, tr, ja, ko und zh-Hans. Inhalte einer Sprache MUST vollständig in dieser Sprache vorliegen; ein Rückfall auf eine andere Sprache innerhalb einer Seite MUST NOT vorkommen.

#### Scenario: Vollständigkeit
- **WHEN** die Website gebaut wird
- **THEN** existiert jede Seite (Startseite, Datenschutzerklärung, Nutzungsbedingungen, Impressum) in allen zwölf Sprachen

#### Scenario: Fehlende Übersetzung
- **WHEN** für eine Sprache ein Text oder eine Seite fehlt
- **THEN** schlägt der Build bzw. die Prüfung fehl, statt eine unvollständige Seite auszuliefern

### Requirement: Kanonische Adressen je Sprache
Jede Sprachfassung MUST genau eine kanonische Adresse haben. Deutsch MUST unter `https://revenuewatch.smartdeer.de/` liegen, Englisch unter `https://revenuewatch.smartdeer.org/`, die übrigen Sprachen unter `https://revenuewatch.smartdeer.org/<sprache>/` mit den Pfadpräfixen fr, es, pt-br, it, nl, pl, tr, ja, ko, zh-hans.

#### Scenario: Deutsche Startseite
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.de/` aufruft
- **THEN** erhält er die deutsche Startseite mit Status 200

#### Scenario: Französische Startseite
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.org/fr/` aufruft
- **THEN** erhält er die französische Startseite mit Status 200

### Requirement: Weiterleitung auf die kanonische Adresse
Wird eine Sprachfassung über die falsche Domain, über HTTP oder über eine `www.`-Variante aufgerufen, MUST der Server dauerhaft (301) auf die kanonische HTTPS-Adresse derselben Seite umleiten. Eine Weiterleitung anhand der Browsersprache MUST NOT erfolgen.

#### Scenario: Fremdsprache auf der .de-Domain
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.de/fr/privacy/` aufruft
- **THEN** leitet der Server mit 301 auf `https://revenuewatch.smartdeer.org/fr/privacy/` um

#### Scenario: Deutsch auf der .org-Domain
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.org/de/datenschutz/` aufruft
- **THEN** leitet der Server mit 301 auf `https://revenuewatch.smartdeer.de/datenschutz/` um

#### Scenario: HTTP
- **WHEN** ein Besucher `http://revenuewatch.smartdeer.org/` aufruft
- **THEN** leitet der Server mit 301 auf `https://revenuewatch.smartdeer.org/` um

#### Scenario: Browsersprache
- **WHEN** ein Browser mit Sprache Japanisch `https://revenuewatch.smartdeer.org/` aufruft
- **THEN** erhält er die englische Startseite ohne Weiterleitung

### Requirement: Stabile Adressen der Rechtstexte
Die Rechtsseiten MUST unter festen, dauerhaft gültigen Pfaden liegen: auf Deutsch `/datenschutz/`, `/nutzungsbedingungen/` und `/impressum/`, in allen anderen Sprachen `/privacy/`, `/terms/` und `/imprint/` unterhalb des Sprachpräfixes. Diese Adressen werden in App, Store-Einträgen und Google-Consent-Screen hinterlegt und MUST NOT ohne dauerhafte Weiterleitung geändert werden.

#### Scenario: Englische Datenschutzerklärung
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.org/privacy/` aufruft
- **THEN** erhält er die englische Datenschutzerklärung mit Status 200

#### Scenario: Deutsche Nutzungsbedingungen
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.de/nutzungsbedingungen/` aufruft
- **THEN** erhält er die deutschen Nutzungsbedingungen mit Status 200

### Requirement: Sprachauswahl
Jede Seite MUST eine Sprachauswahl anbieten, die auf dieselbe Seite in der gewählten Sprache unter deren kanonischer Adresse verlinkt. Die Sprachauswahl MUST ohne Client-JavaScript funktionieren.

#### Scenario: Wechsel von der Datenschutzerklärung
- **WHEN** ein Besucher auf der deutschen Datenschutzerklärung „日本語“ wählt
- **THEN** landet er auf `https://revenuewatch.smartdeer.org/ja/privacy/`

### Requirement: Startseite
Die Startseite MUST die App vorstellen: Nutzen (RevenueCat- und AdMob-Einnahmen in einer App), wichtigste Funktionen, Datenschutzversprechen (kein eigenes Backend, Finanzdaten bleiben auf dem Gerät), Free- und Premium-Version, häufige Fragen und Links bzw. Hinweise zu App Store und Google Play. Solange ein Store-Link nicht feststeht, MUST statt des Links ein Hinweis „demnächst verfügbar“ erscheinen.

#### Scenario: Store-Link noch unbekannt
- **WHEN** die Website ohne App-Store-Link gebaut wird
- **THEN** zeigt die Startseite für den App Store einen Hinweis „demnächst verfügbar“ statt eines toten Links

### Requirement: Datenschutzerklärung
Die Datenschutzerklärung MUST die Datenflüsse der App so beschreiben wie die Datenschutzangaben der Stores: kein eigenes Backend; Finanzdaten werden nur direkt zwischen Gerät und RevenueCat bzw. AdMob übertragen; Google Mobile Ads mit Einwilligung (UMP/ATT) nur in der Free-Version; RevenueCat für den Premium-Kauf; lokale Speicherung und Löschung auf dem Gerät. Für die Website selbst MUST sie Server-Logs des Hosters nennen und festhalten, dass keine Cookies und kein Tracking eingesetzt werden.

#### Scenario: Werbung erwähnt
- **WHEN** die Datenschutzerklärung in einer beliebigen Sprache gelesen wird
- **THEN** nennt sie Google Mobile Ads, die Einwilligung über UMP bzw. ATT und dass Premium-Nutzer keine Werbung und kein Werbe-SDK laden

#### Scenario: Website ohne Tracking
- **WHEN** ein Besucher eine beliebige Seite der Website lädt
- **THEN** werden keine Cookies gesetzt und keine Ressourcen von Drittanbietern geladen

### Requirement: Verbindliche Sprachfassung der Rechtstexte
Die deutsche Fassung von Datenschutzerklärung, Nutzungsbedingungen und Impressum MUST die verbindliche sein. Jede andere Sprachfassung dieser Seiten MUST einen Hinweis in ihrer Sprache tragen, dass es sich um eine Übersetzung handelt, und auf die deutsche Fassung verlinken. Jede Rechtsseite MUST ein Stand-Datum zeigen.

#### Scenario: Übersetzte Nutzungsbedingungen
- **WHEN** ein Besucher die koreanischen Nutzungsbedingungen öffnet
- **THEN** sieht er einen koreanischen Hinweis auf die verbindliche deutsche Fassung mit Link dorthin

### Requirement: Impressum und Kontakt
Die Website MUST ein Impressum mit den Anbieterangaben der SmartDeer GmbH enthalten, das von jeder Seite aus mit einem Klick erreichbar ist, ebenso Datenschutzerklärung und Nutzungsbedingungen.

#### Scenario: Fußzeile
- **WHEN** ein Besucher eine beliebige Seite öffnet
- **THEN** enthält die Fußzeile Links zu Impressum, Datenschutzerklärung und Nutzungsbedingungen in der Sprache der Seite

### Requirement: Suchmaschinen-Metadaten
Jede Seite MUST einen eigenen Titel und eine eigene Beschreibung in ihrer Sprache, `<html lang>`, einen `canonical`-Verweis auf ihre kanonische Adresse, `hreflang`-Verweise auf alle zwölf Sprachfassungen samt `x-default` (Englisch) sowie Open-Graph- und Twitter-Card-Angaben mit Vorschaubild haben.

#### Scenario: Gegenseitige hreflang-Verweise
- **WHEN** die italienische Startseite auf `hreflang` verweist
- **THEN** verweisen alle anderen Sprachfassungen der Startseite ebenfalls auf die italienische, und jeder Verweis zeigt auf eine kanonische Adresse

### Requirement: Strukturierte Daten
Die Startseiten MUST strukturierte Daten nach schema.org enthalten (`MobileApplication` mit Name, Betriebssystemen, Kategorie und Preisangabe der kostenlosen App sowie `Organization` für SmartDeer). Bewertungen oder Angaben, die nicht zutreffen, MUST NOT enthalten sein.

#### Scenario: App-Daten
- **WHEN** eine Startseite ausgeliefert wird
- **THEN** enthält sie ein gültiges JSON-LD-Objekt vom Typ `MobileApplication` ohne erfundene Bewertungen

### Requirement: Sitemap und robots.txt
Beide Domains MUST eine `robots.txt` ausliefern, die das Crawlen erlaubt und auf die Sitemap der eigenen Domain verweist. Jede Sitemap MUST die kanonischen Adressen ihrer Domain mit allen Sprachalternativen (`xhtml:link`) enthalten.

#### Scenario: Sitemap der .org-Domain
- **WHEN** ein Crawler `https://revenuewatch.smartdeer.org/sitemap.xml` abruft
- **THEN** enthält sie alle Seiten der elf Sprachen auf `.org` mit Verweisen auf alle zwölf Sprachfassungen, aber keine Adresse auf `.de`

### Requirement: Fehlerseite
Nicht vorhandene Adressen MUST mit Status 404 und einer Fehlerseite in der Sprache der Domain bzw. des Sprachpräfixes beantwortet werden, die zur Startseite verlinkt und mit `noindex` markiert ist.

#### Scenario: Unbekannte Seite
- **WHEN** ein Besucher `https://revenuewatch.smartdeer.org/es/gibt-es-nicht/` aufruft
- **THEN** erhält er Status 404 und eine spanische Fehlerseite mit Link zur spanischen Startseite

### Requirement: app-ads.txt
Die Website MUST unter `https://revenuewatch.smartdeer.org/app-ads.txt` die `app-ads.txt` mit dem Eintrag des AdMob-Publisher-Kontos der App ausliefern (Status 200, `text/plain`).

#### Scenario: AdMob-Crawler
- **WHEN** der AdMob-Crawler `https://revenuewatch.smartdeer.org/app-ads.txt` abruft
- **THEN** erhält er eine Datei mit der Zeile `google.com, pub-…, DIRECT, f08c47fec0942fa0` des Publisher-Kontos

### Requirement: Ladezeit und Barrierefreiheit
Die Seiten MUST ohne Client-JavaScript vollständig nutzbar sein, Schriften und Bilder selbst ausliefern, Bilder mit Alternativtext und festen Abmessungen einbinden und gut lesbar auf Mobilgeräten darstellen (responsives Layout, ausreichender Kontrast). Unveränderliche Assets MUST mit langer Cache-Dauer, HTML-Seiten MUST ohne lange Cache-Dauer ausgeliefert werden.

#### Scenario: Ohne JavaScript
- **WHEN** ein Besucher die Website mit deaktiviertem JavaScript nutzt
- **THEN** sind alle Inhalte, die Sprachauswahl und alle Links verfügbar
