---
title: "Informativa sulla privacy"
description: "Come RevenueWatch e questo sito trattano i dati: nessun backend proprio, i dati sui ricavi restano sul tuo dispositivo, pubblicità solo nella versione gratuita."
---

## 1. Titolare del trattamento

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Germania\
E-mail: [info@smartdeer.org](mailto:info@smartdeer.org)

La presente informativa sulla privacy si applica all'app RevenueWatch per iOS e Android («app») e ai siti revenuewatch.smartdeer.de e revenuewatch.smartdeer.org («sito»).

## 2. In sintesi

- RevenueWatch **non ha un backend proprio**. I tuoi dati sui ricavi provenienti da RevenueCat e AdMob vengono trasferiti direttamente tra il tuo dispositivo e il rispettivo fornitore e memorizzati solo sul tuo dispositivo. Noi non li riceviamo.
- Le tue credenziali (chiave segreta RevenueCat, accesso Google) sono conservate solo nella memoria sicura del tuo dispositivo.
- La **versione gratuita** mostra pubblicità tramite Google AdMob. Pubblicità personalizzata e tracciamento avvengono solo con il tuo consenso. Con **Premium** l'app non carica alcun SDK pubblicitario.
- Gestiamo l'acquisto Premium tramite RevenueCat con un identificatore anonimo.
- Il sito non utilizza cookie né tracciamento.

## 3. Trattamento dei dati nell'app

### 3.1 Collegamento a RevenueCat

Quando colleghi un progetto RevenueCat, inserisci una chiave segreta (sola lettura) e l'ID del progetto. L'app li usa per recuperare metriche e transazioni del tuo progetto direttamente tramite l'API di RevenueCat. I dati vengono trasferiti esclusivamente a RevenueCat, Inc. Per questo trattamento RevenueCat è la tua controparte contrattuale; si applicano le condizioni del tuo account RevenueCat. Per la vista clienti, l'app recupera inoltre gli abbonamenti e gli eventi di abbonamento (ad es. disdetta, scadenza, problema di pagamento) dei tuoi clienti paganti. A tal fine tratta l'ID cliente (`app_user_id`) che la tua app assegna in RevenueCat; indirizzi e-mail e attributi degli abbonati non vengono salvati. Quando apri un cliente nell'app, questa recupera inoltre quando quel cliente ha aperto la tua app l'ultima volta, in quale paese, con quale versione dell'app e su quale piattaforma (con la versione del sistema). Non viene recuperata alcuna posizione più precisa del paese.

Puoi collegare più progetti RevenueCat, ciascuno con la propria chiave segreta. Ogni chiave viene usata solo per le richieste del suo progetto. Se rimuovi un progetto, l'app elimina dal tuo dispositivo la sua chiave, la sua icona e i suoi dati.

L'app carica l'icona di un progetto dall'indirizzo internet indicato da RevenueCat, inclusi eventuali reindirizzamenti (ad es. a un server di Apple), e la salva sul tuo dispositivo. Per motivi tecnici i gestori di questi server ricevono il tuo indirizzo IP. Chiavi segrete, dati sui ricavi o dati dei clienti non vengono trasmessi.

### 3.2 Collegamento ad AdMob

Quando colleghi un account AdMob, accedi con Google e concedi all'app un accesso in sola lettura (`admob.readonly`). L'app lo usa per recuperare i report del tuo account AdMob direttamente tramite l'API AdMob. L'accesso e tutte le richieste avvengono esclusivamente tra il tuo dispositivo e Google. Puoi scollegare l'account nell'app o revocare l'accesso nel tuo account Google in qualsiasi momento.

### 3.3 Memorizzazione locale

L'app salva metriche, report, transazioni e impostazioni in un database sul tuo dispositivo, in modo che siano disponibili anche offline. Ne fa parte un elenco clienti con l'ID cliente (`app_user_id`), gli abbonamenti e gli eventi di abbonamento dei tuoi clienti paganti. Per i clienti di cui hai aperto il dettaglio, contiene anche data e ora, paese, versione dell'app e piattaforma (con la versione del sistema) dell'ultima apertura della tua app. Non lascia il dispositivo; solo se scegli «Apri in RevenueCat» nel dettaglio cliente, il browser apre la dashboard di RevenueCat con l'ID cliente nell'indirizzo. L'elenco clienti viene eliminato quando scolleghi RevenueCat, con «Elimina tutti i dati locali» o disinstallando l'app. Le credenziali sono conservate nel portachiavi iOS o nell'Android Keystore ed escluse dai backup del dispositivo. «Elimina tutti i dati locali» nelle impostazioni, oppure la disinstallazione dell'app, rimuove tutti questi dati. Il blocco facoltativo dell'app utilizza la biometria o il codice del tuo dispositivo; non riceviamo alcun dato al riguardo.

La base giuridica per fornire queste funzioni è l'esecuzione del contratto d'uso (art. 6, par. 1, lett. b GDPR). Poiché i dati lasciano il tuo dispositivo solo in direzione del rispettivo fornitore, SmartDeer GmbH non tratta alcun tuo dato sui ricavi né alcuna tua credenziale.

### 3.4 Pubblicità nella versione gratuita (Google AdMob)

La versione gratuita mostra un banner pubblicitario. A tal fine utilizziamo il Google Mobile Ads SDK di Google Ireland Limited, Gordon House, Barrow Street, Dublino 4, Irlanda («Google»).

