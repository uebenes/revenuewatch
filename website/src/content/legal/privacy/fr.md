---
title: "Politique de confidentialité"
description: "Comment RevenueWatch et ce site traitent les données – pas de backend, les données de revenus restent sur votre appareil, publicité uniquement dans la version gratuite."
---

## 1. Responsable du traitement

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Allemagne\
E-mail : [info@smartdeer.org](mailto:info@smartdeer.org)

La présente politique de confidentialité s'applique à l'app RevenueWatch pour iOS et Android (« l'app ») ainsi qu'aux sites revenuewatch.smartdeer.de et revenuewatch.smartdeer.org (« le site »).

## 2. L'essentiel en bref

- RevenueWatch n'a **pas de backend**. Vos données de revenus issues de RevenueCat et d'AdMob sont transmises directement entre votre appareil et le fournisseur concerné et stockées uniquement sur votre appareil. Nous ne les recevons pas.
- Vos identifiants (clé secrète RevenueCat, connexion Google) sont conservés uniquement dans le stockage sécurisé de votre appareil.
- La **version gratuite** affiche de la publicité via Google AdMob. La publicité personnalisée et le suivi n'ont lieu qu'avec votre consentement. Avec **Premium**, l'app ne charge aucun SDK publicitaire.
- Nous gérons l'achat Premium via RevenueCat à l'aide d'un identifiant anonyme.
- Le site ne dépose aucun cookie et n'utilise aucun suivi.

## 3. Traitement des données dans l'app

### 3.1 Connexion à RevenueCat

Lorsque vous connectez un projet RevenueCat, vous saisissez une clé secrète (lecture seule) et l'ID du projet. L'app les utilise pour récupérer les indicateurs et transactions de votre projet directement via l'API de RevenueCat. Les données sont transmises exclusivement à RevenueCat, Inc. Pour ce traitement, RevenueCat est votre partenaire contractuel ; les conditions de votre compte RevenueCat s'appliquent. Pour la vue clients, l'app récupère également les abonnements et les événements d'abonnement (p. ex. résiliation, expiration, problème de paiement) de vos clients payants. Elle traite pour cela l'ID client (`app_user_id`) que votre app attribue dans RevenueCat ; les adresses e-mail et les attributs d'abonné ne sont pas enregistrés. Lorsque vous ouvrez un client dans l'app, celle-ci récupère en outre la date et l'heure auxquelles ce client a ouvert votre app pour la dernière fois, le pays, la version de l'app et la plateforme (avec la version du système). Aucune localisation plus précise que le pays n'est récupérée.

Vous pouvez connecter plusieurs projets RevenueCat, chacun avec sa propre clé secrète. Chaque clé n'est utilisée que pour les requêtes de son projet. Si vous supprimez un projet, l'app efface de votre appareil sa clé, son icône et ses données.

L'app charge l'icône d'un projet depuis l'adresse Internet indiquée par RevenueCat, y compris d'éventuelles redirections (p. ex. vers un serveur d'Apple), et l'enregistre sur votre appareil. Pour des raisons techniques, les exploitants de ces serveurs reçoivent votre adresse IP. Aucune clé secrète, aucune donnée de revenus ni aucune donnée client n'est transmise à cette occasion.

### 3.2 Connexion à AdMob

Lorsque vous connectez un compte AdMob, vous vous connectez avec Google et accordez à l'app un accès en lecture seule (`admob.readonly`). L'app l'utilise pour récupérer les rapports de votre compte AdMob directement via l'API AdMob. La connexion et toutes les requêtes ont lieu exclusivement entre votre appareil et Google. Vous pouvez à tout moment déconnecter le compte dans l'app ou révoquer l'accès dans votre compte Google.

### 3.3 Stockage local

L'app enregistre les indicateurs, rapports, transactions et réglages dans une base de données sur votre appareil afin qu'ils restent disponibles hors ligne. Cela comprend une liste de clients avec l'ID client (`app_user_id`), les abonnements et les événements d'abonnement de vos clients payants. Pour les clients dont vous avez ouvert le détail, elle contient aussi la date et l'heure, le pays, la version de l'app et la plateforme (avec la version du système) de la dernière ouverture de votre app. Elle ne quitte pas l'appareil ; ce n'est que si vous choisissez « Ouvrir dans RevenueCat » dans le détail d'un client que votre navigateur ouvre le tableau de bord RevenueCat avec l'ID client dans l'adresse. La liste de clients est supprimée lorsque vous déconnectez RevenueCat, avec « Supprimer toutes les données locales » ou en désinstallant l'app. Les identifiants sont conservés dans le trousseau iOS ou l'Android Keystore et exclus des sauvegardes de l'appareil. « Supprimer toutes les données locales » dans les réglages, ou la désinstallation de l'app, efface toutes ces données. Le verrouillage facultatif de l'app utilise la biométrie ou le code de votre appareil ; nous ne recevons aucune donnée à ce titre.

La base juridique pour fournir ces fonctions est l'exécution du contrat d'utilisation (art. 6, par. 1, point b du RGPD). Comme les données ne quittent votre appareil qu'en direction du fournisseur concerné, SmartDeer GmbH ne traite aucune de vos données de revenus ni aucun de vos identifiants.

### 3.4 Publicité dans la version gratuite (Google AdMob)

La version gratuite affiche une bannière publicitaire. Nous utilisons pour cela le Google Mobile Ads SDK de Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Irlande (« Google »).

