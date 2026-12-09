---
layout: page
title: Architecture pour des applications réactives
---

Le fonctionnement d'une **application réactive** fait intervenir plusieurs éléments logiciels décrits dans le chapitre ci-après.

# Vue générale

### Les "applications"
Les utilisateurs peuvent exécuter une **application** sur un de leurs _appareils / terminaux_ munis d'un moyen de communication avec un humain (écran, clavier, souris ...). Selon la variante technique choisie, un utilisateur lance une application portant un nom (comme `monAppli`):
- soit dans un browser _en ouvrant la page Web_ de l'application: l'URL définit où le logiciel de l'application est stocké.
- soit _en l'installant_ sur un de ses appareils depuis un _magasin d'applications_ puis en la lançant.

> Sur un terminal donné, l'application `monAppli` est ou n'est pas en exécution, il n'est pas possible d'en lancer plusieurs simultanément.

### Les "services" de traitement des données
Un **service**:
- porte un nom qui qualifie synthétiquement son _objet / fonctionnalité_.
- il supporte plusieurs **opérations**: il correspond à un logiciel qui peut être déployé sur un ou plusieurs **sites** gérés par un ou des _opérateurs_.
  - un _site_ est identifié par un code auquel correspondre une URL.
- les opérations sont demandées par une application en citant l'URL du site est déployé le service. Une opération,
  - reçoit en entrée des paramètres, 
  - effectue le traitement demandé, 
  - retourne un résultat qui en général va influer sur l'affichage de l'application l'ayant sollicitée.

En première approche lorsqu'une opération d'un **service** (déployé par un _opérateur_) est invoquée, un **programme** démarre _quelque part sur Internet_, exécute le traitement demandé puis s'arrête.

Si logiquement ceci est perçu comme tel vu de l'extérieur, le scénario _technique_ est un peu différent:
- au lieu de se terminer après la fin de l'opération, le programme reste _vivant_ en attendant qu'une autre opération soit demandée afin que l'énergie de calcul dépensée pour le chargement du programme soit _amortie_ sur un plus grand nombre d'opérations.
- le programme de plus est capable de traiter plusieurs opérations en parallèle.
- de facto le programme ne s'arrête que quand aucune demande d'opérations n'est parvenue _pendant un certain temps_.
- si le service est très sollicité, plusieurs programmes peuvent être lancés, sur des calculateurs différents le cas échéant, afin d'écouler le trafic des demandes d'opérations.

> Le temps au bout duquel un programme de traitement du service s'arrête en l'absence de trafic est un des paramètres de configuration de l'installation du service, de même que le nombre maximal de programmes s'exécutant en parallèle. 

> Certaines configurations peuvent fixer un nombre fixe de ces exécutions et spécifier que les programmes ne s'arrêtent pas même en l'absence de trafic: les choix résultent d'une valorisation économique dépendant des tarifs des fournisseurs de traitements à distance.

> UNE **application** donnée, par exemple `monAppli`, peut faire appel à plusieurs **services**, par exemple `assocs` et `rando`. Une application qui ne fait appel à aucun service a un comportement de _calculette_ et n'utilise aucune donnée externe.

### La "base de donnée d'un service", sa partition par "organisation"
En première approche un **service** déployé (`rando` par exemple) a **SA** base de données (`DB-A` par exemple). Des services différents peuvent se partager la base du site.

La base de données est **partitionnée** par **organisation**:
- Les données relatives à une organisation `amis94` sont totalement disjointes de celles de l'organisation `balad59` mais la structure des données est unique.
- **une opération d'un service est strictement spécifique à UNE organisation** et n'accède dans la base de données qu'aux données de celle-ci.

> Ce dispositif _multi-tenant_ rend possible d'ajouter une nouvelle organisation sans interruption des services (même ceux en cours d'exécution).

Toutefois, ce mécanisme peut conduire à avoir une base de données trop volumineuse quand un grand nombre d'organisations sont supportées. Pour éviter ce problème, un **service** peut disposer de bases annexes, **chacune dédiée à une seule organisation**.
- ceci est déclaré dans la configuration logicielle de déploiement.

> Ajouter une nouvelle organisation ne demande pas de redéployer le site, SAUF s'il a été décidé de lui attribuer une base propriétaire (ce qui nécessite de déployer aussi cette base).

> Vu de l'extérieur c'est _comme si_ il n'y avait qu'une base unique et même c'est _comme si_ celle-ci était dédiée à l'organisation spécifiée en paramètre de chaque opération du service.

> **L'intégration des données provenant de plusieurs services** se fait au niveau des applications. Par clarté de conception mais surtout parce qu'invoquer une opération demande des _credentials_ cryptés qui ne sont détenus que par les applications mais jamais par les services.

> L'intégration des données provenant de plusieurs organisations pour un service donné se fait au niveau des applications: une _opération_ ne traite qu'une organisation.

### Le "storage de fichiers d'un service", sa partition par "organisation"
Un _storage_ a une structure qui s'apparente à un _file-system_.
- le stockage d'un _fichier_ (contenu binaire crypté) se fait en une opération atomique,
- le stockage de plusieurs fichiers ne fait pas l'objet d'un commit de type ACID (chacun peut ou non avoir été mis à jour).

Le _storage_ est également partitionné par _organisation_.

Comme pour une base de données, au cas où le volume l'exigerait, des _storage_ abnnexe propriété chacun d'une seule organisation peuvent exister, chacun avec sa propre technologie le cas échéant.

> Un _storage_ peut aussi être partagé par plusieurs _services_.

