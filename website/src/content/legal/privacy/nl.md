---
title: "Privacyverklaring"
description: "Hoe RevenueWatch en deze website met gegevens omgaan – geen eigen backend, inkomstengegevens blijven op je apparaat, advertenties alleen in de gratis versie."
---

## 1. Verwerkingsverantwoordelijke

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Duitsland\
E-mail: [info@smartdeer.org](mailto:info@smartdeer.org)

Deze privacyverklaring geldt voor de app RevenueWatch voor iOS en Android ('app') en voor de websites revenuewatch.smartdeer.de en revenuewatch.smartdeer.org ('website').

## 2. Het belangrijkste in het kort

- RevenueWatch heeft **geen eigen backend**. Je inkomstengegevens uit RevenueCat en AdMob worden rechtstreeks tussen je apparaat en de betreffende aanbieder uitgewisseld en alleen op je apparaat opgeslagen. Wij ontvangen ze niet.
- Je inloggegevens (RevenueCat-secret-key, Google-aanmelding) worden alleen in de beveiligde opslag van je apparaat bewaard.
- De **gratis versie** toont advertenties via Google AdMob. Gepersonaliseerde advertenties en tracking vinden alleen plaats met je toestemming. Met **Premium** laadt de app geen advertentie-SDK.
- De Premium-aankoop beheren we via RevenueCat met een anonieme identificatie.
- De website plaatst geen cookies en gebruikt geen tracking.

## 3. Gegevensverwerking in de app

### 3.1 Koppeling met RevenueCat

Wanneer je een RevenueCat-project koppelt, voer je een secret key (alleen-lezen) en de project-ID in. De app gebruikt deze om statistieken en transacties van je project rechtstreeks via de API van RevenueCat op te halen. De gegevens worden uitsluitend naar RevenueCat, Inc. verzonden. Voor deze verwerking is RevenueCat je contractpartner; de voorwaarden van je RevenueCat-account zijn van toepassing. Voor het klantoverzicht haalt de app daarnaast de abonnementen en abonnementsgebeurtenissen (bijv. opzegging, verloop, betalingsprobleem) van je betalende klanten op. Daarbij verwerkt de app de klant-ID (`app_user_id`) die jouw app in RevenueCat toekent; e-mailadressen en subscriber-attributen worden niet opgeslagen. Als je een klant in de app opent, haalt de app daarnaast op wanneer die klant jouw app voor het laatst heeft geopend, in welk land, met welke app-versie en op welk platform (met systeemversie). Een nauwkeurigere locatie dan het land wordt niet opgehaald.

Je kunt meerdere RevenueCat-projecten koppelen, elk met een eigen secret key. Elke key wordt alleen gebruikt voor verzoeken van het eigen project. Verwijder je een project, dan wist de app de key, het icoon en de gegevens ervan van je apparaat.

De app laadt het icoon van een project vanaf het internetadres dat RevenueCat daarvoor opgeeft, inclusief eventuele doorverwijzingen (bijv. naar een server van Apple), en slaat het op je apparaat op. Om technische redenen ontvangen de beheerders van deze servers je IP-adres. Secret keys, omzetgegevens of klantgegevens worden daarbij niet verzonden.

### 3.2 Koppeling met AdMob

Wanneer je een AdMob-account koppelt, meld je je aan bij Google en geef je de app alleen-lezentoegang (`admob.readonly`). De app gebruikt deze om de rapporten van je AdMob-account rechtstreeks via de AdMob API op te halen. De aanmelding en alle verzoeken verlopen uitsluitend tussen je apparaat en Google. Je kunt de koppeling op elk moment in de app verbreken of de toegang in je Google-account intrekken.

### 3.3 Lokale opslag

De app slaat statistieken, rapporten, transacties en instellingen op in een database op je apparaat, zodat ze ook offline beschikbaar zijn. Daartoe behoort een klantenbestand met de klant-ID (`app_user_id`), de abonnementen en abonnementsgebeurtenissen van je betalende klanten. Voor klanten van wie je het detail hebt geopend, bevat het ook het tijdstip, het land, de app-versie en het platform (met systeemversie) van de laatste keer dat ze jouw app openden. Het verlaat het apparaat niet; alleen als je in het klantdetail 'Openen in RevenueCat' kiest, opent je browser het RevenueCat-dashboard met de klant-ID in het adres. Het klantenbestand wordt verwijderd wanneer je RevenueCat ontkoppelt, met 'Alle lokale gegevens verwijderen' of door de app te verwijderen. Inloggegevens worden bewaard in de iOS-sleutelhanger of de Android Keystore en zijn uitgesloten van back-ups van het apparaat. Met 'Alle lokale gegevens verwijderen' in de instellingen, of door de app te verwijderen, wis je al deze gegevens. De optionele app-vergrendeling gebruikt de biometrie of toegangscode van je apparaat; wij ontvangen daarbij geen gegevens.

De rechtsgrond voor het aanbieden van deze functies is de uitvoering van de gebruiksovereenkomst (art. 6, lid 1, onder b AVG). Omdat de gegevens je apparaat alleen in de richting van de betreffende aanbieder verlaten, verwerkt SmartDeer GmbH geen van je inkomstengegevens of inloggegevens.

### 3.4 Advertenties in de gratis versie (Google AdMob)

De gratis versie toont een advertentiebanner. Daarvoor gebruiken we de Google Mobile Ads SDK van Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Ierland ('Google').