- **Consentement :** avant la première publicité, l'app vous demande votre consentement via la User Messaging Platform (UMP) de Google (dans l'EEE, au Royaume-Uni et en Suisse). Sur iOS, l'app vous demande en outre via App Tracking Transparency (ATT) si l'identifiant publicitaire (IDFA) peut être utilisé. Vous pouvez modifier votre choix à tout moment dans les réglages sous « Options de confidentialité publicitaire » ou dans les réglages d'iOS.
- **Données traitées :** adresse IP (et localisation approximative qui en découle), informations sur l'appareil et l'app, interactions avec les annonces, données de diagnostic du SDK et – uniquement avec votre consentement – l'identifiant publicitaire de votre appareil (IDFA ou identifiant publicitaire Google).
- **Finalités :** diffusion et mesure des annonces, publicité personnalisée avec consentement, prévention de la fraude et des abus.
- **Bases juridiques :** votre consentement pour l'accès aux informations de votre appareil et pour la publicité personnalisée (§ 25, al. 1 TDDDG, art. 6, par. 1, point a du RGPD). Sans consentement, Google peut diffuser des annonces non personnalisées ou limitées ; le traitement techniquement nécessaire à cet effet repose sur notre intérêt légitime à financer la version gratuite par la publicité (art. 6, par. 1, point f du RGPD).
- Vos données de revenus, identifiants ou les identifiants de vos propres comptes RevenueCat et AdMob ne sont **pas** transmis au système publicitaire.

Google traite une partie des données sous sa propre responsabilité. Plus d'informations : [policies.google.com/privacy](https://policies.google.com/privacy) et [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Achat Premium (RevenueCat)

Premium est un achat unique via l'App Store ou Google Play. Pour gérer l'achat, nous utilisons RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, États-Unis, dans un projet distinct qui nous est propre et indépendant de votre projet RevenueCat. Sont traités un ID utilisateur d'app aléatoire et anonyme, les reçus d'achat du store ainsi que des informations techniques telles que la version de l'app, le système d'exploitation et le pays du store. Nous ne recevons ni votre nom ni votre adresse e-mail. Le paiement lui-même est traité par Apple ou Google. La base juridique est l'exécution du contrat (art. 6, par. 1, point b du RGPD). RevenueCat agit en tant que sous-traitant pour notre compte.

### 3.6 Commentaires

Si vous choisissez « Envoyer un avis » dans l'app, votre app de messagerie s'ouvre avec un message préparé contenant la version de l'app, la plateforme et la langue. Nous ne recevons que ce que vous envoyez réellement et l'utilisons pour traiter votre demande (art. 6, par. 1, point f du RGPD). Nous supprimons les e-mails une fois traités, sauf obligation de conservation.

## 4. Site web

Le site est hébergé par IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Allemagne. À chaque consultation d'une page, le serveur web traite automatiquement des données de connexion : adresse IP, date et heure, adresse consultée, volume de données transférées, code de statut, référent et identifiant du navigateur. Cela est nécessaire pour fournir le site et en garantir la sécurité (art. 6, par. 1, point f du RGPD). IONOS supprime ou anonymise automatiquement ces journaux après une courte durée. IONOS agit en tant que sous-traitant pour notre compte.

Le site ne dépose aucun cookie, n'utilise aucun service d'analyse ou de suivi et ne charge aucun contenu de tiers. Les polices sont servies depuis notre propre serveur.

## 5. Transferts vers des pays tiers

Google et RevenueCat peuvent transférer des données vers les États-Unis. La base en est l'EU-U.S. Data Privacy Framework lorsque le fournisseur concerné est certifié, et à défaut les clauses contractuelles types de la Commission européenne (art. 46, par. 2, point c du RGPD).

## 6. Durée de conservation

- Données dans l'app : jusqu'à ce que vous vous déconnectiez, supprimiez les données dans les réglages ou désinstalliez l'app.
- Achat Premium : tant que l'achat est valable et que des obligations légales de conservation s'appliquent.
- Publicité : selon les durées de conservation de Google ; vous pouvez retirer votre consentement à tout moment.
- Journaux serveur du site : quelques jours chez IONOS.

## 7. Vos droits

Vous disposez d'un droit d'accès (art. 15 du RGPD), de rectification (art. 16 du RGPD), d'effacement (art. 17 du RGPD), de limitation du traitement (art. 18 du RGPD) et à la portabilité des données (art. 20 du RGPD). Vous pouvez retirer votre consentement à tout moment avec effet pour l'avenir (art. 7, par. 3 du RGPD) ; dans l'app via « Options de confidentialité publicitaire ».

Lorsque nous traitons des données sur la base d'intérêts légitimes (art. 6, par. 1, point f du RGPD), vous pouvez vous y opposer à tout moment pour des raisons tenant à votre situation particulière (art. 21 du RGPD).

Pour exercer vos droits, il suffit d'envoyer un e-mail à [info@smartdeer.org](mailto:info@smartdeer.org). Comme nous ne recevons pas les données de votre app, nous ne pouvons pas vous renseigner à leur sujet ; vous pouvez les consulter et les supprimer vous-même dans l'app à tout moment.

Vous avez également le droit d'introduire une réclamation auprès d'une autorité de contrôle de la protection des données, par exemple le délégué à la protection des données et à la liberté d'information du Land de Bade-Wurtemberg.

Aucune prise de décision automatisée au sens de l'art. 22 du RGPD n'a lieu. L'app ne s'adresse pas aux enfants de moins de 16 ans.

## 8. Modifications

Nous mettons à jour la présente politique de confidentialité lorsque l'app, le site ou la situation juridique évoluent. La version publiée ici fait foi.