> Un storage permet de mémoriser des volumes considérables de données,
>- ne subissant que peu ou pas de mises à jour après stockage initial,
>- dont le contenu est en général _opaque_ pour les services (mais ce n'est pas obligatoire),
>- adapté à l'archivage de données de _legacy_.

### Les "Utilisateurs" et leurs _pouvoirs / credentials_ 
Les **utilisateurs** sont identifiés par un identifiant aléatoire et anonyme, sans référence avec des identifiants personnels dans la _vraie_ vie.

Depuis un appareil quelconque un utilisateur peut lancer une application dès lors qu'il en connaît l'URL. Celle-ci peut invoquer des **services** et leurs opérations MAIS une opération exige en général que l'utilisateur exhibe un ou des _pouvoirs_ appropriés pour l'opération demandée et ses paramètres.

Par exemple une opération d'accès aux données d'un `adhérent` identifié `abcd` va exiger que l'application communique à l'opération un _jeton_ qui prouve que l'utilisateur dispose du pouvoir d'accéder aux données de cet adhérent. Le _pouvoir_ requis peut être différent selon que l'opération effectue une lecture ou une mise à jour de l'adhérent.

Un _pouvoir_ comporte deux parties:
- **une partie conservée par l'utilisateur** dont le texte comporte les éléments cryptographiques lui permettant de _signer_ chaque jeton attaché à une demande d'une opération.
- **une partie conservée dans la base de données du service pour l'organisation souhaitée** qui permet à l'opération de _vérifier_ que le jeton reçu en paramètre de l'opération est effectivement valide et contient bien les données qu'il prétend détenir, bref que l'utilisateur détient bien le _pouvoir_ qu'il prétend avoir.

Ce mécanisme détaillé par ailleurs permet,
- de ne pas stocker dans la base de données les éléments de _signature_,
- de pouvoir refuser des _jetons usurpés_, c'est à dire ayant déjà été présentés une fois et représentés plus tard.

### _Safe Box_ d'un utilisateur
Chaque _pouvoir_ est un texte long, comportant des données d'apparence aléatoire, bref impossibles à mémoriser (et à inventer par _force brute_). 

L'utilisateur pourrait certes disposer d'un fichier personnel où il les rangerait mais la sécurité et l'accès depuis plusieurs terminaux à ce fichier exposerait ses données de sécurité _critiques_ aux pertes et aux vols.

Chaque utilisateur dispose à cet effet d'une _Safe Box_ personnelle où ses pouvoirs sont rangés, cryptés et sécurisés. 

La _Safe Box_ d'un utilisateur a pour identifiant celui de l'utilisateur (ou à  l'inverse un utilisateur est identifié par le numéro de sa Safe Box). Il comporte plusieurs _rubriques_:
- son **entête** qui détient les éléments cryptographiques techniques nécessaires à son fonctionnement.
- la **liste de ses pouvoirs**.
- sa **liste de terminaux certifiés de confiance**, c'est à dire des terminaux d'où il pourra s'identifier par un code PIN plus simple que son identification _forte_ et sur lesquels chaque application pourra laisser des _documents en mémoire cache_ locale cryptée permettant un usage en _mode avion_.
- sa **liste de préférences** de comportement et d'affichage de son choix afin de retrouver en lançant une nouvelle session, l'organisation de l'écran qu'il souhaite, les options de son choix, sa langue de travail, etc.
- la **liste de ses profils de sessions favorites**, un profil ouvrant une session avec une liste de pouvoirs réduite à ceux requis pour couvrir un but spécifique. 

#### Dépôts des Safe Box: _standard_ ou _site spécifique_
Un **dépôt _standard_** est géré: tout utilisateur peut en disposer pour y déposer sa Safe Box.

Mais les utilisateurs peuvent préférer confier leurs données de sécurité à un _site_ en qui ils ont confiance (voire être eux-mêmes ou pour un groupe d'entre eux leur propre gestionnaire de ce site). 

Chaque utilisateur (ou groupes d'utilisateurs) peut déployer son propre dépôt de _Safe Box_ par exemple dans une base de données MySQL d'un site Web de son choix (et sous son entière responsabilité d'administration). Un exemple d'un script PHP est fourni: n'importe qui peut lire le texte et s'assurer de sa non nocivité. Mais chaque site spécifique peut avoir le sien

Des moyens sont données pour basculer du dépôt _standard_ vers un _dépôt spécifique_ (et réciproquement), ainsi que pour effectuer des _backup_: l'image d'une _Safe Box_ peut être exportée cryptée par une clé détenue par le seul utilisateur.

> Le _contenu_ d'une Safe Box est lisible _en clair_ **pour son propriétaire et seulement lui**, ... mais étant plein de données cryptographiques le terme _en clair_ est un peu une vue de l'esprit.

### Exécution d'une application en _mode AVION_
Quand un utilisateur a certifié un ou des terminaux **de confiance** et qu'il y ouvre une session d'une application, celle-ci peut utiliser une **mémoire cache de documents et fichiers**, cryptée et sécurisée sur le terminal.

Depuis ce même terminal, l'utilisateur peut rouvrir une session qui s'est antérieurement exécutée sur ce terminal, elle y a été _épinglée_:
- s'il a accès au réseau Internet, le lancement sera rapide du fait que beaucoup de documents n'auront pas à être redemandés aux services, étant déjà _en cache_ (cryptés) dans le terminal.
- s'il n'a pas accès au réseau Internet il peut rouvrir son application en **mode AVION** et accéder (en lecture seulement) aux documents disponibles en cache du terminal du fait d'une exécution antérieure.

### Synthèse
Les **applications** s'exécutent sur le terminal de l'utilisateur où elles ont été chargées depuis leur URL (ou un magasin d'applications).

Elles font appel à des **services de traitement des données** distants, chacun ayant un jeu **d'opérations** pouvant lire / écrire SA **base de données** (éventuellement SES bases en cas de volume excessif) et SON **storage de fichiers** (éventuellement SES) partitionnés par **organisation**.

Chaque requête à une opération est dédiée à UNE organisation et n'accède qu'à la partition de la base de données dédiée à cette organisation et / ou du storage dédié à cette organisation.

Tout **utilisateur** dispose d'une **Safe Box** détenant en particulier ses _pouvoirs_ requis à l'appel des opérations des services par une application. Un utilisateur peut décider de confier la gestion de SA Safe Box, soit au **dépôt standard**, soit à un **dépôt spécifique** géré par l'opérateur de son choix.

# Installation des applications sur un _terminal_

Un PC, une tablette, un mobile sont des _appareils / terminaux_ munis d'un moyen de communication avec un humain (écran, clavier, souris ...).

Selon la variante technique choisie, un utilisateur démarre une application:
- soit dans un browser _en ouvrant la page Web_ de l'application.
- soit _en l'installant_ sur un de ses appareils puis en la lançant.

### Application de type Web : PWA _Progressive Web Application_
Depuis un browser l'utilisateur appelle une URL d'un _magasin d'applications_ qui ouvre la page d'accueil de l'application:
- l'application peut être directement utilisable depuis cette page.
  - L'utilisateur peut déclarer un _raccourci sur son bureau_ ou dans son browser vers cette URL afin d'éviter la ressaisie de celle-ci. 
  - Certains OS (comme iOS) des appareils ne permettent pas une utilisation directe d'une telle page Web et oblige à une _installation_, au demeurant simple, de l'application depuis cette page.
- l'application _peut ou doit_ selon le browser utilisé et l'OS de l'appareil, être _installée_ par le browser. Elle apparaît ensuite comme une application locale de l'appareil avec une icône de lancement, typiquement sur le bureau.

Le changement de version d'une application PWA est automatique, la vérification d'existence et le téléchargement d'une nouvelle version intervenant au lancement: l'utilisateur est convié à appuyer sur un bouton pour redémarrer celle-ci après installation de la nouvelle version.

> Un site comme `github.io` peut être utilisé comme _magasin d'applications_ Web-PWA: la mise en ligne d'un logiciel sur ce site est simple et gratuite, de même que la mise en ligne de sa documentation / aide en ligne.

### Application de type _mobile_
L'utilisateur l'installe depuis le ou un des magasins d'application supportés par l'OS du mobile.

Le changement de version est en général automatique mais peut être opéré manuellement.

> Il n'y a ensuite quasiment pas de différence perceptible par l'utilisateur à l'utilisation de l'application, il clique sur une icône pour l'ouvrir (la lancer).

> On peut installer une application Web-PWA sur un mobile: elle est ci-après considérée comme application PWA (et non comme _mobile_).

# Services dans le _cloud_

Les applications en exécution sur leur appareil envoient des requêtes aux **services _cloud_**, chacune consistant à invoquer une opération de consultation et/ou de mise à jour des données de l'application dans la base de données ou le storage de fichiers du service.

Un _service_ est techniquement déployé selon des variantes techniques non perceptibles de l'extérieur:
- **Serveurs permanents**: plusieurs processus sont en exécution en permanence afin de traiter les requêtes qui leur parviennent sur l'URL du pool de processus et ont été routées vers l'un ou l'autre.
- **Cloud Functions**: un _serveur éphémère_ du _Cloud_ est lancé pour traiter une demande de service reçue sur son URL:
  - la demande est traitée et le serveur éphémère reste actif un certain temps pour traiter d'autres demandes. Un serveur éphémère peut traiter plusieurs dizaines de demandes en parallèle.
  - en l'absence de nouvelles demandes, un serveur éphémère reste en attente, entre 3 et 60 minutes pour fixer les idées, puis s'interrompt.
  - si le flux des demandes sature la capacité d'un serveur éphémère, une deuxième instance, voire une troisième etc. sont lancées.

> Ces choix de déploiement technique ne sont pas détectables par les applications terminales qui sollicitent des _services_.

## Développement du logiciel (éditeur) et ses déploiements (par les opérateurs)
Un _service_ correspond à un logiciel qui a été développé par un **éditeur** en vue d'assurer une **finalité applicative** bien délimitée comme par exemple:
- le service `circuitscourts` : gestion de prises de commandes entre des producteurs et des consommateurs.
- le service `discussions` : gestion de groupes de partage de documents et d'échanges interactifs.
- le service `randos` : proposition de randonnées, inscription, échanges, etc.
- le service `boutiques` : gestion du catalogue d'une boutique, de son stock, etc.

Un ou des opérateurs de _déploiement_ peuvent installer / _déployer_ ce logiciel sur le _cloud_ et le rendre accessible pour les sollicitations des applications. Un même service logiciel peut être déployé sur deux sites **Rouge** et **Bleu**, 
- **Rouge** peut proposer les services `randos` et `discussions`,
- **Bleu** peut proposer les services `circuitscourts` et `randos`.

Les déploiements du logiciel `randos` sur les sites **Rouge** et **Bleu** ont chacun leur URL d'accès et peuvent différer en _prix_ et _qualité_ d'usage: temps de réponse, disponibilité, restrictions de volume...

## Organisations: services _multi-tenant_
Un service comme `randos`, peut à la manière de Discord, héberger les applications d'associations de randonneurs distinctes: chaque organisation / _tenant_ dispose de _son_ espace de données propre complètement étanche à celui des autres.

Un service `boutiques` propose de gérer plusieurs boutiques, mais de manière à ce que les données de chacune soient totalement isolées de celle des autres.

Les données d'un service d'un opérateur sont stockées dans deux _mémoires persistantes_:
- **UNE base de données** logiquement **strictement partitionnée par organisation**, sans aucun lien ou référence à des données / documents d'une organisation par une autre.
- **UN _storage_ de fichiers**, comme un directory de fichiers classiques, avec une **racine** par organisation.

> Une organisation peut _migrer_ d'un site à un autre: ce transfert technique des données est génériquement possible, contractuellement c'est une autre affaire.

**Synthèse**
- un _service_ peut $être déployé sur plusieurs sites, chacun identifié par un code lui-même associé à une URL.
- une organisation donnée est hébergée pour un service donné sur un des sites.

> En conséquence il y a N organisations hébergées par site de déploiement d'un service.

## Applications / services

> Un service **Master Directory** a quelques tables dans sa base de données: `ZZVALUES ZZUSERS ZZEVENTS` (voir plus avant).

### Confiance
Un utilisateur _terminal_ a les moyens techniques de vérifier que l'application déployée qu'il entend utiliser,
- correspond bien au logiciel _officiel_ (et non pirate) mis en ligne en _source_ par son _éditeur_: sa version a pu être certifiée par une autorité de sécurité indépendante.
- accède bien aux _sites officiels_ prévus et non à des sites pirates.

> Il est possible d'accorder sa confiance à une application déployée d'un éditeur la rendant accessible en _open source_ parce qu'il est possible à une entité de certification externe à l'éditeur de vérifier la conformité de ses déploiements.

## Une application terminale peut accéder à plus d'une organisation
Dans le cas de l'application `randos`, un utilisateur peut être membre de plus d'une association de randonneurs: une pour ses randonnées près de chez lui, une autre pour les randonnées de montagne et une troisième pour les treks lointains. Depuis la même application il peut basculer d'une organisation à une autre (le cas échéant avoir des vues les globalisant).

Un gestionnaire de boutiques peut par exemple gérer trois boutiques différentes (trois organisations) avec des rôles différents pour chacune.

Les utilisateurs de Discord accèdent souvent à plusieurs _serveurs_ qui s'ignorent entre eux, ayant des sujets d'intérêt totalement différents.

L'utilisateur qui ouvre sur son terminal son application `randos` peut disposer de pages de synthèse lui montrant ce qui est important pour chacune des associations auxquelles il participe. Pour agir effectivement sur l'une d'entre elles, il sélectionnera celle souhaitée et ses actions de mises à jour ne porteront que sur celle-là.

# Exécution d'une application sur un terminal
Sur un terminal donné, pour une une application donnée, une seule exécution peut être active à un instant donné, par exemple une seule application `randos`.

> Dans le cas d'une application Web-PWA, chaque browser (Firefox, Chrome ...) est vu comme un **terminal différent**: on peut avoir s'exécutant au même instant sur son PC, une même application sous Firefox ET sous Chrome (comme si on avait deux mobiles).

**Une application sur UN terminal** peut avoir trois états:
- être en exécution au **premier plan**. Sa fenêtre est affichée et a le _focus_, elle capte les actions de la souris ou du clavier. Pour un mobile c'est celle (ou l'une des deux ?) visible.
- être en exécution en **arrière plan** : elle a été lancée mais est recouverte par d'autres.
  - sur un browser, c'est un autre onglet qui a le focus ou la fenêtre du browser est en icône: l'utilisateur peut cliquer sur son onglet pour l'amener au premier plan ou sur l'icône du browser dans la barre d'icônes pour l'afficher.
  - sur un mobile elle est cachée mais peut être ramenée au premier plan quand l'utilisateur la choisit dans sa liste des applications _ouvertes mais cachées_.
- être **non lancée**: son exécution n'a pas encore été demandée (ou a été active puis fermée).

### Une application peut _envoyer_ des requêtes aux services
C'est l'application qui appelle par son URL un service qui **traite la requête et retourne un résultat**.
- requêtes et réponses peuvent être volumineuses.

### Une application peut _écouter_ des notifications émises par les services
Une application donnée sur un appareil donné est identifiée par un _jeton_ qui est une sorte de numéro de téléphone universel: tout service ayant connaissance de ce jeton peut envoyer des _notifications_ à l'application correspondante sur le terminal correspondant.

Une notification ressemble à un SMS:
- son texte est _court_ (certes plus long que celui d'un SMS).
- on ne répond pas à une notification: le service émetteur ne sait rien de la suite donnée, ou non, par l'application destinataire.

> L'application _peut_ en tenir compte et effectuer des traitements et des requêtes ultérieures aux services.

**Quand l'application destinatrice d'une notification est au PREMIER PLAN:**
- elle _peut_ afficher un court message dans une petite fenêtre _popup_ (voire émettre un son ...) pour alerter l'utilisateur,
- elle _peut_ et généralement va, effectuer le traitement adapté aux données portées par la notification.

**Quand l'application destinatrice est en ARRIÈRE PLAN:**
- elle _peut_ (ou l'OS de l'appareil ou le browser dans lequel elle s'exécute) afficher en _popup_ la notification ce qui alerte l'utilisateur,
- si l'utilisateur clique sur cette _popup_, l'application correspondante repasse au premier plan.

**Quand l'application destinatrice N'EST PAS en exécution:**
- l'OS de l'appareil ou le browser dans lequel elle est enregistrée, _peut_ selon que l'utilisateur l'autorise ou non, afficher en _popup_ la notification ce qui alerte l'utilisateur,
- si l'utilisateur clique sur cette _popup_, l'application est lancée.

## Des applications _écoutantes_ réagissant au flux d'informations poussées
Les applications **sourdes** classiques ne peuvent afficher des écrans que sur sollicitation de l'utilisateur. 

L'écran ne se remet à jour que suite à une action de l'utilisateur: si ce dernier ne fait rien, l'écran ne change pas et affiche des données plus ou moins anciennes qui ont pu être déjà modifiées par l'action d'autres utilisateurs, du temps qui passe, etc.

Les applications **écoutantes** peuvent remettre à jour leurs écrans et données détenues localement même sans action d'un utilisateur simplement en fonction des _notifications_ poussées vers elles par les serveurs. Elles _peuvent_ rester à l'écoute (même non lancée) et l'utilisateur peut, à réception d'une notification, rouvrir l'application d'un clic.

# Les stockages des données

Pour un _service donné_ assuré par un opérateur donné il existe deux stockages dédiés:
- une base de données,
- un _storage_ de fichiers.

Les stockages sont _partitionnés_ par _organisation_, une partition pour chaque organisation hébergée par ce service.

## La base de données
Elle gère les documents selon un mode _transactionnel_ (ACID).

Elle gère aussi les _abonnements_ des applications terminales aux _documents (synchronisables)_ qui les intéressent, chaque application sur un appareil ayant un _token_ qui l'identifie de manière unique. 

> Sur un terminal _certifié de confiance_ par un utilisateur, une _micro base de données locale_ pour chaque session d'application _épinglée_ détient en _cache_ les _documents_ récemment demandés et les _abonnements_ en cours de l'application. 

Quand un ou des documents évoluent par exécution d'une opération, celle-ci retrouve toutes les applications terminales abonnées et effectue une publication de notifications vers elles.

> Chaque application terminale est en conséquence susceptible de s'abonner éventuellement auprès de plusieurs services, y compris si toutes les organisations de son domaine d'intérêt sont gérées par des opérateurs différents.

### `SINGLETONS` de configuration d'un site
Chaque site dispose d'une table `SINGLETONS` à deux colonnes `key / value`:
- `key`: code définissant l'item de configuration.
- `value`: un texte JSON.

Les `SINGLETONS` donnent typiquement des listes d'énumérations qui,
- ne sont pas assez stables pour être inscrites en dur dans le logiciel,
- peuvent avoir des valeurs différentes selon les sites, voire les organisations qui les référencent.
- `key` est le code de l'énumération. Lorsque key est de la forme `enum1_org1`, la valeur de l'énumération `enum1` est spécifique de l'organisation `org1`, ce qui est un procédé permettant de customiser une énumération extérieurement au code.
- `value` est un JSON de la forme d'une liste de strings: `["val1", "val2" ...]`

Chaque item de `SINGLETONS` est obtenu de la base du site sur demande:
- sa valeur est conservée dans une mémoire cache.
- la valeur est rafraîchie quand elle est trop ancienne.
- un item peut donc être _mis en service_ sans interruption du service, mais avec un certain délai de prise en compte, tout en supportant une forte sollicitation d'accès.
- les applications disposent d'une opération d'accès à ces singletons / énumérations. La mise à jour requiert d'être _administrateur_ du site.

### Documents d'une organisation sur un _site_
Les documents sont regroupés par _classes_ qui définissent leur structure / signification.
- certaines n'ont structurellement qu'un seul document (pour un _service_ et une _organisation_ donnés): sa _primary key_ est arbitrairement fixée à `1`.
- la plupart des classes ont N documents (pour un _service_ et une _organisation_ donnés): chacun a une _primary key_ `pk` calculée depuis certaines propriétés invariantes (string) de la classe du document `p1 / p2 / p3`. Ces propriétés constituantes ne doivent pas comporter de `/`, ce qui est le cas de celles générées aléatoirement ou dont la syntaxe est fonctionnellement contrôlée.
  - `pk` peut être, 
    - soit directement ce _path_: dans ce cas il apparaît _en clair_ dans la base de données.
    - soit le hash de ce path, ce qui le rend _opaque_ dans la base de données.
  - _exemple_: classe `Auteur` avec un document par auteur indiquant quelle `Section` du comité de rédaction le supervise.

Pour un site donné, les _documents_ ont un _path logique_ `svc$docCl / org  / docPk` où,
- `svc$docCl` est le nom _qualifié_ du document, code du service `svc` précédant `docCl` le code de la classe des documents,
- `org` est le code de l'organisation,
- `docPk` est la _primary key_ identifiante du document.

### Organisations _réelles_ versus  _fictive_ `ADMIN`
Des documents attachés à un _site_, NON dépendants d'une organisation ont un nom de classe `ADMIN$docCl`, n'ont pas de code `org`, soit un _path logique_ `ADMIN$docCl / docPk`.
- par exemple `ADMIN$Status / svc` donne l'état de disponibilité **du déploiement du service `svc`** _ouvert / fermé_ avec éventuellement un message d'information de l'administrateur technique, DU _site_, sans distinction d'organisation.
- un document standard `RANDOS$Status / org1 / svc` donne l'état de disponibilité **du déploiement du service `svc` pour l'organisation `org1`** _ouvert, lecture seulement, fermé_ et éventuellement un message d'information de l'administrateur technique.,

> La configuration générale donne pour une organisation `org` le site (donc son URL) pour chacun des services `svc` pour lesquels elle est servie: sur ce site, tout document dont la classe `svc$docCl` et la `pk` (la liste de ses propriétés identifiantes) sont connus est accessible directement par son _path logique_

**Le contenu d'un document est un objet sérialisé** dont la structure dépend de la classe du document.

Sur un _site_, pour un _service_ `svc` donné, les données sont donc structurées logiquement ainsi:
- `org` : organisation propriétaire du document.
- `svc$docCl` : classe _qualifiée_ du document.
- `pk` : clé primaire identifiante.
- `v` : version, date-heure (_epoch_) de l'opération l'ayant changé pour la dernière fois.
- `data` : sérialisation du contenu du _document_.

> La lecture d'un document dans une opération ramène la version la plus récente. Quand celle-ci a été obtenue d'une mémoire cache, le mécanisme ACID de l'opération garantit qu'il n'y a pas une autre version plus récente.

Il est cependant possible d'obtenir un document potentiellement déjà en cache **SANS** s'assurer qu'il n'en n'existe pas une version plus récente en spécifiant une limite de _fraîcheur_ minimale:
- ceci évite d'accéder à la DB en utilisant la version en _cache_,
- MAIS interdit de mettre à jour le document ainsi lu.

#### Classes _virtuelles_
Une classe _virtuelle_ n'a pas _physiquement_ d'instances de document, comme si le contenu de chaque instance était réduite à sa seule `pk`:
- une classe virtuelle **singleton** n'a pour convention qu'un seul document de _primary key_ `1`.
  - `AS2$CoDir/1` : singleton représentant le _comité de direction_.
  - `AS2$Redaction/1` : singleton représentant le _comité de rédaction_.
- on peut avoir des _pouvoirs_ associés à des documents virtuels, par exemple un _pouvoir_ de _Comité de Direction_ (attaché au document virtuel `AS2$CoDir/1`), donc sans pour autant qu'il existe un _vrai_ document `AS2$CoDir/1` ayant des données.

Une classe virtuelle NON singleton doit être déclarée avec la liste énumérée de ses _primary keys_, par exemple:
- `AS2$Section` est une classe multi-document ayant pour liste fermée de _pk_ `roman histoire science`.

Les `pk` sont citées par une liste exhaustive de _codes_, qui de ce fait _peuvent_ le cas échéant avoir une traduction en session d'application. La liste est donnée:
- **soit directement dans la déclaration de la classe virtuelle**: elle est très stable et courte. On ne peut la modifier qu'en redéployant le logiciel du service sur les sites qui en assure le service. La propriété `enum` de son _descriptif_ est une liste de valeurs.
- **soit par la valeur d'un SINGLETON de configuration**: la liste peut être plus longue et peut être mise à jour sans interrompre le service ni redéployer son logiciel. La propriété `extenum` du descriptif donne le nom du _singleton_. Un administrateur du site peut mettre à jour cette liste.

Dans le schema statique qui décrit les classes de documents, si le nom du SINGLETON de configuration se termine par `_`, le code de l'organisation `org` de l'opération qui en sollicite le contenu est ajouté à la fin pour donner le nom effectif du SINGLETON.

> Une classe _virtuelle_ gère ainsi de facto une _énumération_ de codes susceptible d'évoluer dynamiquement sans redéploiement. Les _traductions_ éventuelles étant statiquement déclarées dans les applications, il n'y a pas obligatoirement un _libellé_ traduit pour chaque code.

### Classe _logicielle_ des documents
De manière basique il est déclarée une classe logicielle de nom `AS2$Auteur` pour implémenter en mémoire d'un traitement un document de cette classe.

Mais pour certaines classes, par exemple `AS2$Credential`, on souhaite dans le logiciel **distinguer des sous-classes** selon le nom d'une propriété immuable du document:
- par exemple la propriété `masterDocCl` donne la classe du document maître du credential,  `docPk` étant sa _primary key_.
- l'instanciation en mémoire va donner lieu à des instanciations de classes distinctes `AS2$Credential_Codir` et `AS2$Credential_Auteur` **en fonction de la valeur de la propriété** `masterDocCl` trouvée dans le document (lu ou en création).
- des traitements différentiés selon la sous-classe peuvent être développés.
- dans le descriptif d'une classe, la propriété `subClassBy` indique quel est la propriété dont la valeur donne le nom de la sous-classe à instancier.

## Le _Storage_ de fichiers 
Il stocke des _fichiers_ identifiés par leur _path_: la présence de caractères `/` dans un path définit une sorte d'arborescence. Le _contenu_ de chaque fichier est une suite d'octets opaque.

En lui-même il n'est pas soumis à un protocole transactionnel (ACID): sa sécurité transactionnelle est déportée sur la base de données avec un protocole simple à deux phases. Le couple base de données / storage permet de garantir qu'un fichier existe ou non, de manière atomique.

Le Storage permet de disposer d'un volume pratiquement 10 fois plus important à coût identique par rapport à la base de données: de nombreuses applications ont des données historiques / mortes ou d'évolutions sporadiques qui s’accommodent bien d'un support sur Storage.

# Autres notes associées

### _[Documents et fichiers, souscriptions et synchronisations"](tech/Documents.html)_

### _[Utilisateurs et leur 'Safe Box'"](tech/Safe.html)_

# Services, déploiements, organisations, opérations, credentials
### Service
Définit une liste d'opérations qui peuvent être invoquées avec leurs signatures.
- code `svc` : majuscule + 2 à 7 majuscules / chiffres : `AS2` `RANDOS`

### Site déployé par un opérateur
- code d'un site `red`: 3 à 8 lettres minuscules (a-z) ou chiffres (commençant par une lettre) : `red`. 
  - Lorsque le code du site se termine pas st il désigne un **site dédié au storage de Safe Box**: son URL répond aux requêtes d'appel des opérations de l'API _Safe Box_.
- l'URL d'un site peut changer.

### Organisation
Une organisation dispose de ses propres données.
- son code `org`: minuscule + 2 à 15 minuscules / chiffres: `test demo amis94`
- pour chaque **service** les données sont sur un site. 
- le site d'une organisation pour un service donné peut changer.

> Les données d'une organisation **NE CONTIENNENT PAS** le code de l'organisation: on peut ainsi exporter les données d'une organisation et les ré-importer dans une autre.

### Opérations standard
L'identifiant complet d'une opération est le couple `svc$operation`.
- ce code est un nom de classe.
- elle est invoquée par l'URL du site où le service est déployé avec en argument son service `svc` et son **code d'opération** `opName` relatif à son service.

Un **code organisation** `org` figure en argument de toute opération dédiée à une seule organisation:
- le couple `svc` figurant dans le nom de l'opération et le code de l'organisation `org` passé en argument permet d'obtenir le _site_ (et son URL) qui va exécuter la requête.

Cependant par convention une opération de nom `ADMIN$opname` ne porte pas sur une organisation spécifique, org n'est pas passé en argument:
- le `site` qui doit l'exécuter est donné en argument.
- c'est ainsi que les opérations d'administration d'un site sont sollicitées.

### Opérations s'adressant au _Master Directory_
L'URL est déclarée en configuration des applications (ou des services). Le code de l'opération souhaitée opName est passé en argument de la requête avec les autres paramètres.

### Opérations s'adressant à _storage de Safe Box_
Si le _safe store_ est celui standard, son URL est déclarée en configuration des applications (ou des services). Sinon le code du _safe store_ est celui d'un site de nom xxxst dont la configuration générale donne l'URL d'accès.

Le code de l'opération souhaitée `opName` est passé en argument de la requête avec les autres paramètres, dont le userId identifiant l'utilisateur détenteur de sa _Safe Box_.

## Le directory central _MASTER DIRECTORY_
Il est hébergé dans la base de données du site hébergeant le service `MASTERDIR`: son URL est donnée dans la configuration statique de chaque application et des services.

Comme pour le store _générique_ des _Safe Box_, il n'y a qu'un seul _MASTER DIRECTORY_ de production.

> Il peut y avoir autant de MASTER DIRECTORY de test que souhaité par les développeurs pouvant ainsi disposer chacun d'environnements totalement privatifs.

### Tables: `ZZVALUES ZZUSERS ZZEVENTS`

#### `ZZVALUES`: table de configuration des services et des organisations.
Sa structure est `key v value`: elle donne pour chaque `key`, sa `value` (un JSON) changée la dernière fois à la date-heure `v`. 

`key = '1'` - chaque entrée correspond au **code d'un site** et donne son **URL**.

    {
        "blue":"http://localhost:8091/",
        "yellow":"http://localhost:8091/", 
        "red":"http://localhost:8091"
    }

`key = '2'` - chaque entrée correspond au **code d'un service** et lui donne un **libellé**.

    {
      "RANDOS": "Randonnées",
      "BOUTIQUE": "Sport et santé",
      "AS2": "Auteurs et relecteurs"
    }

`key = 'XXX'` - chaque entrée correspond au **code d'une organisation** et donne pour **chacun des services** auquel elle peut accéder le **code du site** qui en héberge ses données (et assure son traitement).

    amis94 => { "RANDOS": "blue", "AS2":"red" }
    orgidf => { "RANDOS": "yellow" }

Le logiciel déployé d'une **application** dispose dans sa configuration de l'URL d'accès au **Master Directory** ce qui lui permet d'obtenir pour une organisation `amis94` l'URL où est déployé son le service `RANDOS` qui détient ses données (sur le site `blue`).

##### Table `ZZUSERS` 
Une ligne est déclarée pour chaque utilisateur à l'occasion de la création de sa _Safe Box_:
- `userId`: clé primaire.
- `hshk`: hash du Strong Hash de sa clé K, servant à vérifier sur certaines opérations que le demandeur est bien propriétaire de la _Safe Box_ d'ID `userId`.
- `hsha1`: hash du Strong Hash de l'alias 1 de l'utilisateur.
- `hsha2`: hash du Strong Hash de l'alias 2 de l'utilisateur.
- `C` : clé publique de cryptage.
- `V` : clé publique de vérification de signature.
- `llq`: dernier trimestre d'accès à la _Safe Box_.
- `store`: code du site hébergeant la _Safe Box_ s'il est NON standard.

    {
      "qzFuser1...": { "alias": ["Leon27...", ""], "store": ""},
      "9Kvuser2...": { "alias": ["Paulo...", "BigMoi"], "store": "redst"},
    }

Les objectifs de cette table sont les suivants:
- fournir le `userId` et le `store` d'un utilisateur depuis un des deux alias qu'il a déclaré.
  - lors du login de l'utilisateur pour lui permettre _d'ouvrir_ sa _Safe Box_ (après avoir fourni sa phrase secrète d'ouverture).
  - pour un utilisateur _tiers_ d'obtenir le `userId` d'un utilisateur dont il connaît un alias.
- fournir aux services les clés publiques de cryptage et de vérification de signature d'un utilisateur connu par son `userId`.
- accessoirement, déterminer les utilisateurs inactifs depuis un certain temps et lancer des _garbage collectors_ en fonction de la valeur du dernier trimestre d'accès.

#### Table `ZZEVENTS`
Elle est détaillée plus avant dans ce document.

## Stockage des _Safe Box_
Le stockage générique a une URL déclarée dans la configuration des applications.

Quand un utilisateur a sa _Safe Box_ enregistrée dans un site spécifique, il lui faut citer le code de ce site à la création de son compte / _Safe Box_: ce code étant enregistré dans le _Master Directory_, l'utilisateur n'a pas à le redonner à chaque identification.

### Table `ZZSAFE` des store des Safe Box
Cette table a la structure suivante:
- `userId`: ID du propriétaire de la Safe Box (clé primaire).
- `llq` : numéro du dernier trimestre d'accès.
- `data` : contenu sérialisé et crypté d'un _objet JavaScript_. Sections: `auth devices, creds profiles prefs`

    {
      "qzFuser1...": { auth:{}, devices:{}, creds:{}, profiles:{}, prefs:{} },
    }

Cet objet est standardisé de manière à ce qu'un utilisateur puisse exporter sa _Safe Box_ du store actuel et puisse l'importer dans un autre store: les utilisateurs sont ainsi NON dépendant du fournisseur hébergeant leur _Safe Box_.

## Schéma général : exemple

<img src="../tech/archi-1.svg" style="background-color:white">

#### Scenario
##### Obtention de la _Safe Box_
- L'utilisateur d'alias `Leon27` ouvre l'application **MesRandos** qui se trouve hébergée sous _github.io_ à l'URL `https://jollyapps.github.io/mesrandos`
- Il saisit son alias `Leon27` :
  - l'application consulte le _Master Directory_ dont l'URL figure dans sa configuration: la réponse est tirée de `ZZUSERS` qui indique que l'alias `Leon27` est bien enregistré et correspond au userId `qsduUs1` dont la _Safe Box_ est hébergée par le _store_ `standard`.
- L'utilisateur saisit sa phrase secrète: le service _Safe Box standard_ vérifie que cette phrase secrète est bien celle enregistrée pour ce `userId` et le contenu de la Safe Box est copié dans la session de l'application.
- Dès lors `Leon27` peut utiliser l'application qui dispose de ses droits d'accès dans sa _Safe Box_.

##### Lancement d'une opération
L'application _MesRandos_ a besoin de solliciter une opération `op1` du service `RANDOS` sachant que l'utilisateur a désigné son organisation `amis94` dans laquelle il a un droit d'accès `Animateur/wxfr`.
- l'application demande au _Master Directory_ l'URL du service déployé correspondant:
  - Depuis `ZZVALUES`, clé `amis94`, il obtient que le service `RANDOS` est hébergé par le site `blue`.
  - Dans `ZZVALUES`, clé `1`, il obtient l'URL du site `blue` `rndx.blue.org`.
- l'application envoie donc sa requête à cette URL.
- sauf exception, les données sont dans la base par défaut du site. Toutefois la configuration du site a pu indiquer explicitement une base annexe `DB-B` dédiée pour cette organisation.
- l'opération accède aux données / traitement demandé:
  - elle a vérifié que la session disposait bien du droit d'accès correspondant identifié `RANDOS/amis94/Animateur/wxfr`.
  - la session a signé un jeton par sa clé de signature et le service a vérifié par la clé de vérification détenue dans DB-A que ce jeton était bien signé.

## Administrateurs
Un _administrateur_ est un utilisateur standard dont l'ID a été enregistré dans la configuration de déploiement d'un site:

    (1) const MASTERDIRADMINUSERS = new Set(['VpOZWh0Zeh20...'])
    (2) const ADMINUSERS = new Set(['...k5C1BNi'])

La déclaration (1) authentifie les administrateurs du _Master Directory_: ils peuvent, par des formulaires spécifiques, gérer / configurer la table `ZZVALUES` du _Master Directory,_ c'est à dire déclarer / modifier la configuration de l'ensemble du système, 
- les sites et leurs URL,
- les services et leurs libellés,
- les organisations et le site traitant chacun des services auxquelles elles ont accès.

La déclaration (2) authentifie les administrateur **DU SITE** qui peuvent:
- fixer le status d'accès à chaque service du site,
- fixer le status d'accès propre à chaque organisation pour chaque service,
- attribuer quelques _pouvoirs_ de _management général_ à des utilisateurs leur permettant d'agir par exemple _en tant que Membre du Commité Directeur_ ... mais ils sont aussi en mesure de supprimer ces pouvoirs.
  - un administrateur peut lister sur un site les _pouvoirs_ attribués aux documents spécialement qualifiés _manager_ (attribuables seulement par un administrateur).

_Un administrateur d'un site_ est un responsable du déploiement d'un site et a le pouvoir de nomination de quelques utilisateurs clés à des pouvoirs clés sous contrôle conjoint des responsables du site et des organisations qui y sont hébergées.

> Un administrateur peut ainsi confier la gestion d'une organisation à une autre équipe dans des situations critiques sous contrôle humain d'autorités supérieures.

Lors du contrôle d'authentification à l'entrée d'une opération requérant un droit d'administrateur, le `userId` du requérant est,
- certifié par vérification de la signature du _challenge_ par usage de la clé publique de vérification de cet utilisateur obtenu de la table `ZZUSERS`,
- par présence du `userId` dans,
  - la liste `ADMINUSERS` du déploiement du site.
  - la liste `MASTERDIRADMINUSERS` pour l'Administrateur du MASTER DIRECTORY.

## Status

### Status d'un service sur un site
Un administrateur d'un site peut fermer / ouvrir séparément chacun des services déployés sur le site.

Dans la base de données du site le document `ADMIN$Status/RANDOS` donne en JSON le status du service `RANDOS` sur le site:

    { "at":1771588453502,"st":1,"txt":"hello world!" }

- `at` : date-heure (epoch) de dernière mise à jour du status.
- `st` : état du service. 9: DOWN, 1: UP
- `txt` : texte non crypté destiné à l'affichage informatif dans les applications.

### Status _d'une organisation_ pour un service sur un site
Un administrateur d'un site peut fermer / ouvrir séparément chaque **organisation** qu'il héberge pour **chaque service**.

Le status d'une organisation est enregistré dans un document `amis94/RANDOS$Status/RANDOS`:

- `at` : date-heure (_epoch_) de dernière mise à jour du status.
- `st` : état du service. 9: DOWN, 1: UP, 2: READ-ONLY
- `txt` : texte non crypté destiné à l'affichage informatif dans les applications.

## Page d'administration
Les données de status y sont lisibles librement (aussi accessible depuis le _Setting_ "Status des Services").

La mise à jour du status d'un service d'un site n'est accessible qu'à un administrateur du site.
- il peut être mis à _UP ou DOWN_ et être accompagné d'un court texte informatif donné par l'Administrateur.
- les opérations sont bloquées quand le status est DOWN, SAUF celles qui modifient ce status et peut en conséquence le remettre UP et adapter l'information.

La mise à jour du status d'un service vis à vis d'une organisation hébergée sur un site n'est accessible qu'à un administrateur du site.
- il peut être mis à _UP LECTURE-SEULE ou DOWN_ et être accompagné d'un court texte informatif donné par l'Administrateur.
- les opérations sont bloquées quand le status est DOWN, SAUF celle qui modifie ce status et peut en conséquence le remettre UP et adapter l'information.

La mise à jour du _Master Directory_ n'est accessible qu'à un administrateur du _Master Directory_.
- déclaration d'un site, changement de son URL.
- changement des libellés des services.
- déclaration d'accès d'une organisation à un service sur un site.

# Credentials attachés à un document
Un _credential_ est un pouvoir donné à _UN_ utilisateur d'accéder _AU_ document _maître_ du credential qui peut être:
- soit un document _réel_: `AS2$Auteur/VictorHugo`.
- soit un document _virtuel_: `AS2$Redaction/1` `AS2$Section/histoire` `AS2$Codir/1`.

> Un _credential_ attaché à un document maître virtuel donne droit à accéder à son contenu ... vide ! C'est donc simplement un _pur pouvoir_ permettant d'exécuter des opérations.

> Pour un document donné, un utilisateur ne détient au plus qu'UN credential.

**Le pouvoir exact** d'un _credential_ est exprimé par les propriétés de son objet `props` dont les valeurs contrôlent le comportement des opérations.
- quand elle existe la propriété `props.limit` donne une _epoch en minutes_ limite de validité du credential.

Un credential est stocké en deux exemplaires:
- **en tant que _document_** (ou objet embarqué dans son document maître) dans la DB du service / organisation.
- **en tant qu'objet dans la _Safe Box_** de l'utilisateur U propriétaire.

### Credential _embarqué_ versus document _dissocié_
Les données d'un credential identifié `credId` sont regroupées dans un objet `cred` qui peut être:
- soit _embarqué_ **dans son document maître** dont la propriété `creds` contient la liste des objets credentials existants qui lui sont relatifs.
- soit _dissocié_ dans un document séparé de classe `svc$Credential`:
  - sa `pk` est le `credId` du credential.
  - le couple `docCl / docPk` des propriétés du credential identifiant son document maître y est indexé.
  - le contenu du document est l'objet `cred`: `{ credId, pubv, pubc, props, maxLife }`.

**Propriétés du _document_:**
- (`svc org` virtuellement).
- `credId` : identifiant universel du document.
- `docCl docPk`: identifiant _du_ document maître dont il gère les pouvoirs.
  - `docCl` est le nom NON qualifié par le code du service de la classe du document maître.
- `cred`: `{ credId, pubv, pubc, props, maxLife }`.

`pubv pubc`: clés publiques de vérification et cryptage du _credential_.

`props`: objet dont les valeurs règlent le détail du pouvoir de l'utilisateur U.

`maxLife`: date-heure (_epoch_ en secondes) au delà de laquelle le credential est considéré comme _disparu_:
- pendant la phase A de création `maxLife` est une date-heure de quelques secondes plus tardive que la date-heure de l'opération de création.
- à la phase B de création `maxLife` est mise à la valeur définie par `props.limit` (ou 0).
- une phase de création échouant à se conclure durant ce court délai mettrait de facto le credential en création à l'état _disparu_.

**Propriétés de son entrée en _Safe Box_:**
Dans la section _credentials_ d'une _Safe Box_ il y a une entrée par `credId` avec la valeur `[nameK, credK, toCheck]`:
- `credK`: base 64 de la sérialisation cryptée par la clé K de:
  - `svc org`
  - `docCl docPk`
  - `privs privd`: clés _privées_ de signature / décryptage du credential.
- `nameK`: _identifiant humainement lisible _ donné par U correspondant à `docPk` (crypté par K en base 64).
- `toCheck`: si _true_ indique que l'existence du credential est incertaine et à vérifier.

### Création d'un credential
La procédure, typiquement par utilisation d'un _form_, a obligatoirement une phase où une session de l'utilisateur U a pu:
- générer `credId privs/pubv privd/pubc`,
- saisir d'une manière ou d'une autre `name`,
- crypter par sa clé K `credK : { svc, org, docCl, docPk, privs privd }` et `nameK`,
- calculer `signId` la signature de `credId` par la clé de signature de U.

L'opération de création effectue:
- **Opération (A) phase 2 (ACID)**: 
  - enregistrement du credential dans la _Safe Box_ de l'utilisateur par l'opération `sf.CredCreate` dans l'entrée correspondante `{ credId, credK, nameK, signId }`. 
    - la signature de `credId` en `signId` est vérifiée par l'opération afin d'éviter des créations par saturation (du moins pouvoir les ignorer).
    - `toCheck` est mis à _true_, l'existence du credential étant indéterminée (à vérifier).
  - enregistrement du document `{ credId, docCl, docPk, pubv, pubc, props, maxLife }`.
- **en phase 3 (après commit)**: 
  - envoi au _Safe Store_ de la requête `FixOneCred` avec les arguments `{ credId, signId }` qui enlève le booléen `toCheck`.

#### Gestion de l'incertitude d'existence du credential
L'opération de création d'un credential peut, selon le moment où se produit un incident, laisser le credential en état _incertain / toCheck_:
- (A) l'enregistrement dans la _Safe Box_ réussit mais la transaction tombe en exception juste après AVANT commit de l'enregistrement du _document_.
- (B) l'enregistrement dans la _Safe Box_ réussit, l'enregistrement du _document_ est validée par un _commit_ mais l'opération a un incident avant d'avoir pu émettre `FixOneCred`,

> Il peut donc exister en _Safe Box_ des credentials indécis marqué `toCheck`: peut-être valide, peut-être non.

Lorsqu'une session de l'utilisateur se lance ou rafraîchit sa _Safe Box_ en mémoire, elle peut lire des credentials `toCheck`. Pour chacun elle lit le document correspondant,
- s'il existe elle invoque `FixOneCred`, l'indécision est levée,
- s'il n'existe pas elle invoque `AutoRevokeCreds`.

En conséquence l'indécision peut perdurer un temps significatif mais,
- elle n'est indécision que pour une session de l'utilisateur, pas pour les opérations qui interprètent le _vrai_ état du credential,
- tant que l'utilisateur n'a pas de session active, cette indécision n'a pas de conséquence pour lui (puisqu'il est inactif),
- dès que sa session est activée, l'indécision est levée.

### Autres opérations de la _Safe Box_
Le `name` (texte humainement compréhensible figurant docPk), crypté par la clé `K` de l'utilisateur peut être mis à jour.

**L'utilisateur peut révoquer n'importe lequel de ses credentials,** en étant conscient des risques que cela entraîne en termes de pouvoirs de lecture et d'action.

> Toutes les propriétés d'un credential sont immuables SAUF, 
> - en _Safe Box_ la propriété `name` le sont dès passage à l'état valide,
> - dans le _document_ la propriété `props` qui peut être mise à jour par des opérations.

### Credentials _obsolètes_ en _Safe Box_
Après création d'un credential des opérations peuvent changer la propriété `props.limit`: ceci équivaut à une **suppression** du credential (_document_) quand la limite est dans le passé.

En conséquence dans une session d'application, un credential en _Safe Box_ peut exister alors que la copie _document_ a (définitivement) disparu.
- une exception sera levée en cas de tentative d'usage d'un credential obsolète,
- l'utilisateur peut disposer d'une copie synchronisée de ses credentials et recevoir ainsi des notifications en cas d'évolution de _props_ donc aussi de la disparition du credential.

### Usage de `props` d'un credential
`props` ne peut être mis à jour **QUE** par une opération qui a été authentifiée et autorisée à le faire:
- elle peut être _lue_ par l'utilisateur U,
- sauf sur certaines propriétés explicitement déclarées modifiables librement par U, U ne peut pas y intervenir directement et doit passer par une opération, bref U ne maîtrise pas lui-même son propre pouvoir exact.

`props.limit`
- par convention définit par une _epoch en minutes_ la date-heure limite de validité du credential.
- une opération peut mettre à jour cette valeurs.

`props.susp` 
- `{ start, end }` : la validité du credential est _suspendue_ entre ces deux _epochs en minutes_.

`props.xxx`
- ces propriétés sont les paramètres utilisés par les opérations opérant sur le document (seuils, flags diverses, dates de valeurs, etc.).

##### Exemple: `props.dk1`
- `dk1` donne une _clé_ de cryptage AES à laquelle tous les utilisateurs ayant un credential sur le même document `docCl/docPk` peuvent accéder.
- sa valeur est cryptée par la clé AES générée depuis `privd_T / pubc_U` pour une opération sous authentification d'un tiers T: U et seulement U peut décrypter `dk1`.
- remarques: 
  - `dk1` _n'existe plus_ dès lors qu'il n'y a plus de credential sur le document `docCl/docPk`.
  - `dk1` ne peut être transmis _QUE_ par un utilisateur X ayant lui-même un credential sur le document `docCl/docPk` et ayant reçu `dk1` d'un autre (ou l'ayant créé si c'est le premier)

##### Exemple: `props.aboutU`
- `aboutU` donne une information à propos de U, fixée par une opération authentifiée U (son nom / pseudo, carte de visite, etc.).
- `aboutU` est crypté par `dk1` qui est accessible dans le credential de chaque autre utilisateur sur le document `docCl/docPk`.

##### Clés et valeurs confidentielles réservées à U
Une propriété `secretX` peut contenir n'importe quelle valeur qui a été cryptée par la clé AES générée depuis `privd_T / pubc_U` pour une opération sous authentification d'un tiers T (ou U lui-même).

Ainsi les sessions de U bénéficient pour chaque _document_ sous contrôle d'un credential, de propriétés qui ne sont déchiffrables QUE par lui-même et restent _opaques_ aux opérations.

## L'objet `AuthRecord` attaché à toute demande d'opération
Toute opération requérant la présence d'au moins un credential est sollicitée en passant en arguments un objet de classe `AuthRecord`, construit par l'application et ayant les propriétés suivantes:
- `sessionId`: identifiant de session.
- `time`: date-heure en seconde de création du record.
- _challenge_: propriété virtuelle _sessionId '/' time_
- Si l'utilisateur doit être authentifié en tant que tel:
  - `userId`: de l'utilisateur.
  - `userSign`: signature par la clé privée de signature de l'utilisateur, du _challenge_.
- `signatures`: objet ayant une propriété par `credId` de credential inscrit dans le record donnant la signature du challenge par la clé privée de signature du credential.

Au démarrage d'une opération, le `AuthRecord` joint est scanné:
- si la signature du `userId` est présente mais pas validée, c'est un échec.
- une map des  `[docCl docPk]` dont la signature a été vérifiée et validée est établie donne le couple [`credId`, `signature`]. `credId` permet à l'opération,
  - soit d'accéder à l'objet `cred` pointée par `credId` dans la map `creds` du document identifié par `docCl docPk`
  - soit, si la classe de documents n'embarque pas les credentials, d'accéder au document _credential_ correspondant et d'en lire l'objet `cred`,
  - depuis cet objet la clé de vérification permet de vérifier que le _challenge_ a été correctement signé.
  - l'objet `cred` est conservé dans le `AuthRecord` par l'opération, ainsi que le document (_dissocié_ ou maître pour un _embarqué_) et pourra être consulté à volonté par le traitement de l'opération pour décider ce qu'il peut / doit faire en fonction des paramètres inscrits dans `cred`.

> La liste des credentials en échec de vérification est également générée afin de documenter l'exception de rejet de l'opération associée.

> Une opération _peut_ requérir que l'utilisateur soit _authentifié_, voire qu'il soit inscrit comme _administrateur_ du service.

# _Chats_ entre utilisateurs disposant d'un credential sur un même document
La classe du document peut être _virtuelle_.

Les utilisateurs détenteurs d'un credential d'un document `docCl docPk` forment de facto un _groupe_ dont les membres peuvent se connaître les uns les autres typiquement par des propriétés dépendantes de la classe `docCl`.

> Ces utilisateurs ont donc une vision _explicite_ des autres: _nom, carte de visite avec photo, autres propriétés libres, etc_

Chaque credential disposant d'une clé _publique_ de cryptage `pubc`, il peut s'établir des _chats_ entre **DEUX** membres de ce groupe.

Soit deux credentials A et B ayant un chat entre eux. Tout item de chat écrit par A est dédoublé:
- une copie cryptée par A avec la clé de cryptage de B et stockée dans le credential B (dans `props.chat` par exemple).
- une copie cryptée par A avec sa propre clé publique de cryptage et stockée dans le credential de A.

> Un même item peut être _envoyé_ N fois (comme des CC), l'expéditeur n'en ayant qu'une copie (et non N).

### Quelques règles:
- un item peut être marqué _important_ par son **destinataire**.
- le nombre d'items de chat par credential est limité.
- le volume total des items par credential est aussi limité.
- quand le volume est excessif, les plus anciens disparaissent en essayant de conserver ceux _importants_.
- **A dispose d'une liste noire**. Si B est en liste noire de A,
  - il n'a droit **qu'à un seul item chez A**, les précédents s'effacent,
  - cet item est limité en taille (50 signes),
  - il est marqué _liste noire_ et est prioritaire à l'effacement en cas d'excès de volume.
- **A peut à l'inverse exprimer une liste blanche**, tous ceux non cités sont en liste noire.

# Formulaires de _demande / proposition_
Un utilisateur U peut, selon la logique applicative, créer de son propre chef certains documents et s'en donner à lui-même le credential d'accès. Une opération peut effectuer ce traitement sur l'instant.

Mais dans bien des cas U a besoin de recourir à un _tiers_ ayant le pouvoir correspondant pour réaliser cette tâche:
- soit de création d'un document et d'obtention du credential associé,
- soit d'obtention d'un credential sur un document existant, virtuel ou réel.

Il doit engager un _processus_ non immédiat puisque faisant apparaître 2 interlocuteurs, U et un tiers T, ce dernier n'étant par principe pas disponible de manière synchronisée. De plus,
- T n'est pas obligé d'accepter la demande de U telle quelle et peut faire jouer son droit d'arbitrage humain _métier_,
- réciproquement U n'est pas obligé d'accepter les options prises par T et peut jouer de son droit à en négocier les termes, voire à renoncer à sa demande.

### Un processus en 4 états
**(A) Ouverture d'un formulaire par U:**
- U saisit les paramètres de sa demande, ses souhaits, et y joint un texte libre.
- le formulaire est créé en état (1).

**(B) Un tiers ayant les pouvoirs de traiter le formulaire** (qui est en état (1)) l'ouvre et:
- **soit** accepte les termes proposés par U:
  - l'opération correspondante de création de document / credential est exécutée. Le (ou les)credentials sont créés _en attente_ et ne seront effectivement activés qu'à l'occasion de la prochaine ouverture de session de U (voire sur l'instant si U est à l'écoute).
  - le formulaire passe en état (3) _traité avec succès_ et est archivé pendant quelque temps.
- **soit** n'accepte pas les termes proposés par U, les corrige et joint un texte libre. Le formulaire passe en état (2).

**(C) U rouvre son formulaire** (qui est en état (2)) et:
- **soit** en accepte les termes. 
  - l'opération correspondante est exécutée.
  - le formulaire passe en état (3) _traité avec succès_ et est archivé pendant quelque temps.
- **soit** en modifie les termes et y joint un texte libre.
  - le formulaire repasse en état (1) (T pourra alors s'en saisir à nouveau).
- **soit** renonce à sa demande.
  - le formulaire passe en état (4) _annulé_ et est archivé pendant quelque temps.

**(D) Variante du processus:** c'est T qui prend l'initiative de créer un formulaire en faisant une _proposition_:
- T saisit les paramètres de sa proposition et y joint un texte libre.
- le formulaire est créé en état (2) d'où U pourra s'en saisir (étape (C) ci-dessus).

Les états successifs d'un formulaire après sa création sont donc les suivants:
- (0) : état fugitif en mémoire _en création_.
- (1) : saisi / modifié par U en attente d'acceptation / modification par T.
- (2) : saisi / modifié par T en attente d'acceptation / modification par U.
- (3) : processus terminé avec succès, archivé un certain temps.
- (4) : processus annulé, archivé un certain temps.

**Variantes en cours de processus:**
- un formulaire en état (1) peut être repris par U avant que T ne s'en saisisse et,
  - modifié : reste en état (1).
  - rétabli tel que T l'avait proposé et accepté: passe en état (3).
  - annulé : passe en état (4).
- un formulaire en état (2) peut être repris par T avant que U ne s'en saisisse et,
  - modifié : reste en état (2).
  - rétabli tel que U l'avait proposé et accepté: passe en état (3).

## Types de formulaires
Il existe plusieurs **types** de formulaire, autant que de besoins métier à couvrir.
- les informations à saisir sont différentes.
- le traitement final à effectuer est différent selon le type.

### Classe de _document_ `Form`
La création d'un formulaire de type `type` donne lieu à:
- la **création d'un document** de classe `svc$Form_type` héritant de la classe générique `Form` stocké dans la DB du service pour cette organisation.
- la **création d'une nouvelle entrée `Events`** dans le _Master Directory_.

##### Discussion
Il faut que l'utilisateur U puisse avoir une vue de _tous_ les formulaires qui le concerne, tous services et organisations confondues, pas forcément avec le détail du formulaire mais a minima un résumé lui permettant,
- de savoir si un nouveau formulaire est disponible.
- de savoir si des formulaires déjà connus avaient changé d'état depuis la dernière fois qu'il en a inspecté la liste.
- ce que concerne le formulaire et son statut.

**Deux options sont techniquement possibles:**
- inscription dans la _Safe box_ de U.
  - l'inscription par un tiers est possible (voir _credentials en attente_) mais complexe à protéger.
  - la mise à jour de l'état du résumé du formulaire est fréquente et la _Safe Box_ n'a pas une structure optimale pour supporter des modifications ponctuelles.
  - par principe même un formulaire a une durée de vie limitée.
- inscription dans une table dédiée du _Master Directory_.
  - c'est techniquement plus simple.
  - ça fait gérer une table spécifique `ZZEVENTS`, tous services et organisations confondues, ce qui est un élément de fragilité / performances (mais pour des opérations peu critiques et pas en débit stressant).

### Table `ZZEVENTS` du _Master Directory_
Cette table a une portée plus générique que le suivi des formulaires et a pour objet d'enregistrer des événements / processus génériques pour un utilisateur U tous services et organisations confondus.

**Propriétés:**
- Immuables après création:
  - `eventId`: (PK) identifiant universel de l’événement / processus (`formId` pour un Form).
  - `type`: code du type d'événement / processus.
  - `userId`: utilisateur cible (INDEX).
  - `svc`: service concerné.
  - `org`: organisation concernée.
  - `chk`: SHA raccourci de la sérialisation de `[id type userId svc org]`
- Modifiables par les opérations seulement:
  - `v`: version, date-heure (_epoch_) du _document_. 
  - `ttl`: time-to-live calculé depuis `v` et `type`. (INDEX pour purges périodiques).
  - `status`: son statut courant.
  - `detail`: liste de strings dont la signification dépend de _type_.
- Lisibles et modifiables par U seulement:
  - `comment`: commentaire de U crypté par sa clé K.
  - `lv`: last view, date-heure du dernier état _vu_ par U. La comparaison avec `v` permet de détecter ce qui a _changé_ depuis le dernier scan par U.

Opérations supportées:
- **création par une opération**. Toutes les propriétés sont citées, toutefois:
  - `chk` n'est pas fourni mais calculé.
  - `lv` est égal à `v` ou 0.
  - `comment` est facultatif (absent à la création par un _tiers_).
- **resynchronisation**. Demandée par une opération pour mettre à jour `status detail v`.
  - la fourniture de la sérialisation de `[id type userId svc org]` permet de la confronter avec `chk` à titre de vérification que l'opération est bien licite.
- **mise à jour par U**. Mise à jour de `lv` et / ou `comment`.
  - la fourniture de la sérialisation de `[id type userId svc org]` permet de la confronter avec `chk` à titre de vérification que l'opération est bien licite.
- **purge**:
  - soit explicite (sérialisation de `[id type userId svc org]` fournie pour vérification).
  - soit par scan périodique sur `ttl`.

### Propriétés du document `Form`
Il est hébergé dans la DB spécifique de `svc / org`.
- `_svc` `_org` (en mémoire) comme pour tout document.
- `formId`: ID universel aléatoire.
- `type`: type du formulaire.
- `userId`: utilisateur cible.
- `v`: version du document (_epoch_).
- `status`: de 1 à 4.
- `etcU`: objet de structure spécifique du type. Saisi par l'utilisateur.
- `etcB`: objet de structure spécifique du type. Saisi par le tiers.
- `opts`: objet de structure spécifique du type destiné à stocker toutes données qui seront requises lors de la validation et qui ne peuvent être générées / calculées que au cours d'une session de U (ou de T).
- `msgU`: message écrit par U.
- `msgT`: message écrit par le tiers.
- `creds`: liste des credentials permettant à un tiers d'agir quand il possède l'un de ceux-là: `[ docCl1/docPk1 ... ]`.

#### Cryptage de `msgU` et `msgT`
`msgU` est le texte écrit par U: il est crypté par le couple, de sa propre clé _privée_ `D` de décryptage et de la clé _publique_ `C` de cryptage du type de formulaire.

Une opération de lecture du formulaire peut décrypter `msgU` en utilisant le couple, de la clé _privée_ de décryptage du formulaire (accessible dans l'opération du service) et de la clé _publique_ de cryptage de U (également accessible puisque `userId` est l'ID de U). 

`msgU` est,
- envoyée crypté depuis une session de U, 
- relu en clair depuis toute session de U ou de T.

`msgT` est le texte écrit par T: il est envoyé en clair à l'opération d'enregistrement du formulaire ou il est crypté par le couple, de la clé _privée_ de décryptage du formulaire (accessible dans l'opération du service) et de la clé _publique_ de cryptage de U (également accessible puisque `userId` est l'ID de U).

Une opération de lecture peut décrypter `msgT` en utilisant le couple, de la clé _privée_ de décryptage du formulaire (accessible dans l'opération du service) et de la clé _publique_ de cryptage de U (également accessible puisque `userId` est l'ID de U).

`msgT` est,
- envoyée en clair depuis une session de T, 
- relu en clair depuis toute session de U ou de T.

### Descriptif d'un `type`
Un descriptif _statique_ des types de formulaires définit pour chaque type:
- `categ`: un code de classement permettant à l'affichage de regrouper les formulaires dans une présentation à 2 niveaux.
- `key`: un code renvoyant dans la configuration de déploiement à un couple de clés `D C` de décryptage / cryptage.
- `creds`: un _template_ des credentials requis pour un tiers: `[ docCli/xi ... ]`
  - les `docCli` sont des classes de documents dont un credential est requis.
  - pour chaque classe, `xi` est sa `pk`, exprimé:
    - soit explicitement comme `/1 /histoire ...`
    - soit sous la forme `$1 $2 ...`
  - si la liste ne contient qu'un seul terme `['A']` c'est que seul un administrateur peut traiter les formulaires de ce type.

La liste `creds` est générée depuis le _template_ en remplaçant dans celui-ci `$1 $2 ...` par les valeurs des propriétés $1 $2 ... de l'objet `etc`: la liste de credentials dépend donc de la saisie, par exemple d'une cible désignée à la saisie.

### Traitement final
Il peut être déclenché soit par U soit par le tiers.

Il faut que `etcU` et `etcT` existent et soit égaux, preuve que U et le tiers ont chacun vu la solution et en sont d'accord.

# Annexe : concept _d'Office de confiance_
Supposons qu'il existe des _groupes d'intérêt_, chacun étant matérialisé par un _document_ dont les membres du groupe d'intérêt détiennent un credential.

Le groupe peut héberger tout un ensemble de _documents dossiers_ confidentiels cryptés par un jeu de clés AES `K1 K2 ...`
- un membre B peut se faire transmettre certaines de ces clés par un membre A qui les détient, la recevoir cryptée par `privA/pubB`, la décrypter dans sa session, la ré-encrypter par sa clé K et la stocker dans son credential par une opération ad hoc.
- les membres du groupe gérés en gros par cooptation sont en mesure de se communiquer entre eux ces clés **sans que jamais elles ne transitent ni ne soit stockées en clair** ni sur le réseau, ni dans la DB de l'organisation.

De nombreux _dossiers_ peuvent ainsi être cryptés par ces clés et ne peuvent être décryptés que par les membres du groupe d'intérêt (du moins ceux ayant reçu les clés correspondantes).

**Que se passe-t-il si tous les membres disparaissent (ou qu'il ne reste plus qu'un ou quelques membres inactifs) ?**

> Les dossiers sont définitivement perdus, en réalité stockés cryptés mais dont plus personne n'a les clés de décryptage.

Ce peut être le fonctionnement souhaité mais on peut aussi souhaiter disposer d'un _stockage de sécurité_ où placer ces clés et pouvoir les ressortir pour les confier à un nouvel utilisateur actif.

Pour cela on peut définir un _document_ **Office de confiance** en charge de conserver les clés `K1 K2 ...` et de ne les communiquer _qu'à bon escient_ et _qui de droit_:
- sur demande d'un nouvel utilisateur N _licite_ (???) de lui communiquer les clés K1 K2 ... lui permettant ainsi d'avoir un credential sur le groupe en déshérence.

> _à bon escient_,  _qui de droit_, _licite_ ... : des règles formelles à définir, voire des procédures d'habilitation externe à l'application à définir.

> Si les clés sont stockées dans le document **Office de confiance** quel cryptage employer ?

**Option #1**
- crypter toutes les clés `K1 K2 ...` par une clé `OCK` qui peut être mémorisée dans le credential d'accès **d'un** utilisateur _Office_ au document **Office de confiance**.
- dans ce cas il faudra que, s'il y a plusieurs utilisateurs ayant un credential sur le document **Office de confiance**, ils se communiquent les uns les autres cette clé `OCK`.
- l'impasse éventuelle est reproduite au niveau de l'Office avec les nuances suivantes:
  - le point de fragilité est centralisé et non plus présent en autant d'exemplaires qu'il y a de groupes.
  - on peut espérer que le rôle de membre de l'Office soit assez important pour que l'organisation s'assure qu'il existe toujours au moins un utilisateur (ou _une personne morale_) vivant et actif.

**Option #2**
- la clé `OCK` n'est pas aléatoire mais résulte du hash d'une phrase secrète (ou deux par sécurité) _bien connue des bonnes personnes_. Mais ce n'est pas très différent de la déclaration d'un utilisateur _personne morale_ ayant accès à l'Office.

**Option #3 : le _document_ **Office de confiance** est _virtuel_.**
- un utilisateur / _personne morale_ toujours vivant et toujours actif détient un credential sur ce document virtuel et y stocke les clés `K1 K2 ...`.

### Synthèse
Le concept **d'Office de confiance** consiste à définir une autorité, privilégiée, supérieure aux autres détenant des clés secrètes et en conséquence,
- susceptible de les publier,
- susceptible de les communiquer à des _personnes non recommandables_.

Le seul moyen pour éviter ce _pouvoir exorbitant_ est de ne fonctionner que par transmission de clés par _cooptation_ avec le risque de perte définitive de dossiers quand le cercle des _cooptés_ est devenu vide ou de facto inopérant par manque de membre réellement actif.