- **Toestemming:** vóór de eerste advertentie vraagt de app via het User Messaging Platform (UMP) van Google om je toestemming (in de EER, het Verenigd Koninkrijk en Zwitserland). Op iOS vraagt de app daarnaast via App Tracking Transparency (ATT) of de advertentie-ID (IDFA) mag worden gebruikt. Je kunt je keuze op elk moment wijzigen in de instellingen onder 'Privacyopties voor advertenties' of in de iOS-instellingen.
- **Verwerkte gegevens:** IP-adres (en een daaruit afgeleide globale locatie), apparaat- en app-informatie, interacties met advertenties, diagnosegegevens van de SDK en – alleen met je toestemming – de advertentie-ID van je apparaat (IDFA of Google-advertentie-ID).
- **Doeleinden:** advertenties tonen en meten, met toestemming gepersonaliseerde advertenties, fraude en misbruik voorkomen.
- **Rechtsgronden:** je toestemming voor toegang tot informatie op je apparaat en voor gepersonaliseerde advertenties (§ 25, lid 1 TDDDG, art. 6, lid 1, onder a AVG). Zonder toestemming kan Google niet-gepersonaliseerde of beperkte advertenties tonen; de daarvoor technisch noodzakelijke verwerking berust op ons gerechtvaardigd belang om de gratis versie met advertenties te financieren (art. 6, lid 1, onder f AVG).
- Je inkomstengegevens, inloggegevens of identificaties van je eigen RevenueCat- en AdMob-accounts worden **niet** aan het advertentiesysteem doorgegeven.

Google verwerkt een deel van de gegevens onder eigen verantwoordelijkheid. Meer informatie: [policies.google.com/privacy](https://policies.google.com/privacy) en [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Premium-aankoop (RevenueCat)

Premium is een eenmalige aankoop via de App Store of Google Play. Om de aankoop te beheren gebruiken we RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, VS, in een eigen project dat los staat van jouw RevenueCat-project. Daarbij worden een willekeurige, anonieme app-gebruikers-ID, de aankoopbewijzen van de store en technische gegevens zoals app-versie, besturingssysteem en storeland verwerkt. Je naam of e-mailadres ontvangen we niet. De betaling zelf wordt door Apple of Google afgehandeld. De rechtsgrond is de uitvoering van de overeenkomst (art. 6, lid 1, onder b AVG). RevenueCat treedt op als onze verwerker.

### 3.6 Feedback

Als je in de app 'Feedback sturen' kiest, opent je e-mailapp met een voorbereid bericht met de app-versie, het platform en de taal. We ontvangen alleen wat je daadwerkelijk verstuurt en gebruiken dat om je verzoek af te handelen (art. 6, lid 1, onder f AVG). E-mails verwijderen we zodra ze zijn afgehandeld, tenzij bewaarplichten gelden.

## 4. Website

De website wordt gehost door IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Duitsland. Bij elk paginaverzoek verwerkt de webserver automatisch verbindingsgegevens: IP-adres, datum en tijd, opgevraagd adres, hoeveelheid overgedragen gegevens, statuscode, referrer en browseridentificatie. Dit is nodig om de website te leveren en te beveiligen (art. 6, lid 1, onder f AVG). IONOS verwijdert of anonimiseert deze logbestanden na korte tijd automatisch. IONOS treedt op als onze verwerker.

De website plaatst geen cookies, gebruikt geen analyse- of trackingdiensten en laadt geen inhoud van derden. Lettertypen worden vanaf onze eigen server geleverd.

## 5. Doorgifte naar derde landen

Google en RevenueCat kunnen gegevens naar de VS doorgeven. De grondslag is het EU-U.S. Data Privacy Framework voor zover de betreffende aanbieder gecertificeerd is, en anders de modelcontractbepalingen van de Europese Commissie (art. 46, lid 2, onder c AVG).

## 6. Bewaartermijn

- Gegevens in de app: totdat je de koppeling verbreekt, de gegevens in de instellingen verwijdert of de app verwijdert.
- Premium-aankoop: zolang de aankoop geldig is en wettelijke bewaarplichten gelden.
- Advertenties: volgens de termijnen van Google; je kunt je toestemming op elk moment intrekken.
- Serverlogbestanden van de website: enkele dagen bij IONOS.

## 7. Je rechten

Je hebt recht op inzage (art. 15 AVG), rectificatie (art. 16 AVG), wissing (art. 17 AVG), beperking van de verwerking (art. 18 AVG) en gegevensoverdraagbaarheid (art. 20 AVG). Een gegeven toestemming kun je op elk moment met werking voor de toekomst intrekken (art. 7, lid 3 AVG); in de app via 'Privacyopties voor advertenties'.

Voor zover we gegevens verwerken op basis van gerechtvaardigde belangen (art. 6, lid 1, onder f AVG), kun je op elk moment bezwaar maken op grond van je specifieke situatie (art. 21 AVG).

Om je rechten uit te oefenen volstaat een e-mail aan [info@smartdeer.org](mailto:info@smartdeer.org). Omdat we je app-gegevens niet ontvangen, kunnen we daarover geen inzage geven; je kunt ze op elk moment zelf in de app bekijken en verwijderen.

Je hebt bovendien het recht een klacht in te dienen bij een toezichthoudende autoriteit voor gegevensbescherming, bijvoorbeeld de Landesbeauftragte für den Datenschutz und die Informationsfreiheit Baden-Württemberg.

Er vindt geen geautomatiseerde besluitvorming plaats in de zin van art. 22 AVG. De app is niet gericht op kinderen jonger dan 16 jaar.

## 8. Wijzigingen

We passen deze privacyverklaring aan wanneer de app, de website of de wetgeving verandert. De hier gepubliceerde versie is van toepassing.