- **Consenso:** prima del primo annuncio l'app ti chiede il consenso tramite la User Messaging Platform (UMP) di Google (nel SEE, nel Regno Unito e in Svizzera). Su iOS l'app chiede inoltre tramite App Tracking Transparency (ATT) se può essere utilizzato l'identificatore pubblicitario (IDFA). Puoi modificare la tua scelta in qualsiasi momento nelle impostazioni in «Opzioni privacy annunci» o nelle impostazioni di iOS.
- **Dati trattati:** indirizzo IP (e una posizione approssimativa da esso ricavata), informazioni sul dispositivo e sull'app, interazioni con gli annunci, dati diagnostici dell'SDK e, solo con il tuo consenso, l'ID pubblicitario del tuo dispositivo (IDFA o ID pubblicità Google).
- **Finalità:** pubblicazione e misurazione degli annunci, pubblicità personalizzata con consenso, prevenzione di frodi e abusi.
- **Basi giuridiche:** il tuo consenso per l'accesso alle informazioni sul tuo dispositivo e per la pubblicità personalizzata (§ 25, comma 1 TDDDG, art. 6, par. 1, lett. a GDPR). Senza consenso, Google può mostrare annunci non personalizzati o limitati; il trattamento tecnicamente necessario a tal fine si basa sul nostro legittimo interesse a finanziare la versione gratuita con la pubblicità (art. 6, par. 1, lett. f GDPR).
- I tuoi dati sui ricavi, le credenziali o gli identificatori dei tuoi account RevenueCat e AdMob **non** vengono trasmessi al sistema pubblicitario.

Google tratta parte dei dati in qualità di titolare autonomo. Ulteriori informazioni: [policies.google.com/privacy](https://policies.google.com/privacy) e [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Acquisto Premium (RevenueCat)

Premium è un acquisto una tantum tramite App Store o Google Play. Per gestire l'acquisto utilizziamo RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, USA, in un nostro progetto separato e indipendente dal tuo progetto RevenueCat. Vengono trattati un ID utente dell'app casuale e anonimo, le ricevute di acquisto dello store e dati tecnici come versione dell'app, sistema operativo e paese dello store. Non riceviamo il tuo nome né il tuo indirizzo e-mail. Il pagamento stesso è gestito da Apple o Google. La base giuridica è l'esecuzione del contratto (art. 6, par. 1, lett. b GDPR). RevenueCat agisce in qualità di nostro responsabile del trattamento.

### 3.6 Feedback

Se scegli «Invia feedback» nell'app, si apre la tua app di posta con un messaggio predisposto contenente versione dell'app, piattaforma e lingua. Riceviamo solo ciò che invii effettivamente e lo utilizziamo per gestire la tua richiesta (art. 6, par. 1, lett. f GDPR). Cancelliamo le e-mail una volta evase, salvo obblighi di conservazione.

## 4. Sito

Il sito è ospitato da IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Germania. A ogni richiesta di una pagina il server web tratta automaticamente dati di connessione: indirizzo IP, data e ora, indirizzo richiesto, quantità di dati trasferiti, codice di stato, referrer e identificativo del browser. Ciò è necessario per fornire il sito e garantirne la sicurezza (art. 6, par. 1, lett. f GDPR). IONOS cancella o anonimizza automaticamente questi log dopo breve tempo. IONOS agisce in qualità di nostro responsabile del trattamento.

Il sito non utilizza cookie, servizi di analisi o tracciamento e non carica contenuti di terzi. I font vengono forniti dal nostro server.

## 5. Trasferimenti verso paesi terzi

Google e RevenueCat possono trasferire dati negli Stati Uniti. La base è l'EU-U.S. Data Privacy Framework, se il rispettivo fornitore è certificato, altrimenti le clausole contrattuali tipo della Commissione europea (art. 46, par. 2, lett. c GDPR).

## 6. Periodo di conservazione

- Dati nell'app: finché non scolleghi la fonte, elimini i dati nelle impostazioni o disinstalli l'app.
- Acquisto Premium: finché l'acquisto è valido e sussistono obblighi legali di conservazione.
- Pubblicità: secondo i periodi di Google; puoi revocare il consenso in qualsiasi momento.
- Log del server del sito: pochi giorni presso IONOS.

## 7. I tuoi diritti

Hai diritto di accesso (art. 15 GDPR), rettifica (art. 16 GDPR), cancellazione (art. 17 GDPR), limitazione del trattamento (art. 18 GDPR) e portabilità dei dati (art. 20 GDPR). Puoi revocare un consenso in qualsiasi momento con effetto per il futuro (art. 7, par. 3 GDPR); nell'app tramite «Opzioni privacy annunci».

Se trattiamo dati sulla base di legittimi interessi (art. 6, par. 1, lett. f GDPR), puoi opporti in qualsiasi momento per motivi connessi alla tua situazione particolare (art. 21 GDPR).

Per esercitare i tuoi diritti basta un'e-mail a [info@smartdeer.org](mailto:info@smartdeer.org). Poiché non riceviamo i dati della tua app, non possiamo fornire informazioni su di essi; puoi consultarli ed eliminarli tu stesso nell'app in qualsiasi momento.

Hai inoltre il diritto di proporre reclamo a un'autorità di controllo per la protezione dei dati, ad esempio il Garante per la protezione dei dati e la libertà d'informazione del Baden-Württemberg.

Non avviene alcun processo decisionale automatizzato ai sensi dell'art. 22 GDPR. L'app non è destinata a minori di 16 anni.

## 8. Modifiche

Aggiorniamo la presente informativa quando cambiano l'app, il sito o la situazione giuridica. Vale la versione pubblicata qui.
